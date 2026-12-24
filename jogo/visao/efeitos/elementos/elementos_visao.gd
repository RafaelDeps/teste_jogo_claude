class_name ElementosVisao
extends KitVisao
## Agua que chicoteia, ar no pulo, corpo em chamas e o especial dos quatro elementos.

const FOGO := Color(1.0, 0.66, 0.08)
const BRASA := Color(0.78, 0.13, 0.05)
const AGUA := Color(0.62, 0.9, 1.0)
const FUNDO := Color(0.1, 0.32, 0.72)
const VENTO := Color(0.93, 1.0, 1.0)
const CEU := Color(0.45, 0.78, 0.92)
const PEDRA := preload("res://jogo/visao/efeitos/elementos/pedra_subindo.gd")

var _jorros: Array[Jorro] = []
var _pedras: Array[EfeitoVisao] = []


func montar(em: EfeitosPoder) -> void:
	super(em)
	for i in LUGARES:
		_jorros.append(Jorro.new())
		casa.add_child(_jorros[i])
		var p: EfeitoVisao = PEDRA.new()
		p.casa = casa
		casa.add_child(p)
		p.montar()
		p.hide()
		_pedras.append(p)


func limpar() -> void:
	for i in LUGARES:
		_jorros[i].hide()
		_pedras[i].hide()


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.PULO:
			var l := luta.lutadores[e.quem]
			if l.dados.passiva == &"ar" and l.pulos_restantes < l.dados.pulos - 1:
				_redemoinho(e.posicao, 0.7 if l.pulos_restantes > 0 else 1.2)
		Evento.Tipo.EFEITO_ACABOU:
			if e.nome == &"fogo":
				b.estourar(16, e.posicao, Vector3.UP * 0.4, 1.0, 7.0, FOGO, BRASA, 0.34, 0.45, -3.0)
		Evento.Tipo.ACERTO:
			if e.nome == &"agua":
				b.estourar(16, e.posicao, Vector3.UP * 0.5, 1.0, 6.0, AGUA, FUNDO, 0.26, 0.5, 14.0)
			elif e.nome == &"quatro_elementos":
				_batida(e, luta)


func acompanhar(l: Lutador, luta: Luta, tempo: float, delta: float) -> void:
	_agua(l, luta)
	var b := casa.baforadas
	if l.queima_vezes > 0 and EfeitosPoder.as_vezes(38.0, delta):
		var onde := l.posicao + Vector3(randf_range(-0.3, 0.3), randf_range(0.3, 1.6), randf_range(-0.3, 0.3))
		b.soltar(onde, Vector3.UP * 1.5, FOGO, BRASA, 0.22, 0.06, 0.4, -5.0)
	if _usando(l, &"fogo") and l.passos_no_estado <= l.golpe_atual.preparo and EfeitosPoder.as_vezes(70.0, delta):
		b.soltar(casa.bonecos[l.indice].mao(true), Vector3(randf_range(-1, 1), 1.5, randf_range(-1, 1)), FOGO, BRASA, 0.24, 0.05, 0.3, -5.0)
	if _usando(l, &"quatro_elementos"):
		_concentrar(l, tempo)
	if l.dados.passiva == &"ar":
		_encenar(l, casa.bonecos[l.indice], tempo, delta)
	var pedra := _pedras[l.indice]
	if pedra.visible and not pedra.sair(delta):
		pedra.hide()


func _usando(l: Lutador, nome: StringName) -> bool:
	return l.golpe_atual != null and l.golpe_atual.nome == nome


func _agua(l: Lutador, luta: Luta) -> void:
	var jorro := _jorros[l.indice]
	var agua := _usando(l, &"agua")
	var segunda := _usando(l, &"quatro_elementos") and _qual_batida(l) == 1
	if not agua and not segunda:
		jorro.hide()
		return
	var p := l.golpe_atual as DadosPoder
	var mao := casa.bonecos[l.indice].mao(false)
	var alvo := luta.inimigo_de(l).posicao + Vector3.UP
	if segunda:
		jorro.ligar(mao, alvo, 0.3, 0.5)
		return
	var n := l.passos_no_estado - p.preparo
	if n < -3:
		jorro.hide()
		return
	var estica := clampf((n + 3) / 4.0, 0.0, 1.0)
	var longe := l.posicao + l.mira * p.distancia + Vector3.UP * p.altura
	var ponta := alvo if l.conectou else mao.lerp(longe, estica)
	var some := 1.0 - smoothstep(p.ativo + 4.0, p.ativo + 12.0, n)
	if some <= 0.02:
		jorro.hide()
		return
	jorro.ligar(mao, mao.lerp(ponta, some) if not l.conectou else ponta, 0.24 * some, 0.32)


