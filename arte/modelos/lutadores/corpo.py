"""Pecas para montar lutadores. Medidas em metros, no sistema do jogo: Y para cima, frente em -Z e
a direita do lutador em +X. Cada parte e uma malha com origem na junta; a cor vai nos vertices e o
alfa guarda o brilho proprio (1 = nada, 0 = aceso)."""
import math
import os
import sys

import bmesh
import bpy
from mathutils import Euler, Quaternion, Vector

VOLTA, FATIAS = 20, 12
PARTES = []


def comecar():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    PARTES.clear()


def linear(cor):
    """'#rrggbb' para RGB linear."""
    cor = cor.lstrip("#")
    c = [int(cor[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c]


class Parte:
    def __init__(self, nome):
        self.nome = nome
        self.verts, self.faces, self.cores = [], [], []
        PARTES.append(self)

    def _juntar(self, verts, faces, cor, brilho):
        base = len(self.verts)
        self.verts += [Vector(v) for v in verts]
        self.faces += [tuple(i + base for i in f) for f in faces]
        self.cores += [(*linear(cor), 1.0 - brilho)] * len(verts)
        return self

    def bloco(self, centro, tam, cor, canto=0.45, giro=(0, 0, 0), brilho=0.0, afina=0.0):
        """Superelipsoide: canto 1 e bola, 0.2 e caixa de quina arredondada. `afina` estreita o topo."""
        def p(v):
            return math.copysign(abs(v) ** canto, v)
        # Peca pequena nao precisa de tanto detalhe.
        voltas, fatias = (VOLTA, FATIAS) if max(tam) > 0.09 else (10, 6)
        g = Euler([math.radians(a) for a in giro], "YXZ")
        verts = [Vector((0, -tam[1] / 2, 0))]
        for i in range(1, fatias):
            lat = -math.pi / 2 + math.pi * i / fatias
            for j in range(voltas):
                lon = math.tau * j / voltas
                y = p(math.sin(lat))
                k = 1.0 - afina * (y + 1) / 2
                verts.append(Vector((tam[0] / 2 * p(math.cos(lat)) * p(math.cos(lon)) * k, tam[1] / 2 * y,
                                     tam[2] / 2 * p(math.cos(lat)) * p(math.sin(lon)) * k)))
        verts.append(Vector((0, tam[1] / 2, 0)))
        for v in verts:
            v.rotate(g)
            v += Vector(centro)
        return self._juntar(verts, _grade(fatias - 1, voltas), cor, brilho)

    def bola(self, centro, raio, cor, brilho=0.0):
        r = raio if isinstance(raio, tuple) else (raio,) * 3
        return self.bloco(centro, tuple(2 * v for v in r), cor, 1.0, brilho=brilho)

    def tubo(self, a, b, ra, rb, cor, brilho=0.0, meias=4):
        """Capsula de raio variavel entre dois pontos."""
        a, b = Vector(a), Vector(b)
        eixo = b - a
        q = Vector((0, 1, 0)).rotation_difference(eixo.normalized())
        perfil = [(ra * math.cos(t), -ra * math.sin(t)) for t in [math.pi / 2 * (1 - i / meias) for i in range(1, meias + 1)]]
        perfil += [(rb * math.cos(t), eixo.length + rb * math.sin(t)) for t in [math.pi / 2 * i / meias for i in range(meias)]]
        return self._torno(a, q, -ra, perfil, eixo.length + rb, cor, brilho)

    def torno(self, centro, perfil, cor, eixo=(0, 1, 0), brilho=0.0):
        """Gira um perfil [(raio, altura)] em volta do eixo."""
        q = Vector((0, 1, 0)).rotation_difference(Vector(eixo).normalized())
        return self._torno(Vector(centro), q, perfil[0][1], perfil, perfil[-1][1], cor, brilho)

    def ponta(self, base, topo, raio, cor, brilho=0.0, curva=0.0):
        """Espinho ou mecha: grosso embaixo, fino em cima, com curva opcional para baixo."""
        base, topo = Vector(base), Vector(topo)
        meio = (base + topo) / 2 + Vector((0, curva, 0))
        verts, passos = [base], 6
        for i in range(passos):
            t = i / passos
            c = base.lerp(meio, t).lerp(meio.lerp(topo, t), t)
            rumo = (meio - base).lerp(topo - meio, t).normalized()
            q = Vector((0, 1, 0)).rotation_difference(rumo)
            r = raio * (1 - t) ** 0.75
            for j in range(VOLTA):
                v = Vector((r * math.cos(math.tau * j / VOLTA), 0, r * math.sin(math.tau * j / VOLTA)))
                v.rotate(q)
                verts.append(c + v)
        verts.append(topo)
        return self._juntar(verts, _grade(passos), cor, brilho)

    def cristal(self, base, topo, raio, cor, lados=5, giro=0.0, brilho=0.0):
        """Lasca facetada: prisma que alarga um pouco e termina em bico torto."""
        base, topo = Vector(base), Vector(topo)
        eixo = topo - base
        q = Vector((0, 1, 0)).rotation_difference(eixo.normalized())
        verts = []
        for t, r in ((0.0, 0.9), (0.62, 1.0), (0.86, 0.62)):
            for j in range(lados):
                a = giro + math.tau * j / lados
                v = Vector((raio * r * math.cos(a), eixo.length * t, raio * r * math.sin(a)))
                v.rotate(q)
                verts.append(base + v)
        n = lados
        faces = [tuple(range(n))]
        faces += [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(2) for j in range(n)]
        faces += [(2 * n + j, 2 * n + (j + 1) % n, 3 * n) for j in range(n)]
        return self._juntar(verts + [topo], faces, cor, brilho)

    def placa(self, pontos, fundo, cor, brilho=0.0, z=0.0):
        """Desenho chapado de frente, com espessura: pontos (x, y) em volta."""
        n = len(pontos)
        verts = [(x, y, z - fundo / 2) for x, y in pontos] + [(x, y, z + fundo / 2) for x, y in pontos]
        faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))]
        faces += [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)]
        return self._juntar(verts, faces, cor, brilho)

    def _torno(self, onde, q, y0, perfil, y1, cor, brilho):
        verts = [Vector((0, y0, 0))]
        for r, y in perfil:
            verts += [Vector((r * math.cos(math.tau * j / VOLTA), y, r * math.sin(math.tau * j / VOLTA))) for j in range(VOLTA)]
        verts.append(Vector((0, y1, 0)))
        for v in verts:
            v.rotate(q)
            v += onde
        return self._juntar(verts, _grade(len(perfil)), cor, brilho)


