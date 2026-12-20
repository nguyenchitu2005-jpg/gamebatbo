# Run: blender -b --python make_beetles.py   -> beetles.fbx, palette and preview.
# Each species is up to 4 meshes, "<species>__Body|LegsA|LegsB|Antennae", so the game can move them.
# head to +Y, back to +Z, one tiny palette texture.
import math
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

OUT = Path(__file__).parent
PALETTE = {  # sRGB
    "red": (0.85, 0.10, 0.07), "black": (0.03, 0.02, 0.02), "white": (0.97, 0.95, 0.90),
    "navy": (0.07, 0.08, 0.17), "blue": (0.18, 0.25, 0.50), "brown": (0.36, 0.20, 0.08),
    "tan": (0.66, 0.47, 0.22), "copper": (0.62, 0.34, 0.10), "gold": (0.95, 0.70, 0.20),
    "slate": (0.13, 0.14, 0.17), "grey": (0.52, 0.58, 0.45), "moss": (0.30, 0.36, 0.22),
    "teal": (0.00, 0.40, 0.45), "yellow": (0.98, 0.82, 0.15), "emerald": (0.02, 0.62, 0.30),
    "purple": (0.45, 0.12, 0.55), "lime": (0.55, 0.85, 0.30), "ebony": (0.12, 0.08, 0.07),
    "shell": (0.45, 0.14, 0.07), "horn": (0.27, 0.10, 0.06), "shine": (0.72, 0.34, 0.17),
    "forest": (0.07, 0.20, 0.16), "olive": (0.68, 0.60, 0.16), "mahogany": (0.24, 0.07, 0.04),
}
NAMES = list(PALETTE)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

image = bpy.data.images.new("beetle_palette", len(NAMES) * 8, 8)
image.pixels = [c for _ in range(8) for n in NAMES for _ in range(8) for c in (*PALETTE[n], 1.0)]
image.filepath_raw = str(OUT / "beetle_palette.png")
image.file_format = "PNG"
image.save()

material = bpy.data.materials.new("beetle")
material.use_nodes = True
texture = material.node_tree.nodes.new("ShaderNodeTexImage")
texture.image = image
texture.interpolation = "Closest"
bsdf = material.node_tree.nodes["Principled BSDF"]
bsdf.inputs["Roughness"].default_value = 0.32
material.node_tree.links.new(texture.outputs["Color"], bsdf.inputs["Base Color"])

parts = []
group = "Body"  # which moving piece the next shapes belong to


def add(bm, color):
    uv = bm.loops.layers.uv.new("UVMap")
    point = ((NAMES.index(color) + 0.5) / len(NAMES), 0.5)
    for face in bm.faces:
        face.smooth = True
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


def blob(center, size, color, segments=18, rings=10, keep=None):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segments, v_segments=rings, radius=1)
    if keep:
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if not keep(v.co)], context="VERTS")
    bmesh.ops.transform(bm, matrix=Matrix.Translation(center) @ Matrix.Diagonal((*size, 1)), verts=bm.verts)
    add(bm, color)


def tube(points, radii, color, segments=7):
    for (a, b), (ra, rb) in zip(zip(points, points[1:]), zip(radii, radii[1:])):
        a, b = Vector(a), Vector(b)
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, segments=segments, radius1=ra, radius2=rb, depth=(b - a).length)
        turn = (b - a).to_track_quat("Z", "Y").to_matrix().to_4x4()
        bmesh.ops.transform(bm, matrix=Matrix.Translation((a + b) / 2) @ turn, verts=bm.verts)
        add(bm, color)
    for p, r in zip(points, radii):
        blob(p, (r, r, r), color, 7, 5)


def both(points, radii, color):
    for s in (-1, 1):
        tube([(s * x, y, z) for x, y, z in points], radii, color)


def pieces(name):
    global group
    group = name


