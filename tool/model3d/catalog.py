"""The garment templates. One entry per garmentType the app uses.

slot: which outfit slot it fills (the viewer shows one garment per slot):
  top      inner top (t-shirt, shirt, hoodie)  -> replaces base_top
  outer    worn over the top (blazer, jacket)
  bottom   jeans, trousers, skirt, shorts      -> replaces base_bottom
  full     dress                                -> replaces base_top + base_bottom
  shoes
"""
import math
import bpy
import bmesh
import numpy as np
from mathutils import Vector
import garments as G

GARMENTS = {
    # id:            (slot,    genders,          default colour)
    "base_top":      ("base_top", ("woman", "man"), "#8f9196"),
    "base_bottom":   ("base_bottom", ("woman", "man"), "#7d8086"),
    "tshirt":        ("top",    ("woman", "man"), "#f2f0eb"),
    "shirt":         ("top",    ("woman", "man"), "#dfe8f3"),
    "hoodie":        ("top",    ("woman", "man"), "#3b3f46"),
    "blazer":        ("outer",  ("woman", "man"), "#1f2a3c"),
    "jacket":        ("outer",  ("woman", "man"), "#5a4a3a"),
    "dress":         ("full",   ("woman",),       "#8c2f39"),
    "jeans_straight": ("bottom", ("woman", "man"), "#3a5a85"),
    "jeans_skinny":  ("bottom", ("woman", "man"), "#2c3e5c"),
    "trousers":      ("bottom", ("woman", "man"), "#2d2d30"),
    "skirt":         ("bottom", ("woman",),       "#c9a27e"),
    "shorts":        ("bottom", ("woman", "man"), "#b8a88a"),
    "sneakers":      ("shoes",  ("woman", "man"), "#f4f4f2"),
    "heels":         ("shoes",  ("woman",),       "#1c1c1c"),
    "boots":         ("shoes",  ("woman", "man"), "#3b2a20"),
    # Long pieces, for East Africa: maxi dresses and skirts, abayas,
    # jalabiyas, kanzus and thobes.
    "maxi_dress":    ("full",   ("woman",),       "#2f6b55"),
    "maxi_skirt":    ("bottom", ("woman",),       "#c9a27e"),
    "robe":          ("full",   ("woman", "man"), "#262626"),
    # Open shoes: the bare foot shows between the straps.
    "sandals":       ("shoes",  ("woman", "man"), "#7a5238"),
    "heeled_sandals": ("shoes", ("woman",),       "#1c1c1c"),
}

# Shoes with a sole material, and shoes that leave the foot showing.
SHOES = ("sneakers", "boots", "heels", "sandals", "heeled_sandals")
OPEN_SHOES = ("sandals", "heeled_sandals")
# Shoes worn in the heeled pose (feet tipped onto the balls).
HEELED = ("heels", "heeled_sandals")


def _top_sel(info, hem_z, sleeve_t, neck_drop=0.0, open_v=None):
    co = info.co
    z, x, y = co[:, 2], co[:, 0], co[:, 1]
    nc = info.neck_c
    R = info.neck_r + 0.022
    hd = np.hypot(x - nc[0], y - nc[1])
    torso = (info.armw < 0.5) & (z >= hem_z) & (info.headw < 0.7) & ~((z > nc[2] - 0.07) & (hd < R))
    py = info.bone["pelvis"][0][1]
    if neck_drop > 0:
        front = y < py - 0.02
        torso &= ~(front & (z > info.z_neck - neck_drop * (1 - np.clip((x / 0.10) ** 2, 0, 1))))
    if open_v is not None:
        z_btm = open_v
        front = y < py - 0.03
        half = np.where(z > z_btm, 0.012 + 0.085 * (z - z_btm) / (info.z_neck - z_btm), 0.0)
        torso &= ~(front & (np.abs(x) < half))
    sel = torso
    for s in ("l", "r"):
        sel = sel | ((info.arm[s] >= 0.5) & (info.arm_t[s] <= sleeve_t) & (info.hand[s] < 0.25))
    return sel


def _bottom_sel(info, waist_z, end_z):
    z = info.co[:, 2]
    sel = (z <= waist_z) & (z >= end_z) & (info.armw < 0.3)
    if end_z > info.z_ankle - 0.02:
        sel &= info.footw < 0.5
    return sel


