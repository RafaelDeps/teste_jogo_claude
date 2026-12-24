class_name EntregadoraVisao
extends KitVisao
## O que sai dela: faiscas do embalo nas rodas, o rastro, a caixa na mao, o risco da volta e as passadas da expressa.

const NEON := Color(0.7, 1.0, 0.14)
const LARANJA := Color(1.0, 0.45, 0.12)
const PAPELAO := Color(0.85, 0.7, 0.5)
const RISCOS := 20
## Meio do corpo, para os riscos passarem na altura do peito.
const PEITO := 1.05
## A partir daqui o embalo ja se ve.
const APARECE := 0.35


class Dela:
	extends RefCounted
	var caixa: MeshInstance3D
	var aviso := AvisoChao.new()
	var cheia := 0.0


var trilha := TrilhaVisao.new()
var _delas: Array[Dela] = []
var _riscos: Array[CorteLuz] = []
var _vez := 0


func na_mao(quem: int) -> MeshInstance3D:
	return _delas[quem].caixa


func aviso(quem: int) -> AvisoChao:
	return _delas[quem].aviso


## Riscos de luz a vista.
func riscos() -> int:
	return _riscos.filter(func(r: CorteLuz) -> bool: return r.visible).size()


func montar(em: EfeitosPoder) -> void:
	super(em)
	em.add_child(trilha)
	for i in LUGARES:
		var d := Dela.new()
		d.caixa = Objetos.peca("entregadora", "pacote")
		for no: Node3D in [d.caixa, d.aviso]:
			no.top_level = true
			no.hide()
			em.add_child(no)
		_delas.append(d)
	for i in RISCOS:
		_riscos.append(CorteLuz.new())
		em.add_child(_riscos[i])


func limpar() -> void:
	trilha.limpar()
	for d in _delas:
		d.caixa.hide()
		d.aviso.hide()
		d.cheia = 0.0
	for r in _riscos:
		r.hide()


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.PODER_SAIU:
			if e.nome == &"rastro":
				b.estourar(22, e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.3, 7.0, Color.WHITE, casa.cores[e.quem], 0.1, 0.35)
		Evento.Tipo.EFEITO_NASCEU:
			if e.nome == &"retorno":
				var ate := luta.lutadores[e.quem].destino
				_riscar(e.posicao, ate, casa.cores[e.quem], 0.42, 0.32)
				for ponta: Vector3 in [e.posicao, ate]:
					b.estourar(16, ponta + Vector3.UP, Vector3.UP * 0.2, 1.3, 8.0, Color.WHITE, casa.cores[e.quem], 0.1, 0.35)
			elif e.nome == &"expressa":
				var l := luta.lutadores[e.quem]
				_riscar(e.posicao, l.destino, casa.cores[e.quem], 0.3, 0.55)
				b.estourar(8, e.posicao + Vector3.UP * 0.2, -l.direcao * 0.8 + Vector3.UP * 0.2, 0.5, 8.0, Color.WHITE, LARANJA, 0.1, 0.3)
			elif e.nome == &"grudou":
				b.estourar(12, e.posicao, Vector3.UP * 0.2, 1.1, 6.0, PAPELAO, LARANJA, 0.09, 0.35, 6.0)
		Evento.Tipo.ACERTO:
			if e.nome in [&"retorno", &"expressa"]:
				b.estourar(14, e.posicao, luta.lutadores[e.quem].direcao * 0.5 + Vector3.UP * 0.2, 0.8, 11.0, Color.WHITE, casa.cores[e.quem], 0.12, 0.3)


func acompanhar(l: Lutador, luta: Luta, tempo: float, delta: float) -> void:
	if l.indice == 0:
		trilha.acompanhar(luta, casa.cores)
		for r in _riscos:
			r.passar(delta)
	var d := _delas[l.indice]
	var boneco := casa.bonecos[l.indice]
	_avisar(l, d)
	_segurar(l, d, boneco)
	if l.trilha > 0 and not l.no_ar() and EfeitosPoder.as_vezes(40.0, delta):
		casa.baforadas.soltar(l.posicao + Vector3(randf_range(-0.3, 0.3), 0.05, randf_range(-0.3, 0.3)), Vector3.UP * randf_range(1.0, 3.0), Color.WHITE, casa.cores[l.indice], 0.08, 0.01, 0.4, -2.0)
	if l.dados.passiva == &"embalo":
		_embalar(l, d, boneco, tempo, delta)
	if boneco.kit == "entregadora" and boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		boneco.amassar(0.25)
		casa.baforadas.estourar(26, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.2, 1.4, 9.0, Color.WHITE, NEON, 0.1, 0.5)
		casa.baforadas.estourar(14, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.2, 1.4, 6.0, Color(0.9, 0.88, 0.85), Color(0.55, 0.52, 0.52), 0.32, 0.5)