def build(shell, thorax, head, leg, width=0.76, length=1.08, height=0.50, head_w=0.34,
          thorax_w=0.62, spread=1.0, antenna="club"):
    """Body, eyes, legs and antennae. Returns a function giving the top of the wing cases."""
    cy, cz = -0.42, 0.62
    blob((0, -0.35, 0.50), (width * 0.9, length * 0.93, 0.30), "black")
    for s in (-1, 1):
        blob((s * 0.025, cy, cz), (width, length, height), shell, 26, 14,
             keep=lambda v, s=s: v.x * s >= -0.01 and v.z >= -0.35)
    front = cy + length  # where the wing cases end; thorax and head sit on it
    blob((0, front + 0.02, 0.66), (thorax_w, 0.45, height * 0.75), thorax)
    blob((0, front + 0.47, 0.57), (head_w, 0.30, 0.25), head)
    for s in (-1, 1):
        x, y = s * head_w * 0.85, front + 0.61
        blob((x, y, 0.66), (0.14, 0.14, 0.14), "white", 12, 8)
        blob((x + s * 0.05, y + 0.10, 0.69), (0.07, 0.07, 0.07), "black", 9, 7)
        blob((x + s * 0.07, y + 0.16, 0.73), (0.022, 0.022, 0.022), "white", 7, 5)
    pieces("Antennae")
    if antenna in ("club", "fan"):
        base_y = front + 0.66
        both([(0.18, base_y, 0.60), (0.48, base_y + 0.26, 0.74), (0.62, base_y + 0.34, 0.72)],
             [0.035, 0.03, 0.07], leg)
        if antenna == "fan":
            for dx, dy in ((0.20, -0.02), (0.10, 0.20), (0.20, 0.12)):
                both([(0.62, base_y + 0.34, 0.72), (0.62 + dx, base_y + 0.34 + dy, 0.78)], [0.045, 0.04], "tan")
    for pair, (hip_y, knee, ankle, claw) in enumerate((
        (front - 0.04, (1.05, 0.98), (1.30, 1.28), (1.42, 1.45)),
        (0.12, (1.22, 0.10), (1.52, -0.02), (1.70, -0.06)),
        (-0.55, (1.10, -0.92), (1.30, -1.36), (1.40, -1.60)),
    )):
        for s in (-1, 1):
            # a beetle walks on two tripods: front and hind of one side with the middle of the other
            pieces("LegsA" if (pair + (s > 0)) % 2 == 0 else "LegsB")
            tube([(s * 0.40, hip_y, 0.45), (s * knee[0] * spread, knee[1], 0.55),
                  (s * ankle[0] * spread, ankle[1], 0.12), (s * claw[0] * spread, claw[1], 0.04)],
                 [0.13, 0.10, 0.07, 0.035], leg)
    pieces("Body")

    def top(x, y):
        return cz + height * math.sqrt(max(0.0, 1 - (x / width) ** 2 - ((y - cy) / length) ** 2))

    return top


def dots(top, color, places, rx, ry):
    for x, y in places:
        for s in (-1, 1):
            blob((s * x, y, top(x, y) - 0.02), (rx, ry, 0.06), color, 12, 8)


def ladybird():
    top = build("red", "black", "black", "black", width=0.96, length=1.00, height=0.76, spread=0.82)
    dots(top, "black", [(0.34, 0.08), (0.56, -0.50), (0.26, -0.98)], 0.17, 0.17)
    for s in (-1, 1):
        blob((s * 0.40, 0.78, 0.88), (0.15, 0.17, 0.10), "white")


def dung():
    top = build("navy", "navy", "navy", "black", width=0.92, length=0.95, height=0.66, thorax_w=0.82, spread=0.95)
    dots(top, "blue", [(0.42, -0.25)], 0.10, 0.38)
    tube([(0, 1.02, 0.74), (0, 1.14, 0.98)], [0.13, 0.03], "navy")
    blob((0, 1.90, 0.46), (0.46, 0.46, 0.46), "brown", 14, 9)
    for p in ((0.22, 2.12, 0.74), (-0.30, 1.86, 0.70), (0.05, 1.70, 0.90)):
        blob(p, (0.12, 0.12, 0.10), "tan", 8, 6)


