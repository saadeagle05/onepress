"""Poses and animations on the game_engine skeleton.

Directions are in armature space: +X = the character's left, -Y = forward
(towards the camera), +Z = up.

A "pose" is a dict: bone name -> local quaternion (pose-bone channel), plus
"_loc" -> pelvis location offset (local). Poses are built on the live rig with
aim()/turn() helpers, then read back, so all maths uses Blender's own matrices.
"""
import math
import bpy
from mathutils import Vector, Quaternion, Matrix

FPS = 30
LR = ("l", "r")


def update():
    bpy.context.view_layer.update()


def reset(rig):
    for pb in rig.pose.bones:
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = Quaternion()
        pb.location = Vector()
        pb.scale = Vector((1, 1, 1))
    update()


def mirror(v, side):
    v = Vector(v)
    if side == "r":
        v.x = -v.x
    return v


def aim(rig, name, direction):
    """Point a bone along an armature-space direction (shortest rotation)."""
    pb = rig.pose.bones[name]
    update()
    d = (pb.tail - pb.head).normalized()
    q = d.rotation_difference(Vector(direction).normalized())
    m = pb.matrix.copy()
    loc = m.to_translation()
    new = (q.to_matrix().to_4x4() @ Matrix.Translation(-loc) @ m)
    new.translation = loc
    pb.matrix = new
    update()


def turn(rig, name, axis, degrees):
    """Rotate a posed bone about an armature-space axis through its head."""
    pb = rig.pose.bones[name]
    update()
    q = Quaternion(Vector(axis).normalized(), math.radians(degrees))
    m = pb.matrix.copy()
    loc = m.to_translation()
    new = q.to_matrix().to_4x4() @ Matrix.Translation(-loc) @ m
    new.translation = loc
    pb.matrix = new
    update()


def twist(rig, name, degrees):
    """Rotate a bone about its own length."""
    pb = rig.pose.bones[name]
    update()
    turn(rig, name, (pb.tail - pb.head), degrees)


def shift(rig, offset):
    """Move the pelvis (and everything above it) in armature space."""
    pb = rig.pose.bones["pelvis"]
    update()
    m = pb.matrix.copy()
    m.translation = m.translation + Vector(offset)
    pb.matrix = m
    update()


def read(rig):
    pose = {pb.name: pb.rotation_quaternion.copy() for pb in rig.pose.bones}
    pose["_loc"] = rig.pose.bones["pelvis"].location.copy()
    return pose


def apply(rig, pose):
    for pb in rig.pose.bones:
        pb.rotation_quaternion = pose.get(pb.name, Quaternion())
    rig.pose.bones["pelvis"].location = pose.get("_loc", Vector())
    update()


def blend(a, b, t):
    out = {}
    for k in a:
        if k == "_loc":
            out[k] = a[k].lerp(b[k], t)
        else:
            qa, qb = a[k], b[k]
            if qa.dot(qb) < 0:
                qb = -qb
            out[k] = qa.slerp(qb, t)
    return out


def smooth(t):
    t = max(0.0, min(1.0, t))
    return t * t * t * (t * (6 * t - 15) + 10)  # smootherstep


def keep_feet(rig, feet_world):
    """Re-plant the feet where they were (simple 2-bone leg IK per side)."""
    for s in LR:
        thigh = rig.pose.bones["thigh_" + s]
        calf = rig.pose.bones["calf_" + s]
        foot = rig.pose.bones["foot_" + s]
        target = feet_world[s]
        update()
        hip = thigh.head.copy()
        l1 = (calf.head - thigh.head).length
        l2 = (foot.head - calf.head).length
        to = target - hip
        dist = min(to.length, l1 + l2 - 1e-4)
        # Knee bends forward (-Y).
        cos_a = (l1 * l1 + dist * dist - l2 * l2) / (2 * l1 * dist)
        a = math.acos(max(-1, min(1, cos_a)))
        dirn = to.normalized()
        bend_axis = dirn.cross(Vector((0, -1, 0))).normalized()
        if bend_axis.length < 0.5:
            bend_axis = Vector((1, 0, 0))
        thigh_dir = Quaternion(bend_axis, a) @ dirn
        foot_rot = foot.matrix.to_quaternion().copy()
        aim(rig, thigh.name, thigh_dir)
        aim(rig, calf.name, (target - calf.head).normalized())
        # Keep the foot's world orientation.
        update()
        m = foot.matrix.copy()
        new = foot_rot.to_matrix().to_4x4()
        new.translation = m.translation
        foot.matrix = new
        update()


