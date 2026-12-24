"""Ferramentas dos mapas. O mesmo comando faz o bloco das regras e o desenho dele, para ninguem bater no que nao se ve.

As medidas sao as do jogo: x para a direita, y para cima, z para tras. Cada mapa e um script que cria um `Mapa`, poe as
pecas e chama `grava`, que escreve <nome>.glb e <nome>_tintas.tres ao lado e dados/mapas/<nome>.tres.
Uso: blender -b --factory-startup -P arte/modelos/mapas/<nome>.py"""
import math, os, random
import bpy

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
TAU = math.tau


def gira(p, a):
    """Em volta da vertical, como Vector3.rotated(UP, a) do jogo."""
    c, s = math.cos(a), math.sin(a)
    return (p[0] * c + p[2] * s, p[1], -p[0] * s + p[2] * c)


def soma(a, b): return tuple(x + y for x, y in zip(a, b))
def menos(a, b): return tuple(x - y for x, y in zip(a, b))
def vezes(a, k): return tuple(x * k for x in a)
def tamanho(a): return math.sqrt(sum(x * x for x in a))
def unit(a): t = tamanho(a) or 1; return vezes(a, 1 / t)
def cruz(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


class Mapa:
    def __init__(s, nome, titulo, limite, lugares, tem_chao=True, queda=-7.0, dano=60.0, alto=12.0, semente=7):
        s.nome, s.titulo, s.limite, s.lugares, s.tem_chao, s.queda, s.dano, s.alto = nome, titulo, limite, lugares, tem_chao, queda, dano, alto
        s.blocos, s.tintas, s.malhas = [], {}, {}
        s.luzes, s.clima = [], ""
        s.ceu, s.sol, s.ar = {}, {}, {}
        s.no = "fixo"          # em qual objeto as pecas entram
        s.onde = (0, 0, 0)     # deslocamento e giro das pecas seguintes
        s.giro = 0.0
        s.leve = False
        s.marca = (0, 0)       # UV das pecas sem figura; o desenho que anda ou roda usa para saber de onde parte
        random.seed(semente)
        bpy.ops.wm.read_factory_settings(use_empty=True)

    # ---- tintas -------------------------------------------------------
    def tinta(s, nome, cor, cor2=None, padrao=0, **mais):
        s.tintas[nome] = dict(cor=cor, cor2=cor2 or vezes(cor, .7), padrao=padrao, **mais)

    def arte(s, nome, **mais):
        s.tintas[nome] = dict(cor=(1, 1, 1), cor2=(1, 1, 1), padrao=0, arte=nome, **mais)

    # ---- desenho ------------------------------------------------------
    def lados(s, n, r, p=None):
        """Mapa `leve`: peca fina de poucos lados, que na distancia da luta e o mesmo risco. Fora da arena, menos ainda."""
        if not s.leve: return n
        if p and r <= .24:
            p = soma(gira(p, s.giro), s.onde)
            if s.no == "fixo" and max(abs(p[0]) - s.limite[0], abs(p[2]) - s.limite[1]) > 2: return 3
        return min(n, 3 if r <= .035 else 4 if r <= .1 else 6 if r <= .2 else 8 if r <= .4 else n)

    def poe(s, mat, vs, fs, uvs=None):
        assert mat in s.tintas, "tinta sem nome: " + mat
        v, f, u = s.malhas.setdefault((s.no, mat), ([], [], []))
        n = len(v)
        v += [soma(gira(p, s.giro), s.onde) for p in vs]
        f += [tuple(i + n for i in x) for x in fs]
        u += uvs or [s.marca] * len(vs)

    def caixa(s, mat, c, t, giro=0.0, topo=None, tomba=0.0, rampa=0.0):
        """`c` e o meio da base; `topo` encolhe o tampo (x, z); `tomba` inclina para o lado x."""
        x, y, z = t[0] / 2, t[1], t[2] / 2
        kx, kz = topo or (1, 1)
        vs = [(-x, 0, -z), (x, 0, -z), (x, 0, z), (-x, 0, z), (-x * kx, y, -z * kz), (x * kx, y + rampa, -z * kz), (x * kx, y + rampa, z * kz), (-x * kx, y, z * kz)]
        if tomba:
            ca, sa = math.cos(tomba), math.sin(tomba)
            vs = [(p[0] * ca + p[1] * sa, -p[0] * sa + p[1] * ca, p[2]) for p in vs]
        vs = [soma(gira(p, giro), c) for p in vs]
        s.poe(mat, vs, [(0, 1, 2, 3), (7, 6, 5, 4), (4, 5, 1, 0), (5, 6, 2, 1), (6, 7, 3, 2), (7, 4, 0, 3)])

    def cilindro(s, mat, c, r, h, lados=16, r2=None, tampa=True, giro=0.0):
        r2 = r if r2 is None else r2; lados = s.lados(lados, max(r, r2))
        vs = [(c[0] + math.cos(a) * r, c[1], c[2] + math.sin(a) * r) for a in (giro + TAU * i / lados for i in range(lados))]
        vs += [(c[0] + math.cos(a) * r2, c[1] + h, c[2] + math.sin(a) * r2) for a in (giro + TAU * i / lados for i in range(lados))]
        n = lados
        fs = [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)]
        if tampa:
            fs += [tuple(range(n)), tuple(reversed(range(n, 2 * n)))]
        s.poe(mat, vs, fs)

    def tubo(s, mat, pontos, r, lados=6, fecha=False):
        """Cano que passa pelos pontos."""
        vs, n, lados = [], len(pontos), s.lados(lados, r, pontos[0])
        for i, p in enumerate(pontos):
            a = pontos[i - 1] if i or fecha else p
            b = pontos[(i + 1) % n] if i < n - 1 or fecha else p
            d = unit(menos(b, a)); l = unit(cruz(d, (0, 1, 0) if abs(d[1]) < .95 else (1, 0, 0))); k = cruz(l, d)
            vs += [soma(p, soma(vezes(l, math.cos(t) * r), vezes(k, math.sin(t) * r))) for t in (TAU * j / lados for j in range(lados))]
        fs = []
        for i in range(n if fecha else n - 1):
            a, b = i * lados, (i + 1) % n * lados
            fs += [(a + j, a + (j + 1) % lados, b + (j + 1) % lados, b + j) for j in range(lados)]
        if not fecha and not (s.leve and r <= .1):      # ponta de fio nao se ve
            fs += [tuple(reversed(range(lados))), tuple(range((n - 1) * lados, n * lados))]
        s.poe(mat, vs, fs)

    def rolo(s, mat, pontos, raios, lados=8):
        """Cano de grossura que muda. Cada raio e um numero, ou (de lado, de alto) para achatar."""
        vs, n = [], len(pontos); lados = s.lados(lados, max(max(r) if isinstance(r, tuple) else r for r in raios) * .8, pontos[-1])
        for i, p in enumerate(pontos):
            d = unit(menos(pontos[min(i + 1, n - 1)], pontos[max(i - 1, 0)])); l = unit(cruz(d, (0, 1, 0) if abs(d[1]) < .95 else (0, 0, 1))); k = cruz(l, d)
            a, b = raios[i] if isinstance(raios[i], tuple) else (raios[i],) * 2
            vs += [soma(p, soma(vezes(l, math.cos(t) * a), vezes(k, math.sin(t) * b))) for t in (TAU * j / lados for j in range(lados))]
        fs = [(i * lados + j, i * lados + (j + 1) % lados, (i + 1) * lados + (j + 1) % lados, (i + 1) * lados + j) for i in range(n - 1) for j in range(lados)]
        s.poe(mat, vs, fs + [tuple(reversed(range(lados))), tuple(range((n - 1) * lados, n * lados))])

    def prisma(s, mat, contorno, fundo, c, giro=0.0):
        """Desenho de pontos (x, y), em sentido anti-horario visto de frente (+z), com grossura `fundo`."""
        n = len(contorno)
        vs = [soma(gira((x, y, fundo / 2), giro), c) for x, y in contorno] + [soma(gira((x, y, -fundo / 2), giro), c) for x, y in contorno]
        s.poe(mat, vs, [tuple(range(n)), tuple(reversed(range(n, 2 * n)))] + [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)])

    def quadro(s, mat, c, larg, alt, giro=0.0, deita=0.0):
        """Placa com figura, de frente para +z antes do giro. `c` e o meio dela."""
        x, y = larg / 2, alt / 2
        ps = [(-x, -y, 0), (x, -y, 0), (x, y, 0), (-x, y, 0)]
        ps = [(p[0], p[1] * math.cos(deita), -p[1] * math.sin(deita)) for p in ps]
        s.poe(mat, [soma(gira(p, giro), c) for p in ps], [(0, 1, 2, 3)], [(0, 0), (1, 0), (1, 1), (0, 1)])

    def texto(s, mat, frase, c, alt, giro=0.0, fundo=.12, em_pe=False, fonte="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        """Letras de frente para +z antes do giro, com o meio em `c`. `em_pe`, uma embaixo da outra."""
        linhas = "\n".join(frase) if em_pe else frase
        k = bpy.data.curves.new("t", "FONT"); k.body = linhas; k.font = bpy.data.fonts.load(fonte, check_existing=True)
        k.align_x, k.align_y, k.space_line, k.resolution_u, k.extrude = "CENTER", "CENTER", .82, 1 if s.leve and alt < 1.3 else 2, fundo / 2 / alt
        o = bpy.data.objects.new("t", k); bpy.context.collection.objects.link(o); bpy.context.view_layer.update()
        m = bpy.data.meshes.new_from_object(o)
        s.poe(mat, [soma(gira(vezes(v.co, alt), giro), c) for v in m.vertices], [tuple(p.vertices) for p in m.polygons])
        bpy.data.objects.remove(o)

    def anel(s, mat, c, r, grosso, giro=0.0, lados=28, de=0.0, ate=TAU, rx=None):
        """Tubo de neon em volta de `c`, no plano de frente para +z."""
        inteiro = abs(ate - de - TAU) < .001
        n = lados if inteiro else lados + 1
        s.tubo(mat, [soma(gira((math.cos(a) * (rx or r), math.sin(a) * r, 0), giro), c) for a in (de + (ate - de) * i / lados for i in range(n))], grosso, 5, inteiro)

    def luz(s, c, cor, energia, alcance):
        s.luzes.append((c, cor, energia, alcance))

    # ---- regras -------------------------------------------------------
    def bloco(s, c, t, giro=0.0, redondo=False, rampa=0.0, **mais):
        c = soma(gira(c, s.giro), s.onde)
        s.blocos.append(dict(centro=c, tamanho=t, giro=giro + s.giro, redondo=redondo, rampa=rampa, **mais))
        return len(s.blocos) - 1

    def solido(s, mat, c, t, giro=0.0, rampa=0.0, lados=20):
        """Bloco das regras com o desenho igual."""
        s.caixa(mat, c, t, giro, rampa=rampa)
        return s.bloco(c, t, giro, rampa=rampa)

    def tambor(s, mat, c, d, h, lados=20):
        s.cilindro(mat, c, d / 2, h, lados)
        return s.bloco(c, (d, h, d), redondo=True)

    def cerca(s, desenha, alto=2.6):
        """Volta inteira do lugar. A borda ja e parede; o bloco faz a camera parar antes dela. `desenha(meio, comprimento, giro)`."""
        x, z = s.limite
        for c, comp, g in (((0, 0, -z), 2 * x, 0), ((0, 0, z), 2 * x, math.pi), ((-x, 0, 0), 2 * z, TAU / 4), ((x, 0, 0), 2 * z, -TAU / 4)):
            fora = gira((0, 0, -.25), g)
            s.bloco(soma(c, fora), (comp + 1, alto, .5), g); desenha(c, comp, g)

    # ---- saida --------------------------------------------------------
    def _cena(s, pasta, num, v3, cor):
        val = lambda x: ("Vector3(%s)" % ", ".join(num(i) for i in x[1]) if x[0] == "v" else cor(x)) if isinstance(x, tuple) else num(x) if isinstance(x, float) else str(x)
        t = '[gd_scene format=3]\n\n'
        for i, (tipo, onde) in enumerate([("Script", "jogo/visao/mapa_visao.gd"), ("PackedScene", "arte/modelos/mapas/%s.glb" % s.nome), ("Resource", "arte/modelos/mapas/%s_tintas.tres" % s.nome),
                ("Shader", "jogo/visao/shaders/ceu_mapa.gdshader"), ("Shader", "jogo/visao/shaders/contorno.gdshader"), ("Script", "jogo/visao/clima.gd")]):
            t += '[ext_resource type="%s" path="res://%s" id="%d"]\n' % (tipo, onde, i + 1)
        t += '\n[sub_resource type="ShaderMaterial" id="ceu"]\nshader = ExtResource("4")\n' + "".join("shader_parameter/%s = %s\n" % (k, val(x)) for k, x in s.ceu.items())
        t += '\n[sub_resource type="Sky" id="sky"]\nsky_material = SubResource("ceu")\nprocess_mode = 2\n'
        ar = dict(background_mode=2, sky='SubResource("sky")', ambient_light_source=2, reflected_light_source=1); ar.update(s.ar)
        t += '\n[sub_resource type="Environment" id="ambiente"]\n' + "".join("%s = %s\n" % (k, val(x)) for k, x in ar.items())
        t += '\n[sub_resource type="ShaderMaterial" id="traco"]\nrender_priority = -10\nshader = ExtResource("5")\n\n[sub_resource type="QuadMesh" id="quadro"]\n'
        t += '\n[node name="Mapa" type="Node3D"]\nscript = ExtResource("1")\ntintas = ExtResource("3")\n\n[node name="Modelo" parent="." instance=ExtResource("2")]\n'
        t += '\n[node name="Ambiente" type="WorldEnvironment" parent="."]\nenvironment = SubResource("ambiente")\n'
        sol = dict(light_energy=1.0, shadow_enabled="true", shadow_blur=.5, directional_shadow_max_distance=60.0); rumo = s.sol.get("rumo", (-46, 55, 0)); sol.update({k: x for k, x in s.sol.items() if k != "rumo"})
        t += '\n[node name="Sol" type="DirectionalLight3D" parent="."]\nrotation_degrees = %s\n' % v3(rumo) + "".join("%s = %s\n" % (k, val(x)) for k, x in sol.items())
        t += '\n[node name="Contorno" type="MeshInstance3D" parent="."]\nmaterial_override = SubResource("traco")\ncast_shadow = 0\nextra_cull_margin = 16384.0\nmesh = SubResource("quadro")\n'
        for i, (c, k, e, a) in enumerate(s.luzes):
            t += '\n[node name="Luz%d" type="OmniLight3D" parent="."]\nposition = %s\nlight_color = %s\nlight_energy = %s\nomni_range = %s\nomni_attenuation = 1.2\n' % (i, v3(c), cor(k), num(e), num(a))
        if s.clima:
            t += '\n[node name="Clima" type="Node3D" parent="."]\nscript = ExtResource("6")\ntipo = "%s"\n' % s.clima
        with open(os.path.join(RAIZ, "jogo", "visao", "mapas", s.nome + ".tscn"), "w") as a: a.write(t)

    def limpa(s):
        """Tira a face que nenhum lugar da arena ve: fundo de caixa no chao, tampa enterrada, costas do que fica na borda. Fica o que o
        sol ilumina perto da luta, senao a sombra fura. O que se mexe nao e tocado."""
        from mathutils import Vector
        from mathutils.bvhtree import BVHTree
        parada = lambda no, t: no == "fixo" and not any(k in t for k in ("anda", "roda_ritmo", "em_pe", "feito", "arte"))
        vs, fs = [], []
        for (no, mat), (v, f, u) in s.malhas.items():
            if parada(no, s.tintas[mat]):
                fs += [tuple(i + len(vs) for i in x) for x in f]; vs += v
        arvore = BVHTree.FromPolygons(vs, fs); sorte = random.Random(3); x, z = s.limite
        olhos = [Vector((x * (-1 + (i + sorte.random()) / 4.5), y + sorte.uniform(-.3, .3), z * (-1 + (j + sorte.random()) / 4)))
                 for y in ([-3.0] if not s.tem_chao else []) + [.5, 1.8, 3.5, 6.0, 10.0, s.alto + 2] for i in range(9) for j in range(8)]
        sorte.shuffle(olhos)
        def livre(k, d, longe):
            # O jogo nao desenha as costas de uma face (e os canos sao desenhados pelo lado de dentro): so tapa quem esta virado para o olho.
            while longe > .01:
                onde, n, _, dist = arvore.ray_cast(k, d, longe)
                if onde is None: return True
                if n.dot(d) > 1e-5: return False
                k = onde + d * .002; longe -= dist + .002
            return True
        a, b = (math.radians(g) for g in s.sol.get("rumo", (-46, 55, 0))[:2])
        sol = -Vector(gira((0, math.sin(a), -math.cos(a)), b)); antes = depois = 0
        for (no, mat), (v, f, u) in s.malhas.items():
            antes += sum(len(q) - 2 for q in f)
            if parada(no, s.tintas[mat]):
                sombra = not s.tintas[mat].get("sem_sombra"); fica = []
                for q in f:
                    ps = [Vector(v[i]) for i in q]; c = sum(ps, Vector()) / len(ps); n = Vector()
                    for i in range(len(ps)): n += (ps[i] - c).cross(ps[(i + 1) % len(ps)] - c)
                    if n.length < 1e-9: continue
                    n.normalize(); lado = max((k - c).length for k in ps); m = min(6, 1 + int(lado / .8))
                    pontos = [c + n * .004] + [c + (k - c) * (.94 * (i + 1) / m) + n * .004 for k in ps for i in range(m)]
                    if sombra and n.dot(sol) > 0 and abs(c.x) < x + 14 and abs(c.z) < z + 14 and any(livre(k, sol, 80) for k in pontos):
                        fica.append(q); continue
                    for o in olhos:
                        if n.dot(o - c) > -lado * .02 and any(livre(k, (o - k).normalized(), (o - k).length) for k in pontos):
                            fica.append(q); break
                usados = sorted({i for q in fica for i in q}); novo = {i: k for k, i in enumerate(usados)}
                s.malhas[(no, mat)] = ([v[i] for i in usados], [tuple(novo[i] for i in q) for q in fica], [u[i] for i in usados])
            depois += sum(len(q) - 2 for q in s.malhas[(no, mat)][1])
        s.malhas = {k: x for k, x in s.malhas.items() if x[1]}
        print("LIMPA", s.nome, "de", antes, "ficou", depois)

    def grava(s, cena=None, limpa=False):
        if limpa: s.limpa()
        faces = 0
        for (no, mat), (v, f, u) in s.malhas.items():
            m = bpy.data.meshes.new(no + "__" + mat)
            m.from_pydata([(p[0], -p[2], p[1]) for p in v], [], f)
            camada = m.uv_layers.new(name="UV")
            for l in m.loops: camada.data[l.index].uv = u[l.vertex_index]
            b = bpy.data.materials.get(mat) or bpy.data.materials.new(mat)
            m.materials.append(b); m.validate(); faces += sum(len(p.vertices) - 2 for p in m.polygons)
            bpy.context.collection.objects.link(bpy.data.objects.new(no + "__" + mat, m))
        pasta = os.path.dirname(os.path.abspath(__file__))
        bpy.ops.export_scene.gltf(filepath=os.path.join(pasta, s.nome + ".glb"), export_format="GLB", export_yup=True, export_apply=True, export_animations=False)
        num = lambda x: repr(round(float(x), 4))
        v3 = lambda p: "Vector3(%s)" % ", ".join(num(x) for x in p)
        cor = lambda c: "Color(%s, 1)" % ", ".join(num(x) for x in c)
        with open(os.path.join(pasta, s.nome + "_tintas.tres"), "w") as a:
            a.write('[gd_resource type="Resource" script_class="TintasMapa" format=3]\n\n[ext_resource type="Script" path="res://jogo/visao/tintas_mapa.gd" id="1"]\n\n[resource]\nscript = ExtResource("1")\ntintas = {\n')
            for n, t in s.tintas.items():
                itens = ['"%s": %s' % (k, (v3(x[1]) if x[0] == "v" else cor(x)) if isinstance(x, tuple) else ('"%s"' % x if isinstance(x, str) else num(x) if isinstance(x, float) else str(x).lower())) for k, x in t.items()]
                a.write('"%s": {%s},\n' % (n, ", ".join(itens)))
            a.write("}\n")
        s._cena(pasta, num, v3, cor)
        with open(os.path.join(RAIZ, "dados", "mapas", s.nome + ".tres"), "w") as a:
            a.write('[gd_resource type="Resource" script_class="DadosMapa" format=3]\n\n[ext_resource type="Script" path="res://jogo/regras/dados/dados_mapa.gd" id="1"]\n[ext_resource type="Script" path="res://jogo/regras/dados/bloco_mapa.gd" id="2"]\n\n')
            for i, b in enumerate(s.blocos):
                a.write('[sub_resource type="Resource" id="b%d"]\nscript = ExtResource("2")\ncentro = %s\ntamanho = %s\n' % (i, v3(b["centro"]), v3(b["tamanho"])))
                for k in ("giro", "rampa", "gira"):
                    if b.get(k): a.write("%s = %s\n" % (k, num(b[k])))
                if b.get("redondo"): a.write("redondo = true\n")
                if "pivo" in b: a.write("orbita = true\npivo = %s\n" % v3(b["pivo"]))
                if "balanca" in b: a.write("balanca = %s\nperiodo = %d\n" % (v3(b["balanca"]), b["periodo"]))
                a.write("\n")
            a.write('[resource]\nscript = ExtResource("1")\nnome = "%s"\ncena = "%s"\nblocos = Array[ExtResource("2")]([%s])\ntem_chao = %s\nlimite = Vector2(%s, %s)\naltura_maxima = %s\nqueda_altura = %s\nqueda_dano = %s\nlugares = PackedVector3Array(%s)\n' % (
                s.titulo, cena or "res://jogo/visao/mapas/%s.tscn" % s.nome, ", ".join('SubResource("b%d")' % i for i in range(len(s.blocos))), str(s.tem_chao).lower(),
                num(s.limite[0]), num(s.limite[1]), num(s.alto), num(s.queda), num(s.dano), ", ".join(num(x) for p in s.lugares for x in p)))
        print("MAPA", s.nome, "blocos", len(s.blocos), "triangulos", faces, "malhas", len(s.malhas))
