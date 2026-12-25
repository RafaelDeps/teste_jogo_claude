class_name VocalistaVisao
extends KitVisao
## O pedestal nas costas e na mao, o sangue que ele paga e recebe, o gutural e a sangria.

const OSSO := Color(1.0, 0.93, 0.8)
const SANGUE := Color(0.86, 0.05, 0.1)
const FUNDO := Color(0.3, 0.0, 0.06)
const FERRO := Color(0.55, 0.55, 0.62)
const PO := Color(0.74, 0.7, 0.68)
const PO_FUNDO := Color(0.42, 0.38, 0.38)

## Meio do ferro nas costas, no quadro do peito, e quanto ele deita.
const NAS_COSTAS := Vector3(0.02, 0.12, 0.25)
const DEITA := 0.62
## Do meio do ferro ate as garras.
const PES := 0.72
const MICROFONE := Vector3(0, 0.74, 0)
const TROCA := 9.0
## Golpes em que o ferro vai a mao, e como: plantado no chao, seguro pelas duas maos ou pronto para voar.
enum Jeito { COSTAS, PLANTADO, DUAS_MAOS, LANCA }
const NA_MAO := { &"gutural": Jeito.PLANTADO, &"muro": Jeito.PLANTADO, &"pedestal": Jeito.LANCA, &"vocalista_refrao": Jeito.PLANTADO,
	&"vocalista_breakdown": Jeito.DUAS_MAOS, &"vocalista_gancho": Jeito.DUAS_MAOS }


class Dele:
	extends RefCounted
	var ferro := Node3D.new()
	var microfone: MeshInstance3D
	var esta := Transform3D()
	var mudando := 1.0
	var de := Transform3D()
	var jeito := Jeito.COSTAS
	var visto := false


var _deles: Array[Dele] = []
var _ondas: Array[OndaChao] = []
var _voz := AneisVoz.new()


func pedestal(quem: int) -> Node3D:
	return _deles[quem].ferro


func voz() -> AneisVoz:
	return _voz


func montar(em: EfeitosPoder) -> void:
	super(em)
	em.add_child(_voz)
	for i in LUGARES:
		var d := Dele.new()
		d.ferro.top_level = true
		d.ferro.add_child(Objetos.peca("vocalista", "pedestal", "pedestal"))
		d.microfone = Objetos.peca("vocalista", "microfone", "pedestal")
		d.microfone.position = MICROFONE
		d.ferro.add_child(d.microfone)
		d.ferro.hide()
		em.add_child(d.ferro)
		_deles.append(d)
		_ondas.append(OndaChao.new())
		em.add_child(_ondas[i])


func limpar() -> void:
	for d in _deles:
		d.ferro.hide()
		d.visto = false
		d.mudando = 1.0
	for o in _ondas:
		o.hide()
	_voz.limpar()


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.EFEITO_NASCEU:
			match e.nome:
				&"sangrou":
					var peito := e.posicao + Vector3.UP * 1.25
					b.estourar(clampi(int(e.forca / 5.0), 4, 16), peito, Vector3.UP * 0.5, 1.1, 5.0, SANGUE, FUNDO, 0.15, 0.55, 9.0)
				&"gutural":
					_grito(luta.lutadores[e.quem], int(e.forca))
				&"pedestal_fincou":
					_onda(e.quem, e.posicao, 0.5)
					b.estourar(14, e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.5, 1.1, 6.0, PO, PO_FUNDO, 0.26, 0.45)
					b.estourar(10, e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.8, 1.0, 8.0, Color.WHITE, OSSO, 0.09, 0.3, 9.0)
				&"volta_pedestal":
					_voz.gritar(e.posicao, Vector3.UP, 0.0, 0.2, 1.1, 0.25)
				&"pedestal_na_mao":
					b.estourar(10, casa.bonecos[e.quem].mao(true), Vector3.UP * 0.4, 1.2, 6.0, Color.WHITE, OSSO, 0.1, 0.25)
					_deles[e.quem].mudando = 0.0
				&"muro_corre":
					b.estourar(16, e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.8, 1.0, 6.0, OSSO, SANGUE, 0.2, 0.4)
				&"muro_bateu":
					_onda(e.quem, e.posicao, 3.4)
					_voz.gritar(e.posicao + Vector3.UP * 0.3, Vector3.UP, 0.0, 0.5, 4.4, 0.4)
					b.estourar(44, e.posicao + Vector3.UP * 0.9, Vector3.UP * 0.7, 1.3, 13.0, OSSO, SANGUE, 0.34, 0.6, 6.0)
					b.estourar(26, e.posicao + Vector3.UP * 0.2, Vector3.UP * 0.2, 1.5, 9.0, PO, PO_FUNDO, 0.45, 0.7)
		Evento.Tipo.EFEITO_ACABOU:
			if e.nome == &"sangria":
				_sangria(e)
		Evento.Tipo.ACERTO:
			if e.quem < 0 or e.em < 0 or not KitVocalista.do_sangue(luta.lutadores[e.quem]):
				return
			if e.nome in [&"gutural", &"pedestal", &"volta_pedestal", &"sangria", &"muro"]:
				b.estourar(10, e.posicao, luta.lutadores[e.quem].direcao * 0.6 + Vector3.UP * 0.2, 0.9, 10.0, OSSO, SANGUE, 0.2, 0.35)
			if luta.lutadores[e.quem].fiado > 0.0 or luta.lutadores[e.quem].curado > 0.0:
				_volta_para_ele(luta.lutadores[e.quem], e.posicao)


