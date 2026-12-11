"""Quick front renders for checking the build (Workbench, textured)."""
import os
import math
import bpy
from mathutils import Vector


def setup(height=1.8, engine="BLENDER_EEVEE"):
    scene = bpy.context.scene
    scene.render.engine = engine
    scene.render.resolution_x = 600
    scene.render.resolution_y = 1000
    scene.render.film_transparent = False
    if engine == "BLENDER_WORKBENCH":
        scene.display.shading.light = "STUDIO"
        scene.display.shading.color_type = "TEXTURE"
    world = bpy.data.worlds.new("w") if not scene.world else scene.world
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.85, 0.83, 0.8, 1)
        bg.inputs[1].default_value = 0.9
    cam_data = bpy.data.cameras.new("cam")
    cam_data.lens = 85
    cam = bpy.data.objects.new("cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    for name, loc, energy in (("key", (-2, -3, 3), 600), ("fill", (3, -2, 2), 250), ("rim", (0, 3, 3), 300)):
        ld = bpy.data.lights.new(name, "AREA")
        ld.energy = energy
        ld.size = 2
        lo = bpy.data.objects.new(name, ld)
        lo.location = loc
        d = Vector((0, 0, 1)) - lo.location
        lo.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
        scene.collection.objects.link(lo)
    return cam


def frame(cam, height, yaw=0.0, zoom=1.0, center_z=None):
    dist = 6.0 / zoom
    cz = height / 2 if center_z is None else center_z
    a = math.radians(yaw)
    cam.location = (dist * math.sin(a), -dist * math.cos(a), cz)
    d = Vector((0, 0, cz)) - cam.location
    cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()


def render(path):
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
