"""Step 3: garment templates, built from the body itself.

Each garment is a "shell": the part of the body it covers, pushed out by a
few millimetres, then draped (smoothed so it bridges hollows instead of
hugging every muscle) while never sinking inside the body. Skirts, the dress
hem, collars and the hood are generated tubes. Because a shell keeps the
body's own skin weights, every garment moves with the skeleton.

UVs are in metres around the body (u) and up the body (v), so the viewer can
lay patterns (stripes, check, floral, denim) at real-world scale.
UV circumferences: torso 0.9 m, arms 0.3 m, legs 0.45 m, skirts 1.2 m; any
pattern tile that divides these (0.15 m does) wraps without a seam.

To add a garment, add an entry to GARMENTS below (see README.md).
"""
import math
import bpy
import bmesh
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

C_TORSO, C_ARM, C_LEG, C_TUBE = 0.9, 0.3, 0.45, 1.2

FINGERS = ("index", "middle", "ring", "pinky", "thumb")


# ------------------------------------------------------------ body info ---

class BodyInfo:
    def __init__(self, body, rig):
        self.body = body
        self.rig = rig
        me = body.data
        n = len(me.vertices)
        self.co = np.array([v.co[:] for v in me.vertices])
        self.no = np.array([v.normal[:] for v in me.vertices])
        self.n = n
        names = [g.name for g in body.vertex_groups]
        self.group_names = names
        W = np.zeros((n, len(names)))
        for v in me.vertices:
            for g in v.groups:
                W[v.index, g.group] = g.weight
        self.W = W
        self.gi = {nm: i for i, nm in enumerate(names)}
        bones = rig.data.bones
        self.bone = {b.name: (np.array(b.head_local[:]), np.array(b.tail_local[:])) for b in bones}
        self.bvh = BVHTree.FromPolygons([v.co.copy() for v in me.vertices], [p.vertices[:] for p in me.polygons])
        self._polys = [p.vertices[:] for p in me.polygons]

        def w(*groups):
            s = np.zeros(n)
            for g in groups:
                if g in self.gi:
                    s += W[:, self.gi[g]]
            return s

        self.w = w
        self.arm = {}
        self.hand = {}
        self.leg = {}
        for s in ("l", "r"):
            fingers = ["%s_0%d_%s" % (f, i, s) for f in FINGERS for i in (1, 2, 3)]
            self.hand[s] = w("hand_" + s, *fingers)
            self.arm[s] = w("upperarm_" + s, "lowerarm_" + s) + self.hand[s]
            self.leg[s] = w("thigh_" + s, "calf_" + s, "foot_" + s, "ball_" + s)
        self.armw = self.arm["l"] + self.arm["r"]
        self.legw = self.leg["l"] + self.leg["r"]
        self.footw = w("foot_l", "foot_r", "ball_l", "ball_r")
        self.headw = w("head", "neck_01")
        # Chest detail clothes should bridge over (nipples), grown by 3 rings.
        m = w("nipple", "nippleTip") > 0.01
        for _ in range(3):
            g = m.copy()
            for p in [pp.vertices[:] for pp in me.polygons]:
                if any(m[i] for i in p):
                    for i in p:
                        g[i] = True
            m = g
        self.soft = m
        # Key heights.
        self.z_neck = self.bone["neck_01"][0][2]
        self.z_chest = self.bone["spine_03"][0][2]
        self.z_waist = self.bone["spine_02"][0][2]
        self.z_belly = self.bone["spine_01"][0][2]
        self.z_hip = self.bone["pelvis"][0][2]
        self.z_crotch = self.bone["thigh_l"][0][2] - 0.07
        self.z_knee = self.bone["calf_l"][0][2]
        self.z_ankle = self.bone["foot_l"][0][2]
        self.arm_t = {s: self._arm_param(s) for s in ("l", "r")}
        # Neck: centre and radius at the base of the neck, for round necklines.
        nc = self.bone["neck_01"][0]
        self.neck_c = nc
        m = (np.abs(self.co[:, 2] - nc[2]) < 0.012) & (self.headw > 0.5)
        d = np.hypot(self.co[m][:, 0] - nc[0], self.co[m][:, 1] - nc[1]) if m.any() else np.array([0.06])
        self.neck_r = float(np.median(d))
        # Feet with the toes smoothed away: shoes are pushed out of this.
        foot = self.w("foot_l", "foot_r", "ball_l", "ball_r") > 0.2
        sm = self.co.copy()
        nbs = [[] for _ in range(n)]
        for p in self._polys:
            for a in p:
                for b in p:
                    if a != b:
                        nbs[a].append(b)
        for _ in range(40):
            new = sm.copy()
            for i in np.where(foot)[0]:
                new[i] = sm[nbs[i]].mean(axis=0) * 0.7 + sm[i] * 0.3
            sm = new
        self.bvh_feet = BVHTree.FromPolygons([Vector(c) for c in sm], self._polys)
        # Body without arms: tubes (skirts, collars) are sized against this.
        self.bvh_core = BVHTree.FromPolygons(
            [v.co.copy() for v in me.vertices],
            [p for p in self._polys if all(self.armw[i] < 0.5 for i in p)])

    def arm_chain(self, s):
        sh = self.bone["upperarm_" + s][0]
        el = self.bone["lowerarm_" + s][0]
        wr = self.bone["hand_" + s][0]
        return sh, el, wr

    def _arm_param(self, s, pts=None):
        """0 at the shoulder joint, 1 at the wrist, for every vertex."""
        sh, el, wr = self.arm_chain(s)
        p = self.co if pts is None else pts
        l1, l2 = np.linalg.norm(el - sh), np.linalg.norm(wr - el)
        out = []
        for a, b, off, ln in ((sh, el, 0.0, l1), (el, wr, l1, l2)):
            d = (b - a) / ln
            t = np.clip((p - a) @ d, -0.3, ln + 0.3)
            closest = a + np.outer(t, d)
            dist = np.linalg.norm(p - closest, axis=1)
            out.append(((off + t) / (l1 + l2), dist))
        (t1, d1), (t2, d2) = out
        return np.where(d1 < d2, t1, t2)

    def leg_axis_point(self, s, z):
        hip = self.bone["thigh_" + s][0]
        knee = self.bone["calf_" + s][0]
        ankle = self.bone["foot_" + s][0]
        if z >= knee[2]:
            t = (z - knee[2]) / (hip[2] - knee[2])
            return knee + (hip - knee) * t
        t = (z - ankle[2]) / (knee[2] - ankle[2])
        return ankle + (knee - ankle) * t


