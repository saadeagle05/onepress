"""Shared helpers for the OnePress 3D model build (run inside Blender).

Everything here is used by build_models.py. Run it headless:

    blender -b --python-exit-code 1 -P tool/model3d/build_models.py -- --gender woman

See tool/model3d/README.md for the full pipeline.
"""
import os
import sys
import math
import bpy
from mathutils import Vector, Quaternion, Matrix

# MPFB is installed as a Blender extension: bl_ext.blender_org.mpfb
import importlib

MPFB = importlib.import_module("bl_ext.blender_org.mpfb")
from bl_ext.blender_org.mpfb.services.humanservice import HumanService  # noqa: E402
from bl_ext.blender_org.mpfb.services.locationservice import LocationService  # noqa: E402
from bl_ext.blender_org.mpfb.services.targetservice import TargetService  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT_MODELS = os.path.join(ROOT, "assets", "models")
OUT_TEX = os.path.join(ROOT, "assets", "models", "textures")
PREVIEW = os.path.join(HERE, "previews")


def user_data(*parts):
    return os.path.join(LocationService.get_user_data(), *parts)


def mpfb_data(*parts):
    return os.path.join(LocationService.get_mpfb_data(), *parts)


def args():
    argv = sys.argv
    return argv[argv.index("--") + 1:] if "--" in argv else []


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def ensure_dirs():
    for d in (OUT_MODELS, OUT_TEX, PREVIEW):
        os.makedirs(d, exist_ok=True)


# ---------------------------------------------------------------- bones ---

def local_axis(pbone, world_axis):
    """A direction in armature space, expressed in the bone's rest frame."""
    m = pbone.bone.matrix_local.to_3x3().inverted()
    return (m @ Vector(world_axis)).normalized()


def rot(pbone, world_axis, degrees):
    """Quaternion that turns a bone about an armature-space axis."""
    return Quaternion(local_axis(pbone, world_axis), math.radians(degrees))


def compose(pbone, rotations):
    """rotations: list of (axis, degrees) applied in order (armature frame)."""
    q = Quaternion()
    for axis, deg in rotations:
        q = rot(pbone, axis, deg) @ q
    return q


def smoothstep(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)
