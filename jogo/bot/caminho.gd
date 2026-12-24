class_name Caminho
extends RefCounted
## Ajusta o comando de um bot ao lugar: nao anda para o vao, pula por cima dele e contorna o que e alto demais.

const PASSO := 0.75
## Ate onde ele tenta cruzar, e quanto sobe num pulo.
const CRUZA := 6.4
const SOBE := 2.5
## Descer mais do que isto conta como vao.
const DESCE := 5.0
const DASH := 4.7
const DESVIOS := [0.6, -0.6, 1.2, -1.2, 1.9, -1.9]
const PULA_DE_NOVO := 1.5


static func ajustar(luta: Luta, eu: Lutador, c: Comando, lado: float) -> void:
	if luta.config.mapa == null or not eu.estado in [Lutador.Estado.LIVRE, Lutador.Estado.DASH]:
		return
	if eu.no_ar():
		_no_ar(luta, eu, c)
		return
	if c.mover.length() < 0.1:
		if c.acao == Comando.Acao.DASH and not _tem_chao(luta, eu.posicao + eu.direcao * DASH, eu.posicao.y):
			c.acao = Comando.Acao.NENHUMA
		return
	var rumo := c.mover.normalized()
	var frente := _ponto(eu.posicao, rumo, PASSO)
	if c.acao == Comando.Acao.DASH and not _tem_chao(luta, _ponto(eu.posicao, rumo, DASH), eu.posicao.y):
		c.acao = Comando.Acao.NENHUMA
	if _parede(luta, eu, frente):
		_passar_da_parede(luta, eu, c, rumo, lado)
	elif not _tem_chao(luta, frente, eu.posicao.y):
		if _do_outro_lado(luta, eu.posicao, rumo, eu.posicao.y + SOBE) > 0.0:
			c.acao = Comando.Acao.PULO
		else:
			_desviar(luta, eu, c, rumo, lado)


## Sobre o vao, segue ate o chao mais perto; caindo, gasta o pulo e o dash para chegar.
static func _no_ar(luta: Luta, eu: Lutador, c: Comando) -> void:
	if eu.chao != Mapa.VAZIO and eu.posicao.y - eu.chao < DESCE:
		return
	var rumo := c.mover.normalized() if c.mover.length() > 0.1 else Vector2(eu.velocidade.x, eu.velocidade.z).normalized()
	if rumo == Vector2.ZERO or _do_outro_lado(luta, eu.posicao, rumo, eu.posicao.y + 1.0) <= 0.0:
		var volta := eu.seguro - eu.posicao
		rumo = Vector2(volta.x, volta.z).normalized()
	c.mover = rumo
	if c.acao in [Comando.Acao.LEVE, Comando.Acao.PESADO, Comando.Acao.PROVOCAR]:
		c.acao = Comando.Acao.NENHUMA
	if eu.velocidade.y > PULA_DE_NOVO:
		return
	if eu.pulos_restantes > 0:
		c.acao = Comando.Acao.PULO
	elif eu.cargas_dash > 0 and eu.velocidade.y < 0.0 and eu.posicao.y > eu.seguro.y - 1.0:
		c.acao = Comando.Acao.DASH


static func _passar_da_parede(luta: Luta, eu: Lutador, c: Comando, rumo: Vector2, lado: float) -> void:
	var alto := Mapa.chao(luta, _ponto(eu.posicao, rumo, PASSO + 0.4), eu.posicao.y + SOBE)
	if alto != Mapa.VAZIO and alto > eu.posicao.y + Mapa.DEGRAU:
		c.acao = Comando.Acao.PULO
		return
	_desviar(luta, eu, c, rumo, lado)


static func _desviar(luta: Luta, eu: Lutador, c: Comando, rumo: Vector2, lado: float) -> void:
	for d: float in DESVIOS:
		var outro := rumo.rotated(d * lado)
		var ponto := _ponto(eu.posicao, outro, PASSO)
		if _tem_chao(luta, ponto, eu.posicao.y) and not _parede(luta, eu, ponto):
			c.mover = outro
			return
	c.mover = Vector2.ZERO


## Metros ate o proximo chao em linha reta, ou 0 se nao ha onde pousar.
static func _do_outro_lado(luta: Luta, de: Vector3, rumo: Vector2, alto: float) -> float:
	var longe := PASSO * 2.0
	while longe <= CRUZA:
		var y := Mapa.chao(luta, _ponto(de, rumo, longe), alto, 0.0)
		if y != Mapa.VAZIO and y > de.y - DESCE:
			return longe
		longe += PASSO
	return 0.0


static func _tem_chao(luta: Luta, onde: Vector3, pes: float) -> bool:
	return Mapa.chao(luta, onde, pes) > pes - DESCE


static func _parede(luta: Luta, eu: Lutador, onde: Vector3) -> bool:
	return Mapa.empurrar(luta, onde, luta.gerais.raio_corpo * 0.8, luta.gerais.altura_corpo)[1] != Vector3.ZERO


static func _ponto(de: Vector3, rumo: Vector2, longe: float) -> Vector3:
	return de + Vector3(rumo.x, 0, rumo.y) * longe
