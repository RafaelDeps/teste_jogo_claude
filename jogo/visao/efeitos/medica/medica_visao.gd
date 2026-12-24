class_name MedicaVisao
extends KitVisao
## O que sai dela: seringa e frasco na mao, cruzes de quem foi curado, o corpo aceso de adrenalina e a overdose.

const REMEDIO := Color(0.1, 0.8, 0.5)
const CLARO := Color(0.7, 1.0, 0.86)
const FUNDO := Color(0.03, 0.3, 0.2)
const ROSA := Color(1.0, 0.35, 0.6)
const CRUZES := 14
const SOBE := 0.75
const RISCOS := 4
## Quanto o gas demora para chegar na beirada, em segundos.
const GAS := 0.45


class Dela:
	extends RefCounted
	var pecas := {}
	var aviso := AvisoChao.new()
	var acesa := 0.0


class Cruz:
	extends RefCounted
	var no: MeshInstance3D
	var resta := 0.0
	var quem := 0
	var fora := Vector3.ZERO


var _delas: Array[Dela] = []
var _cruzes: Array[Cruz] = []
var _riscos: Array[CorteLuz] = []
var _vez := 0


func na_mao(quem: int, peca: String) -> MeshInstance3D:
	return _delas[quem].pecas[peca]


func aviso(quem: int) -> AvisoChao:
	return _delas[quem].aviso


## Cruzes a vista.
func cruzes() -> int:
	return _cruzes.filter(func(c: Cruz) -> bool: return c.no.visible).size()


func montar(em: EfeitosPoder) -> void:
	super(em)
	for i in LUGARES:
		var d := Dela.new()
		for nome: String in ["seringa", "frasco"]:
			d.pecas[nome] = Objetos.peca("medica", nome)
		for no: Node3D in d.pecas.values() + [d.aviso]:
			no.top_level = true
			no.hide()
			em.add_child(no)
		_delas.append(d)
	var forma := _forma_cruz()
	for i in CRUZES:
		var c := Cruz.new()
		c.no = MeshInstance3D.new()
		c.no.mesh = forma
		c.no.material_override = _luz()
		c.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.no.top_level = true
		c.no.hide()
		em.add_child(c.no)
		_cruzes.append(c)
	for i in RISCOS:
		_riscos.append(CorteLuz.new())
		em.add_child(_riscos[i])


func limpar() -> void:
	for d in _delas:
		for no: Node3D in d.pecas.values() + [d.aviso]:
			no.hide()
		d.acesa = 0.0
	for c in _cruzes:
		c.no.hide()
		c.resta = 0.0
	for r in _riscos:
		r.hide()


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.CUROU:
			_curar(e.em, clampi(roundi(e.forca / 30.0), 1, 4))
		Evento.Tipo.EFEITO_NASCEU:
			if e.nome == &"injetou":
				var ate := e.posicao + Vector3.UP
				casa.bonecos[e.em].brilhar(1.0)
				b.estourar(24, ate, Vector3.UP * 0.5, 1.2, 7.0, Color.WHITE, ROSA, 0.13, 0.45)
				if e.em != e.quem:
					_riscar(luta.lutadores[e.quem].posicao + Vector3.UP, ate, ROSA)
			elif e.nome == &"gas":
				_soltar_gas(e)
			elif e.nome == &"estourou":
				b.estourar(34, e.posicao, Vector3.UP * 0.4, 1.3, 13.0, CLARO, REMEDIO, 0.36, 0.5, 3.0)
				b.estourar(20, e.posicao, Vector3.UP * 0.7, 1.2, 9.0, ROSA, FUNDO, 0.2, 0.7, 9.0)
				_riscar(e.posicao, luta.lutadores[e.quem].posicao + Vector3.UP, CLARO)
		Evento.Tipo.ACERTO:
			if e.em >= 0 and KitMedica.diagnostico(luta.lutadores[e.quem], luta.lutadores[e.em], luta.lutadores[e.quem].golpe_atual) > 1.0:
				b.estourar(12, e.posicao, luta.lutadores[e.quem].direcao * 0.4, 1.0, 9.0, Color.WHITE, REMEDIO, 0.14, 0.32)


