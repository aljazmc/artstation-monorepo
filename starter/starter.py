"""The starter project, and the template for new projects: a cube that turns
once round in the animation, lit by a point light and filmed by a camera that
keeps looking at it.

The exporters at the root run load_project(target) with runpy; open the file
in Blender's text editor and run it to build the scene there."""

__version__ = "1.0.0"

import math
import os

import bmesh
import bpy
from bpy_extras import anim_utils

FPS = 25
FRAMES = 250  # 10 seconds; exportpng100.py renders frame 100

BACKGROUND = (0.02, 0.03, 0.05, 1.0)
CUBE_COLOR = (0.18, 0.45, 0.75, 1.0)


def clear_scene():
    """Removes every object, and the data that no object uses any more."""
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for blocks in (bpy.data.meshes, bpy.data.cameras, bpy.data.lights,
                   bpy.data.materials):
        for block in list(blocks):
            if block.users == 0:
                blocks.remove(block)


def add_object(scene, name, data):
    """Links a new object of the given data into the scene."""
    obj = bpy.data.objects.new(name, data)
    scene.collection.objects.link(obj)
    return obj


def add_cube(scene):
    """A 2 m cube at the origin, in a blue material."""
    mesh = bpy.data.meshes.new("Cube")
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    bm.to_mesh(mesh)
    bm.free()

    material = bpy.data.materials.new("Cube")
    material.diffuse_color = CUBE_COLOR
    material.node_tree.nodes["Principled BSDF"].inputs[
        "Base Color"].default_value = CUBE_COLOR
    mesh.materials.append(material)

    return add_object(scene, "Cube", mesh)


def add_camera(scene, target):
    """A camera that keeps looking at target, as the scene's camera."""
    camera = add_object(scene, "Camera", bpy.data.cameras.new("Camera"))
    camera.location = (7.36, -6.93, 4.96)
    track = camera.constraints.new("TRACK_TO")
    track.target = target
    track.track_axis = "TRACK_NEGATIVE_Z"
    track.up_axis = "UP_Y"
    scene.camera = camera
    return camera


def add_light(scene):
    """A point light above the cube, on the camera's side."""
    light = bpy.data.lights.new("Light", type="POINT")
    light.energy = 1000
    obj = add_object(scene, "Light", light)
    obj.location = (4.08, 1.01, 5.90)
    return obj


def set_world(scene):
    """A dark background, which also lights the scene a little."""
    if scene.world is None:
        scene.world = bpy.data.worlds.new("World")
    scene.world.color = BACKGROUND[:3]
    background = scene.world.node_tree.nodes.get("Background")
    if background is not None:
        background.inputs["Color"].default_value = BACKGROUND


def spin(obj, frames):
    """Turns obj once round its z axis at an even pace: the frame after the
    last is the first again, so the animation loops."""
    obj.rotation_euler.z = 0.0
    obj.keyframe_insert("rotation_euler", index=2, frame=1)
    obj.rotation_euler.z = 2 * math.pi
    obj.keyframe_insert("rotation_euler", index=2, frame=frames + 1)

    animation = obj.animation_data
    channels = anim_utils.action_get_channelbag_for_slot(
        animation.action, animation.action_slot)
    for fcurve in channels.fcurves:
        for keyframe in fcurve.keyframe_points:
            keyframe.interpolation = "LINEAR"


def starter():
    """Builds the scene of the project."""
    scene = bpy.context.scene
    clear_scene()

    scene.render.fps = FPS
    scene.frame_start = 1
    scene.frame_end = FRAMES

    cube = add_cube(scene)
    spin(cube, FRAMES)
    add_camera(scene, cube)
    add_light(scene)
    set_world(scene)
    return scene


def load_project(target):
    """Builds the scene and returns the path of the output without its
    extension, <root>/<target>/<project>, making <root>/<target> on the way."""
    starter()
    project_dir = os.path.dirname(os.path.abspath(__file__))
    target_dir = os.path.join(os.path.dirname(project_dir), target)
    os.makedirs(target_dir, exist_ok=True)
    return os.path.join(target_dir, os.path.basename(project_dir))


if __name__ == "__main__":
    starter()
