# Run: blender -b --python make_jungle.py   -> jungle.fbx, palette and preview.
# Plants are one mesh each. Animals are several, "<animal>__<Piece>", so the game can move them.
# Head to +Y, up to +Z, 1 unit = 1 stud.
import math
import random
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

OUT = Path(__file__).parent
PALETTE = {
    "bark": (0.34, 0.22, 0.13), "bark2": (0.24, 0.16, 0.10), "moss": (0.28, 0.40, 0.14),
    "leaf": (0.13, 0.40, 0.14), "leaf2": (0.24, 0.55, 0.18), "leaf3": (0.42, 0.66, 0.20),
    "vine": (0.20, 0.34, 0.12), "stone": (0.42, 0.44, 0.40), "black": (0.04, 0.03, 0.03),
    "white": (0.96, 0.94, 0.88), "red": (0.84, 0.16, 0.10), "orange": (0.96, 0.52, 0.08),
    "yellow": (0.98, 0.80, 0.16), "blue": (0.12, 0.42, 0.90), "cyan": (0.20, 0.80, 0.82),
    "green": (0.45, 0.76, 0.16), "boar": (0.30, 0.20, 0.15), "snake": (0.36, 0.52, 0.12),
    "wing": (0.78, 0.90, 0.96),
}
NAMES = list(PALETTE)
random.seed(11)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

image = bpy.data.images.new("jungle_palette", len(NAMES) * 8, 8)
image.pixels = [c for _ in range(8) for n in NAMES for _ in range(8) for c in (*PALETTE[n], 1.0)]
image.filepath_raw = str(OUT / "jungle_palette.png")
image.file_format = "PNG"
image.save()

material = bpy.data.materials.new("jungle")
material.use_nodes = True
texture = material.node_tree.nodes.new("ShaderNodeTexImage")
texture.image = image
texture.interpolation = "Closest"
bsdf = material.node_tree.nodes["Principled BSDF"]
bsdf.inputs["Roughness"].default_value = 0.8
material.node_tree.links.new(texture.outputs["Color"], bsdf.inputs["Base Color"])

parts = []
group = "Body"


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
    obj["group"] = group
    scene.collection.objects.link(obj)
    parts.append(obj)


def piece(name):
    global group
    group = name


def ball(center, size, color, detail=2, jitter=0.0):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=detail, radius=1)
    for v in bm.verts:
        v.co *= 1 + random.uniform(-jitter, jitter)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(center) @ Matrix.Diagonal((*size, 1)), verts=bm.verts)
    add(bm, color)


def tube(points, radii, color, sides=7, jitter=0.0):
    """One skin along the points; jitter roughens it into bark."""
    bm = bmesh.new()
    rings = []
    points = [Vector(p) for p in points]
    for i, (p, r) in enumerate(zip(points, radii)):
        along = (points[min(i + 1, len(points) - 1)] - points[max(i - 1, 0)]).normalized()
        side = along.orthogonal().normalized()
        other = along.cross(side)
        ring = []
        for k in range(sides):
            a = k / sides * math.tau
            rr = r * (1 + random.uniform(-jitter, jitter) + (0.07 if jitter and k % 2 else 0))
            ring.append(bm.verts.new(p + (side * math.cos(a) + other * math.sin(a)) * rr))
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for k in range(sides):
            bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    bm.faces.new(rings[0][::-1])
    bm.faces.new(rings[-1])
    add(bm, color)


def blade(base, direction, length, width, color, droop=0.0):
    """A pointed leaf with a fold along its middle, drawn on both sides."""
    base, direction = Vector(base), Vector(direction).normalized()
    side = direction.cross(Vector((0, 0, 1)))
    side = side.normalized() if side.length > 0.01 else Vector((1, 0, 0))
    up = side.cross(direction).normalized()
    bm = bmesh.new()
    for flip, lift in ((False, 0.0), (True, -0.02)):
        offset = up * lift
        root = bm.verts.new(base + offset)
        mid = bm.verts.new(base + direction * length * 0.5 - up * width * 0.15 + offset)
        left = bm.verts.new(base + direction * length * 0.45 + side * width / 2 + offset)
        right = bm.verts.new(base + direction * length * 0.45 - side * width / 2 + offset)
        tip = bm.verts.new(base + direction * length - Vector((0, 0, droop)) + offset)
        for face in ((root, left, mid), (root, mid, right), (mid, left, tip), (mid, tip, right)):
            bm.faces.new(face[::-1] if flip else face)
    add(bm, color)


