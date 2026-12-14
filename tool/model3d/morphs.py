"""Shape keys (glTF morph targets) for a more human model and body sizes.

    blink   both eyelids closed          (viewer blinks every few seconds)
    smile   soft closed-mouth smile      (viewer smiles during some moves)
    heavy   MakeHuman weight macro up    (weight slider; run partly backwards
                                          for a slimmer body)

Kept small for the download: one weight key (not heavy + slim), no weight
key on hair, eyes and brows (the head hardly changes), and offsets under
0.3 mm are dropped so the exporter can store keys sparsely.

Deltas come from MakeHuman's own CC0 targets, read on the full base mesh
right after the body is baked (`capture`), so the vertex numbers match the
target files. MakeHuman's helper geometry is deleted later, so every body
vertex carries its original number in the "orig_idx" attribute.

Clothes, hair, brows, lashes and eyes don't have targets of their own: they
copy the movement of the nearest body skin (`transfer`). Shell garments are
made from the body, so they follow it closely; skirts and hair follow the
nearest thigh, back or head.
"""
import os
import numpy as np
import bpy
from mathutils import kdtree
from common import TargetService, mpfb_data

KEYS = ("blink", "smile", "heavy")
# Which keys each kind of mesh copies from the body.
TRANSFER = {
    "garment": ("heavy",),
    "lashes": ("blink", "smile"),
}
EPS = 0.0003  # metres


def _target_delta(body, rel):
    """(N, 3) offsets of one MakeHuman target on the body's current mesh."""
    path = os.path.join(mpfb_data("targets"), rel + ".target.gz")
    TargetService.load_target(body, path, weight=0.0, name="tmp_target")
    keys = body.data.shape_keys.key_blocks
    kb = keys["tmp_target"]
    n = len(body.data.vertices)
    co = np.empty(n * 3, np.float32)
    base = np.empty(n * 3, np.float32)
    kb.data.foreach_get("co", co)
    keys[0].data.foreach_get("co", base)
    body.shape_key_remove(kb)
    if len(body.data.shape_keys.key_blocks) == 1:
        body.shape_key_remove(body.data.shape_keys.key_blocks[0])
    return (co - base).reshape(-1, 3)


def _weight_target(gender, muscle, weight):
    g = "female" if gender == "woman" else "male"
    return "macrodetails/universal-%s-young-%smuscle-%sweight" % (g, muscle, weight)


def capture(body, gender, macro):
    """Deltas for every key on the full (baked) base mesh, and number the
    vertices so the deltas can be found again after helpers are deleted."""
    d = {}
    eyes = "expression/units/caucasian/"
    d["blink"] = _target_delta(body, eyes + "eye-left-closure") + _target_delta(body, eyes + "eye-right-closure")
    d["smile"] = _target_delta(body, eyes + "mouth-corner-puller") * 0.55
    # Weight: the average-muscle targets only. Mixing in the max-muscle ones
    # (the man's muscle macro is high) turns extra weight into bodybuilder
    # bulk, which isn't what a heavier shopper looks like.
    d["heavy"] = (_target_delta(body, _weight_target(gender, "average", "max"))
                  - _target_delta(body, _weight_target(gender, "average", "average")))
    attr = body.data.attributes.new("orig_idx", "INT", "POINT")
    attr.data.foreach_set("value", np.arange(len(body.data.vertices), dtype=np.int32))
    return d


def body_deltas(body, captured):
    """The captured deltas for the body as it is now (helpers removed)."""
    n = len(body.data.vertices)
    idx = np.empty(n, np.int32)
    body.data.attributes["orig_idx"].data.foreach_get("value", idx)
    return {k: v[idx] for k, v in captured.items()}


def _world_co(obj):
    n = len(obj.data.vertices)
    co = np.empty(n * 3, np.float32)
    obj.data.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    mw = np.array(obj.matrix_world)
    return co @ mw[:3, :3].T + mw[:3, 3]