# -------------------------------------------------------- shell builder ---

def _new_object(name, mesh, rig, body):
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    for g in body.vertex_groups:
        obj.vertex_groups.new(name=g.name)
    obj.parent = rig
    mod = obj.modifiers.new("Armature", "ARMATURE")
    mod.object = rig
    return obj


def shell(info, sel, offset, *, smooth_iter=4, min_offset=None, cuts=(), inflate=None, hang_from=None, hang_extra=0.004, feet=False):
    """Return a bmesh of the selected body region, offset and draped.

    sel: bool array over body vertices.
    offset: metres (scalar or per-vertex array over body vertices).
    cuts: list of (kind, value) where kind is "z" or "arm"; boundary vertices
          snap onto the nearest cut so hems are straight.
    inflate: optional fn(points, orig_index) -> new points (loose fits).
    """
    body = info.body
    if cuts:
        grow = sel.copy()
        for p in info._polys:
            if any(sel[i] for i in p) and not all(sel[i] for i in p):
                for i in p:
                    if not _excluded_hard(info, i):
                        grow[i] = True
        sel = grow
    bm = bmesh.new()
    bm.from_mesh(body.data)
    bm.verts.ensure_lookup_table()
    kill = [v for v in bm.verts if not sel[v.index]]
    orig = {}
    for v in bm.verts:
        orig[v] = v.index
    bmesh.ops.delete(bm, geom=kill, context="VERTS")
    # Drop stray fragments (fewer than 40 vertices).
    _remove_small_islands(bm, 40)
    bm.verts.ensure_lookup_table()
    bm.verts.index_update()
    idx = np.array([orig[v] for v in bm.verts])
    pts = np.array([v.co[:] for v in bm.verts])
    nrm = info.no[idx]
    off = np.full(len(idx), offset) if np.isscalar(offset) else np.asarray(offset)[idx]

    boundary = np.array([v.is_boundary for v in bm.verts])
    # Snap hems.
    if cuts:
        for i in np.where(boundary)[0]:
            best = None
            for kind, value in cuts:
                if kind == "neck":
                    continue
                if kind == "z":
                    d = abs(pts[i, 2] - value)
                    if d < 0.06 and (best is None or d < best[0]):
                        best = (d, kind, value)
                elif kind.startswith("arm"):
                    s = kind[-1]
                    if info.arm[s][idx[i]] < 0.3:
                        continue
                    t = info._arm_param(s, pts[i:i + 1])[0]
                    sh, el, wr = info.arm_chain(s)
                    L = np.linalg.norm(el - sh) + np.linalg.norm(wr - el)
                    d = abs(t - value) * L
                    if d < 0.06 and (best is None or d < best[0]):
                        best = (d, kind, value)
            if best is None:
                continue
            _, kind, value = best
            if kind == "z":
                pts[i, 2] = value
            else:
                s = kind[-1]
                t = info._arm_param(s, pts[i:i + 1])[0]
                sh, el, wr = info.arm_chain(s)
                seg = (el - sh) if value * 1.0 < np.linalg.norm(el - sh) / (np.linalg.norm(el - sh) + np.linalg.norm(wr - el)) else (wr - el)
                L = np.linalg.norm(el - sh) + np.linalg.norm(wr - el)
                pts[i] += seg / np.linalg.norm(seg) * (value - t) * L

    # Clamp everything that sticks past a hem back onto it (no zig-zag).
    for kind, value in cuts:
        if kind == "neck":
            c = info.neck_c
            dxy = pts[:, :2] - c[:2]
            r = np.hypot(dxy[:, 0], dxy[:, 1])
            near = (pts[:, 2] > c[2] - 0.09) & (r < value + 0.03) & (r > 1e-6)
            for i in np.where(near)[0]:
                if r[i] < value or boundary[i]:
                    pts[i, :2] = c[:2] + dxy[i] / r[i] * value
            continue
        if kind == "z":
            side = 1.0 if np.median(pts[:, 2]) > value else -1.0
            bad = ((pts[:, 2] - value) * side < 0) & (np.abs(pts[:, 2] - value) < 0.08)
            pts[bad, 2] = value
        else:
            s = kind[-1]
            sh, el, wr = info.arm_chain(s)
            l1 = np.linalg.norm(el - sh)
            L = l1 + np.linalg.norm(wr - el)
            on = info.arm[s][idx] >= 0.3
            t = info._arm_param(s, pts)
            bad = on & (t > value) & (t - value < 0.2)
            seg = (el - sh) if value < l1 / L else (wr - el)
            seg = seg / np.linalg.norm(seg)
            pts[bad] += np.outer((value - t[bad]) * L, seg)
    pts = pts + nrm * off[:, None]
    if inflate is not None:
        pts = inflate(pts, idx)
    if hang_from is not None:
        pts = _hang(info, pts, idx, hang_from, hang_extra)

    # Drape: Laplacian smoothing + stay outside the body.
    nb = [[] for _ in range(len(idx))]
    for e in bm.edges:
        a, b = e.verts[0].index, e.verts[1].index
        nb[a].append(b)
        nb[b].append(a)
    minoff = off * 0.8 if min_offset is None else np.full(len(idx), min_offset)
    for it in range(smooth_iter):
        new = pts.copy()
        for i, ns in enumerate(nb):
            if not ns:
                continue
            avg = pts[ns].mean(axis=0)
            if boundary[i]:
                # Hems: smooth along the hem only (keep their height).
                bn = [j for j in ns if boundary[j]]
                if bn:
                    avg = pts[bn].mean(axis=0)
                    avg[2] = pts[i, 2]
                else:
                    continue
            new[i] = pts[i] * 0.4 + avg * 0.6
        pts = new
        _push_out(info, pts, minoff, info.bvh_feet if feet else None)
    # Extra drape over chest detail so it doesn't print through.
    soft = info.soft[idx]
    if soft.any():
        for _ in range(25):
            new = pts.copy()
            for i in np.where(soft)[0]:
                if nb[i]:
                    new[i] = pts[nb[i]].mean(axis=0)
            pts = new
        _push_out(info, pts, minoff)
    # Round, smooth necklines: relax the neck edge along itself.
    if any(k == "neck" for k, _ in cuts):
        c = info.neck_c
        r = np.hypot(pts[:, 0] - c[0], pts[:, 1] - c[1])
        edge = boundary & (pts[:, 2] > c[2] - 0.1) & (r < info.neck_r + 0.06)
        ring1 = np.zeros(len(pts), bool)
        for i in np.where(edge)[0]:
            ring1[nb[i]] = True
        ring1 &= ~edge
        for _ in range(30):
            new = pts.copy()
            for i in np.where(edge)[0]:
                bn = [j for j in nb[i] if edge[j]]
                if len(bn) >= 2:
                    new[i] = pts[i] * 0.3 + pts[bn].mean(axis=0) * 0.7
            for i in np.where(ring1)[0]:
                new[i] = pts[i] * 0.5 + pts[nb[i]].mean(axis=0) * 0.5
            pts = new
        _push_out(info, pts, minoff * 0.8)
    if feet:
        # Never let a real toe through.
        _push_out(info, pts, np.full(len(pts), 0.004))
    for v, p in zip(bm.verts, pts):
        v.co = p
    bm.normal_update()
    return bm, idx


