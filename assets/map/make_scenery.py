# Run: blender -b --python make_scenery.py   -> scenery.fbx (one mesh per prop), palette and preview
# 1 Blender unit = 1 stud. Trees keep a trunk of radius 1.5 up to z=8, so beetles still sit on it.
import math
import random
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

OUT = Path(__file__).parent
PALETTE = {
    "bark": (0.40, 0.24, 0.12), "bark2": (0.30, 0.18, 0.09), "leaf": (0.25, 0.56, 0.20),
    "leaf2": (0.38, 0.68, 0.22), "leaf3": (0.16, 0.44, 0.24), "pine": (0.11, 0.37, 0.27),
    "pine2": (0.17, 0.46, 0.30), "blossom": (0.96, 0.62, 0.70), "blossom2": (0.99, 0.76, 0.80),
    "stone": (0.55, 0.57, 0.58), "stone2": (0.42, 0.45, 0.48), "grass": (0.40, 0.66, 0.22),
    "grass2": (0.52, 0.74, 0.27), "red": (0.86, 0.18, 0.14), "yellow": (0.99, 0.81, 0.18),
    "white": (0.96, 0.94, 0.88), "violet": (0.55, 0.36, 0.80), "cut": (0.79, 0.62, 0.38),
    "iron": (0.16, 0.16, 0.19), "glow": (1.00, 0.86, 0.45),
}
NAMES = list(PALETTE)
random.seed(7)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

image = bpy.data.images.new("scenery_palette", len(NAMES) * 8, 8)
image.pixels = [c for _ in range(8) for n in NAMES for _ in range(8) for c in (*PALETTE[n], 1.0)]
image.filepath_raw = str(OUT / "scenery_palette.png")
image.file_format = "PNG"
image.save()

material = bpy.data.materials.new("scenery")
material.use_nodes = True
texture = material.node_tree.nodes.new("ShaderNodeTexImage")
texture.image = image
texture.interpolation = "Closest"
bsdf = material.node_tree.nodes["Principled BSDF"]
bsdf.inputs["Roughness"].default_value = 0.85
material.node_tree.links.new(texture.outputs["Color"], bsdf.inputs["Base Color"])

parts = []


def add(bm, color):
    uv = bm.loops.layers.uv.new("UVMap")
    point = ((NAMES.index(color) + 0.5) / len(NAMES), 0.5)
    for face in bm.faces:
        for loop in face.loops:
            loop[uv].uv = point
    mesh = bpy.data.meshes.new(color)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(material)
    obj = bpy.data.objects.new(color, mesh)
    scene.collection.objects.link(obj)
    parts.append(obj)