func _qual_batida(l: Lutador) -> int:
	var p := l.golpe_atual as DadosPoder
	var n := l.passos_no_estado - p.preparo - 1
	return -1 if n < 0 else n / p.intervalo


## No preparo os quatro elementos giram em volta dele e fecham no corpo.
func _concentrar(l: Lutador, tempo: float) -> void:
	var p := l.golpe_atual
	if l.passos_no_estado > p.preparo:
		return
	_girar_elementos(l.posicao, 0.5 + 1.5 * (1.0 - float(l.passos_no_estado) / p.preparo), tempo)


func _girar_elementos(centro: Vector3, raio: float, tempo: float) -> void:
	var cores := [[FOGO, BRASA], [AGUA, FUNDO], [Color(0.85, 0.7, 0.5), Color(0.42, 0.3, 0.2)], [VENTO, CEU]]
	for i in 4:
		var a := tempo * 13.0 + i * TAU / 4.0
		var onde := centro + Vector3(cos(a) * raio, 1.4 + 0.5 * sin(tempo * 9.0 + i), sin(a) * raio)
		casa.baforadas.soltar(onde, Vector3.ZERO, cores[i][0], cores[i][1], 0.2, 0.03, 0.2)


func _encenar(l: Lutador, boneco: LutadorVisao, tempo: float, delta: float) -> void:
	var b := casa.baforadas
	match boneco.cena:
		Cenas.ENTRADA:
			if boneco.tempo_cena > 0.0 and boneco.tempo_cena < Cenas.QUEDA:
				for i in 3:
					b.soltar(boneco.global_position + Vector3(randf_range(-0.4, 0.4), 1.0, randf_range(-0.4, 0.4)), Vector3.UP * 3.0, FOGO, BRASA, 0.4, 0.1, 0.35)
			if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
				boneco.amassar(0.3)
				_redemoinho(l.posicao, 1.8)
				b.estourar(34, l.posicao + Vector3.UP * 0.2, Vector3.UP * 0.5, 1.2, 9.0, FOGO, BRASA, 0.4, 0.55, -3.0)
			elif boneco.passou(Cenas.ENTRADA, 0.85):
				b.estourar(12, boneco.mao(true), Vector3.UP, 0.6, 4.0, FOGO, BRASA, 0.26, 0.45, -4.0)
				b.estourar(12, boneco.mao(false), Vector3.UP, 0.6, 4.0, AGUA, FUNDO, 0.24, 0.5, 9.0)
		Cenas.PROVOCACAO:
			if boneco.passou(Cenas.PROVOCACAO, 0.28) or boneco.passou(Cenas.PROVOCACAO, 0.62):
				b.estourar(8, boneco.mao(true), Vector3.UP, 0.5, 3.0, FOGO, BRASA, 0.24, 0.4, -4.0)
		Cenas.VITORIA:
			if EfeitosPoder.as_vezes(50.0, delta):
				_girar_elementos(l.posicao + Vector3.DOWN * 0.75, 1.1, tempo * 0.45)


func _batida(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	var l := luta.lutadores[e.quem]
	if not _usando(l, &"quatro_elementos"):
		return
	var alvo := luta.inimigo_de(l)
	match _qual_batida(l):
		0:
			b.estourar(40, e.posicao, l.direcao * 0.6 + Vector3.UP * 0.4, 1.0, 10.0, FOGO, BRASA, 0.42, 0.5, -4.0)
		1:
			b.estourar(40, e.posicao, Vector3.UP * 0.7, 1.1, 9.0, AGUA, FUNDO, 0.3, 0.55, 16.0)
		2:
			var pedra := _pedras[l.indice]
			pedra.position = Vector3(alvo.posicao.x, alvo.chao if alvo.chao != Mapa.VAZIO else alvo.posicao.y - 1.0, alvo.posicao.z)
			pedra._saiu = false
			pedra.show()
			pedra.estourar()
		3:
			_redemoinho(alvo.posicao, 1.6)
			b.estourar(30, e.posicao, l.direcao * 1.2, 0.8, 14.0, VENTO, CEU, 0.34, 0.45)


func _redemoinho(onde: Vector3, tamanho: float) -> void:
	for i in 14:
		var a := i * TAU / 14.0
		var fora := Vector3(cos(a), 0, sin(a))
		var gira := Vector3(-sin(a), 0.1, cos(a))
		casa.baforadas.soltar(onde + fora * 0.35 * tamanho + Vector3.UP * 0.1, (fora + gira * 1.3) * 4.0 * tamanho, VENTO, CEU, 0.2 * tamanho, 0.05, 0.4)