def _grade(aneis, voltas=VOLTA):
    """Faces de um solido feito de aneis entre dois polos."""
    fim = aneis * voltas + 1
    faces = []
    for j in range(voltas):
        k = (j + 1) % voltas
        faces.append((0, 1 + j, 1 + k))
        faces.append((fim, fim - voltas + k, fim - voltas + j))
        for i in range(aneis - 1):
            a, b = 1 + i * voltas, 1 + (i + 1) * voltas
            faces.append((a + j, b + j, b + k, a + k))
    return faces


def espelhar(parte, nome):
    """Copia uma parte para o outro lado do corpo."""
    nova = Parte(nome)
    nova.verts = [Vector((-v.x, v.y, v.z)) for v in parte.verts]
    nova.faces = [tuple(reversed(f)) for f in parte.faces]
    nova.cores = list(parte.cores)
    return nova


def salvar(nome):
    """Grava <nome>.glb na pasta passada depois de `--`."""
    pasta = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
    mat = bpy.data.materials.new("corpo")
    for p in PARTES:
        me = bpy.data.meshes.new(p.nome)
        me.from_pydata([(v.x, -v.z, v.y) for v in p.verts], [], p.faces)
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me)
        bm.free()
        cor = me.color_attributes.new("Color", "FLOAT_COLOR", "POINT")
        for i, c in enumerate(p.cores):
            cor.data[i].color = c
        me.color_attributes.active_color = cor
        me.shade_smooth()
        me.set_sharp_from_angle(angle=math.radians(55))
        me.materials.append(mat)
        bpy.context.scene.collection.objects.link(bpy.data.objects.new(p.nome, me))
    bpy.ops.export_scene.gltf(filepath=os.path.join(pasta, nome + ".glb"), export_format="GLB",
                              export_vertex_color="ACTIVE", export_all_vertex_colors=False)
    print(nome, sum(len(p.verts) for p in PARTES), "vertices em", len(PARTES), "partes")