func acompanhar(l: Lutador, luta: Luta, tempo: float, delta: float) -> void:
	if l.indice == 0:
		for r in _riscos:
			r.passar(delta)
		_subir(delta)
	var d := _delas[l.indice]
	var boneco := casa.bonecos[l.indice]
	_avisar(l, d)
	_segurar(l, d, boneco)
	_acender(l, d, boneco, tempo, delta)
	var g := l.golpe_atual
	if g != null and g.nome == &"overdose" and l.passos_no_estado > g.preparo:
		_ferver(l, luta, delta)
	if boneco.kit == "medica" and boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		casa.baforadas.estourar(30, l.posicao + Vector3.UP * 0.2, Vector3.UP * 0.3, 1.4, 6.0, CLARO, REMEDIO, 0.34, 0.7, -0.5)
	elif boneco.kit == "medica" and boneco.passou(Cenas.ENTRADA, 1.15):
		casa.baforadas.estourar(8, boneco.mao(true) + Vector3.UP * 0.35, Vector3.UP * 0.8, 0.5, 3.0, Color.WHITE, REMEDIO, 0.05, 0.4, 9.0)


## O alcance do gas, enquanto ela prepara.
func _avisar(l: Lutador, d: Dela) -> void:
	var g := l.golpe_atual as DadosPoder
	if g == null or g.nome != &"overdose" or l.passos_no_estado > g.preparo:
		d.aviso.hide()
		return
	if not d.aviso.visible:
		d.aviso.marcar(g.distancia, casa.cores[l.indice])
	d.aviso.global_position = Vector3(l.posicao.x, l.chao if l.chao != Mapa.VAZIO else l.posicao.y, l.posicao.z) + Vector3.UP * 0.04
	d.aviso.encher(float(l.passos_no_estado) / g.preparo)


## O que vai ser jogado aparece na mao antes de sair; na entrada ela testa a seringa, e na vitoria brinda.
func _segurar(l: Lutador, d: Dela, boneco: LutadorVisao) -> void:
	var g := l.golpe_atual
	var preparando := g != null and l.estado == Lutador.Estado.ATACANDO and l.passos_no_estado <= g.preparo
	var minha := boneco.kit == "medica"
	var base := boneco.global_basis.orthonormalized()
	var seringa: MeshInstance3D = d.pecas.seringa
	var frasco: MeshInstance3D = d.pecas.frasco
	var testa := minha and (boneco.cena == Cenas.ENTRADA and boneco.tempo_cena > 0.6 or boneco.cena == Cenas.PROVOCACAO)
	var aplica := preparando and g.nome == &"adrenalina"
	seringa.visible = boneco.visible and (preparando and g.nome == &"seringa" or aplica or testa)
	frasco.visible = boneco.visible and (preparando and g.nome == &"frasco" or minha and boneco.cena == Cenas.VITORIA)
	if seringa.visible:
		var rumo := Vector3(0, 1, -0.15) if testa else (Vector3(-0.3, -1, -0.1) if aplica else Vector3(0, 0.1, -1))
		var gira := Basis.looking_at(base * rumo.normalized(), base * (Vector3.BACK if testa or aplica else Vector3.UP))
		seringa.global_transform = Transform3D(gira.scaled(Vector3.ONE * SeringaVisao.TAMANHO), boneco.mao(true) + gira * Vector3(0, 0, -0.06))
	if frasco.visible:
		frasco.global_transform = Transform3D(base.scaled(Vector3.ONE * FrascoVisao.TAMANHO), boneco.mao(true) + base * Vector3(0, 0.1, -0.07))


## Com adrenalina o corpo bate como um coracao e solta calor, ate o golpe que a gasta terminar.
func _acender(l: Lutador, d: Dela, boneco: LutadorVisao, tempo: float, delta: float) -> void:
	var tem := l.firme > 0 or (l.estado == Lutador.Estado.ATACANDO and l.blindado == l.acao)
	if not tem and d.acesa == 0.0:
		return
	d.acesa = move_toward(d.acesa, 1.0 if tem else 0.0, delta * 5.0)
	var bate := pow(maxf(0.0, sin(tempo * 9.0)), 6.0) + 0.6 * pow(maxf(0.0, sin(tempo * 9.0 - 0.9)), 6.0)
	boneco.pulsar(d.acesa * (0.14 + 0.4 * bate))
	if tem and EfeitosPoder.as_vezes(30.0, delta):
		casa.baforadas.soltar(boneco.global_position + Vector3(randf_range(-0.4, 0.4), randf_range(0.2, 1.7), randf_range(-0.4, 0.4)), Vector3.UP * 2.0, Color.WHITE, ROSA, 0.09, 0.02, 0.35, -2.0)