def _leg_radius(info, z):
    rs = []
    for s in ("l", "r"):
        ax = info.leg_axis_point(s, z)
        m = (np.abs(info.co[:, 2] - z) < 0.01) & (info.leg[s] > 0.5)
        if m.any():
            d = info.co[m][:, :2] - ax[:2]
            rs.append(np.linalg.norm(d, axis=1).max())
    return max(rs) if rs else 0.06


def _inflate_legs(info, r_min_fn):
    def f(pts, idx):
        for i in range(len(pts)):
            o = idx[i]
            if info.legw[o] < 0.5:
                continue
            s = "l" if info.leg["l"][o] > info.leg["r"][o] else "r"
            z = pts[i, 2]
            rmin = r_min_fn(z)
            if rmin <= 0:
                continue
            ax = info.leg_axis_point(s, z)
            d = pts[i, :2] - ax[:2]
            r = np.linalg.norm(d)
            if 1e-6 < r < rmin:
                # Inner thighs stay put so legs don't merge.
                inner = (d[0] * (1 if s == "l" else -1)) < 0
                target = rmin if not inner or z < info.z_knee else r + (rmin - r) * 0.3
                pts[i, :2] = ax[:2] + d / r * target
        return pts
    return f


def _inflate_arms(info, rmin, from_t=0.2):
    def f(pts, idx):
        for s in ("l", "r"):
            sh, el, wr = info.arm_chain(s)
            for i in range(len(pts)):
                o = idx[i]
                if info.arm[s][o] < 0.5 or info.arm_t[s][o] < from_t:
                    continue
                t = info.arm_t[s][o]
                a, b = (sh, el) if t < 0.53 else (el, wr)
                d = (b - a) / np.linalg.norm(b - a)
                rel = pts[i] - a
                foot = a + d * (rel @ d)
                rv = pts[i] - foot
                r = np.linalg.norm(rv)
                k = min(1.0, (t - from_t) / 0.15)
                # Sleeves narrow towards the cuff.
                want = r + max(0.0, rmin * (1 - 0.38 * max(0.0, t - 0.5) / 0.5) - r) * k
                if r > 1e-6:
                    pts[i] = foot + rv / r * want
        return pts
    return f


def _hip_ease(info, ease=0.012):
    """Extra room in a skirt from the hip down (none at the waist), so the
    thighs don't come through when the weight shifts from leg to leg."""
    def f(th, z):
        return ease * min(1.0, max(0.0, (info.z_hip + 0.03 - z) / 0.10))
    return f


def _flatten_sole(bm, sole_h, floor=-0.004):
    for v in bm.verts:
        if v.co.z < 0.012:
            v.co.z = floor
    for f in bm.faces:
        if all(v.co.z < sole_h for v in f.verts):
            f.material_index = 1