def _hang(info, pts, idx, z_from, extra, bins=72):
    """Below z_from the torso part falls straight down (fabric hangs from
    the belly/chest instead of hugging the lower belly)."""
    cy = info.bone["pelvis"][0][1]
    torso = (info.armw[idx] < 0.5)
    ang = np.arctan2(pts[:, 0], -(pts[:, 1] - cy))
    r = np.hypot(pts[:, 0], pts[:, 1] - cy)
    b = ((ang + np.pi) / (2 * np.pi) * bins).astype(int) % bins
    band = torso & (pts[:, 2] >= z_from) & (pts[:, 2] < z_from + 0.07)
    rmax = np.zeros(bins)
    for i in np.where(band)[0]:
        rmax[b[i]] = max(rmax[b[i]], r[i])
    rmax = np.maximum(rmax, np.maximum(np.roll(rmax, 1), np.roll(rmax, -1)) * 0.98)
    below = torso & (pts[:, 2] < z_from) & (rmax[b] > 0)
    for i in np.where(below)[0]:
        want = rmax[b[i]] + extra
        if r[i] < want:
            k = want / r[i]
            pts[i, 0] *= k
            pts[i, 1] = cy + (pts[i, 1] - cy) * k
    return pts


def _excluded_hard(info, i):
    """Never pull hands, head or feet into a garment when growing a hem."""
    return info.hand["l"][i] > 0.5 or info.hand["r"][i] > 0.5 or info.headw[i] > 0.6


