class_name SucateiroVisao
extends KitVisao
## O que sai dele: a porta grudada no ima antes de voar, as ondas que puxam, as chapas em volta e as faiscas.

const LARANJA := Color(1.0, 0.55, 0.12)
const FAISCA := Color(1.0, 0.93, 0.62)
const BRASA := Color(0.95, 0.3, 0.05)
const PO := Color(0.78, 0.7, 0.62)
const PO_FUNDO := Color(0.4, 0.34, 0.3)
const ONDAS := 5
## Quantas vezes por segundo cada onda faz o caminho ate a mao, e a largura dela la longe.
const PRESSA := 3.2
const BOCA := 1.5
const VOLTA := 2.6
const LONGE := 1.02
const CRESCE := 0.18


class Dele:
	extends RefCounted
	var porta: MeshInstance3D
	var ondas: Array[MeshInstance3D] = []
	var chapas: Array[MeshInstance3D] = []
	var tamanhos: Array[float] = [0.0, 0.0, 0.0]


var _deles: Array[Dele] = []


func porta_na_mao(quem: int) -> MeshInstance3D:
	return _deles[quem].porta


## Ondas do ima a vista.
func ondas(quem: int) -> int:
	return _deles[quem].ondas.filter(func(o: MeshInstance3D) -> bool: return o.visible).size()


## Chapas em volta dele a vista.
func chapas(quem: int) -> int:
	return _deles[quem].chapas.filter(func(c: MeshInstance3D) -> bool: return c.visible).size()


func montar(em: EfeitosPoder) -> void:
	super(em)
	var forma := TorusMesh.new()
	forma.inner_radius = 0.93
	forma.outer_radius = 1.0
	forma.rings = 40
	forma.ring_segments = 6
	for i in LUGARES:
		var d := Dele.new()
		d.porta = Objetos.peca("sucateiro", SucataVisao.PORTA)
		for k in ONDAS:
			var o := MeshInstance3D.new()
			o.mesh = forma
			o.material_override = _luz()
			o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			d.ondas.append(o)
		for k in KitSucateiro.CHAPAS:
			d.chapas.append(Objetos.peca("sucateiro", SucataVisao.CHAPA))
		for no: Node3D in [d.porta] + d.ondas + d.chapas:
			no.top_level = true
			no.hide()
			em.add_child(no)
		_deles.append(d)


func limpar() -> void:
	for d in _deles:
		for no: Node3D in [d.porta] + d.ondas + d.chapas:
			no.hide()
		d.tamanhos = [0.0, 0.0, 0.0]


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.EFEITO_NASCEU:
			if e.nome == &"sucata_volta":
				b.estourar(12, e.posicao, Vector3.UP * 0.6, 1.0, 5.0, FAISCA, LARANJA, 0.14, 0.35)
			elif e.nome == &"chapas":
				b.estourar(20, e.posicao + Vector3.UP, Vector3.UP * 0.2, 1.4, 6.0, FAISCA, LARANJA, 0.12, 0.4)
				casa.bonecos[e.quem].brilhar(0.6)
		Evento.Tipo.AGUENTOU:
			if e.nome == &"chapa":
				b.estourar(22, e.posicao, Vector3.UP * 0.4, 1.2, 10.0, FAISCA, BRASA, 0.1, 0.45, 14.0)
				b.estourar(8, e.posicao, Vector3.UP * 0.3, 1.0, 4.0, PO, PO_FUNDO, 0.26, 0.4)
		Evento.Tipo.ACERTO:
			if e.nome in [&"porta", &"sucata_volta", &"prensa"]:
				b.estourar(16, e.posicao, luta.lutadores[e.quem].direcao * 0.4, 1.0, 9.0, FAISCA, BRASA, 0.1, 0.4, 12.0)