def build(info, gid, gender):
    """Return (list of (bmesh, weights_kind) parts) for one garment."""
    I = info
    man = gender == "man"
    pel_y = I.bone["pelvis"][0][1]
    neck_c = I.bone["neck_01"][0]
    parts = []

    def collar(height=0.035, offset=0.006, back=0.0, start=-0.075):
        bm = G.tube(I, I.z_neck + start, I.z_neck + height, center=neck_c, offset=offset,
                    monotonic=False, ring_step=0.008, segments=40, from_inside=True,
                    extra=lambda th, z: back * (1 - math.cos(th)) / 2)
        return (bm, {"neck_01": 0.45, "spine_03": 0.55})

    NECK = ("neck", I.neck_r + 0.022)

    def neckband(offset):
        return collar(-0.012, offset, 0.0, start=-0.035)

    if gid == "base_top":
        # A soft fitted tee, not a second skin: loose enough over the chest
        # that the body never shows through while breathing, and long enough
        # to sit over the leggings' waistband (no skin gap when moving).
        hem = I.z_hip - 0.03
        bm, idx = G.shell(I, _top_sel(I, hem, 0.2),
                          0.0085 if man else 0.0085, smooth_iter=10, min_offset=0.0072,
                          hang_from=I.z_belly,
                          cuts=[("z", hem), ("arm_l", 0.2), ("arm_r", 0.2), NECK],
                          inflate=_inflate_arms(I, 0.042 if man else 0.038, from_t=0.12))
        parts.append((bm, idx))
    elif gid == "base_bottom":
        off = 0.0032 if man else 0.003
        bm, idx = G.shell(I, _bottom_sel(I, I.z_hip + 0.0, I.z_ankle + 0.03), off,
                          smooth_iter=3 if man else 3, min_offset=0.0026,
                          cuts=[("z", I.z_hip + 0.0), ("z", I.z_ankle + 0.03)])
        parts.append((bm, idx))
    elif gid == "tshirt":
        hem = I.z_hip - 0.035
        bm, idx = G.shell(I, _top_sel(I, hem, 0.27),
                          0.0105 if man else 0.0095, smooth_iter=7, min_offset=0.009, hang_from=I.z_belly,
                          cuts=[("z", hem), ("arm_l", 0.27), ("arm_r", 0.27), NECK],
                          inflate=_inflate_arms(I, 0.058 if man else 0.05, from_t=0.12))
        parts.append((bm, idx))
    elif gid == "shirt":
        hem = I.z_hip - 0.05
        bm, idx = G.shell(I, _top_sel(I, hem, 0.975), 0.0105, smooth_iter=7, min_offset=0.009, hang_from=I.z_belly,
                          cuts=[("z", hem), ("arm_l", 0.975), ("arm_r", 0.975), NECK],
                          inflate=_inflate_arms(I, 0.05 if man else 0.045, from_t=0.3))
        parts.append((bm, idx))
        parts.append(collar(0.022, 0.009, back=0.004))
    elif gid == "hoodie":
        hem = I.z_hip - 0.04
        bm, idx = G.shell(I, _top_sel(I, hem, 0.99), 0.015, smooth_iter=12, hang_from=I.z_belly, hang_extra=0.008,
                          cuts=[("z", hem), ("arm_l", 0.99), ("arm_r", 0.99), NECK],
                          inflate=_inflate_arms(I, 0.062 if man else 0.056, from_t=0.15))
        parts.append((bm, idx))
        parts.append(collar(0.018, 0.016, back=0.03))
    elif gid == "blazer":
        hem = I.z_crotch + 0.025
        bm, idx = G.shell(I, _top_sel(I, hem, 0.975, open_v=I.z_waist), 0.019, smooth_iter=12, hang_from=I.z_belly, hang_extra=0.012,
                          cuts=[("z", hem), ("arm_l", 0.975), ("arm_r", 0.975), NECK],
                          inflate=_inflate_arms(I, 0.06 if man else 0.054, from_t=0.15))
        parts.append((bm, idx))
        parts.append(collar(0.016, 0.017, back=0.004))
    elif gid == "jacket":
        hem = I.z_hip - 0.01
        bm, idx = G.shell(I, _top_sel(I, hem, 0.985), 0.022, smooth_iter=12, hang_from=I.z_belly, hang_extra=0.014,
                          cuts=[("z", hem), ("arm_l", 0.985), ("arm_r", 0.985), NECK],
                          inflate=_inflate_arms(I, 0.064 if man else 0.058, from_t=0.15))
        parts.append((bm, idx))
        parts.append(collar(0.02, 0.02, back=0.004))
    elif gid == "dress":
        hem = I.z_hip - 0.02
        bm, idx = G.shell(I, _top_sel(I, hem, 0.09, neck_drop=0.06), 0.0085, smooth_iter=5, min_offset=0.008,
                          cuts=[("z", hem), ("arm_l", 0.09), ("arm_r", 0.09), NECK])
        parts.append((bm, idx))
        top = I.z_belly + 0.01
        parts.append((G.tube(I, top, I.z_knee - 0.20, offset=0.005, flare=0.30, flare_from=I.z_hip - 0.05,
                             extra=_hip_ease(I)), ("tube", top)))
    elif gid == "maxi_dress":
        # The dress bodice, with a skirt that falls to just above the ankle.
        hem = I.z_hip - 0.02
        bm, idx = G.shell(I, _top_sel(I, hem, 0.09, neck_drop=0.06), 0.0085, smooth_iter=5, min_offset=0.008,
                          cuts=[("z", hem), ("arm_l", 0.09), ("arm_r", 0.09), NECK])
        parts.append((bm, idx))
        top = I.z_belly + 0.01
        parts.append((G.tube(I, top, I.z_ankle + 0.045, offset=0.006, flare=0.16, flare_from=I.z_hip - 0.05,
                             extra=_hip_ease(I, 0.018)), ("tube", top)))
    elif gid == "robe":
        # Abaya / kanzu: long sleeves to the wrist, loose from the chest down,
        # hem just above the ankle.
        hem = I.z_hip - 0.02
        bm, idx = G.shell(I, _top_sel(I, hem, 0.985), 0.011, smooth_iter=8, min_offset=0.0095,
                          cuts=[("z", hem), ("arm_l", 0.985), ("arm_r", 0.985), NECK],
                          inflate=_inflate_arms(I, 0.064 if man else 0.058, from_t=0.15))
        parts.append((bm, idx))
        # The skirt part starts inside the bodice, so there's no ledge at the hips.
        top = I.z_belly + 0.01
        parts.append((G.tube(I, top, I.z_ankle + 0.035, offset=0.0075, flare=0.12, flare_from=I.z_hip - 0.05,
                             extra=_hip_ease(I, 0.014)), ("tube", top)))
    elif gid == "maxi_skirt":
        top = I.z_belly + 0.005
        parts.append((G.tube(I, top, I.z_ankle + 0.06, offset=0.006, flare=0.16, flare_from=I.z_hip - 0.05,
                             extra=_hip_ease(I, 0.018)), ("tube", top)))
    elif gid == "skirt":
        top = I.z_belly + 0.005
        parts.append((G.tube(I, top, I.z_knee + 0.03, offset=0.006, flare=0.30, flare_from=I.z_hip - 0.05,
                             extra=_hip_ease(I)), ("tube", top)))
    elif gid in ("jeans_straight", "jeans_skinny", "trousers"):
        waist = I.z_belly - (0.03 if gid != "trousers" else 0.005)
        end = I.z_ankle + (0.02 if gid == "jeans_skinny" else 0.0)
        rk = _leg_radius(I, I.z_knee)
        if gid == "jeans_skinny":
            off, inflate, it = 0.0042, None, 2
        else:
            extra = 0.01 if gid == "jeans_straight" else 0.02
            R = rk + extra

            def rmin(z, R=R):
                if z > I.z_knee + 0.12:
                    return 0.0
                k = min(1.0, (I.z_knee + 0.12 - z) / 0.12)
                return R * k
            off, inflate, it = (0.0055 if gid == "jeans_straight" else 0.0062), _inflate_legs(I, rmin), 5
        bm, idx = G.shell(I, _bottom_sel(I, waist, end), off, smooth_iter=it,
                          cuts=[("z", waist), ("z", end)], inflate=inflate)
        parts.append((bm, idx))
    elif gid == "shorts":
        waist = I.z_belly - 0.03
        end = I.z_knee + 0.16
        bm, idx = G.shell(I, _bottom_sel(I, waist, end), 0.006, smooth_iter=5,
                          cuts=[("z", waist), ("z", end)],
                          inflate=_inflate_legs(I, lambda z: 0.085 if man else 0.078))
        parts.append((bm, idx))
    elif gid in ("sneakers", "boots", "heels"):
        if gid == "sneakers":
            top, off, sole, shrink = I.z_ankle + 0.025, 0.008, 0.024, 0.12
        elif gid == "boots":
            top, off, sole, shrink = I.z_ankle + 0.05, 0.008, 0.02, 0.12
        else:
            # Top edge well above where the bare foot is cut off (z_ankle - 0.025),
            # so no edge shows when the foot tips forward in the heel pose.
            top, off, sole, shrink = I.z_ankle - 0.002, 0.004, 0.008, 0.3
        for s in ("l", "r"):
            bm = G.foot_hull(I, s, top, off, shrink=shrink, back_rise=0.02 if gid == "heels" else 0.0)
            _flatten_sole(bm, sole, floor=-0.002 if gid == "heels" else -0.006)
            parts.append((bm, ("nearest", s)))
        if gid == "boots":
            shaft_top = I.z_knee - 0.09
            z = I.co[:, 2]
            sel = (z <= shaft_top) & (z >= I.z_ankle + 0.01) & (I.legw > 0.5)
            bm, idx = G.shell(I, sel, 0.010, smooth_iter=10, cuts=[("z", shaft_top), ("z", I.z_ankle + 0.01)],
                              inflate=_inflate_legs(I, lambda zz: 0.056 if zz > I.z_ankle + 0.07 else 0.0))
            parts.append((bm, idx))
    elif gid in OPEN_SHOES:
        for s in ("l", "r"):
            parts.append((_sandal(I, s, gid == "heeled_sandals"), ("nearest", s)))
    else:
        raise KeyError(gid)
    return parts