## Faiscas nas rodas, mais fortes quanto maior o embalo; cheio, o aro do chao pulsa e um risco sai das costas.
func _embalar(l: Lutador, d: Dela, boneco: LutadorVisao, tempo: float, delta: float) -> void:
	var k := float(l.embalo) / KitEntregadora.EMBALO
	var antes := d.cheia
	d.cheia = move_toward(d.cheia, 1.0 if k >= 1.0 else 0.0, delta * 6.0)
	boneco.pulsar(d.cheia * (0.22 + 0.12 * sin(tempo * 14.0)))
	if antes == 0.0 and d.cheia > 0.0:
		boneco.brilhar(0.5)
		casa.baforadas.estourar(16, l.posicao + Vector3.UP * 0.2, Vector3.UP * 0.3, 1.2, 6.0, Color.WHITE, NEON, 0.09, 0.35)
	if k < APARECE or l.no_ar() or l.velocidade.length() < 2.0:
		return
	for lado: String in ["pe_e", "pe_d"]:
		if EfeitosPoder.as_vezes(34.0 * k, delta):
			casa.baforadas.soltar(boneco._onde(lado).origin + Vector3.DOWN * 0.12, -l.velocidade * 0.25 + Vector3(randf() - 0.5, randf_range(0.3, 1.4), randf() - 0.5) * 1.6, Color.WHITE, NEON.lerp(LARANJA, d.cheia * randf()), 0.055 + 0.03 * d.cheia, 0.01, 0.26, 5.0)
	if d.cheia > 0.5 and EfeitosPoder.as_vezes(26.0, delta):
		var onde := l.posicao + Vector3(randf_range(-0.4, 0.4), randf_range(0.4, 1.7), randf_range(-0.4, 0.4))
		casa.baforadas.soltar(onde, -l.velocidade * 0.35, Color.WHITE, NEON, 0.05, 0.01, 0.3)


## O alcance da entrega expressa, enquanto ela prepara.
func _avisar(l: Lutador, d: Dela) -> void:
	var g := l.golpe_atual as DadosPoder
	if g == null or g.nome != &"expressa" or l.passos_no_estado > g.preparo:
		d.aviso.hide()
		return
	if not d.aviso.visible:
		d.aviso.marcar(g.distancia, casa.cores[l.indice])
	d.aviso.global_position = Vector3(l.posicao.x, l.chao if l.chao != Mapa.VAZIO else l.posicao.y, l.posicao.z) + Vector3.UP * 0.04
	d.aviso.encher(float(l.passos_no_estado) / g.preparo)


## A caixa aparece na mao antes de voar, e nas duas maos quando ela vence.
func _segurar(l: Lutador, d: Dela, boneco: LutadorVisao) -> void:
	var g := l.golpe_atual
	var jogando := g != null and g.nome == &"encomenda" and l.passos_no_estado <= g.preparo and l.estado == Lutador.Estado.ATACANDO
	var entregando := boneco.kit == "entregadora" and boneco.cena == Cenas.VITORIA
	d.caixa.visible = boneco.visible and (jogando or entregando)
	if not d.caixa.visible:
		return
	var base := boneco.global_basis.orthonormalized()
	var onde := boneco.mao(true) + base * Vector3(0, 0.12, -0.08)
	if entregando:
		onde = (boneco.mao(true) + boneco.mao(false)) / 2.0 + base * Vector3(0, 0.12, -0.05)
	d.caixa.global_transform = Transform3D(base * Basis.from_scale(Vector3.ONE * EncomendaVisao.TAMANHO), onde)


func _riscar(de: Vector3, ate: Vector3, cor: Color, grosso: float, fica: float) -> void:
	var linha := ate - de
	if linha.length() < 0.1:
		return
	var x := linha.normalized()
	var lado := x.cross(Vector3.UP).normalized() if absf(x.y) < 0.95 else Vector3.RIGHT
	_vez = (_vez + 1) % _riscos.size()
	_riscos[_vez].riscar(Transform3D(Basis(x * linha.length() / 2.0, lado.cross(x) * grosso, lado), (de + ate) / 2.0 + Vector3.UP * PEITO), cor, false, 0.07, fica)