## O sangue que ele cobra sai de quem apanhou e corre para o peito dele.
func _volta_para_ele(l: Lutador, de: Vector3) -> void:
	var ate := l.posicao + Vector3.UP * 1.25 - de
	for i in 7:
		var torto := Vector3(randf_range(-1, 1), randf_range(-0.2, 1.4), randf_range(-1, 1)) * 1.3
		var dura := randf_range(0.24, 0.36)
		casa.baforadas.soltar(de, ate / dura + torto, OSSO if i == 0 else SANGUE, SANGUE, 0.13, 0.05, dura, 0.0)


func _grito(l: Lutador, batida: int) -> void:
	var boca := _boca(l)
	var alcance := 6.0 - boca.distance_to(l.posicao + Vector3.UP * boca.y) * 0.5
	var cone := tan(deg_to_rad(KitVocalista.ABERTURA))
	var rumo := (l.direcao + Vector3.DOWN * 0.06).normalized()
	_voz.gritar(boca, rumo, alcance, 0.12, alcance * cone * 0.92, 0.34)
	if batida % 2 == 0:
		_voz.gritar(boca, rumo, alcance * 0.7, 0.08, alcance * cone * 0.42, 0.28)
	var lado := rumo.cross(Vector3.UP)
	for i in 6:
		var abre := randf_range(-cone, cone)
		casa.baforadas.soltar(boca + rumo * 0.2, (rumo + lado * abre + Vector3.UP * randf_range(-0.12, 0.25)) * randf_range(11.0, 17.0), OSSO if i < 2 else SANGUE, FUNDO, 0.1, 0.3, 0.32, 0.0)


func _sangria(e: Evento) -> void:
	var meio := e.posicao + Vector3.UP * 0.12
	_onda(e.quem, e.posicao, e.forca)
	_voz.gritar(meio, Vector3.UP, 0.0, 0.3, e.forca / AneisVoz.FORA * 1.15, 0.34)
	_voz.gritar(meio + Vector3.UP * 0.9, Vector3.UP, 0.0, 0.3, e.forca * 0.75, 0.28)
	# Lancas de sangue para todo lado, na altura do peito.
	for i in 26:
		var a := TAU * i / 26.0 + randf_range(-0.08, 0.08)
		var fora := Vector3(cos(a), randf_range(0.0, 0.35), sin(a))
		casa.baforadas.soltar(e.posicao + Vector3.UP * 1.1 + fora * 0.3, fora * randf_range(9.0, 14.0), OSSO if i % 5 == 0 else SANGUE, FUNDO, 0.24, 0.05, 0.42, 7.0)


func acompanhar(l: Lutador, luta: Luta, tempo: float, delta: float) -> void:
	if l.indice == 0:
		_voz.passar(delta)
		for o in _ondas:
			o.passar(delta)
	var d := _deles[l.indice]
	var boneco := casa.bonecos[l.indice]
	if boneco.kit != "vocalista" or not boneco.visible or KitVocalista.mastro_de(luta, l.indice):
		d.ferro.hide()
		d.visto = false
		return
	_segurar(l, d, boneco, tempo, delta)
	if boneco.cena == &"" and l.fiado > 0.0 and EfeitosPoder.as_vezes(4.0 + 14.0 * minf(1.0, l.fiado / KitVocalista.DIVIDA_CHEIA), delta):
		# Quanto mais deve, mais fumega.
		casa.baforadas.soltar(l.posicao + Vector3(randf_range(-0.35, 0.35), randf_range(0.5, 1.6), randf_range(-0.35, 0.35)), Vector3.UP * 1.4, SANGUE, FUNDO, 0.13, 0.02, 0.5, -1.0)
	if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		_onda(l.indice, l.posicao, 1.8)
		casa.baforadas.estourar(24, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.4, 7.0, PO, PO_FUNDO, 0.4, 0.6)
	elif boneco.passou(Cenas.ENTRADA, Cenas.GRITA):
		_voz.gritar(_boca(l), l.direcao + Vector3.UP * 0.1, 2.6, 0.12, 1.5, 0.45)
		_voz.gritar(_boca(l), l.direcao + Vector3.UP * 0.1, 1.6, 0.1, 0.9, 0.4)


