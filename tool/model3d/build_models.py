"""OnePress 3D model build. Run headless from the project root:

    blender -b --python-exit-code 1 -P tool/model3d/build_models.py -- woman --preview
    blender -b --python-exit-code 1 -P tool/model3d/build_models.py -- man --preview

Options after "--": the gender, then
    --preview        render check images into tool/model3d/previews/
    --only a,b       build only these garments (faster when adding one)
    --no-export      skip writing the GLB
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy  # noqa: E402
from common import args, clear_scene, ensure_dirs, PREVIEW  # noqa: E402
import humans  # noqa: E402
import posing  # noqa: E402
import preview  # noqa: E402
import garments as G  # noqa: E402
import catalog  # noqa: E402
import export  # noqa: E402
import morphs  # noqa: E402
import json  # noqa: E402
import numpy as np  # noqa: E402
from mathutils import Vector  # noqa: E402
from common import OUT_MODELS  # noqa: E402

a = args()
gender = a[0] if a and not a[0].startswith("--") else "woman"
only = a[a.index("--only") + 1].split(",") if "--only" in a else None
ensure_dirs()
clear_scene()

rig, body, parts = humans.build_human(gender)
captured = parts.pop("morphs")
# Flat nipples: they printed through every top (the body is never bare).
print("NIPPLES flattened", G.flatten_nipples(body))
height = max((body.matrix_world @ v.co).z for v in body.data.vertices)
print("HEIGHT", gender, round(height, 3), "verts", len(body.data.vertices))

# Garments are built on the rest pose.
posing.reset(rig)
info = G.BodyInfo(body, rig)
built = {}
for gid, (slot, genders, colour) in catalog.GARMENTS.items():
    if gender not in genders or (only and gid not in only):
        continue
    obj = catalog.make_object(info, gid, gender, rig, colour)
    built[gid] = obj
    print("GARMENT", gid, len(obj.data.vertices))

# Blazers and jackets sit clearly outside every top that can be worn under
# them, so the shirt never shows through the sleeves or sides.
inner_tops = [built[g] for g in ("base_top", "tshirt", "shirt", "hoodie", "dress", "maxi_dress", "robe") if g in built]
for gid, obj in built.items():
    if catalog.GARMENTS[gid][0] == "outer" and inner_tops:
        n = G.layer_over(info, obj, inner_tops, margin=0.005, z_max=info.z_neck - 0.03)
        print("LAYER", gid, "pushed", n, "of", len(obj.data.vertices))

# Softer skin weights on tops, so sleeves don't pinch when an arm goes up.
for gid in ("base_top", "tshirt", "shirt", "hoodie", "blazer", "jacket", "dress", "maxi_dress", "robe"):
    if gid in built:
        G.smooth_weights(built[gid])

# Long hair lies on the clothes: out of every top in the base model, and
# out of blazers/jackets through the "over_outer" key (set by the viewer
# while one is worn).
hair_tops = [built[g] for g in ("base_top", "tshirt", "shirt", "hoodie", "dress", "maxi_dress", "robe") if g in built]
hair_outers = [built[g] for g in ("blazer", "jacket") if g in built]
hair_keys = {}
for style, h in parts["hairs"].items():
    inv = np.linalg.inv(np.array(h.matrix_world)[:3, :3])
    d = G.hair_clear(info, h, hair_tops) @ inv.T
    for v, dv in zip(h.data.vertices, d):
        if dv.any():
            v.co = v.co + Vector(dv)
    h.data.update()
    if hair_outers:
        hair_keys[style] = G.hair_clear(info, h, hair_tops + hair_outers, margin=0.005) @ inv.T
    print("HAIR", style, "moved", int((np.abs(d).sum(axis=1) > 0).sum()),
          "outer key", int((np.abs(hair_keys.get(style, d * 0)).sum(axis=1) > 0).sum()))

base = posing.base_pose(rig, gender)
core = (info.armw < 0.3) & (np.abs(info.co[:, 2] - (info.z_belly - 0.03)) < 0.015) & (info.co[:, 0] > 0)
hip_info = {"hip_x": float(info.co[core][:, 0].max()), "hip_y": float(info.bone["pelvis"][0][1]),
            "hip_z": float(info.z_belly - 0.03)}
P = posing.key_poses(rig, gender, base, hip_info)

# Heels: a raised heel under the shoe, and the pose the viewer puts the feet
# in while they're worn (body lifted, feet tipped onto the balls).
heel = None
heeled = [g for g in catalog.HEELED if g in built]
if heeled:
    lift = catalog.heel_pose(info, rig, base)
    for g in heeled:
        catalog.add_heels(info, rig, built[g], base, catalog.HEEL_ANGLE, lift)
    heel = {"lift": round(lift, 4), "footAngle": catalog.HEEL_ANGLE}
    print("HEELS lift", round(lift, 3), "foot angle", catalog.HEEL_ANGLE)
    posing.apply(rig, base)


def show(ids, hair=None):
    for gid, o in built.items():
        o.hide_render = gid not in ids
    for style, h in parts["hairs"].items():
        h.hide_render = style != (hair or next(iter(parts["hairs"])))


if "--preview" in a:
    cam = preview.setup()
    looks = [("base", ["base_top", "base_bottom"], None)]
    if gender == "woman":
        looks += [("look1", ["tshirt", "jeans_straight", "sneakers"], "ponytail"),
                  ("look2", ["dress", "blazer", "heels"], "long"),
                  ("look3", ["hoodie", "skirt", "boots"], "bob"),
                  ("look4", ["shirt", "trousers", "jacket", "sneakers"], "braid"),
                  ("look5", ["robe", "sandals"], "long"),
                  ("look6", ["maxi_dress", "heeled_sandals"], "bob"),
                  ("look7", ["tshirt", "maxi_skirt", "sandals"], "ponytail")]
    else:
        looks += [("look1", ["tshirt", "jeans_straight", "sneakers"], "short"),
                  ("look2", ["shirt", "trousers", "blazer", "boots"], "textured"),
                  ("look3", ["hoodie", "shorts", "sneakers"], "swept"),
                  ("look4", ["base_top", "jeans_skinny", "jacket", "boots"], "afro"),
                  ("look5", ["robe", "sandals"], "short")]
    for name, ids, hair in looks:
        if only and not all(i in built or i.startswith("base") for i in ids):
            continue
        show(ids, hair)
        preview.frame(cam, height)
        preview.render(os.path.join(PREVIEW, "%s_%s.png" % (gender, name)))
    # Open shoes up close: the straps against the bare foot.
    for gid in catalog.OPEN_SHOES:
        if gid in built:
            show(["base_top", "base_bottom", gid])
            preview.frame(cam, height, yaw=25, zoom=9, center_z=0.07)
            preview.render(os.path.join(PREVIEW, "%s_%s_close.png" % (gender, gid)))
    show(["base_top", "base_bottom"])
    preview.frame(cam, height, zoom=4.5, center_z=height - 0.13)
    preview.render(os.path.join(PREVIEW, gender + "_face.png"))
    posing.update()
    hp = rig.pose.bones["hand_l"].head
    preview.frame(cam, height, zoom=6, center_z=hp.z - 0.05)
    cam.location.x = hp.x
    preview.render(os.path.join(PREVIEW, gender + "_hand.png"))

if "--preview" in a:
    # Key poses, to check the animations.
    show(["tshirt", "jeans_straight", "sneakers"])
    for k in ("shift", "hip", "turn", "look", "hips", "shoulder", "hair", "step", "wave"):
        posing.apply(rig, P[k])
        preview.frame(cam, height)
        preview.render(os.path.join(PREVIEW, "%s_pose_%s.png" % (gender, k)))
    posing.apply(rig, base)

if "--no-export" not in a:
    posing.reset(rig)
    actions = posing.bake_animations(rig, base, P)
    # Shape keys: blink/smile/heavy/slim on the body, copied onto the rest.
    deltas = morphs.body_deltas(body, captured)
    morphs.add_keys(body, deltas)
    morphs.transfer(body, deltas, {
        "garment": list(built.values()),
        "lashes": [parts["lashes"]],
    })
    for style, d in hair_keys.items():
        morphs.add_keys(parts["hairs"][style], {"over_outer": d})
    export.tidy_materials(body, parts)
    morphs.subdivide_with_keys(body)
    export.split_feet(body, info.z_ankle - 0.025)
    for gid, o in built.items():
        o["garment"] = gid
    tones = export.skin_textures(gender, humans.SKIN_TONES[gender])
    path = os.path.join(OUT_MODELS, gender + ".glb")
    size = export.export_glb(gender, path)
    print("EXPORTED", path, round(size / 1e6, 2), "MB")
    manifest = {
        "gender": gender,
        "model": gender + ".glb",
        "height": round(height, 3),
        "hair": [h[0] for h in humans.BODIES[gender]["hair"]],
        "skinTones": tones,
        "animations": {k: v[0] for k, v in posing.ANIMS.items()},
        "garments": {gid: {"node": "G_" + gid, "slot": catalog.GARMENTS[gid][0],
                           "color": catalog.GARMENTS[gid][2]} for gid in built},
        "heels": heel,
        "morphs": list(morphs.KEYS) + ["over_outer"],
    }
    with open(os.path.join(OUT_MODELS, gender + ".json"), "w") as fh:
        json.dump(manifest, fh, indent=1)

bpy.ops.wm.save_as_mainfile(filepath=os.path.join(PREVIEW, gender + ".blend"))