def _sandal(info, s, heeled):
    """One sandal, built around the real foot (which stays visible): a flat
    sole cut to the footprint, a strap over the toes, one over the instep
    and, on heeled ones, an ankle strap. Material 0 = straps, 1 = sole."""
    from mathutils.bvhtree import BVHTree
    I = info
    co = I.co
    foot = (I.leg[s] > 0.5) & (co[:, 2] < I.z_ankle + 0.02)
    ids = set(np.where(foot)[0].tolist())
    bvh = BVHTree.FromPolygons([Vector(c) for c in co],
                               [p for p in I._polys if all(i in ids for i in p)])
    pts = co[foot]
    low = pts[pts[:, 2] < 0.035]
    y0, y1 = float(low[:, 1].min()), float(low[:, 1].max())   # toe (-Y) .. heel (+Y)
    bm = bmesh.new()

    # Sole: the footprint outline, 4 mm wider, as a slab.
    N = 48
    cx, cy = float(low[:, 0].mean()), float(low[:, 1].mean())
    ang = np.arctan2(low[:, 1] - cy, low[:, 0] - cx)
    rad = np.hypot(low[:, 0] - cx, low[:, 1] - cy)
    outline = []
    for k in range(N):
        a = -math.pi + 2 * math.pi * k / N
        d = np.abs(np.angle(np.exp(1j * (ang - a))))
        near = d < (2 * math.pi / N) * 1.5
        r = float(rad[near].max()) if near.any() else float(rad.mean())
        outline.append(r + 0.004)
    outline = np.array(outline)
    for _ in range(3):
        outline = 0.5 * outline + 0.25 * (np.roll(outline, 1) + np.roll(outline, -1))
    floor, top = (-0.002, 0.006) if heeled else (-0.008, 0.008)
    rings = []
    for z in (floor, top):
        ring = []
        for k in range(N):
            a = -math.pi + 2 * math.pi * k / N
            ring.append(bm.verts.new((cx + math.cos(a) * outline[k], cy + math.sin(a) * outline[k], z)))
        rings.append(ring)
    sole = [bm.faces.new(list(reversed(rings[0]))), bm.faces.new(rings[1])]
    for k in range(N):
        k2 = (k + 1) % N
        sole.append(bm.faces.new((rings[0][k], rings[0][k2], rings[1][k2], rings[1][k])))
    for f in sole:
        f.material_index = 1

    def strap_arc(y, width, lift=0.003):
        """A band over the foot at depth y (side to side over the top)."""
        rows = []
        for dy in (-width / 2, 0.0, width / 2):
            yy = y + dy
            sec = pts[np.abs(pts[:, 1] - yy) < 0.006]
            if len(sec) == 0:
                return
            mx = float(sec[:, 0].mean())
            c = Vector((mx, yy, 0.004))
            M = 18
            # The foot's outline at this depth, seen from the toes: for each
            # direction over the top, the farthest skin point near it. Like a
            # hull, so the strap bridges the gaps between toes.
            vx, vz = sec[:, 0] - mx, sec[:, 2] - 0.004
            phi = np.arctan2(vz, vx)
            dist = np.hypot(vx, vz)
            dirs, rs = [], []
            for k in range(M + 1):
                th = math.pi * k / M                       # 0 = outer side .. pi = inner side
                dirs.append(Vector((math.cos(th), 0.0, math.sin(th))))
                near = np.abs(phi - th) < math.pi / M * 1.6
                rs.append(float(dist[near].max()) if near.any() else 0.0)
            r = np.array(rs)
            if (r > 0).any():
                ok = r > 0
                r = np.interp(np.arange(len(r)), np.where(ok)[0], r[ok])
            else:
                r = np.full(len(r), 0.03)

            def nb(arr):
                pad = np.pad(arr, 1, mode="edge")
                return pad[:-2], pad[2:]
            for _ in range(3):
                l1, r1 = nb(r)
                r = np.maximum(r, 0.5 * r + 0.25 * (l1 + r1))
            row = []
            for d, rr in zip(dirs, r):
                p = c + d * (rr + lift)
                p.z = max(p.z, top - 0.001)
                row.append(bm.verts.new(p))
            rows.append(row)
        for a, b in zip(rows, rows[1:]):
            for k in range(len(a) - 1):
                bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))

    span = y1 - y0
    strap_arc(y0 + span * 0.20, 0.014)
    strap_arc(y0 + span * 0.50, 0.018)
    if heeled:
        # Ankle strap: a ring round the ankle, just above the bone.
        z = I.z_ankle - 0.012
        ring_pts = co[(I.leg[s] > 0.5) & (np.abs(co[:, 2] - z) < 0.008)]
        ax, ay = float(ring_pts[:, 0].mean()), float(ring_pts[:, 1].mean())
        rows = []
        for dz in (-0.006, 0.006):
            row = []
            M = 28
            for k in range(M):
                th = 2 * math.pi * k / M
                d = Vector((math.cos(th), math.sin(th), 0.0))
                origin = Vector((ax, ay, z + dz)) + d * 0.2
                hit = I.bvh.ray_cast(origin, -d, 0.25)
                p = (hit[0] + d * 0.003) if hit[0] is not None else Vector((ax, ay, z + dz)) + d * 0.04
                row.append(bm.verts.new(p))
            rows.append(row)
        for k in range(len(rows[0])):
            k2 = (k + 1) % len(rows[0])
            bm.faces.new((rows[0][k], rows[0][k2], rows[1][k2], rows[1][k]))
    bm.normal_update()
    return bm