def _push_out(info, pts, minoff, bvh=None):
    bvh = bvh or info.bvh
    for i in range(len(pts)):
        p = Vector(pts[i])
        loc, normal, _, dist = bvh.find_nearest(p)
        if loc is None:
            continue
        signed = (p - loc).dot(normal)
        if signed < minoff[i]:
            pts[i] = (loc + normal * minoff[i])[:]


def _remove_small_islands(bm, min_verts):
    seen = set()
    kill = []
    for v in bm.verts:
        if v in seen:
            continue
        comp, stack = [], [v]
        seen.add(v)
        while stack:
            x = stack.pop()
            comp.append(x)
            for e in x.link_edges:
                y = e.other_vert(x)
                if y not in seen:
                    seen.add(y)
                    stack.append(y)
        if len(comp) < min_verts:
            kill.extend(comp)
    if kill:
        bmesh.ops.delete(bm, geom=kill, context="VERTS")


# ----------------------------------------------------------------- UVs ---

def _uv_region(info, i_orig, p):
    if i_orig is not None:
        if info.arm["l"][i_orig] >= 0.5:
            return "arm_l"
        if info.arm["r"][i_orig] >= 0.5:
            return "arm_r"
        if info.legw[i_orig] >= 0.5 and p[2] < info.z_crotch + 0.04:
            return "leg_l" if p[0] > 0 else "leg_r"
    return "torso"


