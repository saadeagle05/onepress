"""Step 1: create the man and the woman with MPFB (MakeHuman for Blender)."""
import os
import bpy
import bmesh
from common import (HumanService, TargetService, user_data, mpfb_data)
import morphs

# Body settings. MakeHuman macros run 0..1; age 0.5 = 25 years old.
BODIES = {
    "woman": {
        "macro": dict(gender=0.0, age=0.5, muscle=0.58, weight=0.42, height=0.58,
                      proportions=0.85, cupsize=0.48, firmness=0.65),
        # Extra shape targets: a healthy, athletic but slim figure.
        "targets": {
            "stomach/stomach-tone-incr": 0.35,
            "hip/hip-waist-up": 0.15,
            "torso/torso-vshape-decr": 0.10,
        },
        # Hairstyles (switchable in the app). First one is the default.
        "hair": [("long", "long01", "toigo_long_01_black/long01_diffuse_black.png"),
                 ("ponytail", "ponytail01", "dariush086_ponytail01_black/ponytail01_black.png"),
                 ("bob", "bob02", None),
                 ("braid", "braid01", "toigo_braid01_black/braid01_diffuse_black.png")],
        "eyebrows": "eyebrow009",
        "eyelashes": "eyelashes02",
        "eye_color": "brownlight",
        "skin": "young_caucasian_female/young_caucasian_female.mhmat",
    },
    "man": {
        "macro": dict(gender=1.0, age=0.5, muscle=0.86, weight=0.5, height=0.6,
                      proportions=0.85, cupsize=0.5, firmness=0.5),
        # Broad shoulders, defined arms, not bulky.
        "targets": {
            "torso/torso-vshape-incr": 0.7,
            "torso/torso-scale-horiz-incr": 0.2,
            "torso/torso-muscle-pectoral-incr": 0.5,
            "torso/torso-muscle-dorsi-incr": 0.45,
            "arms/l-upperarm-muscle-incr": 0.6, "arms/r-upperarm-muscle-incr": 0.6,
            "arms/l-upperarm-shoulder-muscle-incr": 0.6, "arms/r-upperarm-shoulder-muscle-incr": 0.6,
            "arms/l-lowerarm-muscle-incr": 0.4, "arms/r-lowerarm-muscle-incr": 0.4,
            "neck/neck-scale-horiz-incr": 0.2,
            "stomach/stomach-tone-incr": 0.5,
            "hip/hip-scale-horiz-decr": 0.15,
        },
        "hair": [("short", "short02", None),
                 ("textured", "short04", None),
                 ("swept", "short03", None),
                 ("afro", "afro01", None)],
        "eyebrows": "eyebrow001",
        "eyelashes": "eyelashes01",
        "eye_color": "brownlight",
        "skin": "young_caucasian_male/young_caucasian_male.mhmat",
    },
}

# Skin tone variants: light, light-medium, medium, medium-deep, deep.
# All CC0 MakeHuman skins. The GLB ships with the first one; the others are
# swapped in at runtime from web/model3d/textures/.
SKIN_TONES = {
    "woman": [
        ("light", "young_caucasian_female"),
        ("light_medium", "toigo_light_skin_female_bronze"),
        ("medium", "cutoff3d_indian_female_skin"),
        ("medium_deep", "callharvey3d_midtoned_female"),
        ("deep", "young_african_female"),
    ],
    "man": [
        ("light", "young_caucasian_male"),
        ("light_medium", "toigo_light_skin_male_bronze"),
        ("medium", "young_asian_male"),
        ("medium_deep", "mindfront_skin_male_african_middleage"),
        ("deep", "young_african_male"),
    ],
}


def _load_target(body, name, weight):
    path = os.path.join(mpfb_data("targets"), name + ".target.gz")
    TargetService.load_target(body, path, weight=weight, name=os.path.basename(name))


def _swap_texture(obj, png_path):
    img = bpy.data.images.load(png_path, check_existing=True)
    for mat in obj.data.materials:
        for node in mat.node_tree.nodes:
            if node.type == "TEX_IMAGE" and node.image is not None and "normal" not in node.name.lower():
                node.image = img