def make_object(info, gid, gender, rig, colour):
    parts = build(info, gid, gender)
    objs = []
    for k, (bm, meta) in enumerate(parts):
        if isinstance(meta, np.ndarray):
            G.set_uvs(info, bm, meta)
        elif isinstance(meta, tuple) and meta[0] == "nearest":
            G.set_uvs(info, bm, None, region_override="leg_" + meta[1])
        else:
            G.set_uvs(info, bm, None, region_override="tube")
        me = bpy.data.meshes.new("%s_%d" % (gid, k))
        bm.to_mesh(me)
        # set_uvs wrote to the active UV layer, whose name depends on where the
        # part came from (a body shell: "UVMap", a new tube: "Float2"). Keep
        # just that one, named the same everywhere, so joined parts share it.
        active = me.uv_layers.active.name
        for layer in [l for l in me.uv_layers if l.name != active]:
            me.uv_layers.remove(layer)
        me.uv_layers[0].name = "UVMap"
        cos = [v.co[:] for v in bm.verts]
        bm.free()
        obj = G._new_object("%s_%d" % (gid, k), me, rig, info.body)
        if isinstance(meta, tuple) and meta[0] == "tube":
            G.tube_weights(info, obj, cos, meta[1])
        elif isinstance(meta, tuple) and meta[0] == "nearest":
            G.nearest_weights(info, obj, cos, meta[1])
        elif isinstance(meta, dict):
            G.ring_weights(info, obj, cos, meta)
        objs.append(obj)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    obj.name = "G_" + gid
    obj.data.name = "G_" + gid
    _materials(obj, gid, colour)
    for p in obj.data.polygons:
        p.use_smooth = True
    obj["garment"] = gid
    return obj