def click():
    top = build("brown", "mahogany", "black", "ebony", width=0.52, length=1.30, height=0.40,
                thorax_w=0.54, head_w=0.30, spread=0.85)
    dots(top, "tan", [(0.20, -0.45)], 0.05, 0.75)
    both([(0.40, 0.72, 0.68), (0.66, 0.40, 0.66)], [0.13, 0.02], "mahogany")


def chafer():
    top = build("copper", "forest", "forest", "brown", width=0.80, length=1.00, height=0.58, antenna="fan")
    dots(top, "gold", [(0.36, -0.22)], 0.09, 0.42)
    blob((0, -0.34, 1.19), (0.13, 0.13, 0.05), "forest")


def longhorn():
    top = build("slate", "slate", "black", "slate", width=0.56, length=1.22, height=0.44,
                thorax_w=0.46, head_w=0.30, antenna=None)
    dots(top, "white", [(0.28, 0.20), (0.18, -0.30), (0.34, -0.60), (0.20, -1.15)], 0.10, 0.11)
    pieces("Antennae")
    both([(0.22, 1.40, 0.72), (0.70, 1.75, 1.15), (1.20, 1.20, 1.35), (1.45, 0.10, 1.25),
          (1.55, -1.10, 0.95)], [0.09, 0.075, 0.06, 0.05, 0.035], "slate")
    for p in ((0.70, 1.75, 1.15), (1.45, 0.10, 1.25)):
        for s in (-1, 1):
            blob((s * p[0], p[1], p[2]), (0.09, 0.09, 0.09), "white", 9, 7)


def weevil():
    top = build("grey", "moss", "moss", "moss", width=0.72, length=0.95, height=0.66, thorax_w=0.46,
                head_w=0.30, antenna=None)
    dots(top, "moss", [(0.22, 0.05), (0.48, -0.30), (0.20, -0.62), (0.42, -0.92)], 0.11, 0.11)
    tube([(0, 1.12, 0.62), (0, 1.55, 0.78), (0, 1.98, 0.56), (0, 2.14, 0.34)], [0.17, 0.12, 0.10, 0.11], "moss")
    pieces("Antennae")
    both([(0.08, 1.70, 0.74), (0.55, 1.82, 1.00), (0.76, 2.02, 0.92)], [0.04, 0.035, 0.09], "moss")


def tiger():
    top = build("teal", "teal", "teal", "ebony", width=0.62, length=1.05, height=0.42,
                thorax_w=0.42, head_w=0.46, spread=1.18)
    dots(top, "yellow", [(0.34, 0.14), (0.26, -0.48), (0.30, -1.10)], 0.14, 0.12)
    dots(top, "red", [(0.10, -0.15)], 0.05, 0.30)
    pieces("Horn")
    both([(0.20, 1.32, 0.50), (0.42, 1.68, 0.50), (0.06, 1.90, 0.50)], [0.10, 0.07, 0.02], "white")
    pieces("Body")


def stag():
    top = build("ebony", "ebony", "black", "black", width=0.72, length=1.05, height=0.44,
                thorax_w=0.70, head_w=0.50)
    dots(top, "brown", [(0.34, -0.30)], 0.08, 0.45)
    pieces("Horn")
    both([(0.30, 1.30, 0.62), (0.70, 1.72, 0.72), (0.70, 2.18, 0.78), (0.36, 2.55, 0.78),
          (0.10, 2.58, 0.76)], [0.17, 0.13, 0.11, 0.07, 0.02], "mahogany")
    both([(0.66, 1.90, 0.74), (0.34, 2.02, 0.76)], [0.08, 0.02], "mahogany")
    pieces("Body")


def jewel():
    top = build("emerald", "emerald", "forest", "forest", width=0.66, length=1.28, height=0.48,
                thorax_w=0.56, head_w=0.32, spread=0.9)
    dots(top, "purple", [(0.28, -0.42)], 0.09, 0.95)
    dots(top, "gold", [(0.46, -0.42)], 0.04, 0.70)
    dots(top, "lime", [(0.12, -0.20)], 0.035, 0.55)
    for s in (-1, 1):
        blob((s * 0.24, 0.84, 0.97), (0.07, 0.30, 0.05), "purple")