def crown(center, radius, count, size):
    """A clump of single leaves round a small dark core."""
    center = Vector(center)
    ball(center, (radius * 0.6, radius * 0.6, radius * 0.42), "leaf", detail=1, jitter=0.2)
    for _ in range(count):
        v = Vector((random.gauss(0, 1), random.gauss(0, 1), random.gauss(0, 0.7))).normalized()
        at = center + Vector((v.x * radius * 0.7, v.y * radius * 0.7, v.z * radius * 0.5))
        blade(at, v + Vector((0, 0, random.uniform(-0.3, 0.3))), size * random.uniform(0.7, 1.2), size * 0.55,
              random.choice(("leaf", "leaf2", "leaf2", "leaf3")), droop=size * 0.3)


def vine(top, length):
    x, y, z = top
    pts = [(x + math.sin(i) * 0.25, y + math.cos(i * 1.3) * 0.25, z - length * i / 6) for i in range(7)]
    tube(pts, [0.09] * 7, "vine", 4)
    for i in range(1, 7):
        blade(pts[i], (math.cos(i * 2.4), math.sin(i * 2.4), -0.4), 0.9, 0.55, "leaf2")


# plants

def giant_tree():
    tube([(0, 0, 0), (0, 0, 2), (0, 0, 8), (0.2, 0.1, 15), (-0.3, 0.2, 22), (0, 0, 28)],
         [3.0, 2.5, 2.2, 1.9, 1.5, 0.9], "bark", 14, 0.06)
    for k in range(6):  # buttress roots
        a = k * math.tau / 6 + 0.4
        x, y = math.cos(a), math.sin(a)
        tube([(x * 1.6, y * 1.6, 3.6), (x * 3.0, y * 3.0, 1.2), (x * 4.8, y * 4.8, 0.1)], [0.9, 0.6, 0.15], "bark2", 6, 0.1)
    for a, z, reach in ((0.3, 17, 8), (2.4, 20, 9), (4.3, 18.5, 8), (1.4, 24, 6), (5.3, 23, 7)):
        x, y = math.cos(a), math.sin(a)
        end = (x * reach, y * reach, z + 5)
        tube([(x, y, z), (x * reach * 0.55, y * reach * 0.55, z + 3.6), end], [0.8, 0.45, 0.2], "bark", 7, 0.05)
        crown((end[0], end[1], end[2] + 0.8), 4.2, 85, 1.9)
        vine((x * reach * 0.6, y * reach * 0.6, z + 3.4), random.uniform(5, 10))
    crown((0, 0, 30), 5.5, 140, 2.1)
    for z in (1.5, 5, 9):
        ball((random.uniform(-1, 1), -2.1, z), (1.1, 0.45, 1.5), "moss", jitter=0.25)


def palm():
    pts = [(0, 0, 0), (0.3, 0, 3), (0.9, 0, 6), (1.8, 0, 8.6)]
    tube(pts, [0.6, 0.45, 0.36, 0.3], "bark2", 9, 0.1)
    for k in range(9):
        a = k * math.tau / 9
        d = Vector((math.cos(a), math.sin(a), 0.35))
        blade((1.8, 0, 8.7), d, 5.5, 1.7, "leaf2" if k % 2 else "leaf", droop=2.6)


def fern():
    for k in range(11):
        a = k * math.tau / 11
        d = Vector((math.cos(a), math.sin(a), 0.75))
        blade((0, 0, 0.1), d, random.uniform(2.2, 3.2), 0.9, "leaf2" if k % 2 else "leaf3", droop=1.3)


