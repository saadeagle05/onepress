"""Turns an AliExpress Portals export (Ad Center → Select all → Export
selected: an .xls file) into a JSON list of shop products, ready for
upload_products.mjs.

    python3 export_to_json.py export.xls products.json

Needs the `xlrd` package. Each product gets a shop group (Subcategory.name in
lib/data/models/product.dart) from the words in its title; one that fits no
group, or is something the shop shouldn't sell, is listed as skipped and left
out. The sheet's name says the delivery country and currency (TR_TRY_en).
"""
import json
import re
import sys

import xlrd

# Left out whatever their group: health claims, alcohol, weapons, adult.
BLOCKED = [
    (r"probiotic|supplement|vitamin|capsule|slimming|weight loss|medicine", "health supplement"),
    (r"distill|moonshine|brewing|\bvape|e-?cig|tobacco|hookah", "alcohol or tobacco equipment"),
    (r"\bknife\b(?! set)|dagger|stun gun|pepper spray|crossbow", "weapon"),
    (r"\bsex\b|adult toy|lingerie|nightgown|fetish|see[- ]through", "adult product"),
]

WOMEN = r"\b(women|woman|ladies|lady|female|girls?)\b"
MEN = r"\b(men|man|male|boys?)\b"

# Shoes are sorted before everything else ("wedding dress shoes" are shoes,
# "quilted boots" aren't bedding): men's only when the title says men and
# not women, women's otherwise.
FOOTWEAR = (
    r"\b(shoes?|heels?|pumps|sandals?|boots?|booties|slippers?|mules?|sneakers?|loafers?|flats"
    r"|flip flops?|stilettos?|slingbacks?|mary janes?|wedges?|espadrilles?|oxfords?)\b"
)

# First match wins: (group, words that must appear, words that must also appear or None).
RULES = [
    ("techAudio", r"earbuds?|headphones?|earphones?|headset", None),
    ("techSmartwatches", r"smart ?watch|fitness band|smart band", None),
    ("techChargers", r"charger|power ?bank|charging cable|usb cable", None),
    (
        "techPhoneAccessories",
        r"phone case|case for (iphone|samsung|xiaomi|huawei)|iphone case|screen protector|selfie stick"
        r"|(phone|smartphone) (holder|stand|mount|cage|stabilizer|grip|tripod|video cage)|\bcable\b",
        None,
    ),
    ("techSpeakers", r"speaker|soundbar", None),
    ("homeDecor", r"bouquet|eternal flower|preserved rose|candle|\bvase\b|wall art|home decor|\bdecor\b", None),
    ("homeKitchen", r"thermal bottle|thermos|water bottle|\bmug\b|cookware|frying pan|kitchen|lunch box|tumbler", None),
    ("homeLamps", r"\blamp\b|night light|led strip|chandelier", None),
    ("homeBedding", r"bedding|duvet|pillow|bed sheet|blanket|\bquilt\b", None),
    ("homeStorage", r"storage|organizer|shelf|drawer|basket", None),
    ("womenSwimwear", r"bikini|swimsuit|swimwear", None),
    ("womenBeauty", r"makeup|lipstick|skincare|serum|mascara|eyeshadow|perfume|nail polish", None),
    ("womenDresses", r"\bdress\b|\bgown\b|abaya", None),
    ("womenHandbags", r"handbag|shoulder bag|crossbody bag|\bpurse\b|clutch", None),
    ("womenActivewear", r"yoga|leggings|sports bra|activewear", None),
    ("womenJeans", r"jeans", WOMEN),
    ("womenShoes", r"sandals?|heels|shoes|sneakers?|boots|slippers", WOMEN),
    ("womenCoats", r"coat|jacket|blazer|cardigan", WOMEN),
    ("menGrooming", r"shaver|trimmer|beard|razor", None),
    ("menWatches", r"\bwatch(es)?\b", None),
    ("menJeans", r"jeans", None),
    ("menSportswear", r"tracksuit|sportswear|jogger|gym shorts", None),
    ("menOvershirts", r"overshirt|shacket", None),
    ("menShoes", r"sneakers?|shoes|boots|loafers", None),
    ("menShirts", r"t-?shirt|\bshirt\b|\btee\b|polo|hoodie", None),
    ("menAccessories", r"sunglasses|glasses|eyewear|eyeglass|wallet|\bbelt\b|\bcap\b|\bhat\b|backpack", None),
]