def hercules():
    top = build("olive", "black", "black", "black", width=0.80, length=1.10, height=0.52)
    dots(top, "black", [(0.30, 0.22), (0.52, -0.30), (0.22, -0.62), (0.40, -1.05)], 0.09, 0.09)
    pieces("Horn")
    tube([(0, 0.72, 0.98), (0, 1.35, 1.52), (0, 2.15, 1.68), (0, 2.85, 1.42)], [0.22, 0.14, 0.11, 0.04], "black")
    tube([(0, 1.30, 0.55), (0, 1.90, 0.62), (0, 2.45, 0.92), (0, 2.62, 1.16)], [0.15, 0.11, 0.08, 0.02], "black")
    tube([(0, 1.85, 1.62), (0, 1.95, 1.34)], [0.08, 0.02], "black")
    tube([(0, 2.10, 0.70), (0, 2.02, 1.00)], [0.07, 0.02], "black")
    pieces("Body")


def atlas():
    top = build("forest", "forest", "black", "ebony", width=0.84, length=1.08, height=0.58, thorax_w=0.74)
    dots(top, "teal", [(0.34, -0.28)], 0.09, 0.45)
    pieces("Horn")
    both([(0.44, 0.80, 0.96), (0.56, 1.45, 1.20), (0.36, 2.10, 1.24), (0.20, 2.30, 1.20)],
         [0.17, 0.11, 0.07, 0.02], "forest")
    tube([(0, 1.30, 0.62), (0, 1.80, 0.76), (0, 1.98, 1.18), (0, 1.90, 1.52)], [0.15, 0.11, 0.07, 0.02], "forest")
    pieces("Body")


def rhino():
    # belly, two wing cases with a gap between them, a shine on each
    blob((0, -0.35, 0.50), (0.68, 1.00, 0.30), "ebony")
    for side in (-1, 1):
        blob((side * 0.035, -0.42, 0.62), (0.76, 1.08, 0.50), "shell", 28, 16,
             keep=lambda v, s=side: v.x * s >= -0.01 and v.z >= -0.35)
        blob((side * 0.36, -0.30, 1.02), (0.11, 0.38, 0.07), "shine", 12, 8)
    blob((0, 0.66, 0.68), (0.66, 0.47, 0.40), "shell")   # thorax
    blob((0, 1.13, 0.57), (0.34, 0.30, 0.25), "ebony")    # head

    # big forked horn, small thorax horn
    pieces("Horn")
    tube([(0, 1.28, 0.62), (0, 1.72, 0.82), (0, 1.92, 1.22), (0, 1.90, 1.62)], [0.17, 0.13, 0.10, 0.09], "horn")
    for side in (-1, 1):
        tube([(0, 1.90, 1.62), (side * 0.24, 1.98, 1.86), (side * 0.33, 1.90, 2.04)], [0.09, 0.065, 0.02], "horn")
    tube([(0, 0.82, 0.98), (0, 1.12, 1.24), (0, 1.36, 1.26)], [0.14, 0.085, 0.02], "horn")
    pieces("Body")

    for side in (-1, 1):
        blob((side * 0.29, 1.27, 0.66), (0.14, 0.14, 0.14), "white", 14, 10)
        blob((side * 0.34, 1.37, 0.69), (0.07, 0.07, 0.07), "black", 10, 8)
        blob((side * 0.36, 1.43, 0.73), (0.022, 0.022, 0.022), "white", 8, 6)
        pieces("Antennae")
        tube([(side * 0.20, 1.34, 0.56), (side * 0.52, 1.60, 0.66), (side * 0.66, 1.68, 0.62)], [0.035, 0.03, 0.07], "ebony", 6)
        for pair, (hip_y, knee, ankle, claw) in enumerate((
            (0.62, (1.05, 0.98), (1.30, 1.28), (1.42, 1.45)),
            (0.12, (1.22, 0.10), (1.52, -0.02), (1.70, -0.06)),
            (-0.55, (1.10, -0.92), (1.30, -1.36), (1.40, -1.60)),
        )):
            pieces("LegsA" if (pair + (side > 0)) % 2 == 0 else "LegsB")
            tube([(side * 0.45, hip_y, 0.45), (side * knee[0], knee[1], 0.55),
                  (side * ankle[0], ankle[1], 0.12), (side * claw[0], claw[1], 0.04)],
                 [0.13, 0.10, 0.07, 0.035], "ebony")
        pieces("Body")