def _uv_point(info, region, p):
    p = np.asarray(p)
    if region == "torso" or region == "tube":
        c = C_TORSO if region == "torso" else C_TUBE
        ang = math.atan2(p[0], -(p[1] - info.bone["pelvis"][0][1]))
        return ((ang / (2 * math.pi) + 0.5) * c, p[2]), c
    if region.startswith("leg"):
        s = region[-1]
        ax = info.leg_axis_point(s, p[2])
        ang = math.atan2(p[0] - ax[0], -(p[1] - ax[1]))
        return ((ang / (2 * math.pi) + 0.5) * C_LEG, p[2]), C_LEG
    s = region[-1]
    sh, el, wr = info.arm_chain(s)
    t = info._arm_param(s, p[None, :])[0]
    L = np.linalg.norm(el - sh) + np.linalg.norm(wr - el)
    a, b = (sh, el) if t < 0.53 else (el, wr)
    d = (b - a) / np.linalg.norm(b - a)
    rel = p - a
    rel = rel - d * (rel @ d)
    fwd = np.array([0.0, -1.0, 0.0])
    fwd = fwd - d * (fwd @ d)
    fwd /= np.linalg.norm(fwd)
    side = np.cross(d, fwd)
    ang = math.atan2(rel @ side, rel @ fwd)
    return ((ang / (2 * math.pi) + 0.5) * C_ARM, -t * L), C_ARM


def set_uvs(info, bm, idx=None, region_override=None):
    uv = bm.loops.layers.uv.verify()
    for f in bm.faces:
        data = []
        for loop in f.loops:
            v = loop.vert
            io = int(idx[v.index]) if idx is not None and v.index < len(idx) else None
            region = region_override or _uv_region(info, io, v.co)
            data.append((loop, region))
        # One region per face (the most common), so the wrap fix works.
        regions = [r for _, r in data]
        region = max(set(regions), key=regions.count)
        coords = []
        c = 1.0
        for loop, _ in data:
            (u, vv), c = _uv_point(info, region, loop.vert.co)
            coords.append([u, vv])
        us = [q[0] for q in coords]
        if max(us) - min(us) > c / 2:
            for q in coords:
                if q[0] < c / 2:
                    q[0] += c
        for (loop, _), q in zip(data, coords):
            loop[uv].uv = q


# ---------------------------------------------------------------- tubes ---

def tube(info, z_top, z_bottom, *, center=None, offset=0.006, flare=0.0, ring_step=0.015,
         segments=64, monotonic=True, extra=None, smooth_rings=3, from_inside=False, flare_from=None):
    """A hanging tube (skirt, dress hem, collar) around a vertical axis.

    extra(theta, z) -> additional radius (e.g. a taller collar at the back).
    """
    cy = info.bone["pelvis"][0][1] if center is None else center[1]
    cx = 0.0 if center is None else center[0]
    zs = np.arange(z_top, z_bottom - 1e-6, -ring_step) if z_bottom < z_top else np.arange(z_top, z_bottom + 1e-6, ring_step)
    rings = []
    prev = None
    for k, z in enumerate(zs):
        r = np.zeros(segments)
        for j in range(segments):
            th = 2 * math.pi * j / segments
            d = Vector((math.sin(th), -math.cos(th), 0))
            if from_inside:
                hit = info.bvh_core.ray_cast(Vector((cx, cy, z)), d, 0.3)
                rb = hit[3] if hit[0] is not None else 0.06
            else:
                origin = Vector((cx, cy, z)) + d * 0.7
                hit = info.bvh_core.ray_cast(origin, -d, 0.7)
                rb = (0.7 - hit[3]) if hit[0] is not None else 0.0
            r[j] = rb + offset
            if extra:
                r[j] += extra(th, z)
        # Round the shape a little.
        for _ in range(smooth_rings):
            r = 0.5 * r + 0.25 * (np.roll(r, 1) + np.roll(r, -1))
        if prev is not None and monotonic:
            f = flare if flare_from is None or z < flare_from else 0.0
            r = np.maximum(r, prev + f * ring_step)
        rings.append((z, r))
        prev = r
    bm = bmesh.new()
    vrings = []
    for z, r in rings:
        ring = []
        for j in range(segments):
            th = 2 * math.pi * j / segments
            ring.append(bm.verts.new((cx + math.sin(th) * r[j], cy - math.cos(th) * r[j], z)))
        vrings.append(ring)
    for a, b in zip(vrings[:-1], vrings[1:]):
        for j in range(segments):
            k = (j + 1) % segments
            # Outward-facing winding.
            bm.faces.new((a[j], a[k], b[k], b[j]) if zs[0] > zs[-1] else (a[j], b[j], b[k], a[k]))
    bm.normal_update()
    # Make sure normals point outward.
    bm.faces.ensure_lookup_table()
    f0 = bm.faces[0]
    c = f0.calc_center_median()
    if Vector((c.x - cx, c.y - cy, 0)).dot(f0.normal) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
        bm.normal_update()
    return bm