SECTION = lambda group: re.match(r"[a-z]+", group).group(0)  # womenDresses → women


def money(text):
    """'TRY 1,050.76' → 1050.76; None when there is no number."""
    m = re.search(r"\d[\d,]*(?:\.\d+)?", str(text))
    return float(m.group(0).replace(",", "")) if m else None


def group_for(title):
    low = title.lower()
    for words, why in BLOCKED:
        if re.search(words, low):
            return None, why
    women, men = re.search(WOMEN, low), re.search(MEN, low)
    if re.search(FOOTWEAR, low) and not re.search(r"phone|shoe (rack|cabinet|organizer|box)", low):
        return ("menShoes" if men and not women else "womenShoes"), None
    for group, words, also in RULES:
        if re.search(words, low) and (also is None or re.search(also, low)):
            # The shop has no women's accessories group: a women's hat
            # doesn't belong in the men's section.
            if SECTION(group) == "men" and women and not men:
                return None, "fits no group of the shop"
            return group, None
    return None, "fits no group of the shop"


def gender_for(group, title):
    low = title.lower()
    women, men = re.search(WOMEN, low), re.search(MEN, low)
    if SECTION(group) in ("tech", "home") or (women and men):
        return "unisex"
    if women:
        return "women"
    if men:
        return "men"
    return {"women": "women", "men": "men" if group == "menShoes" else "unisex"}[SECTION(group)]


def rating(percent):
    """'96.5%' positive feedback → 4.8 out of 5; None when missing."""
    try:
        value = float(str(percent).replace("%", ""))
    except ValueError:
        return None
    return round(min(value, 100) / 20, 1) if value > 0 else None


def main(source, target):
    book = xlrd.open_workbook(source)
    products, skipped = [], []
    for sheet in book.sheets():
        parts = sheet.name.split("_")
        ship_to = parts[0] if len(parts) >= 2 else ""
        head = [str(sheet.cell_value(0, c)).strip() for c in range(sheet.ncols)]
        for r in range(1, sheet.nrows):
            row = {head[c]: sheet.cell_value(r, c) for c in range(sheet.ncols)}
            product_id = re.sub(r"\D", "", str(row.get("ProductId", "")).split(".")[0])
            title = re.sub(r"\s+", " ", str(row.get("Product Desc", ""))).strip()
            image = str(row.get("Image Url", "")).strip()
            link = str(row.get("Promotion Url", "")).strip()
            price = money(row.get("Discount Price"))
            was = money(row.get("Origin Price"))
            currency = str(row.get("Currency", "")).strip()
            problem = None
            if not product_id or not title:
                problem = "no id or title"
            elif not image.startswith("https://"):
                problem = "no picture"
            elif not link.startswith("https://s.click.aliexpress.com/"):
                problem = "no affiliate link"
            elif price is None or not re.fullmatch(r"[A-Z]{3}", currency):
                problem = "no price"
            group = None
            if problem is None:
                group, problem = group_for(title)
            if problem is not None:
                skipped.append({"id": product_id, "title": title[:70], "why": problem})
                continue
            try:
                sold = int(float(row.get("Sales180Day") or 0))
            except ValueError:
                sold = 0
            item = {
                "id": f"ae_{product_id}",
                "productId": product_id,
                "name": title[:160],
                "subcategory": group,
                "category": SECTION(group),
                "gender": gender_for(group, title),
                "imageUrl": image,
                "price": price,
                "currency": currency,
                "url": link,
                "shipTo": ship_to,
                "sold": sold,
            }
            if was is not None and was > price:
                item["originalPrice"] = was
            stars = rating(row.get("Positive Feedback"))
            if stars is not None:
                item["rating"] = stars
            products.append(item)
    with open(target, "w", encoding="utf-8") as out:
        json.dump({"products": products, "skipped": skipped}, out, ensure_ascii=False, indent=1)
    for p in products:
        print(f"  keep  {p['subcategory']:<16} {p['gender']:<6} {p['currency']} {p['price']:>10}  {p['name'][:60]}")
    for s in skipped:
        print(f"  skip  ({s['why']})  {s['title']}")
    print(f"{len(products)} products, {len(skipped)} skipped → {target}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