# the eight added later
def firefly():
    top = build("ebony", "red", "black", "black", width=0.56, length=1.10, height=0.40, thorax_w=0.62, spread=0.9)
    dots(top, "yellow", [(0.14, -0.30)], 0.05, 0.50)
    blob((0, -1.40, 0.56), (0.40, 0.34, 0.24), "yellow")
    blob((0, -1.55, 0.58), (0.28, 0.22, 0.18), "lime")


def ground():
    top = build("navy", "navy", "black", "black", width=0.70, length=1.12, height=0.40, thorax_w=0.54, spread=1.12)
    for x in (0.14, 0.34, 0.52):
        dots(top, "purple", [(x, -0.42)], 0.025, 0.72)
    pieces("Horn")
    both([(0.18, 1.35, 0.50), (0.34, 1.66, 0.50), (0.08, 1.82, 0.50)], [0.09, 0.06, 0.02], "ebony")
    pieces("Body")


def leaf():
    top = build("lime", "forest", "forest", "emerald", width=0.82, length=0.98, height=0.66, spread=0.9)
    dots(top, "gold", [(0.30, -0.30)], 0.11, 0.55)
    dots(top, "forest", [(0.46, 0.16), (0.40, -0.92)], 0.11, 0.11)


def blister():
    top = build("black", "black", "red", "black", width=0.52, length=1.24, height=0.42, thorax_w=0.40, head_w=0.42)
    for y in (0.22, -0.42, -1.06):
        dots(top, "yellow", [(0.24, y)], 0.20, 0.14)


def goliath():
    top = build("mahogany", "white", "white", "ebony", width=0.98, length=1.12, height=0.62, thorax_w=0.80,
                head_w=0.36, antenna="fan")
    dots(top, "white", [(0.22, -0.38)], 0.04, 0.80)
    for s in (-1, 1):
        for x in (0.14, 0.40):
            blob((s * x, 0.70, 1.10 - x * 0.35), (0.06, 0.34, 0.05), "black")
    pieces("Horn")
    both([(0.10, 1.40, 0.70), (0.30, 1.78, 0.80)], [0.10, 0.03], "black")
    pieces("Body")


def violin():
    top = build("brown", "ebony", "ebony", "ebony", width=0.40, length=1.20, height=0.26, thorax_w=0.34,
                head_w=0.24, spread=1.05)
    for s in (-1, 1):  # the wide flat rims that give it its name
        blob((s * 0.62, -0.10, 0.62), (0.44, 0.44, 0.07), "brown")
        blob((s * 0.56, -0.92, 0.62), (0.40, 0.50, 0.07), "brown")
    dots(top, "gold", [(0.16, -0.40)], 0.04, 0.50)


def giraffe():
    top = build("red", "black", "black", "black", width=0.68, length=0.92, height=0.58, thorax_w=0.38,
                head_w=0.26, antenna=None)
    pieces("Horn")
    tube([(0, 0.85, 0.72), (0, 1.45, 1.35), (0, 2.05, 1.80), (0, 2.45, 1.70)], [0.16, 0.11, 0.09, 0.14], "black")
    both([(0.08, 2.45, 1.75), (0.45, 2.70, 2.00), (0.56, 2.95, 1.92)], [0.04, 0.035, 0.08], "black")
    pieces("Body")