def broadleaf():
    for k in range(7):
        a = k * math.tau / 7 + 0.2
        top = (math.cos(a) * 0.9, math.sin(a) * 0.9, random.uniform(1.6, 3.0))
        tube([(0, 0, 0), top], [0.12, 0.07], "vine", 5)
        blade(top, (math.cos(a), math.sin(a), 0.1), 2.4, 1.7, "leaf" if k % 2 else "leaf2", droop=0.7)


def boulder():
    ball((0, 0, 1.4), (3.2, 2.6, 2.2), "stone", detail=3, jitter=0.16)
    ball((0.2, -0.1, 2.7), (2.2, 1.8, 1.1), "moss", detail=2, jitter=0.25)
    for k in range(5):
        blade((random.uniform(-2, 2), random.uniform(-2, 2), 0.2), (random.uniform(-1, 1), random.uniform(-1, 1), 0.8),
              1.6, 0.6, "leaf3", droop=0.5)


# animals

def eyes(y, z, gap, r):
    for s in (-1, 1):
        ball((s * gap, y, z), (r, r, r), "white", 1)
        ball((s * gap * 1.05, y + r * 0.75, z), (r * 0.5, r * 0.5, r * 0.5), "black", 1)


def bird():
    ball((0, 0, 0), (0.55, 0.85, 0.55), "red")
    ball((0, 0.85, 0.42), (0.40, 0.40, 0.40), "red")
    tube([(0, 1.18, 0.42), (0, 1.62, 0.34)], [0.16, 0.02], "yellow", 6)
    eyes(1.10, 0.55, 0.22, 0.11)
    for k in (-0.25, 0, 0.25):
        blade((k * 0.5, -0.7, 0.05), (k, -1, 0.15), 1.3, 0.34, "blue")
    for s, name in ((-1, "WingL"), (1, "WingR")):
        piece(name)
        for i, color in enumerate(("red", "yellow", "blue")):
            blade((s * 0.4, 0.3 - i * 0.28, 0.15), (s, -0.25 - i * 0.2, 0), 1.9 - i * 0.25, 0.55, color)


def butterfly():
    tube([(0, -0.5, 0), (0, 0.4, 0)], [0.08, 0.13], "black", 6)
    ball((0, 0.55, 0), (0.15, 0.15, 0.15), "black", 1)
    for s in (-1, 1):
        tube([(0, 0.6, 0.05), (s * 0.35, 1.05, 0.35)], [0.025, 0.02], "black", 4)
    for s, name in ((-1, "WingL"), (1, "WingR")):
        piece(name)
        blade((s * 0.05, 0.15, 0), (s, 0.6, 0), 1.35, 1.0, "blue")
        blade((s * 0.05, -0.15, 0), (s, -0.7, 0), 1.0, 0.85, "cyan")
        ball((s * 0.75, 0.55, 0.04), (0.14, 0.14, 0.03), "white", 1)


def dragonfly():
    tube([(0, -1.6, 0), (0, -0.2, 0), (0, 0.35, 0)], [0.05, 0.12, 0.2], "cyan", 7)
    ball((0, 0.6, 0.03), (0.26, 0.22, 0.2), "green")
    eyes(0.72, 0.08, 0.17, 0.13)
    for s, name in ((-1, "WingL"), (1, "WingR")):
        piece(name)
        blade((s * 0.12, 0.2, 0.1), (s, 0.12, 0), 1.7, 0.42, "wing")
        blade((s * 0.12, -0.12, 0.1), (s, -0.2, 0), 1.45, 0.36, "wing")


def spider():
    ball((0, -0.7, 0.7), (0.75, 0.9, 0.65), "black")
    ball((0, 0.35, 0.65), (0.48, 0.5, 0.4), "black")
    ball((0, -0.75, 1.32), (0.25, 0.45, 0.07), "red")
    eyes(0.78, 0.82, 0.17, 0.11)
    for s in (-1, 1):
        for i, y in enumerate((0.6, 0.35, 0.05, -0.25)):
            piece("LegsA" if (i + (s > 0)) % 2 == 0 else "LegsB")
            spread = 1.2 - i * 0.8
            tube([(s * 0.35, y, 0.65), (s * 1.3, y + spread * 0.5, 1.35), (s * 2.0, y + spread, 0.05)],
                 [0.11, 0.09, 0.03], "black", 5)


