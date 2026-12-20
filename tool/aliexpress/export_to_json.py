"""Turns an AliExpress Portals export (Ad Center → Select all → Export
selected: an .xls file) into a JSON list of shop products, ready for
upload_products.mjs.

    python3 export_to_json.py export.xls products.json

Needs the `xlrd` package. Each product gets a shop group (Subcategory.name in
lib/data/models/product.dart) from the words in its title; one that fits no
group, or is something the shop shouldn't sell, is listed as skipped and left
out. The groups named here must exist in the app. The sheet's name says the delivery country and currency (TR_TRY_en).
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
    # Things for businesses, not shoppers: custom shop signs, label printing.
    (r"label making|custom(ized)? (logo|label|sign)|clothes store|boutique .*(metal|rack|display)|\boem\b.*wholesale", "made for businesses, not shoppers"),
]

WOMEN = r"\b(women|woman|womens|ladies|lady|female|girls?)\b"
MEN = r"\b(men|man|mens|male|boys?)\b"

# Shoes are sorted before clothing ("wedding dress shoes" are shoes).
FOOTWEAR = (
    r"\b(shoes?|heels?|pumps|sandals?|boots?|booties|slippers?|mules?|sneakers?|loafers?"
    r"|flip flops?|stilettos?|slingbacks?|mary janes?|espadrilles?)\b"
)

# Checked before clothing, so a "coat rack" or a "phone case" isn't filed as
# clothes. First match wins.
BEFORE_CLOTHING = [
    ("techAudio", r"earbuds?|headphones?|earphones?|headset"),
    ("techSmartwatches", r"smart ?watch|fitness band|smart band"),
    ("techChargers", r"charger|power ?bank|charging cable|usb cable"),
    (
        "techPhoneAccessories",
        r"phone case|case for (iphone|samsung|xiaomi|huawei)|iphone case|screen protector|selfie stick"
        r"|(phone|smartphone) (holder|stand|mount|cage|stabilizer|grip|tripod|video cage)|\bcable\b",
    ),
    ("techSpeakers", r"speaker|soundbar"),
    ("techGadgets", r"projector|drone|\bcamera\b|smart (plug|bulb|home)|vr headset|game ?pad|console|keyboard|\bmouse\b"),
    ("homeStorage", r"\bracks?\b|hangers?|organizer|storage|wardrobe|closet|\bshelf\b|drawer"),
]

# Clothing, by kind: (kind, words). First match wins, so a "hooded denim
# jacket" is a jacket.
CLOTHING = [
    ("coats", r"\b(coats?|jackets?|blazers?|windbreakers?|parkas?|bombers?|overcoats?|trench)\b|leatherjacket"),
    ("dresses", r"\b(dress(es)?(?! shirts?)|gowns?|abaya)\b"),
    ("jeans", r"\bjeans\b"),
    ("swim", r"bikini|swimsuit|swimwear|swim trunks"),
    ("active", r"yoga|leggings|sports bra|activewear|tracksuit|sportswear|joggers?|gym shorts"),
    ("tops", r"t-?shirts?|\bshirts?\b|\btees?\b|\bpolos?\b|hoodies?|hooded|sweatshirts?|blouses?"),
    (
        "other",
        r"sweaters?|pullovers?|cardigans?|knit(ted|wear)?|\bvests?\b|\bpants\b|trousers|\bshorts\b|jumpsuits?|overalls"
        r"|rompers?|bodysuits?|\bsuits?\b|pieces? sets?|costumes?|cosplay|outfits?|uniforms?|clothes|clothing"
        r"|pajamas?|skirts?|\btops?\b",
    ),
]
# kind → the group for a women's piece, a men's piece, and one for both
# (or that doesn't say).
CLOTHING_GROUP = {
    "coats": ("womenCoats", "menCoats", "menCoats"),
    "dresses": ("womenDresses", "menClothing", "womenDresses"),
    "jeans": ("womenJeans", "menJeans", "menJeans"),
    "swim": ("womenSwimwear", "menClothing", "womenSwimwear"),
    "active": ("womenActivewear", "menSportswear", "menSportswear"),
    "tops": ("womenClothing", "menShirts", "menShirts"),
    "other": ("womenClothing", "menClothing", "menClothing"),
}

# Worn but not clothing: (words, women's group, men's group, group for both).
ACCESSORIES = [
    (r"\bwigs?\b(?!.*(costume|outfit|uniform))", "womenAccessories", "menAccessories", "womenAccessories"),
    (
        r"bracelet|necklace|earrings?|\bring\b|jewel|anklet|brooch|badge|hair (clip|band|extension)|scarf|shawl|hijab",
        "womenAccessories", "menAccessories", "womenAccessories",
    ),
    (r"handbag|shoulder bag|crossbody bag|\bpurse\b|clutch|tote bag", "womenHandbags", "menAccessories", "womenHandbags"),
    (r"\bwatch(es)?\b", "womenAccessories", "menWatches", "menWatches"),
    (
        r"\bhats?\b|\bcaps?\b|beanie|gloves|sunglasses|glasses|eyewear|eyeglass|wallet|\bbelts?\b|backpack|\bties?\b",
        "womenAccessories", "menAccessories", "menAccessories",
    ),
]

# Everything else. First match wins.
AFTER_CLOTHING = [
    ("homeDecor", r"bouquet|eternal flower|preserved rose|candle|\bvase\b|wall art|home decor|\bdecor\b"),
    ("homeKitchen", r"thermal bottle|thermos|water bottle|\bmug\b|cookware|frying pan|kitchen|lunch box|tumbler"),
    ("homeLamps", r"\blamp\b|night light|led strip|chandelier"),
    ("homeBedding", r"bedding|duvet|pillow|bed sheet|blanket|\bquilt\b"),
    ("womenBeauty", r"makeup|lipstick|skincare|serum|mascara|eyeshadow|perfume|nail polish"),
    ("menGrooming", r"shaver|trimmer|beard|razor"),
    (
        "homeOutdoor",
        r"camping|\btent\b|\btarp\b|canopy|bicycle|\bbike\b|fishing|hiking|hunting|sleeping bag|picnic|bbq|dumbbell|fitness",
    ),
]

SECTION = lambda group: re.match(r"[a-z]+", group).group(0)  # womenDresses → women


def money(text):
    """'TRY 1,050.76' → 1050.76; None when there is no number."""
    m = re.search(r"\d[\d,]*(?:\.\d+)?", str(text))
    return float(m.group(0).replace(",", "")) if m else None


def side_of(title):
    """0 for a women's piece, 1 for a men's, 2 for both or unsaid."""
    low = title.lower().replace("’", "'").replace("'s", "s")
    women, men = re.search(WOMEN, low), re.search(MEN, low)
    return 0 if women and not men else 1 if men and not women else 2


def group_for(title):
    """(shop group, None), or (None, why it is left out)."""
    low = title.lower()
    for words, why in BLOCKED:
        if re.search(words, low):
            return None, why
    side = side_of(title)
    if re.search(FOOTWEAR, low) and not re.search(r"phone|shoe (rack|cabinet|organizer|box)", low):
        return ("menShoes" if side == 1 else "womenShoes"), None
    for group, words in BEFORE_CLOTHING:
        if re.search(words, low):
            return group, None
    # A costume that comes with a wig is a costume; a wig alone, a hat or a
    # brooch is an accessory even when its title says "clothes".
    for words, *groups in ACCESSORIES:
        if re.search(words, low) and not re.search(r"costume|outfit|uniform|\b(coats?|jackets?|shirts?|dress)\b", low):
            return groups[side], None
    for kind, words in CLOTHING:
        if re.search(words, low):
            return CLOTHING_GROUP[kind][side], None
    for words, *groups in ACCESSORIES:
        if re.search(words, low):
            return groups[side], None
    for group, words in AFTER_CLOTHING:
        if re.search(words, low):
            return group, None
    return None, "fits no group of the shop"


def gender_for(group, title):
    if SECTION(group) in ("tech", "home"):
        return "unisex"
    return ("women", "men", "unisex")[side_of(title)]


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