def _neutral_hair(obj, colour=(0.42, 0.42, 0.42)):
    """Turn a hair texture into neutral grey detail (any colour multiplies it)."""
    import numpy as np
    for mat in obj.data.materials:
        for node in mat.node_tree.nodes:
            if node.type == "TEX_IMAGE" and node.image is not None and "normal" not in node.name.lower():
                src = node.image
                w, h = src.size
                px = np.empty(w * h * 4, dtype=np.float32)
                src.pixels.foreach_get(px)
                px = px.reshape(-1, 4)
                lum = px[:, :3] @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)
                lum = lum / max(1e-4, float(np.percentile(lum[px[:, 3] > 0.5], 90))) if (px[:, 3] > 0.5).any() else lum
                for c in range(3):
                    px[:, c] = np.clip(lum * colour[c] * 2.2, 0, 1)
                img = bpy.data.images.new(src.name + "_neutral", w, h, alpha=True)
                img.pixels.foreach_set(px.ravel())
                img.pack()
                node.image = img


def build_human(gender):
    cfg = BODIES[gender]
    macro = TargetService.get_default_macro_info_dict()
    macro.update(cfg["macro"])
    body = HumanService.create_human(macro_detail_dict=macro)
    for name, weight in cfg["targets"].items():
        _load_target(body, name, weight)
    # Bake shape keys before rigging so the skeleton fits the final shape.
    TargetService.bake_targets(body)
    # Blink, smile and body-weight keys, read while the mesh is still whole.
    captured = morphs.capture(body, gender, macro)
    lowest = min((body.matrix_world @ v.co).z for v in body.data.vertices
                 if any(g.group == body.vertex_groups["body"].index for g in v.groups))
    body.location.z -= lowest
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.transform_apply(location=True, rotation=False, scale=False)

    rig = HumanService.add_builtin_rig(body, "game_engine")
    rig.name = "Armature"
    rig.data.name = "Armature"

    def add(kind, folder, name):
        return HumanService.add_mhclo_asset(user_data(folder, name, name + ".mhclo"), body,
                                            asset_type=kind, material_type="MAKESKIN", subdiv_levels=0)

    eyes = add("Eyes", "eyes", "low-poly")
    _swap_texture(eyes, user_data("eyes", "materials", cfg["eye_color"] + "_eye.png"))
    brows = add("Eyebrows", "eyebrows", cfg["eyebrows"])
    lashes = add("Eyelashes", "eyelashes", cfg["eyelashes"])
    hairs = {}
    for style, folder, tex in cfg["hair"]:
        h = add("Hair", "hair", folder)
        # Hair is exported as neutral grey detail; the app tints it to the
        # chosen hair colour (black, brunette, blonde, auburn, platinum).
        _neutral_hair(h)
        h.name = "Hair_" + style
        hairs[style] = h

    HumanService.set_character_skin(user_data("skins", cfg["skin"]), body, skin_type="GAMEENGINE")

    _strip_helpers(body)
    for obj in (eyes, brows, lashes, *hairs.values()):
        for m in list(obj.modifiers):
            if m.type != "ARMATURE":
                obj.modifiers.remove(m)
    body.name, eyes.name, brows.name, lashes.name = "Body", "Eyes", "Eyebrows", "Eyelashes"
    return rig, body, {"eyes": eyes, "brows": brows, "lashes": lashes, "hairs": hairs,
                       "morphs": captured}


def _strip_helpers(body):
    """Delete MakeHuman helper geometry (tights, skirt helper, joint cubes)."""
    for m in list(body.modifiers):
        if m.type == "MASK":
            body.modifiers.remove(m)
    gi = body.vertex_groups["body"].index
    bm = bmesh.new()
    bm.from_mesh(body.data)
    deform = bm.verts.layers.deform.active
    kill = [v for v in bm.verts if deform is None or v[deform].get(gi, 0.0) < 0.5]
    bmesh.ops.delete(bm, geom=kill, context="VERTS")
    bm.to_mesh(body.data)
    bm.free()
    for g in list(body.vertex_groups):
        n = g.name
        if n.startswith(("helper", "joint", "Helper", "Joint")) or n in ("Left", "Right", "Mid", "body"):
            body.vertex_groups.remove(g)