def tube_weights(info, obj, bm_verts_co, z_top, legs=True):
    """Pelvis at the waist, blending to each thigh lower down. Where the tube
    lies close to the body (the hips) it takes the body's own weights, so it
    moves with the thigh and the leg never shows through."""
    from mathutils.kdtree import KDTree
    gi = {g.name: g for g in obj.vertex_groups}
    knee = info.z_knee
    ids = np.where(info.armw < 0.3)[0]
    kd = KDTree(len(ids))
    for k, i in enumerate(ids):
        kd.insert(info.co[i], k)
    kd.balance()
    for i, co in enumerate(bm_verts_co):
        z, x = co[2], co[0]
        t = min(1.0, max(0.0, (z_top - z) / max(0.05, z_top - knee))) if legs else 0.0
        side = 1 / (1 + math.exp(-x / 0.035))
        wl, wr = 0.7 * t * side, 0.7 * t * (1 - side)
        w = {"pelvis": 1 - wl - wr, "thigh_l": wl, "thigh_r": wr}
        if legs:
            _, k, d = kd.find(co)
            near = min(1.0, max(0.0, 1 - (d - 0.008) / 0.025))
            if near > 0:
                bw = info.W[ids[k]]
                w = {g: v * (1 - near) for g, v in w.items()}
                for g in np.nonzero(bw)[0]:
                    n = info.group_names[g]
                    w[n] = w.get(n, 0.0) + near * float(bw[g])
        for n, v in w.items():
            if v > 0.001:
                gi[n].add([i], v, "REPLACE")


def ring_weights(info, obj, cos, groups):
    """Fixed weights for small pieces (collars, hoods): {group: weight}."""
    gi = {g.name: g for g in obj.vertex_groups}
    for i in range(len(cos)):
        for g, wt in groups.items():
            gi[g].add([i], wt, "REPLACE")


# ---------------------------------------------------------------- shoes ---

def foot_hull(info, s, top_z, offset, shrink=0.45, cuts=2, back_rise=0.0):
    """A smooth, toe-free shoe volume around one foot (convex hull pulled
    back towards the foot so the arch and heel read). back_rise lifts the top
    edge towards the back of the heel (a pump's heel counter)."""
    co = info.co
    m = (info.leg[s] > 0.5) & (co[:, 2] <= top_z + back_rise)
    fy = co[(info.leg[s] > 0.5) & (co[:, 2] < top_z), 1]
    y_mid, y_back = float(np.median(fy)), float(fy.max())   # back of the heel is +Y

    def top_at(y):
        t = np.clip((np.asarray(y) - y_mid) / max(y_back - y_mid, 1e-6), 0.0, 1.0)
        return top_z + back_rise * t * t * (3 - 2 * t)

    pts = co[m] + info.no[m] * offset
    bm = bmesh.new()
    for p in pts:
        bm.verts.new(p)
    res = bmesh.ops.convex_hull(bm, input=bm.verts[:], use_existing_faces=False)
    bmesh.ops.delete(bm, geom=list(set(res["geom_interior"]) | set(res["geom_unused"])), context="VERTS")
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    # Open the top.
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if all(v.co.z > top_at(v.co.y) - 0.004 for v in f.verts)], context="FACES")
    bm.verts.ensure_lookup_table()
    P = np.array([v.co[:] for v in bm.verts])
    for _ in range(2):
        for i in range(len(P)):
            loc, nrm, _, _ = info.bvh_feet.find_nearest(Vector(P[i]))
            if loc is None:
                continue
            target = np.array((loc + nrm * offset)[:])
            P[i] = P[i] + (target - P[i]) * shrink
        # Relax.
        nb = [[e.other_vert(v).index for e in v.link_edges] for v in bm.verts]
        P = np.array([P[i] * 0.5 + P[n].mean(axis=0) * 0.5 if n else P[i] for i, n in enumerate(nb)])
    # (The bare foot under a shoe is hidden in the viewer, so the shoe only
    # has to clear the smoothed foot.)
    _push_out(info, P, np.full(len(P), offset * 0.3), info.bvh_feet)
    # Above where the bare foot is cut off (export.split_feet: z_ankle - 0.025)
    # the real skin stays visible, so the shoe must clear it too, not just the
    # smoothed foot (else the heel shows through, most of all in the heel pose).
    # (The cut follows faces, so its edge dips ~1.5 cm below that line.)
    above = P[:, 2] > info.z_ankle - 0.055
    if above.any():
        Q = P[above]
        _push_out(info, Q, np.full(len(Q), offset * 0.8 + 0.002))
        P[above] = Q
    # Straight top edge.
    edge = np.array([v.is_boundary for v in bm.verts])
    top = top_at(P[:, 1])
    P[edge, 2] = np.minimum(P[edge, 2], top[edge] - 0.006)
    snap = edge & (P[:, 2] > top - 0.02)
    P[snap, 2] = top[snap] - 0.006
    for v, p in zip(bm.verts, P):
        v.co = p
    bm.normal_update()
    return bm


