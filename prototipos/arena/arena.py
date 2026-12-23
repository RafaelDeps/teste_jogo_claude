"""Rascunho da arena: chao redondo, muro, arquibancada e arcos. Exporta GLB e renderiza uma previa."""
import math
import os
import sys

import bpy

OUT = sys.argv[sys.argv.index("--") + 1]

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def material(name, rgb):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*rgb, 1)
    bsdf.inputs["Roughness"].default_value = 0.95
    return m


STONE = material("pedra", (0.50, 0.36, 0.22))
FLOOR = material("chao", (0.62, 0.48, 0.32))
DARK = material("pedra_escura", (0.30, 0.20, 0.13))
TEAL = material("tinta_azul", (0.05, 0.42, 0.42))
YELLOW = material("tinta_amarela", (0.85, 0.48, 0.05))
PINK = material("tinta_rosa", (0.80, 0.08, 0.30))


def mesh(name, verts, faces, mat):
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.materials.append(mat)
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    return ob


def ring(name, profile, mat, seg=96):
    """Gira um perfil fechado (raio, altura), em sentido anti-horario, em volta do centro."""
    n = len(profile)
    verts = [
        (r * math.cos(2 * math.pi * s / seg), r * math.sin(2 * math.pi * s / seg), z)
        for s in range(seg)
        for r, z in profile
    ]
    faces = [
        (s * n + i, ((s + 1) % seg) * n + i, ((s + 1) % seg) * n + (i + 1) % n, s * n + (i + 1) % n)
        for s in range(seg)
        for i in range(n)
    ]
    return mesh(name, verts, [f[::-1] for f in faces], mat)


def band(name, r0, r1, z0, z1, mat):
    return ring(name, [(r0, z0), (r1, z0), (r1, z1), (r0, z1)], mat)


def box(name, r, ang, size, z, mat):
    sx, sy, sz = (v / 2 for v in size)
    c, s = math.cos(ang), math.sin(ang)
    verts = []
    for x, y, h in [(-sx, -sy, -sz), (sx, -sy, -sz), (sx, sy, -sz), (-sx, sy, -sz),
                    (-sx, -sy, sz), (sx, -sy, sz), (sx, sy, sz), (-sx, sy, sz)]:
        px = r + x
        verts.append((px * c - y * s, px * s + y * c, z + h))
    faces = [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    return mesh(name, verts, faces, mat)


R = 12.0  # raio de luta, em metros
band("Chao", 0.01, R, -0.5, 0.0, FLOOR)
band("Anel_central", 2.6, 3.0, 0.0, 0.02, TEAL)
band("Anel_meio", 6.2, 6.6, 0.0, 0.02, YELLOW)
band("Anel_borda", 10.0, 10.3, 0.0, 0.02, TEAL)
band("Muro", R, R + 0.6, -0.5, 1.9, STONE)
band("Muro_topo", R - 0.1, R + 0.75, 1.9, 2.15, DARK)

PAINT = [PINK, TEAL, YELLOW]
for i in range(24):
    a = 2 * math.pi * i / 24
    box(f"Pilar_{i}", R, a, (0.6, 0.6, 2.9), 1.0, DARK)
    if i % 2 == 0:
        box(f"Painel_{i}", R - 0.02, a + math.pi / 24, (0.12, 1.9, 1.1), 1.0, PAINT[(i // 2) % 3])

STEPS = 9
for tier in range(STEPS):
    r0 = R + 0.6 + tier * 1.0
    band(f"Degrau_{tier}", r0, r0 + 1.0, -0.5, 1.5 + tier * 0.6, STONE)

# Arcada do topo: pilares com arcos de meia-volta entre eles.
ARCHES = 32
rr = R + 0.6 + STEPS + 0.5
base = 1.5 + (STEPS - 1) * 0.6
step = 2 * math.pi / ARCHES
pillar_half = 0.17 * step
spring, top, depth = base + 2.6, base + 4.6, 0.9
band("Base_arcada", rr - 0.8, rr + 0.8, -0.5, base, STONE)
for i in range(ARCHES):
    a = i * step
    box(f"Coluna_{i}", rr, a, (depth, 2 * rr * pillar_half, spring - base), (spring + base) / 2, STONE)
    pts = 10
    a0, a1 = a + pillar_half, a + step - pillar_half
    half = (a1 - a0) * rr / 2
    verts, faces = [], []
    samples = [(a - pillar_half, spring)] + [
        (a0 + (a1 - a0) * k / pts, spring + math.sqrt(max(0, 1 - (2 * k / pts - 1) ** 2)) * min(half, 1.6))
        for k in range(pts + 1)
    ]
    for ang, z in samples:
        for r in (rr - depth / 2, rr + depth / 2):
            verts += [(r * math.cos(ang), r * math.sin(ang), z), (r * math.cos(ang), r * math.sin(ang), top)]
    for k in range(len(samples) - 1):
        p, q = 4 * k, 4 * (k + 1)
        faces += [(p, p + 1, q + 1, q), (p + 2, q + 2, q + 3, p + 3), (p, q, q + 2, p + 2), (p + 1, p + 3, q + 3, q + 1)]
    ob = mesh(f"Arco_{i}", verts, faces, STONE)
band("Cornija", rr - 0.65, rr + 0.65, top, top + 0.35, DARK)

# Normais para fora em tudo.
import bmesh
for ob in scene.objects:
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(ob.data)
    bm.free()

tris = sum(len(p.vertices) - 2 for o in scene.objects for p in o.data.polygons)
print(f"ARENA objetos={len(scene.objects)} triangulos={tris}")
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "arena.glb"), export_format="GLB")
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "arena.blend"))