def caterpillar():
    for i in range(7):
        ball((0, -i * 0.55, 0.42 + abs(math.sin(i * 0.9)) * 0.25), (0.40, 0.38, 0.40), "green" if i % 2 else "leaf3")
        for s in (-1, 1):
            ball((s * 0.28, -i * 0.55, 0.08), (0.11, 0.11, 0.11), "bark2", 1)
    ball((0, 0.45, 0.6), (0.45, 0.42, 0.45), "orange")
    eyes(0.8, 0.72, 0.19, 0.12)
    for s in (-1, 1):
        tube([(s * 0.18, 0.5, 0.95), (s * 0.35, 0.7, 1.4)], [0.04, 0.03], "black", 4)


def snake():
    pts = [(math.sin(i * 0.95) * 1.0, -5 + i * 0.85, 0.35) for i in range(12)]
    tube(pts, [0.06 + min(i, 6) * 0.06 for i in range(12)], "snake", 9)
    tube([pts[-1], (pts[-1][0] * 0.4, 5.1, 1.3), (0, 5.5, 1.7)], [0.42, 0.36, 0.34], "snake", 9)
    ball((0, 5.85, 1.72), (0.48, 0.7, 0.34), "snake")
    eyes(6.25, 1.92, 0.26, 0.13)
    tube([(0, 6.5, 1.65), (0, 7.2, 1.55)], [0.05, 0.02], "red", 4)
    for i in range(1, 11):
        ball((pts[i][0], pts[i][1], 0.35 + 0.05 + min(i, 6) * 0.055), (0.18, 0.3, 0.08), "yellow", 1)


def legs(name_color, hips, top, radius):
    for n, (x, y) in enumerate(hips, 1):
        piece(f"Leg{n}")
        tube([(x, y, top), (x * 1.05, y + 0.1, top * 0.5), (x * 1.05, y, 0.18)], [radius, radius * 0.7, radius * 0.55], name_color, 7)
        ball((x * 1.05, y + 0.18, 0.16), (radius * 0.75, radius * 1.0, 0.18), "black", 1)
    piece("Body")


def boar():
    ball((0, -0.2, 2.1), (1.35, 2.2, 1.35), "boar", 3)
    ball((0, 1.9, 2.15), (0.95, 1.0, 0.95), "boar", 3)
    tube([(0, 2.5, 2.0), (0, 3.4, 1.7)], [0.6, 0.38], "bark2", 9)
    ball((0, 3.45, 1.7), (0.4, 0.14, 0.32), "black", 2)
    eyes(2.72, 2.55, 0.42, 0.16)
    for s in (-1, 1):
        tube([(s * 0.38, 3.0, 1.55), (s * 0.7, 3.35, 1.75), (s * 0.68, 3.3, 2.2)], [0.13, 0.1, 0.02], "white", 6)
        blade((s * 0.55, 1.7, 2.9), (s * 0.5, -0.2, 1), 0.85, 0.6, "boar")
    for i in range(9):
        blade((0, 1.6 - i * 0.45, 3.35), (0, -0.5, 1), 0.8, 0.3, "black")
    tube([(0, -2.3, 2.3), (0, -2.9, 1.7)], [0.1, 0.05], "boar", 5)
    legs("bark2", ((-0.8, 1.2), (0.8, 1.2), (-0.8, -1.4), (0.8, -1.4)), 1.7, 0.42)