def _hex(c):
    c = c.lstrip("#")
    return tuple(int(c[i:i + 2], 16) / 255 for i in (0, 2, 4))


def _materials(obj, gid, colour):
    obj.data.materials.clear()
    m = bpy.data.materials.new("G_" + gid)
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    r, g, b = _hex(colour)
    lin = [x ** 2.2 for x in (r, g, b)]
    bsdf.inputs["Base Color"].default_value = (*lin, 1)
    bsdf.inputs["Roughness"].default_value = 0.85
    m.use_backface_culling = False
    obj.data.materials.append(m)
    if gid in SHOES:
        s = bpy.data.materials.new("G_%s_sole" % gid)
        s.use_nodes = True
        sb = s.node_tree.nodes["Principled BSDF"]
        sc = {"sneakers": (0.92, 0.92, 0.9), "sandals": (0.45, 0.32, 0.22)}.get(gid, (0.03, 0.03, 0.03))
        sb.inputs["Base Color"].default_value = (*sc, 1)
        sb.inputs["Roughness"].default_value = 0.7
        obj.data.materials.append(s)


# ------------------------------------------------------------- heels ---

HEEL_ANGLE = 25.0   # degrees the feet tip forward in heels (about a 7 cm heel)


def heel_pose(info, rig, base, angle_deg=HEEL_ANGLE):
    """How far (metres) to lift the body when each foot is tipped forward by
    `angle_deg` about the ankle (a rotation about the model's left-right
    axis, +X), so the ball of the foot stays on the floor. The viewer
    applies the same lift and angle while heels are worn."""
    from mathutils import Matrix
    import posing
    posing.apply(rig, base)
    mw = rig.matrix_world
    R = Matrix.Rotation(math.radians(angle_deg), 3, "X")
    drops = []
    for s in ("l", "r"):
        ankle = mw @ rig.pose.bones["foot_" + s].head
        ball = mw @ rig.pose.bones["ball_" + s].head
        sole = Vector((ball.x, ball.y, 0.0))          # floor under the ball
        drops.append(-(ankle + R @ (sole - ankle)).z)
    return max(drops)