def add_keys(obj, deltas_local):
    """Basis + one shape key per delta array (object space)."""
    if not obj.data.shape_keys:
        obj.shape_key_add(name="Basis", from_mix=False)
    base = np.empty(len(obj.data.vertices) * 3, np.float32)
    obj.data.shape_keys.key_blocks["Basis"].data.foreach_get("co", base)
    for name, d in deltas_local.items():
        d = np.where(np.linalg.norm(d, axis=1, keepdims=True) < EPS, 0.0, d)
        kb = obj.shape_key_add(name=name, from_mix=False)
        kb.data.foreach_set("co", (base + d.astype(np.float32).ravel()))
        kb.value = 0.0
        kb.slider_min = 0.0


def transfer(body, deltas, objs_by_kind, k=4):
    """Give clothes, hair etc. the body's keys, from the nearest body skin."""
    bco = _world_co(body)
    tree = kdtree.KDTree(len(bco))
    for i, p in enumerate(bco):
        tree.insert(p, i)
    tree.balance()
    bmw3 = np.array(body.matrix_world)[:3, :3]
    for kind, objs in objs_by_kind.items():
        names = TRANSFER[kind]
        for obj in objs:
            co = _world_co(obj)
            out = {n: np.zeros_like(co) for n in names}
            for i, p in enumerate(co):
                hits = tree.find_n(p, k)
                ws = np.array([1.0 / max(dist, 1e-4) ** 2 for (_, _, dist) in hits])
                ws /= ws.sum()
                ids = [j for (_, j, _) in hits]
                for n in names:
                    out[n][i] = ws @ deltas[n][ids]
            inv = np.linalg.inv(np.array(obj.matrix_world)[:3, :3]) @ bmw3
            add_keys(obj, {n: v @ inv.T for n, v in out.items()})


def subdivide_with_keys(obj, levels=1):
    """Apply a Subdivision modifier to a mesh that has shape keys (Blender
    refuses that directly): subdivide one copy per key and copy the result
    back. Every copy comes from the same mesh, so vertex order matches."""
    keys = [kb.name for kb in obj.data.shape_keys.key_blocks]
    shapes = {}
    for name in keys:
        tmp = obj.copy()
        tmp.data = obj.data.copy()
        bpy.context.collection.objects.link(tmp)
        for kb in tmp.data.shape_keys.key_blocks:
            kb.value = 1.0 if kb.name == name else 0.0
        bpy.context.view_layer.objects.active = tmp
        for m in list(tmp.modifiers):
            tmp.modifiers.remove(m)
        bpy.ops.object.select_all(action="DESELECT")
        tmp.select_set(True)
        bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
        mod = tmp.modifiers.new("Subdiv", "SUBSURF")
        mod.levels = mod.render_levels = levels
        bpy.ops.object.modifier_apply(modifier=mod.name)
        n = len(tmp.data.vertices)
        co = np.empty(n * 3, np.float32)
        tmp.data.vertices.foreach_get("co", co)
        shapes[name] = co
        me = tmp.data
        bpy.data.objects.remove(tmp)
        bpy.data.meshes.remove(me)
    # The real object: drop keys, subdivide, then put the keys back.
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    for kb in obj.data.shape_keys.key_blocks:
        kb.value = 0.0
    bpy.ops.object.shape_key_remove(all=True, apply_mix=False)
    mod = obj.modifiers.new("Subdiv", "SUBSURF")
    mod.levels = mod.render_levels = levels
    bpy.ops.object.modifier_move_to_index(modifier=mod.name, index=0)
    bpy.ops.object.modifier_apply(modifier=mod.name)
    obj.shape_key_add(name="Basis", from_mix=False)
    base = shapes[keys[0]].reshape(-1, 3)
    for name in keys[1:]:
        d = shapes[name].reshape(-1, 3) - base
        d = np.where(np.linalg.norm(d, axis=1, keepdims=True) < EPS, 0.0, d)
        kb = obj.shape_key_add(name=name, from_mix=False)
        kb.data.foreach_set("co", (base + d).astype(np.float32).ravel())
        kb.value = 0.0
