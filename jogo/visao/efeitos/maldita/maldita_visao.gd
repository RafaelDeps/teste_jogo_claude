class_name MalditaVisao
extends KitVisao
## O que sai dela: a brasa da raiva nas maos, a troca de corpo, a poeira do bote e do coice.

const BRASA := Color(1.0, 0.36, 0.06)
const CLARA := Color(1.0, 0.82, 0.45)
const VINHO := Color(0.66, 0.05, 0.12)
## O miolo da nuvem clareia sozinho: preto de verdade viraria cinza.
const FUMO := Color(0.36, 0.02, 0.07)
const OSSO := Color(0.86, 0.78, 0.62)
const PO := Color(0.72, 0.64, 0.56)
const PO_FUNDO := Color(0.4, 0.32, 0.3)
const ONDAS := 4
## Brasas por segundo em cada mao com a barra cheia.
const BRASAS := 26.0

var _ondas: Array[OndaChao] = []
var _vez := 0
## De cada um: se estava no bote no quadro anterior.
var _saltava: Array[bool] = [false, false, false, false]


func montar(em: EfeitosPoder) -> void:
	super(em)
	for i in ONDAS:
		_ondas.append(OndaChao.new())
		em.add_child(_ondas[i])


func limpar() -> void:
	for o in _ondas:
		o.hide()
	_saltava = [false, false, false, false]


func sobrou() -> bool:
	return _ondas.any(func(o: OndaChao) -> bool: return o.visible)


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.EFEITO_NASCEU:
			if e.nome == &"virou_fera":
				_onda(e.posicao, luta.lutadores[e.quem].dados.outra.poderes[2].raio if luta.lutadores[e.quem].dados.outra else 2.6)
				b.estourar(18, e.posicao + Vector3.UP * 0.4, Vector3.UP * 0.1, 1.6, 9.0, BRASA, VINHO, 0.3, 0.42)
				b.estourar(26, e.posicao + Vector3.UP, Vector3.UP * 0.5, 1.4, 12.0, CLARA, BRASA, 0.16, 0.6, 9.0)
				casa.bonecos[e.quem].brilhar(1.0, BRASA)
			elif e.nome == &"voltou_a_si":
				# A fera se desfaz: o fumo cai em vez de estourar.
				b.estourar(18, e.posicao + Vector3.UP * 1.1, Vector3.UP * 0.1, 1.2, 5.0, VINHO, FUMO, 0.26, 0.55, 6.0)
				casa.bonecos[e.quem].brilhar(0.7, VINHO)
			elif e.nome == &"rosnou":
				b.estourar(8, casa.bonecos[e.quem].mao(true), Vector3.UP * 0.5, 1.0, 4.0, CLARA, BRASA, 0.13, 0.45)
			elif e.nome == &"bote":
				_poeira(18, e.posicao, -luta.lutadores[e.quem].direcao)
		Evento.Tipo.PODER_SAIU:
			if e.nome == &"coice":
				_poeira(16, e.posicao, luta.lutadores[e.quem].direcao)
		Evento.Tipo.ACERTO:
			if e.nome in [&"coice", &"bote", &"rasgo"]:
				b.estourar(16, e.posicao, luta.lutadores[e.quem].direcao * 0.4, 1.0, 10.0, CLARA, BRASA, 0.16, 0.4, 8.0)


func acompanhar(l: Lutador, _luta: Luta, _tempo: float, delta: float) -> void:
	if l.indice == 0:
		for o in _ondas:
			o.passar(delta)
	if l.dados.passiva != &"maldicao":
		return
	var boneco := casa.bonecos[l.indice]
	if not boneco.visible:
		return
	var raiva := l.furia / KitMaldita.CHEIA
	if raiva * KitMaldita.CHEIA >= KitMaldita.MINIMO:
		for direita: bool in [true, false]:
			if EfeitosPoder.as_vezes(BRASAS * raiva, delta):
				casa.baforadas.soltar(boneco.mao(direita) + Vector3(randf_range(-0.08, 0.08), 0, randf_range(-0.08, 0.08)),
						Vector3(randf_range(-0.4, 0.4), randf_range(0.8, 1.8), randf_range(-0.4, 0.4)), CLARA, BRASA, 0.07 + 0.05 * raiva, 0.02, 0.45, -1.0)
	if l.fera():
		if boneco.corpo and EfeitosPoder.as_vezes(9.0, delta):
			# O bafo quente que sai do focinho.
			var boca := boneco.corpo.junta_no_mundo("cabeca")
			casa.baforadas.soltar(boca.origin + l.direcao * 0.3, l.direcao * 1.2 + Vector3.UP * 0.6, OSSO, PO_FUNDO, 0.05, 0.13, 0.45)
		var salta := KitMaldita.saltando(l) and l.no_ar()
		if _saltava[l.indice] and not salta and not l.no_ar():
			_poeira(22, l.posicao, l.direcao * 0.5)
		_saltava[l.indice] = salta


func _onda(onde: Vector3, raio: float) -> void:
	_vez = (_vez + 1) % ONDAS
	_ondas[_vez].bater(onde, raio, BRASA)


func _poeira(quantas: int, onde: Vector3, rumo: Vector3) -> void:
	casa.baforadas.estourar(quantas, onde + Vector3.UP * 0.1, rumo * 0.5 + Vector3.UP * 0.2, 1.0, 7.0, PO, PO_FUNDO, 0.32, 0.45)