def ball(center, size, color, detail=2, jitter=0.12, floor=None):
    """Faceted lumpy ball."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=detail, radius=1)
    for v in bm.verts:
        v.co *= 1 + random.uniform(-jitter, jitter)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(center) @ Matrix.Diagonal((*size, 1)), verts=bm.verts)
    if floor is not None:
        for v in bm.verts:
            v.co.z = max(v.co.z, floor)
    add(bm, color)


def pair(center, size, color, **kw):
    """The same ball twice, half a turn apart, so a tree stays centred on its trunk."""
    state = random.getstate()
    for s in (1, -1):
        random.setstate(state)
        bm_center = (s * center[0], s * center[1], center[2])
        ball(bm_center, size, color, **kw)


def cone(a, b, ra, rb, color, sides=10):
    a, b = Vector(a), Vector(b)
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=sides, radius1=ra, radius2=rb, depth=(b - a).length)
    turn = (b - a).to_track_quat("Z", "Y").to_matrix().to_4x4()
    bmesh.ops.transform(bm, matrix=Matrix.Translation((a + b) / 2) @ turn, verts=bm.verts)
    add(bm, color)


def trunk(top):
    cone((0, 0, 0), (0, 0, 8), 1.55, 1.5, "bark")
    cone((0, 0, 8), (0, 0, top), 1.5, 0.8, "bark")
    for turn in range(4):  # root flares
        x, y = math.cos(turn * math.pi / 2 + 0.7), math.sin(turn * math.pi / 2 + 0.7)
        cone((x * 1.1, y * 1.1, 0.7), (x * 2.5, y * 2.5, 0.05), 0.55, 0.12, "bark2", 6)


def tree_round():
    trunk(13)
    ball((0, 0, 15.6), (5.2, 5.2, 3.8), "leaf")
    pair((3.6, 1.4, 14.0), (3.0, 3.0, 2.4), "leaf3")
    pair((-1.4, 3.4, 14.8), (2.9, 2.9, 2.3), "leaf2")
    ball((0.4, -0.3, 18.4), (3.1, 3.1, 2.4), "leaf2")


def tree_blossom():
    trunk(12)
    ball((0, 0, 14.6), (4.6, 4.6, 3.3), "blossom")
    pair((3.4, 1.0, 13.2), (2.7, 2.7, 2.0), "blossom2")
    pair((-1.2, 3.2, 14.0), (2.5, 2.5, 1.9), "blossom")
    ball((-0.3, 0.4, 17.0), (2.6, 2.6, 2.0), "blossom2")


def tree_pine():
    trunk(11)
    for z, r, h, color in ((8.5, 6.0, 5.5, "pine"), (11.8, 4.8, 5.0, "pine2"), (14.9, 3.6, 4.6, "pine"),
                           (17.6, 2.4, 4.2, "pine2")):
        cone((0, 0, z), (0, 0, z + h), r, 0.0, color, 10)


def bush():
    ball((0, 0, 1.0), (1.9, 1.9, 1.5), "leaf3", floor=0)
    pair((1.5, 0.4, 0.7), (1.2, 1.2, 1.1), "leaf", floor=0)
    pair((-0.3, 1.4, 0.6), (1.0, 1.0, 0.9), "leaf2", floor=0)


def rock():
    ball((0, 0, 0.8), (2.0, 1.6, 1.3), "stone", detail=2, jitter=0.25, floor=0)
    ball((1.7, 0.7, 0.4), (0.9, 0.9, 0.7), "stone2", detail=1, jitter=0.3, floor=0)


def grass():
    for i in range(9):
        angle, reach = i * 2.4, 0.25 + 0.09 * i
        x, y = math.cos(angle) * reach, math.sin(angle) * reach
        cone((x, y, 0), (x * 1.6, y * 1.6, random.uniform(0.8, 1.4)), 0.14, 0.0,
             "grass" if i % 2 else "grass2", 3)


def flowers():
    for i, color in enumerate(("red", "yellow", "white", "violet", "yellow", "red", "white")):
        angle, reach = i * 2.4, 0.3 + 0.22 * i
        x, y, z = math.cos(angle) * reach, math.sin(angle) * reach, random.uniform(0.6, 1.1)
        cone((x, y, 0), (x, y, z), 0.06, 0.05, "leaf", 4)
        ball((x, y, z), (0.32, 0.32, 0.16), color, detail=1, jitter=0)
        ball((x, y, z + 0.12), (0.12, 0.12, 0.10), "yellow" if color != "yellow" else "cut", detail=1, jitter=0)


def mushroom():
    for x, y, s in ((0, 0, 1.0), (1.0, 0.4, 0.6), (-0.5, 0.9, 0.45)):
        cone((x, y, 0), (x, y, 1.1 * s), 0.30 * s, 0.22 * s, "white", 7)
        ball((x, y, 1.15 * s), (0.85 * s, 0.85 * s, 0.55 * s), "red", jitter=0, floor=1.05 * s)
        for dx, dy, dz in ((0.45, 0.2, 0.36), (-0.3, -0.45, 0.34), (-0.15, 0.3, 0.5)):
            ball((x + dx * s, y + dy * s, (1.15 + dz) * s), (0.13 * s, 0.13 * s, 0.09 * s), "white", detail=1, jitter=0)


def log():
    cone((-3.2, 0, 0.95), (3.2, 0, 0.95), 1.0, 0.9, "bark", 10)
    cone((-3.26, 0, 0.95), (-3.2, 0, 0.95), 0.75, 0.75, "cut", 10)
    cone((3.2, 0, 0.95), (3.26, 0, 0.95), 0.68, 0.68, "cut", 10)
    cone((0.8, 0, 1.6), (1.4, 0.3, 2.6), 0.35, 0.22, "bark2", 7)
    ball((-1.2, 0, 1.85), (1.1, 0.8, 0.3), "grass", detail=2)


def fence():
    for x in (-3.0, 0.0, 3.0):
        cone((x, 0, 0), (x, 0, 2.6), 0.30, 0.26, "bark2", 6)
        cone((x, 0, 2.6), (x, 0, 3.0), 0.34, 0.0, "cut", 6)
    for z in (1.0, 2.0):
        cone((-3.8, 0, z), (3.8, 0, z), 0.18, 0.18, "cut", 6)


def lamp():
    cone((0, 0, 0), (0, 0, 0.5), 0.8, 0.6, "stone2", 8)
    cone((0, 0, 0.5), (0, 0, 6.5), 0.22, 0.18, "iron", 8)
    cone((0, 0, 6.5), (0, 0, 7.7), 0.55, 0.75, "glow", 6)
    cone((0, 0, 7.7), (0, 0, 8.6), 1.05, 0.0, "iron", 6)


made = []
for index, make in enumerate((tree_round, tree_blossom, tree_pine, bush, rock, grass, flowers,
                              mushroom, log, fence, lamp)):
    parts.clear()
    make()
    bpy.ops.object.select_all(action="DESELECT")
    for obj in parts:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    prop = bpy.context.view_layer.objects.active
    prop.name = prop.data.name = make.__name__
    triangles = sum(len(p.vertices) - 2 for p in prop.data.polygons)
    print("PROP", prop.name, triangles)
    assert triangles < 2500, f"{prop.name} is too heavy to repeat hundreds of times"
    prop.location = (index * 16.0, 0, 0) if index < 3 else ((index - 3) * 8.0, -18.0, 0)
    made.append(prop)

bpy.ops.object.select_all(action="DESELECT")
for obj in made:
    obj.select_set(True)
bpy.ops.export_scene.fbx(filepath=str(OUT / "scenery.fbx"), use_selection=True, path_mode="COPY",
                         embed_textures=True, apply_scale_options="FBX_SCALE_ALL")

floor = bmesh.new()
bmesh.ops.create_grid(floor, x_segments=1, y_segments=1, size=200)
add(floor, "grass")
center = Vector((28, -8, 6))
camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
camera.data.type = "ORTHO"
camera.data.ortho_scale = 68
camera.location = center + Vector((0, -60, 30))
camera.rotation_euler = (center - camera.location).to_track_quat("-Z", "Y").to_euler()
scene.collection.objects.link(camera)
scene.camera = camera
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
sun.data.energy = 3.0
sun.rotation_euler = Vector((0.4, -0.6, 0.8)).to_track_quat("Z", "Y").to_euler()
scene.collection.objects.link(sun)
scene.world = bpy.data.worlds.new("sky")
scene.world.use_nodes = True
background = scene.world.node_tree.nodes["Background"]
background.inputs["Color"].default_value = (0.60, 0.80, 0.95, 1)
background.inputs["Strength"].default_value = 0.8
scene.view_settings.view_transform = "Standard"
scene.render.engine = "CYCLES"
scene.cycles.samples = 24
scene.render.resolution_x, scene.render.resolution_y = 1600, 900
scene.render.filepath = str(OUT / "scenery_preview.png")
bpy.ops.render.render(write_still=True)
