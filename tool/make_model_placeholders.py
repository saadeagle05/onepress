"""Draws the Outfit Builder's placeholder pictures: one base model and three
clothing layers (top, bottom, shoes), all 1024 x 1536 and lined up.

They only show how layering works; replace them with real art (see
assets/model/README.md). The app uses them when built with
--dart-define=MODEL_ROOT=assets/model_placeholder

Run: python3 tool/make_model_placeholders.py   (needs Pillow)
"""
from pathlib import Path

from PIL import Image, ImageDraw

W, H = 1024, 1536
OUT = Path("assets/model_placeholder/woman")

# The pose every layer is cut to (pixels on the 1024 x 1536 canvas).
HEAD = (442, 110, 582, 290)
NECK = (488, 270, 536, 330)
SHOULDERS_Y, WAIST_Y, HIP_Y = 330, 700, 790
TORSO = [(392, SHOULDERS_Y), (632, SHOULDERS_Y), (606, WAIST_Y), (622, HIP_Y),
         (402, HIP_Y), (418, WAIST_Y)]
ARM_L = [(392, SHOULDERS_Y), (350, 360), (318, 760), (352, 770), (400, 420)]
ARM_R = [(632, SHOULDERS_Y), (674, 360), (706, 760), (672, 770), (624, 420)]
LEG_L = [(402, HIP_Y), (510, HIP_Y), (500, 1400), (440, 1400)]
LEG_R = [(514, HIP_Y), (622, HIP_Y), (584, 1400), (524, 1400)]
FOOT_L = (410, 1390, 504, 1440)
FOOT_R = (520, 1390, 614, 1440)

SKIN = (198, 150, 118, 255)
HAIR = (30, 26, 24, 255)


def label(d, xy, text, fill):
    d.text(xy, text, fill=fill, anchor="mm", font_size=28)


def save(img, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, "WEBP", quality=80, method=6)
    print(path, path.stat().st_size // 1024, "KB")


def base():
    img = Image.new("RGBA", (W, H), (236, 232, 226, 255))  # studio backdrop
    d = ImageDraw.Draw(img)
    d.ellipse((430, 95, 594, 330), fill=HAIR)  # long hair behind the head
    for shape in (ARM_L, ARM_R, TORSO, LEG_L, LEG_R):
        d.polygon(shape, fill=SKIN)
    d.rectangle(NECK, fill=SKIN)
    d.ellipse(HEAD, fill=SKIN)
    d.chord((442, 100, 582, 230), 180, 360, fill=HAIR)  # fringe
    for foot in (FOOT_L, FOOT_R):
        d.ellipse(foot, fill=SKIN)
    # Plain underwear so the base reads as a model, not a silhouette.
    d.polygon([(402, 730), (622, 730), (622, HIP_Y + 20), (402, HIP_Y + 20)],
              fill=(120, 116, 110, 255))
    label(d, (W // 2, 1515), "PLACEHOLDER BASE (woman, medium, long, black)",
          (90, 86, 80, 255))
    save(img.convert("RGB"), OUT / "body/medium-long-black.webp")


def layer(name, draw, text, text_y):
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))  # transparent canvas
    d = ImageDraw.Draw(img)
    draw(d)
    label(d, (W // 2, text_y), text, (40, 40, 40, 255))
    save(img, OUT / f"pieces/{name}.webp")


def top(d):  # p02, white T-shirt: torso plus short sleeves
    fill, edge = (250, 249, 245, 255), (160, 156, 150, 255)
    d.polygon([(380, 322), (644, 322), (700, 360), (690, 470), (628, 470),
               (614, 742), (410, 742), (396, 470), (334, 470), (324, 360)],
              fill=fill, outline=edge, width=4)
    d.ellipse((480, 300, 544, 350), fill=SKIN)  # neckline


def bottom(d):  # p51, blue straight jeans: hips to ankles
    fill, edge = (74, 104, 150, 255), (40, 60, 92, 255)
    d.polygon([(400, 712), (624, 712), (626, 800), (590, 1392), (520, 1392),
               (512, 860), (504, 1392), (434, 1392), (398, 800)],
              fill=fill, outline=edge, width=4)


def shoes(d):  # p09, white court sneakers
    fill, edge = (252, 252, 250, 255), (150, 150, 150, 255)
    for x0, x1 in ((402, 512), (512, 622)):
        d.rounded_rectangle((x0, 1376, x1, 1452), radius=26, fill=fill,
                            outline=edge, width=4)
        d.rectangle((x0 + 4, 1436, x1 - 4, 1448), fill=edge)  # sole


base()
layer("p02", top, "TOP p02", 600)
layer("p51", bottom, "BOTTOM p51", 1100)
layer("p09", shoes, "SHOES p09", 1475)