func acompanhar(l: Lutador, _luta: Luta, tempo: float, delta: float) -> void:
	var d := _deles[l.indice]
	var boneco := casa.bonecos[l.indice]
	_grudar(l, d, boneco)
	_puxar(l, d, boneco, tempo)
	_cercar(l, d, boneco, tempo, delta)
	if boneco.kit == "sucateiro" and boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		casa.baforadas.estourar(34, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.15, 1.6, 8.0, PO, PO_FUNDO, 0.42, 0.6)
	elif boneco.kit == "sucateiro" and boneco.passou(Cenas.ENTRADA, 1.1):
		casa.baforadas.estourar(16, boneco.mao(true) + Vector3.UP * 0.25, Vector3.UP * 0.6, 1.0, 6.0, FAISCA, LARANJA, 0.1, 0.4, 7.0)


## A porta chega no ima um instante antes de ser jogada.
func _grudar(l: Lutador, d: Dele, boneco: LutadorVisao) -> void:
	var g := l.golpe_atual
	d.porta.visible = boneco.visible and g != null and g.nome == &"porta" and l.estado == Lutador.Estado.ATACANDO and l.passos_no_estado <= g.preparo
	if not d.porta.visible:
		return
	var chega := smoothstep(0.0, 0.35, float(l.passos_no_estado) / g.preparo)
	var base := boneco.global_basis.orthonormalized()
	d.porta.global_transform = Transform3D((base * Basis(Vector3.UP, 0.9) * Basis(Vector3.RIGHT, -0.5)).scaled(Vector3.ONE * SucataVisao.TAMANHO[SucataVisao.PORTA] * maxf(0.05, chega)),
			boneco.mao(true) + base * Vector3(0.15, 0.18, 0.1))


## Aros que nascem la na frente e fecham na mao: o desenho do que o ima alcanca.
func _puxar(l: Lutador, d: Dele, boneco: LutadorVisao, tempo: float) -> void:
	var g := l.golpe_atual as DadosPoder
	var liga := boneco.visible and g != null and g.nome == &"ima" and l.estado == Lutador.Estado.ATACANDO and l.passos_no_estado > g.preparo / 2.0
	var mao := boneco.mao(true)
	for i in ONDAS:
		var o := d.ondas[i]
		o.visible = liga
		if not liga:
			continue
		var t := fposmod(tempo * PRESSA + float(i) / ONDAS, 1.0)
		var frente := l.direcao
		var raio := lerpf(BOCA, 0.16, t) * minf(1.0, t * 6.0)
		var gira := Basis.looking_at(frente) * Basis(Vector3.RIGHT, PI / 2)
		o.global_transform = Transform3D(gira.scaled(Vector3(raio, maxf(0.4, raio), raio)), mao + frente * (0.35 + (1.0 - t) * g.distancia))
		(o.material_override as StandardMaterial3D).albedo_color = Color(LARANJA.lerp(FAISCA, t), smoothstep(0.0, 0.3, t))


## Uma chapa por golpe que ele ainda aguenta, rodando de pe em volta do corpo.
func _cercar(l: Lutador, d: Dele, boneco: LutadorVisao, tempo: float, delta: float) -> void:
	var acaba := l.chapas > 0 and l.chapas_passos < 60 and l.chapas_passos % 12 < 5
	for i in d.chapas.size():
		var tem := i < l.chapas and boneco.visible
		d.tamanhos[i] = move_toward(d.tamanhos[i], 1.0, delta / CRESCE) if tem else 0.0
		var c := d.chapas[i]
		c.visible = tem and not (acaba and i == l.chapas - 1)
		if not c.visible:
			continue
		var a := tempo * VOLTA + TAU * i / d.chapas.size()
		var fora := Vector3(sin(a), 0, cos(a))
		var gira := Basis.looking_at(fora) * Basis(Vector3.BACK, 0.18 * sin(tempo * 3.0 + i))
		var k: float = d.tamanhos[i]
		c.global_transform = Transform3D(gira.scaled(Vector3.ONE * (0.25 + 0.75 * k)), boneco.global_position + fora * lerpf(2.0, LONGE, k) + Vector3.UP * (1.0 + 0.1 * sin(tempo * 4.0 + i * 2.0)))


static func _luz() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = LARANJA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