def tiger():
    ball((0, 0, 2.7), (1.15, 2.5, 1.15), "orange", 3)
    ball((0, 2.7, 3.45), (0.95, 0.85, 0.85), "orange", 3)
    ball((0, 3.4, 3.2), (0.55, 0.42, 0.42), "white", 2)
    ball((0, 3.82, 3.35), (0.18, 0.1, 0.13), "black", 1)
    eyes(3.42, 3.75, 0.38, 0.17)
    for s in (-1, 1):
        ball((s * 0.65, 2.55, 4.25), (0.3, 0.15, 0.34), "orange", 2)
        tube([(s * 0.25, 3.62, 3.05), (s * 0.25, 3.68, 2.75)], [0.08, 0.01], "white", 5)
    ball((0, 0.2, 2.15), (0.85, 1.9, 0.65), "white", 2)
    for i in range(6):  # stripes, hoops round the back
        y = 1.6 - i * 0.62
        r = 1.15 * math.sqrt(max(0.0, 1 - (y / 2.5) ** 2)) + 0.02
        tube([(math.cos(a) * r, y + abs(math.cos(a)) * 0.1, 2.7 + math.sin(a) * r)
              for a in (math.radians(d) for d in range(-10, 191, 25))], [0.05, 0.09, 0.11, 0.12, 0.13, 0.12, 0.11, 0.09, 0.05], "black", 5)
    tube([(0, -2.3, 2.9), (0, -3.5, 2.7), (0, -4.3, 3.3), (0, -4.5, 4.2)], [0.25, 0.2, 0.18, 0.15], "orange", 8)
    ball((0, -4.52, 4.25), (0.2, 0.2, 0.3), "black", 1)
    legs("orange", ((-0.8, 1.6), (0.8, 1.6), (-0.8, -1.6), (0.8, -1.6)), 2.4, 0.45)


plants = (giant_tree, palm, fern, broadleaf, boulder)
animals = (bird, butterfly, dragonfly, spider, caterpillar, snake, boar, tiger)
made, labels = [], []
for index, make in enumerate(plants + animals):
    parts.clear()
    piece("Body")
    make()
    if index < len(plants):
        place = (index * 26.0 - 52, 30, 0)
    else:
        place = ((index - len(plants)) * 11.0 - 38, -2, 0)
    labels.append((make.__name__, place))
    groups = {}
    for obj in parts:
        groups.setdefault(obj["group"], []).append(obj)
    for name, members in groups.items():
        bpy.ops.object.select_all(action="DESELECT")
        for obj in members:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = members[0]
        if len(members) > 1:
            bpy.ops.object.join()
        mesh = bpy.context.view_layer.objects.active
        mesh.name = mesh.data.name = f"{make.__name__}__{name}" if index >= len(plants) else make.__name__
        triangles = sum(len(p.vertices) - 2 for p in mesh.data.polygons)
        print("MESH", mesh.name, triangles)
        assert triangles < 12000, f"{mesh.name} is too heavy"
        mesh.location = place
        made.append(mesh)

bpy.ops.object.select_all(action="DESELECT")
for obj in made:
    obj.select_set(True)
bpy.ops.export_scene.fbx(filepath=str(OUT / "jungle.fbx"), use_selection=True, path_mode="COPY",
                         embed_textures=True, apply_scale_options="FBX_SCALE_ALL")

floor = bmesh.new()
bmesh.ops.create_grid(floor, x_segments=1, y_segments=1, size=200)
add(floor, "moss")
center = Vector((0, 8, 6))
camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
camera.data.type = "ORTHO"
camera.data.ortho_scale = 128
camera.location = center + Vector((0, -90, 42))
camera.rotation_euler = (center - camera.location).to_track_quat("-Z", "Y").to_euler()
scene.collection.objects.link(camera)
scene.camera = camera
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
sun.data.energy = 3.2
sun.rotation_euler = Vector((0.4, -0.6, 0.8)).to_track_quat("Z", "Y").to_euler()
scene.collection.objects.link(sun)
scene.world = bpy.data.worlds.new("sky")
scene.world.use_nodes = True
background = scene.world.node_tree.nodes["Background"]
background.inputs["Color"].default_value = (0.65, 0.80, 0.90, 1)
background.inputs["Strength"].default_value = 0.85
scene.view_settings.view_transform = "Standard"
scene.render.engine = "CYCLES"
scene.cycles.samples = 16
scene.render.resolution_x, scene.render.resolution_y = 1600, 800
scene.render.filepath = str(OUT / "jungle_preview.png")
bpy.ops.render.render(write_still=True)