def feet(rig):
    update()
    return {s: rig.pose.bones["foot_" + s].head.copy() for s in LR}


# ---------------------------------------------------------- key poses ---

def base_pose(rig, gender):
    """Relaxed standing pose: arms down by the sides, soft elbows and hands."""
    reset(rig)
    out = 0.20 if gender == "man" else 0.17
    for s in LR:
        sx = 1 if s == "l" else -1
        turn(rig, "clavicle_" + s, (0, 1, 0), 3 * sx)        # shoulders drop a little
        aim(rig, "upperarm_" + s, mirror((out, 0.02, -1.0), s))
        aim(rig, "lowerarm_" + s, mirror((0.07, -0.20, -1.0), s))
        aim(rig, "hand_" + s, mirror((0.02, -0.12, -1.0), s))
        # Palms face the thighs.
        twist(rig, "lowerarm_" + s, 0)
        _relax_fingers(rig, s, 1.0)
    turn(rig, "head", (1, 0, 0), -2)
    # Bring the feet in from MakeHuman's wide stance to a natural one.
    stance = 0.125 if gender == "man" else 0.10
    f = feet(rig)
    keep_feet(rig, {s: Vector((stance if s == "l" else -stance, f[s].y, f[s].z)) for s in LR})
    return read(rig)


def _relax_fingers(rig, s, amount):
    for f, base in (("index", 12), ("middle", 15), ("ring", 18), ("pinky", 20)):
        for i, k in ((1, 0.8), (2, 1.0), (3, 0.8)):
            pb = rig.pose.bones["%s_0%d_%s" % (f, i, s)]
            update()
            # Curl towards the palm: rotate about the bone's local X axis.
            ax = pb.matrix.to_3x3() @ Vector((1, 0, 0))
            turn(rig, pb.name, ax, base * k * amount)
    for i, deg in ((1, 6), (2, 10), (3, 8)):
        pb = rig.pose.bones["thumb_0%d_%s" % (i, s)]
        update()
        ax = pb.matrix.to_3x3() @ Vector((1, 0, 0))
        turn(rig, pb.name, ax, deg * amount)


# ------------------------------------------------------- pose deltas ---

def delta(a, b):
    """Per-bone local rotation taking pose a to pose b."""
    d = {}
    for k in a:
        if k == "_loc":
            d[k] = b[k] - a[k]
        else:
            d[k] = a[k].inverted() @ b[k]
    return d


def add(pose, d, w):
    """pose + w * delta (w may be negative)."""
    out = {}
    for k, q in pose.items():
        if k == "_loc":
            out[k] = q + d[k] * w
            continue
        axis, ang = d[k].to_axis_angle()
        if ang > math.pi:
            ang -= 2 * math.pi
        out[k] = q @ Quaternion(axis, ang * w)
    return out


def _arm_ik(rig, s, target, pole):
    upper = rig.pose.bones["upperarm_" + s]
    lower = rig.pose.bones["lowerarm_" + s]
    hand = rig.pose.bones["hand_" + s]
    update()
    S = upper.head.copy()
    l1 = (lower.head - upper.head).length
    l2 = (hand.head - lower.head).length
    to = target - S
    d = min(to.length, l1 + l2 - 1e-3)
    a = math.acos(max(-1, min(1, (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d))))
    dirn = to.normalized()
    p = (pole - dirn * pole.dot(dirn)).normalized()
    elbow_dir = dirn * math.cos(a) + p * math.sin(a)
    aim(rig, upper.name, elbow_dir)
    update()
    aim(rig, lower.name, (target - lower.head).normalized())


