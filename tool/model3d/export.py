"""Step 4: tidy materials, smooth the body, write the GLB + skin textures."""
import os
import json
import bpy
from common import OUT_MODELS, OUT_TEX, user_data


def _scale(img, size):
    if img is not None and max(img.size) > size:
        img.scale(size, size)


def tidy_materials(body, parts):
    # Body: plain Principled with the diffuse texture (glTF friendly).
    for m in body.data.materials:
        nt = m.node_tree
        bsdf = nt.nodes.get("Principled BSDF")
        for n in list(nt.nodes):
            if n.type == "TEX_IMAGE" and "alpha" in n.name.lower():
                nt.nodes.remove(n)
            elif n.type == "TEX_IMAGE":
                _scale(n.image, 2048)
        if bsdf:
            bsdf.inputs["Roughness"].default_value = 0.52
            if "Specular IOR Level" in bsdf.inputs:
                bsdf.inputs["Specular IOR Level"].default_value = 0.35
    for key, obj in list(parts.items()):
        objs = obj.values() if isinstance(obj, dict) else [obj]
        for o in objs:
            for m in o.data.materials:
                if not m or not m.use_nodes:
                    continue
                nt = m.node_tree
                bsdf = nt.nodes.get("Principled BSDF")
                tex = None
                for n in list(nt.nodes):
                    if n.type == "TEX_IMAGE":
                        if "normal" in n.name.lower() or "bump" in n.name.lower():
                            nt.nodes.remove(n)
                            continue
                        tex = n
                        _scale(n.image, 1024)
                # Rewire: texture colour -> base colour, alpha -> alpha.
                for n in list(nt.nodes):
                    if n.type in ("MIX_RGB", "MIX", "NORMAL_MAP", "BUMP"):
                        nt.nodes.remove(n)
                if tex and bsdf:
                    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
                    if key in ("hairs", "brows", "lashes"):
                        nt.links.new(tex.outputs["Alpha"], bsdf.inputs["Alpha"])
                    bsdf.inputs["Roughness"].default_value = 0.45 if key == "hairs" else 0.3
                m.name = {"hairs": "Hair_" + o.name.split("_", 1)[-1], "brows": "Eyebrows",
                          "lashes": "Eyelashes", "eyes": "Eyes"}.get(key, m.name)
    body.data.materials[0].name = "Skin"


def subdivide_body(body):
    """One level of smoothing for a less 'low-poly' look (face, hands)."""
    bpy.context.view_layer.objects.active = body
    mod = body.modifiers.new("Subdiv", "SUBSURF")
    mod.levels = 1
    mod.render_levels = 1
    bpy.ops.object.modifier_move_to_index(modifier=mod.name, index=0)
    bpy.ops.object.modifier_apply(modifier=mod.name)


def split_feet(body, z_split):
    """Feet below z_split become their own mesh (Body_feet) so the viewer can
    hide them under shoes (no toes poking through)."""
    import bmesh
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.mode_set(mode="EDIT")
    bm = bmesh.from_edit_mesh(body.data)
    for f in bm.faces:
        f.select = all(v.co.z < z_split for v in f.verts)
    bmesh.update_edit_mesh(body.data)
    bpy.ops.mesh.separate(type="SELECTED")
    bpy.ops.object.mode_set(mode="OBJECT")
    feet = [o for o in bpy.context.selected_objects if o != body][0]
    feet.name = "Body_feet"
    feet.data.name = "Body_feet"
    return feet


# The app's skin swatches (lib/app/tokens.dart, OPColors.skin*), the two
# lightest made a little warmer so they read as skin, not grey, under the
# studio light. Every tone
# is made from one base skin so the face and body detail stay the same and
# only the colour changes.
TONE_COLOURS = {
    "light": (0xEB, 0xBA, 0x95),
    "light_medium": (0xDD, 0xA9, 0x86),
    "medium": (0xC6, 0x8E, 0x69),
    "medium_deep": (0x93, 0x60, 0x3F),
    "deep": (0x5E, 0x3B, 0x26),
}


def skin_textures(gender, tones):
    """Write <gender>_<tone>.webp for the five tones from the base skin."""
    import numpy as np
    d = user_data("skins", tones[0][1])
    mhmat = [f for f in os.listdir(d) if f.endswith(".mhmat")][0]
    tex = None
    for line in open(os.path.join(d, mhmat)):
        if line.startswith("diffuseTexture"):
            tex = line.split(None, 1)[1].strip()
    src = bpy.data.images.load(os.path.join(d, os.path.basename(tex)))
    _scale(src, 2048)
    w, h = src.size
    px = np.empty(w * h * 4, dtype=np.float32)
    src.pixels.foreach_get(px)
    px = px.reshape(h, w, 4)
    # Reference skin colour: the middle of the torso island.
    ref = np.median(px[int(h * 0.45):int(h * 0.6), int(w * 0.2):int(w * 0.45), :3].reshape(-1, 3), axis=0)
    ratio = px[:, :, :3] / np.maximum(ref, 1e-3)
    # Keep detail but soften extremes (veins, highlights) a little.
    ratio = 1 + (ratio - 1) * 0.85
    sc = bpy.context.scene
    sc.render.image_settings.file_format = "WEBP"
    sc.render.image_settings.quality = 82
    out = {}
    for tone, _ in tones:
        target = np.array(TONE_COLOURS[tone], dtype=np.float32) / 255.0
        # Slightly deeper than the flat swatch: studio light brightens it.
        target = target ** 1.1
        res = np.clip(ratio * target, 0, 1)
        img = bpy.data.images.new("skin_%s_%s" % (gender, tone), w, h, alpha=False)
        arr = np.concatenate([res, np.ones((h, w, 1), dtype=np.float32)], axis=2)
        img.pixels.foreach_set(arr.ravel())
        name = "%s_%s.webp" % (gender, tone)
        img.save_render(os.path.join(OUT_TEX, name), scene=sc)
        out[tone] = "textures/" + name
        if tone == "light":
            # The GLB ships with the light tone.
            for m in bpy.data.materials:
                if m.name == "Skin":
                    for n in m.node_tree.nodes:
                        if n.type == "TEX_IMAGE":
                            img.pack()
                            n.image = img
    return out


def export_glb(gender, path):
    for o in bpy.data.objects:
        o.hide_set(False)
        o.hide_render = False
        o.select_set(o.type in ("MESH", "ARMATURE") and o.name not in ("cam",))
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_image_format="WEBP",
        export_image_quality=82,
        export_draco_mesh_compression_enable=True,
        export_draco_mesh_compression_level=7,
        export_draco_position_quantization=14,
        export_draco_normal_quantization=10,
        export_draco_texcoord_quantization=12,
        export_skins=True,
        export_animations=True,
        export_animation_mode="ACTIONS",
        export_force_sampling=True,
        export_frame_step=2,
        export_morph=True,
        export_morph_normal=False,
        export_morph_tangent=False,
        export_try_sparse_sk=True,
        export_extras=False,
        export_yup=True,
    )
    return os.path.getsize(path)