def add_heels(info, rig, obj, base, angle_deg, lift):
    """Add a tapered heel under each heel cup of the `heels` shoe. Built in
    the heeled pose (feet tipped by angle_deg, floor at z = -lift), then
    taken back to the rest pose and tied to the foot bone."""
    from mathutils import Matrix
    import posing
    posing.apply(rig, base)
    mw = rig.matrix_world
    R = Matrix.Rotation(math.radians(angle_deg), 4, "X")
    me = obj.data
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    uv = bm.loops.layers.uv.active
    deform = bm.verts.layers.deform.verify()
    new_ids = {}
    N = 20
    for s in ("l", "r"):
        pb = rig.pose.bones["foot_" + s]
        ankle = mw @ pb.head
        # Where the foot bone moves points: base pose, then tipped about the ankle.
        tip = Matrix.Translation(ankle) @ R @ Matrix.Translation(-ankle)
        skin = mw @ pb.matrix @ pb.bone.matrix_local.inverted() @ mw.inverted()
        to_pose = tip @ skin
        to_rest = to_pose.inverted()
        gi = obj.vertex_groups["foot_" + s].index
        # The heel cup: the back third of the shoe's sole.
        side = [v for v in bm.verts if (v.co.x > 0) == (s == "l") and v.co.z < 0.01]
        ys = [v.co.y for v in side]
        y0, y1 = min(ys), max(ys)                      # toe (-Y) .. heel (+Y)
        cup = [to_pose @ v.co for v in side if v.co.y > y1 - (y1 - y0) * 0.22]
        cx = sum(p.x for p in cup) / len(cup)
        cy = sum(p.y for p in cup) / len(cup)
        cz = min(p.z for p in cup)
        wx = (max(p.x for p in cup) - min(p.x for p in cup)) * 0.36
        wy = (max(p.y for p in cup) - min(p.y for p in cup)) * 0.40
        floor = -lift + 0.001
        rings = []
        # Top ring sits inside the shoe; the heel narrows to a small tip that
        # is set a little forward of the back, like a real heel.
        for k, t in enumerate((0.0, 0.25, 0.6, 1.0)):
            z = (cz + 0.012) + (floor - (cz + 0.012)) * t
            sx = wx * (1 - 0.62 * t ** 0.8)
            sy = wy * (1 - 0.55 * t ** 0.8)
            oy = -0.012 * t
            ring = []
            for j in range(N):
                th = 2 * math.pi * j / N
                p = Vector((cx + sx * math.cos(th), cy + oy + sy * math.sin(th), z))
                v = bm.verts.new(to_rest @ p)
                v[deform][gi] = 1.0
                ring.append(v)
            rings.append(ring)
        faces = []
        for a, b in zip(rings, rings[1:]):
            for j in range(N):
                f = bm.faces.new((a[j], b[j], b[(j + 1) % N], a[(j + 1) % N]))  # outward
                faces.append(f)
        cap = bm.faces.new(list(reversed(rings[-1])))
        cap.material_index = 1
        for f in faces:
            f.material_index = 0
        for f in faces + [cap]:
            for l in f.loops:
                l[uv].uv = (l.vert.co.x * 4, l.vert.co.z * 4)
    bm.normal_update()
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = True
    me.update()
