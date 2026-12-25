class_name CapoeiristaVisao
extends KitVisao
## O que sai dele: o arco de cada chute, uma corda acesa por golpe diferente da ginga, e o berimbau na mao.

const VERDE := Color(0.3, 1.0, 0.58)
const OURO := Color(1.0, 0.78, 0.2)
const AZUL := Color(0.3, 0.6, 1.0)
const PO := Color(0.86, 0.74, 0.56)
const PO_FUNDO := Color(0.55, 0.42, 0.3)
## A graduacao: cada golpe diferente poe mais uma.
const CORES: Array[Color] = [VERDE, OURO, AZUL, Color(1.0, 1.0, 1.0)]
const RISCOS := 10
const RODA_CORDA := 3.4
const NASCE := 7.0
const TIRA := 12.0
## De pe na mao: a ponta para cima e a cabaca virada para a barriga.
const DE_PE := Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0))
## Por golpe: giro do arco em volta da frente, se vem ao contrario, altura e raio.
const ARCOS := {
	&"leve_2": [0.35, true, 1.05, 1.35], &"leve_3": [-0.5, false, 1.15, 1.35], &"leve_4": [0.15, true, 1.1, 1.6],
	&"leve_ritmo": [PI / 2, true, 1.2, 1.4], &"pesado_abre": [-0.1, false, 1.4, 1.7], &"pesado_meio": [1.0, true, 1.35, 1.7],
	&"pesado": [-0.15, false, 1.4, 1.75], &"aereo": [0.8, true, 0.9, 1.5], &"rasteira": [0.0, false, 0.16, 1.9], &"meia_lua": [1.35, false, 1.05, 1.9],
}


class Dele:
	extends RefCounted
	var cordas: Array[MeshInstance3D] = []
	var tamanhos: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var berimbau: MeshInstance3D
	var costas := 1.0
	var mao := 0.0
	var antes: DadosGolpe
	var riscou := false


var _deles: Array[Dele] = []
var _riscos: Array[CorteLuz] = []
var _vez := 0


static func novo_berimbau() -> MeshInstance3D:
	return Objetos.peca("capoeirista", "berimbau")


func berimbau(quem: int) -> MeshInstance3D:
	return _deles[quem].berimbau


## Cordas da ginga a vista.
func cordas(quem: int) -> int:
	return _deles[quem].cordas.filter(func(c: MeshInstance3D) -> bool: return c.visible).size()


func arcos() -> int:
	return _riscos.filter(func(r: CorteLuz) -> bool: return r.visible).size()


func montar(em: EfeitosPoder) -> void:
	super(em)
	var forma := TorusMesh.new()
	forma.inner_radius = 0.955
	forma.outer_radius = 1.0
	forma.rings = 40
	forma.ring_segments = 5
	for i in LUGARES:
		var d := Dele.new()
		for cor in CORES:
			var c := MeshInstance3D.new()
			c.mesh = forma
			c.material_override = _luz(cor)
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			d.cordas.append(c)
		d.berimbau = novo_berimbau()
		for no: Node3D in d.cordas + ([d.berimbau] as Array[MeshInstance3D]):
			no.top_level = true
			no.hide()
			em.add_child(no)
		_deles.append(d)
	for i in RISCOS:
		_riscos.append(CorteLuz.new())
		em.add_child(_riscos[i])


func limpar() -> void:
	for d in _deles:
		for c in d.cordas:
			c.hide()
		d.tamanhos = [0.0, 0.0, 0.0, 0.0]
		d.berimbau.hide()
		d.costas = 1.0
		d.mao = 0.0
		d.riscou = false
	for r in _riscos:
		r.hide()


## O chute da roda: um arco deitado por cima da marca, e poeira.
func riscar_chute(onde: Vector3, raio: float) -> void:
	_novo().riscar(Transform3D((Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.BACK, 0.45)).scaled_local(Vector3.ONE * raio), onde + Vector3.UP * 0.9), VERDE, true, 0.06, 0.3)
	casa.baforadas.estourar(18, onde + Vector3.UP * 0.1, Vector3.UP * 0.15, 1.3, 7.0, PO, PO_FUNDO, 0.3, 0.45)


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.EFEITO_NASCEU:
			if e.nome == &"quebrou":
				b.estourar(26, e.posicao, Vector3.UP * 0.3, 1.4, 11.0, Color.WHITE, OURO, 0.2, 0.45, 9.0)
				casa.bonecos[e.quem].brilhar()
			elif e.nome == &"ginga" and e.forca >= KitCapoeirista.TETO:
				b.estourar(10, e.posicao + Vector3.UP, Vector3.UP * 0.4, 1.2, 4.0, Color.WHITE, VERDE, 0.13, 0.5)
		Evento.Tipo.PODER_SAIU:
			if e.nome == &"rasteira":
				b.estourar(22, e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.1, 1.5, 7.0, PO, PO_FUNDO, 0.32, 0.45)
			elif e.nome == &"au_chute":
				_riscar(casa.bonecos[e.quem], [-0.2, false, 1.05, 1.5], VERDE)
		Evento.Tipo.ACERTO:
			if e.nome in [&"rasteira", &"au_chute", &"meia_lua", &"roda"]:
				b.estourar(16, e.posicao, luta.lutadores[e.quem].direcao * 0.3, 1.0, 9.0, Color.WHITE, VERDE, 0.16, 0.35, 8.0)