def key_poses(rig, gender, base, info):
    """The poses the animations move between (all start from base)."""
    planted = None
    apply(rig, base)
    planted = feet(rig)
    P = {}

    # Breathing: chest lifts, shoulders rise a touch.
    apply(rig, base)
    turn(rig, "spine_02", (1, 0, 0), -1.4)
    turn(rig, "spine_03", (1, 0, 0), -1.8)
    turn(rig, "clavicle_l", (0, 1, 0), -2.2)
    turn(rig, "clavicle_r", (0, 1, 0), 2.2)
    turn(rig, "neck_01", (1, 0, 0), 1.8)
    turn(rig, "head", (1, 0, 0), 1.2)
    P["breath"] = read(rig)

    # Gentle side sway for the idle loop.
    apply(rig, base)
    shift(rig, (0.006, 0, 0))
    turn(rig, "spine_01", (0, 1, 0), 0.8)
    keep_feet(rig, planted)
    P["sway"] = read(rig)

    # Weight onto the left leg: hip out, right knee softens.
    apply(rig, base)
    shift(rig, (0.032, 0.0, -0.008))
    turn(rig, "pelvis", (0, 1, 0), -3.5)
    turn(rig, "spine_01", (0, 1, 0), 3.0)
    turn(rig, "spine_03", (0, 1, 0), 1.5)
    turn(rig, "head", (0, 1, 0), -2.5)
    turn(rig, "pelvis", (0, 0, 1), -3)
    keep_feet(rig, planted)
    turn(rig, "upperarm_l", (0, 1, 0), 3)
    turn(rig, "upperarm_r", (1, 0, 0), -4)
    turn(rig, "lowerarm_r", (1, 0, 0), -6)
    P["shift"] = read(rig)

    # Left hand on hip.
    apply(rig, base)
    # Hand on the side of the hip (a little forward), elbow out to the side.
    hip = Vector((info["hip_x"] + 0.008, info["hip_y"] - 0.04, info["hip_z"]))
    _arm_ik(rig, "l", hip, Vector((1, 0.25, -0.1)))
    aim(rig, "hand_l", (-0.45, -0.35, -0.8))
    twist(rig, "hand_l", 0)
    shift(rig, (0.012, 0, 0))
    turn(rig, "spine_02", (0, 1, 0), -1.5)
    turn(rig, "head", (0, 1, 0), 3)
    turn(rig, "head", (0, 0, 1), 4)
    keep_feet(rig, planted)
    P["hip"] = read(rig)

    # Small turn to her/his left, feet planted.
    apply(rig, base)
    turn(rig, "pelvis", (0, 0, 1), 7)
    for b, deg in (("spine_01", 3), ("spine_02", 3), ("spine_03", 4), ("neck_01", 3), ("head", 5)):
        turn(rig, b, (0, 0, 1), deg)
    keep_feet(rig, planted)
    turn(rig, "upperarm_r", (1, 0, 0), -5)
    turn(rig, "upperarm_l", (1, 0, 0), 4)
    P["turn"] = read(rig)

    # Look down at the outfit, hands lift a little.
    apply(rig, base)
    turn(rig, "spine_03", (1, 0, 0), 4)
    turn(rig, "neck_01", (1, 0, 0), 12)
    turn(rig, "head", (1, 0, 0), 15)
    for s in LR:
        sx = 1 if s == "l" else -1
        turn(rig, "upperarm_" + s, (1, 0, 0), -8)
        turn(rig, "upperarm_" + s, (0, 1, 0), -6 * sx)
        turn(rig, "lowerarm_" + s, (1, 0, 0), -28)
    P["look"] = read(rig)

    # Both hands on the hips, chest open, chin up: the "model" pose.
    apply(rig, base)
    for s in LR:
        sx = 1 if s == "l" else -1
        hip_s = Vector((sx * (info["hip_x"] + 0.01), info["hip_y"] - 0.04, info["hip_z"]))
        _arm_ik(rig, s, hip_s, Vector((sx * 1, 0.25, -0.1)))
        aim(rig, "hand_" + s, mirror((-0.45, -0.35, -0.8), s))
    shift(rig, (-0.014, 0, 0))
    turn(rig, "spine_03", (1, 0, 0), -2.5)
    turn(rig, "head", (1, 0, 0), -3)
    turn(rig, "head", (0, 0, 1), -4)
    keep_feet(rig, planted)
    P["hips"] = read(rig)

    # Look back over the right shoulder (shows the back of the outfit).
    apply(rig, base)
    turn(rig, "pelvis", (0, 0, 1), -9)
    for b, deg in (("spine_01", -6), ("spine_02", -7), ("spine_03", -8), ("neck_01", -9), ("head", -14)):
        turn(rig, b, (0, 0, 1), deg)
    turn(rig, "head", (1, 0, 0), 3)
    keep_feet(rig, planted)
    turn(rig, "upperarm_l", (1, 0, 0), -7)
    turn(rig, "lowerarm_l", (1, 0, 0), -10)
    turn(rig, "upperarm_r", (1, 0, 0), 5)
    P["shoulder"] = read(rig)

    # Left hand up to the hair, head tilting into it.
    apply(rig, base)
    hp = rig.pose.bones["head"].head.copy()
    _arm_ik(rig, "l", hp + Vector((0.11, 0.045, -0.025)), Vector((1, -0.15, 0.0)))
    aim(rig, "hand_l", (-0.3, 0.35, 1.0))
    turn(rig, "head", (0, 1, 0), -5)
    turn(rig, "head", (0, 0, 1), 4)
    turn(rig, "spine_03", (0, 1, 0), -2)
    shift(rig, (-0.012, 0, 0))
    keep_feet(rig, planted)
    P["hair"] = read(rig)

    # Fashion step: right foot forward and out, weight on the back leg.
    apply(rig, base)
    target = dict(planted)
    target["r"] = planted["r"] + Vector((-0.025, -0.13, 0.0))
    shift(rig, (0.018, 0.025, -0.012))
    turn(rig, "pelvis", (0, 0, 1), 5)
    turn(rig, "spine_02", (0, 0, 1), -3)
    turn(rig, "spine_03", (0, 0, 1), -3)
    turn(rig, "head", (0, 0, 1), -2)
    keep_feet(rig, target)
    turn(rig, "upperarm_l", (1, 0, 0), 5)
    turn(rig, "upperarm_r", (1, 0, 0), -5)
    P["step"] = read(rig)

    # Wave hello with the right hand (two ends of the wave).
    apply(rig, base)
    aim(rig, "upperarm_r", mirror((0.62, -0.22, 0.12), "r"))
    aim(rig, "lowerarm_r", mirror((0.12, -0.18, 1.0), "r"))
    aim(rig, "hand_r", mirror((0.05, -0.05, 1.0), "r"))
    turn(rig, "head", (0, 1, 0), 4)
    turn(rig, "spine_03", (0, 1, 0), 1.5)
    shift(rig, (0.008, 0, 0))
    keep_feet(rig, planted)
    P["wave"] = read(rig)
    turn(rig, "lowerarm_r", (0, 1, 0), 16)
    P["wave_b"] = read(rig)
    apply(rig, base)
    return P