def nearest_weights(info, obj, cos, side=None):
    """Copy skin weights from the nearest body vertex (same side)."""
    from mathutils.kdtree import KDTree
    ok = info.armw < 0.3
    if side:
        ok &= info.leg[side] > 0.3
    ids = np.where(ok)[0]
    kd = KDTree(len(ids))
    for k, i in enumerate(ids):
        kd.insert(info.co[i], k)
    kd.balance()
    groups = obj.vertex_groups
    for vi, c in enumerate(cos):
        _, k, _ = kd.find(c)
        bi = ids[k]
        for gi in np.nonzero(info.W[bi])[0]:
            groups[info.group_names[gi]].add([vi], float(info.W[bi, gi]), "REPLACE")


def layer_over(info, outer, inners, margin=0.005, z_max=None, reach=0.08):
    """Push `outer` (an object, rest pose) out so it sits at least `margin`
    outside every object in `inners`, measured along the body normal. Below
    `z_max` only (the collars stay as built). Returns how many vertices moved."""
    from mathutils.bvhtree import BVHTree
    deps = bpy.context.evaluated_depsgraph_get()
    trees = []
    for o in inners:
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bm.transform(o.matrix_world)
        trees.append(BVHTree.FromBMesh(bm))
        bm.free()
    mw = outer.matrix_world
    inv = mw.inverted()
    arm_groups = {g.index for g in outer.vertex_groups
                  if any(k in g.name for k in ("upperarm", "lowerarm", "hand"))}
    moved = 0
    for v in outer.data.vertices:
        p = mw @ v.co
        if z_max is not None and p.z > z_max:
            continue
        # Sleeves measure from the arm; the body of the garment from the torso
        # (so a hip next to the hand isn't pushed sideways off the hand).
        sleeve = sum(g.weight for g in v.groups if g.group in arm_groups) > 0.5
        loc, nrm, _, _ = (info.bvh if sleeve else info.bvh_core).find_nearest(p)
        if loc is None:
            continue
        s = (p - loc).dot(nrm)
        need = s
        for t in trees:
            hit, _, _, dist = t.ray_cast(loc + nrm * 0.0005, nrm, reach)
            if hit is not None:
                need = max(need, dist + 0.0005 + margin)
        if need > s:
            v.co = inv @ (p + nrm * (need - s))
            moved += 1
    outer.data.update()
    return moved


# ------------------------------------------------- fixes for realism ---