func _segurar(l: Lutador, d: Dele, boneco: LutadorVisao, tempo: float, delta: float) -> void:
	var jeito := _jeito(l, boneco)
	if jeito != d.jeito:
		d.jeito = jeito
		d.de = d.esta
		d.mudando = 0.0
	var quer := _onde(jeito, l, boneco, tempo)
	d.mudando = minf(1.0, d.mudando + delta * TROCA) if d.visto else 1.0
	var k := smoothstep(0.0, 1.0, d.mudando)
	d.esta = quer if k >= 1.0 else Transform3D(d.de.basis.orthonormalized().slerp(quer.basis.orthonormalized(), k), d.de.origin.lerp(quer.origin, k))
	d.visto = true
	d.ferro.global_transform = d.esta
	d.ferro.show()
	# Com o microfone solto no cabo, o ferro fica nas costas sem ele.
	d.microfone.visible = not (l.golpe_atual and boneco.cena == &"" and l.golpe_atual.nome in [&"vocalista_cabo", &"vocalista_cabo_solto"])


func _jeito(l: Lutador, boneco: LutadorVisao) -> Jeito:
	if boneco.cena == Cenas.ENTRADA:
		return Jeito.PLANTADO
	if boneco.cena == Cenas.VITORIA:
		return Jeito.PLANTADO
	if boneco.cena != &"" or l.golpe_atual == null or l.estado not in [Lutador.Estado.ATACANDO, Lutador.Estado.EM_ESPECIAL]:
		return Jeito.COSTAS
	return NA_MAO.get(l.golpe_atual.nome, Jeito.COSTAS)


func _onde(jeito: Jeito, l: Lutador, boneco: LutadorVisao, tempo: float) -> Transform3D:
	var corpo := boneco.global_basis.orthonormalized()
	match jeito:
		Jeito.PLANTADO:
			# Em pe na frente dele, tombado para a boca, na altura das maos.
			var maos := boneco.mao(true).lerp(boneco.mao(false), 0.5) if l.golpe_atual == null or l.golpe_atual.nome != &"muro" else boneco.global_position - corpo.z * 0.45
			var pe := boneco.global_position - corpo.z * 0.52
			if boneco.cena != &"":
				maos = boneco.mao(false)
				pe = boneco.global_position + corpo * Vector3(-0.42, 0, -0.42)
			var topo := Vector3(maos.x, pe.y + 1.35, maos.z)
			var y := (topo - pe).normalized()
			y = y.rotated(corpo.x, 0.03 * sin(tempo * 30.0) if KitVocalista.gritando(l) else 0.0)
			return _em_pe(pe + y * PES, y, corpo.x)
		Jeito.DUAS_MAOS:
			var tras := boneco.mao(false)
			var perto := boneco.mao(true)
			var y := (perto - tras).normalized()
			# No gancho quem vai na frente sao as garras.
			if l.golpe_atual.nome == &"vocalista_gancho":
				return _em_pe(perto + y * 0.12, -y, corpo.x)
			return _em_pe(perto + y * 0.12, y, corpo.x)
		Jeito.LANCA:
			return _em_pe(boneco.mao(true), corpo * Vector3(0, -0.12, 1).normalized(), corpo.x)
	var peito := boneco._onde("peito").orthonormalized()
	return Transform3D(peito.basis * Basis(Vector3.BACK, DEITA), peito * NAS_COSTAS)


static func _em_pe(meio: Vector3, y: Vector3, lado: Vector3) -> Transform3D:
	var z := lado.cross(y).normalized()
	if z.length() < 0.5:
		z = Vector3.UP.cross(y).normalized()
	return Transform3D(Basis(y.cross(z), y, z), meio)


func _boca(l: Lutador) -> Vector3:
	var boneco := casa.bonecos[l.indice]
	return boneco._onde("cabeca").origin + Vector3.UP * 0.04 + l.direcao * 0.2


func _onda(quem: int, onde: Vector3, raio: float) -> void:
	_ondas[quem].bater(onde, raio, SANGUE)