func _soltar_gas(e: Evento) -> void:
	for i in 78:
		var a := TAU * i / 78.0 + randf() * 0.06
		var fora := Vector3(cos(a), 0, sin(a))
		var k := 1.0 if i % 2 == 0 else randf_range(0.35, 0.8)
		casa.baforadas.soltar(e.posicao + fora * 0.4 + Vector3.UP * randf_range(0.15, 0.8), fora * e.forca * k / GAS, CLARO, REMEDIO.lerp(FUNDO, randf() * 0.6), 0.5, 0.14, GAS * randf_range(0.95, 1.25))


## Entre o gas e o estouro, o veneno ferve em todo inimigo que o tem.
func _ferver(l: Lutador, luta: Luta, delta: float) -> void:
	for x in luta.inimigos_de(l):
		if x.veneno_vezes > 0 and EfeitosPoder.as_vezes(70.0, delta):
			casa.baforadas.soltar(x.posicao + Vector3(randf_range(-0.45, 0.45), randf_range(0.1, 1.8), randf_range(-0.45, 0.45)), Vector3.UP * randf_range(1.0, 3.0), CLARO, REMEDIO, 0.17, 0.04, 0.4, -2.0)


func _curar(quem: int, quantas: int) -> void:
	var onde := casa.bonecos[quem].global_position
	casa.baforadas.estourar(6 * quantas, onde + Vector3.UP * 0.8, Vector3.UP * 0.6, 0.9, 3.0, Color.WHITE, REMEDIO, 0.09, 0.5, -2.0)
	for i in quantas:
		_vez = (_vez + 1) % CRUZES
		var c := _cruzes[_vez]
		var a := TAU * (float(i) / quantas + randf() * 0.2)
		c.quem = quem
		c.fora = Vector3(cos(a) * 0.5, randf_range(0.9, 1.5), sin(a) * 0.5)
		c.resta = SOBE
		c.no.show()


func _subir(delta: float) -> void:
	var camera := casa.get_viewport().get_camera_3d()
	for c in _cruzes:
		if not c.no.visible:
			continue
		c.resta -= delta
		if c.resta <= 0.0:
			c.no.hide()
			continue
		var k := 1.0 - c.resta / SOBE
		var onde := casa.bonecos[c.quem].global_position + c.fora + Vector3.UP * k * 0.9
		var tamanho := smoothstep(0.0, 0.15, k) * (1.0 - smoothstep(0.6, 1.0, k))
		var vira := camera.global_basis if camera else Basis.IDENTITY
		c.no.global_transform = Transform3D(vira.orthonormalized().scaled(Vector3.ONE * maxf(0.01, tamanho)), onde)


func _riscar(de: Vector3, ate: Vector3, cor: Color) -> void:
	var linha := ate - de
	if linha.length() < 0.5:
		return
	var x := linha.normalized()
	var lado := x.cross(Vector3.UP).normalized() if absf(x.y) < 0.95 else Vector3.RIGHT
	for r in _riscos:
		if not r.visible:
			r.riscar(Transform3D(Basis(x * linha.length() / 2.0, lado.cross(x) * 0.16, lado), (de + ate) / 2.0), cor, false, 0.08, 0.35)
			return


## Uma cruz chata com a borda branca por tras.
static func _forma_cruz() -> Mesh:
	var m := SurfaceTool.new()
	m.begin(Mesh.PRIMITIVE_TRIANGLES)
	for camada: Array in [[0.155, 0.068, -0.004, Color.WHITE], [0.13, 0.043, 0.0, REMEDIO]]:
		var g: float = camada[0]
		var f: float = camada[1]
		for meio: Vector2 in [Vector2(g, f), Vector2(f, g)]:
			for canto: Vector2 in [Vector2(-1, -1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				m.set_color(camada[3])
				m.set_normal(Vector3.BACK)
				m.add_vertex(Vector3(canto.x * meio.x, canto.y * meio.y, camada[2]))
	return m.commit()


static func _luz() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