def flatten_nipples(body, inner=0.013, outer=0.03):
    """Take the nipples off the body mesh. The model is never shown without
    a top, and garments are built from the body, so any bump here prints
    through every top.

    Per side: fit a smooth quadratic surface depth = f(x, z) to the skin in
    a ring around the nipple (inner..outer metres from it), then pull every
    vertex within `inner` that sticks out in front of that surface back onto
    it, blending out towards the edge. (Laplacian smoothing barely moves
    this very dense patch.)"""
    me = body.data
    names = {g.name: g.index for g in body.vertex_groups}
    gid = names.get("nippleTip", names.get("nipple"))
    if gid is None:
        return 0
    co = np.array([v.co[:] for v in me.vertices])
    tip = np.array([any(g.group == gid and g.weight > 0.3 for g in v.groups) for v in me.vertices])
    moved = 0
    for side in (1, -1):
        t = tip & (np.sign(co[:, 0]) == side)
        if not t.any():
            continue
        c = co[t].mean(axis=0)
        d = np.hypot(co[:, 0] - c[0], co[:, 2] - c[2])
        front = co[:, 1] < c[1] + 0.06          # front of the chest only
        ring = front & (d > inner) & (d < outer)
        x, z, y = co[ring, 0] - c[0], co[ring, 2] - c[2], co[ring, 1]
        A = np.stack([np.ones_like(x), x, z, x * x, x * z, z * z], axis=1)
        coef, *_ = np.linalg.lstsq(A, y, rcond=None)
        near = np.where(front & (d <= inner))[0]
        for i in near:
            xi, zi = co[i, 0] - c[0], co[i, 2] - c[2]
            fy = coef @ np.array([1, xi, zi, xi * xi, xi * zi, zi * zi])
            # -Y is the front: a vertex in front of the surface sticks out.
            if co[i, 1] < fy:
                w = 1.0 if d[i] < inner * 0.7 else (inner - d[i]) / (inner * 0.3)
                co[i, 1] += (fy - co[i, 1]) * max(0.0, min(1.0, w))
                me.vertices[i].co = co[i]
                moved += 1
    me.update()
    return moved


def smooth_weights(obj, iterations=6, keep=4):
    """Laplacian-smooth a garment's skin weights. Shells copy the body's
    weights, whose sharp shoulder transitions pinch and wing loose sleeves
    when an arm is raised; cloth wants softer ones."""
    me = obj.data
    n = len(me.vertices)
    G = len(obj.vertex_groups)
    if not n or not G:
        return
    W = np.zeros((n, G))
    for v in me.vertices:
        for g in v.groups:
            W[v.index, g.group] = g.weight
    nb = [[] for _ in range(n)]
    for e in me.edges:
        a, b = e.vertices
        nb[a].append(b)
        nb[b].append(a)
    for _ in range(iterations):
        new = W.copy()
        for i in range(n):
            if nb[i]:
                new[i] = W[i] * 0.5 + W[nb[i]].mean(axis=0) * 0.5
        W = new
    # Keep the strongest few, normalised.
    for i in range(n):
        row = W[i]
        if keep < G:
            cut = np.partition(row, -keep)[-keep]
            row[row < max(cut, 0.01)] = 0
        s = row.sum()
        if s > 0:
            W[i] = row / s
    for g in obj.vertex_groups:
        g.remove(range(n))
    for gi, g in enumerate(obj.vertex_groups):
        col = W[:, gi]
        for i in np.where(col > 0)[0]:
            g.add([int(i)], float(col[i]), "REPLACE")


def hair_clear(info, hair, garments, margin=0.004, reach=0.1):
    """World-space offsets that move `hair` out of `garments` (rest pose),
    along the body normal, so long hair lies on the clothes instead of
    passing through them. Hair on the head is left alone; the push fades in
    below the neck."""
    from mathutils.bvhtree import BVHTree
    trees = []
    for o in garments:
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bm.transform(o.matrix_world)
        trees.append(BVHTree.FromBMesh(bm))
        bm.free()
    mw = hair.matrix_world
    out = np.zeros((len(hair.data.vertices), 3))
    z_start = info.z_neck - 0.01
    for v in hair.data.vertices:
        p = mw @ v.co
        if p.z > z_start:
            continue
        fade = min(1.0, (z_start - p.z) / 0.05)
        loc, nrm, _, _ = info.bvh_core.find_nearest(p)
        if loc is None:
            continue
        s = (p - loc).dot(nrm)
        if s < -0.01:
            continue  # inside the body: not a strand lying on the clothes
        need = s
        for t in trees:
            hit, _, _, dist = t.ray_cast(loc + nrm * 0.0005, nrm, reach)
            if hit is not None:
                need = max(need, dist + 0.0005 + margin)
        if need > s:
            out[v.index] = np.array(nrm) * (need - s) * fade
    return out
