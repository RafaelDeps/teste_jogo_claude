class_name InvocadoraVisao
extends KitVisao
## A lanca na mao dela e a coleira que voa antes da fera nascer.

const FERAS := [&"lobo", &"urso"]
## Rapidez com que a lanca sai das costas e volta, por segundo.
const SACA := 12.0
## Em que parte do preparo a coleira larga a mao.
const LARGA := 0.4
const TAMANHO := { &"lobo": 1.0, &"urso": 1.75 }

var _lancas: Array[MeshInstance3D] = []
var _coleiras: Array[MeshInstance3D] = []
var _costas := PackedFloat32Array()
var _mao := PackedFloat32Array()
var _de := PackedVector3Array()


func lanca(quem: int) -> MeshInstance3D:
	return _lancas[quem]


func coleira(quem: int) -> MeshInstance3D:
	return _coleiras[quem]


func montar(em: EfeitosPoder) -> void:
	super(em)
	for i in LUGARES:
		_lancas.append(LancaVisao.nova())
		var aro := MeshInstance3D.new()
		aro.mesh = Bicho.malha("coleira")
		aro.material_override = Objetos.material()
		_coleiras.append(aro)
		for no: MeshInstance3D in [_lancas[i], aro]:
			no.top_level = true
			no.hide()
			em.add_child(no)
	_costas.resize(LUGARES)
	_costas.fill(1.0)
	_mao.resize(LUGARES)
	_de.resize(LUGARES)


func limpar() -> void:
	_costas.fill(1.0)
	_mao.fill(0.0)
	for no: MeshInstance3D in _lancas + _coleiras:
		no.hide()


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.ACERTO:
			if e.nome == &"mordida_lobo":
				b.estourar(20, e.posicao, luta.lutadores[e.quem].direcao * 0.2, 1.0, 11.0, Color(1.0, 0.98, 0.75), Color(1.0, 0.8, 0.2), 0.3, 0.3)
			elif e.nome == &"patada_urso":
				b.estourar(22, e.posicao, Vector3.UP * 0.4, 1.0, 9.0, Color.WHITE, Color(0.6, 0.88, 1.0), 0.4, 0.5, 6.0)
			elif e.nome == &"fera_unica":
				b.estourar(30, e.posicao, Vector3.UP * 0.4, 1.0, 13.0, Color(1.0, 0.98, 0.8), Color(0.55, 0.82, 1.0), 0.5, 0.5)
		Evento.Tipo.ESPECIAL_SAIU:
			if e.nome == &"fera_unica":
				b.estourar(14, luta.lutadores[e.quem].posicao + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.2, 8.0, Color(1.0, 0.95, 0.6), Color(0.5, 0.78, 1.0), 0.26, 0.45)


func acompanhar(l: Lutador, _luta: Luta, _tempo: float, delta: float) -> void:
	_jogar_coleira(l)
	if l.dados.passiva != &"coleira":
		return
	var boneco := casa.bonecos[l.indice]
	var i := l.indice
	var p := l.golpe_atual as DadosPoder
	var armando := p != null and p.nome == &"lanca_osso" and l.passos_no_estado <= p.preparo
	var em_cena := Cenas.arma(boneco.kit, boneco.cena) == "lanca"
	_mao[i] = move_toward(_mao[i], 1.0 if armando or em_cena else 0.0, delta * (16.0 if armando or em_cena else 60.0))
	# A que ela jogou so volta para as costas quando o poder recarrega.
	var fora := armando or em_cena or (p != null and p.nome == &"lanca_osso") or l.recargas[0] > 0
	_costas[i] = move_toward(_costas[i], 0.0 if fora else 1.0, delta * SACA)
	if boneco.corpo:
		boneco.corpo.guardar("lanca", _costas[i])
	var na_mao := _lancas[i]
	na_mao.visible = _mao[i] > 0.02 and boneco.visible
	if na_mao.visible:
		na_mao.global_transform = _segura(boneco, em_cena).scaled_local(Vector3.ONE * _mao[i])
	if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		boneco.amassar(0.3)
		casa.baforadas.estourar(26, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.5, 1.3, 8.0, Color.WHITE, Color(0.62, 0.86, 1.0), 0.42, 0.6)
	if boneco.passou(Cenas.VITORIA, 0.05):
		casa.baforadas.estourar(10, boneco.mao(true), Vector3.UP * 0.6, 0.8, 4.0, Color.WHITE, Color(0.62, 0.86, 1.0), 0.16, 0.6)


## Para jogar, a ponta olha para a frente; nas cenas ela fica de pe, como um cajado.
func _segura(boneco: LutadorVisao, em_pe: bool) -> Transform3D:
	var vira := Basis(Vector3.RIGHT, -PI / 2) if em_pe else Basis(Vector3.UP, PI)
	return Transform3D(boneco.global_basis.orthonormalized() * vira, boneco.arma_na_mao(false).origin)


## Sai da mao, gira no ar e cai aberta onde a fera vai nascer.
func _jogar_coleira(l: Lutador) -> void:
	var p := l.golpe_atual as DadosPoder
	var aro := _coleiras[l.indice]
	var jogando := p != null and p.nome in FERAS and l.passos_no_estado <= p.preparo
	aro.visible = jogando
	if not jogando:
		return
	var t := float(l.passos_no_estado) / p.preparo
	var mao := casa.bonecos[l.indice].mao(true)
	if t < LARGA:
		_de[l.indice] = mao
		aro.global_transform = Transform3D(Basis(Vector3.RIGHT, 1.2).scaled(Vector3.ONE * 0.7), mao)
		return
	var voa := (t - LARGA) / (1.0 - LARGA)
	var ate := l.posicao + l.direcao * p.alcance + Vector3.UP * 0.12
	var onde := _de[l.indice].lerp(ate, voa) + Vector3.UP * sin(PI * voa) * 0.6
	aro.global_transform = Transform3D(Basis(Vector3.UP, voa * 9.0) * Basis(Vector3.RIGHT, 1.2 * (1.0 - voa)).scaled(Vector3.ONE * lerpf(0.7, TAMANHO[p.nome], voa)), onde)