ANIMS = {
    # name: (seconds, key pose or None, loop[, (oscillation pose, waves/s)])
    "idle": (8.0, None, True),
    "weight_shift": (5.0, "shift", False),
    "hand_on_hip": (5.5, "hip", False),
    "turn": (4.0, "turn", False),
    "look_down": (4.5, "look", False),
    "hands_on_hips": (5.5, "hips", False),
    "over_shoulder": (5.0, "shoulder", False),
    "hair_touch": (4.5, "hair", False),
    "step_pose": (5.5, "step", False),
    "wave": (3.6, "wave", False, ("wave_b", 1.6)),
}


def _envelope(t, dur, rise=1.3, fall=1.3):
    """0 -> 1 -> 0 with slow, human ease."""
    s = t * dur
    if s < rise:
        return smooth(s / rise)
    if s > dur - fall:
        return smooth((dur - s) / fall)
    return 1.0


def bake_animations(rig, base, P):
    d_breath = delta(base, P["breath"])
    d_sway = delta(base, P["sway"])
    rig.animation_data_create()
    actions = []
    for name, spec in ANIMS.items():
        dur, key, loop = spec[:3]
        osc = spec[3] if len(spec) > 3 else None
        act = bpy.data.actions.new(name)
        act.use_fake_user = True
        rig.animation_data.action = act
        frames = int(round(dur * FPS))
        d_key = delta(base, P[key]) if key else None
        d_osc = delta(P[key], P[osc[0]]) if osc else None
        rise = 0.8 if osc else (1.5 if name == "turn" else 1.2)
        for f in range(0, frames + 1, 2):
            t = f / frames
            pose = dict(base)
            if d_key:
                e = _envelope(t, dur, rise=rise, fall=1.0 if osc else 1.4)
                # A slow, small settle while holding, so holds never freeze.
                hold = 0.05 * math.sin(2 * math.pi * t * max(1, round(dur / 2.5))) * e * e
                pose = add(pose, d_key, e + hold)
                if d_osc:
                    s = t * dur
                    pose = add(pose, d_osc, e * (0.5 - 0.5 * math.cos(2 * math.pi * osc[1] * s)))
            # About one breath every 4 s, a whole number of them per clip.
            breath = (1 - math.cos(2 * math.pi * t * max(1, round(dur / 4.0)))) / 2
            pose = add(pose, d_breath, breath)
            if loop:
                # Two sways of different speeds, so the loop doesn't read as
                # a metronome.
                pose = add(pose, d_sway, math.sin(2 * math.pi * t) + 0.35 * math.sin(4 * math.pi * t + 1.1))
            apply(rig, pose)
            for pb in rig.pose.bones:
                pb.keyframe_insert("rotation_quaternion", frame=f + 1)
            rig.pose.bones["pelvis"].keyframe_insert("location", frame=f + 1)
        actions.append(act)
    rig.animation_data.action = actions[0]
    return actions