func acompanhar(l: Lutador, luta: Luta, tempo: float, delta: float) -> void:
	if l.indice == 0:
		for r in _riscos:
			r.passar(delta)
	var d := _deles[l.indice]
	var boneco := casa.bonecos[l.indice]
	_enrolar(l, d, boneco, tempo, delta)
	_chutar(l, d, boneco)
	_segurar(l, luta, d, boneco, delta)
	if boneco.kit == "capoeirista" and boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		casa.baforadas.estourar(26, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.12, 1.5, 7.0, PO, PO_FUNDO, 0.36, 0.55)


## Cada corda e um aro torto rodando em volta do corpo; a que acabou de entrar vem de fora.
func _enrolar(l: Lutador, d: Dele, boneco: LutadorVisao, tempo: float, delta: float) -> void:
	var acaba := l.ginga > 0 and l.ginga_passos < 50 and l.ginga_passos % 12 < 5
	for i in d.cordas.size():
		var tem := i < l.ginga and boneco.visible
		d.tamanhos[i] = move_toward(d.tamanhos[i], 1.0 if tem else 0.0, delta * NASCE)
		var k: float = d.tamanhos[i]
		var c := d.cordas[i]
		c.visible = k > 0.02 and boneco.visible and not acaba
		if not c.visible:
			continue
		var gira := Basis(Vector3.UP, tempo * RODA_CORDA * (1.0 if i % 2 == 0 else -0.8) + i * 1.9) * Basis(Vector3.RIGHT, 0.32 + 0.1 * i)
		var raio := lerpf(1.3, 0.62 + 0.07 * i, k)
		c.global_transform = Transform3D(gira.scaled_local(Vector3(raio, raio * 0.9, raio)), boneco.global_position + Vector3.UP * (0.55 + 0.24 * i))
		(c.material_override as StandardMaterial3D).albedo_color.a = 0.85 * k


func _chutar(l: Lutador, d: Dele, boneco: LutadorVisao) -> void:
	var g := l.golpe_atual
	if g != d.antes or g == null or l.passos_no_estado <= g.preparo:
		d.antes = g
		d.riscou = false
	if g == null or d.riscou or l.passos_no_estado <= g.preparo or not ARCOS.has(g.nome):
		return
	if l.dados.passiva != &"ginga" and g.nome not in [&"rasteira", &"meia_lua"]:
		return
	d.riscou = true
	_riscar(boneco, ARCOS[g.nome], VERDE if g is DadosPoder else casa.cores[l.indice])


func _riscar(boneco: LutadorVisao, a: Array, cor: Color) -> void:
	var base := boneco.global_basis.orthonormalized() * Basis(Vector3.BACK, a[0])
	_novo().riscar(Transform3D(base.scaled_local(Vector3(-a[3] if a[1] else a[3], a[3], a[3])), boneco.global_position + Vector3.UP * a[2]), cor, true, 0.05, 0.22)


## Nas costas; na mao esquerda quando toca; e em nenhum dos dois enquanto a roda e dele.
func _segurar(l: Lutador, luta: Luta, d: Dele, boneco: LutadorVisao, delta: float) -> void:
	if boneco.kit != "capoeirista":
		return
	var tocando := boneco.cena == Cenas.VITORIA or (boneco.cena == Cenas.ENTRADA and boneco.tempo_cena > 0.7)
	var na_roda := KitCapoeirista._dele(luta, l.indice) != null
	d.costas = move_toward(d.costas, 0.0 if tocando or na_roda else 1.0, delta * TIRA)
	d.mao = move_toward(d.mao, 1.0 if tocando else 0.0, delta * TIRA)
	if boneco.corpo:
		boneco.corpo.guardar("berimbau", d.costas)
	d.berimbau.visible = d.mao > 0.02 and boneco.visible
	if d.berimbau.visible:
		var base := boneco.global_basis.orthonormalized() * Basis(Vector3.BACK, 0.16) * DE_PE
		d.berimbau.global_transform = Transform3D(base.scaled_local(Vector3.ONE * d.mao), boneco.mao(false) + boneco.global_basis.orthonormalized() * Vector3(0, -0.02, -0.06))


func _novo() -> CorteLuz:
	_vez = (_vez + 1) % _riscos.size()
	return _riscos[_vez]


static func _luz(cor: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = cor
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