def scarab():
    top = build("gold", "gold", "gold", "copper", width=0.84, length=1.00, height=0.58, thorax_w=0.82, head_w=0.44)
    dots(top, "teal", [(0.30, -0.22)], 0.07, 0.55)
    dots(top, "yellow", [(0.52, -0.40)], 0.05, 0.40)
    blob((0, 0.66, 1.08), (0.17, 0.17, 0.09), "red")
    pieces("Horn")
    for x in (-0.28, -0.10, 0.10, 0.28):
        tube([(x, 1.36, 0.62), (x * 1.5, 1.62, 0.70)], [0.07, 0.02], "gold")
    pieces("Body")


made = []
labels = []
species = (ladybird, dung, click, chafer, longhorn, weevil, tiger, stag, jewel, atlas, hercules, rhino,
           firefly, ground, leaf, blister, goliath, violin, giraffe, scarab)
for index, make in enumerate(species):
    parts.clear()
    pieces("Body")
    make()
    place = ((index % 5) * 5.2, -(index // 5) * 5.6, 0)
    labels.append((make.__name__, place))
    # sorted out before any join, as joining removes the objects it takes in
    groups = {name: [obj for obj in parts if obj["group"] == name] for name in ("Body", "LegsA", "LegsB", "Antennae", "Horn")}
    for name, members in groups.items():
        if not members:
            continue
        bpy.ops.object.select_all(action="DESELECT")
        for obj in members:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = members[0]
        bpy.ops.object.join()
        piece = bpy.context.view_layer.objects.active
        piece.name = piece.data.name = f"{make.__name__}__{name}"
        triangles = sum(len(p.vertices) - 2 for p in piece.data.polygons)
        assert triangles < 10000, f"{piece.name} is too heavy for a phone"
        piece.location = place
        made.append(piece)
print("PIECES", len(made))

bpy.ops.object.select_all(action="DESELECT")
for obj in made:
    obj.select_set(True)
bpy.ops.export_scene.fbx(filepath=str(OUT / "beetles.fbx"), use_selection=True, path_mode="COPY",
                         embed_textures=True, apply_scale_options="FBX_SCALE_ALL")

# preview: a 4 x 3 sheet seen from above and a little to the front
ink = bpy.data.materials.new("ink")
ink.diffuse_color = (0, 0, 0, 1)
for text, place in labels:
    curve = bpy.data.curves.new(text, "FONT")
    curve.body, curve.align_x, curve.size = text, "CENTER", 0.55
    curve.materials.append(ink)
    label = bpy.data.objects.new(f"label_{text}", curve)
    label.location = (place[0], place[1] - 2.35, 0.1)
    scene.collection.objects.link(label)
center = Vector((10.4, -8.4, 0))
camera = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
camera.data.type = "ORTHO"
camera.data.ortho_scale = 27.5
camera.location = center + Vector((0, 18, 28))
camera.rotation_euler = (center - camera.location).to_track_quat("-Z", "Y").to_euler()
# seen from +Y the sheet would be mirrored, so look from -Y and keep the heads up the picture
camera.location = center + Vector((0, -16, 30))
camera.rotation_euler = (center - camera.location).to_track_quat("-Z", "Y").to_euler()
scene.collection.objects.link(camera)
scene.camera = camera
for direction, power in (((0.3, -0.6, 1.0), 3.0), ((-1.0, 0.4, 0.6), 1.2)):
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy = power
    sun.rotation_euler = Vector(direction).to_track_quat("Z", "Y").to_euler()
    scene.collection.objects.link(sun)
scene.world = bpy.data.worlds.new("sky")
scene.world.use_nodes = True
background = scene.world.node_tree.nodes["Background"]
background.inputs["Color"].default_value = (0.55, 0.70, 0.55, 1)
background.inputs["Strength"].default_value = 0.8
scene.view_settings.view_transform = "Standard"
scene.render.engine = "CYCLES"
scene.cycles.samples = 24
scene.render.resolution_x, scene.render.resolution_y = 1600, 1400
scene.render.filepath = str(OUT / "beetles_preview.png")
bpy.ops.render.render(write_still=True)
