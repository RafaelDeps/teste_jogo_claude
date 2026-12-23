class_name Arena
extends RefCounted
## Chao, muro redondo e corpos que nao se atravessam.

const VOLTAS_SEPARACAO := 6


static func limitar(luta: Luta) -> void:
	for l in luta.lutadores:
		_chao(luta, l)
		_muro(luta, l)
	_separar(luta)


static func _chao(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	if l.posicao.y > g.altura_maxima:
		l.posicao.y = g.altura_maxima
		l.velocidade.y = minf(l.velocidade.y, 0.0)
	if l.posicao.y > 0.0 or l.velocidade.y > 0.0:
		return
	var caiu := l.velocidade.y < 0.0
	l.posicao.y = 0.0
	l.velocidade.y = 0.0
	if not caiu:
		return
	l.pulos_restantes = l.dados.pulos
	Corrente.renovar(l)
	luta.avisar(Evento.Tipo.ATERRISSOU, l.indice, l.posicao)
	if l.estado == Lutador.Estado.ARREMESSADO:
		l.velocidade = Vector3.ZERO
		l.mudar(Lutador.Estado.LEVANTANDO, g.levantar)


static func _muro(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	var fora := Vector3(l.posicao.x, 0, l.posicao.z)
	if fora.length() <= g.raio_arena - g.raio_corpo:
		return
	var normal := fora.normalized()
	_prender(g, l)
	var contra := l.velocidade.dot(normal)
	if contra <= 0.0:
		return
	if l.estado == Lutador.Estado.ARREMESSADO and not l.bateu_no_muro:
		l.bateu_no_muro = true
		l.vida = maxf(0.0, l.vida - g.muro_dano)
		var volta := Vector3(l.velocidade.x, 0, l.velocidade.z) - 2.0 * contra * normal
		l.velocidade = volta * g.muro_volta + Vector3.UP * g.muro_subida
		luta.avisar(Evento.Tipo.BATEU_NO_MURO, l.indice, l.posicao, contra)
	else:
		l.velocidade -= contra * normal


static func _prender(g: DadosGerais, l: Lutador) -> void:
	var limite := g.raio_arena - g.raio_corpo
	var plano := Vector2(l.posicao.x, l.posicao.z).limit_length(limite)
	l.posicao.x = plano.x
	l.posicao.z = plano.y


static func _separar(luta: Luta) -> void:
	var g := luta.gerais
	var a := luta.lutadores[0]
	var b := luta.lutadores[1]
	for l: Lutador in [a, b]:
		if l.estado in [Lutador.Estado.DASH, Lutador.Estado.DERROTADO, Lutador.Estado.MERGULHADO, Lutador.Estado.PUXADO]:
			return
	if absf(a.posicao.y - b.posicao.y) >= g.altura_corpo:
		return
	for i in VOLTAS_SEPARACAO:
		var entre := Vector3(b.posicao.x - a.posicao.x, 0, b.posicao.z - a.posicao.z)
		var falta := 2.0 * g.raio_corpo - entre.length()
		if falta <= 0.0001:
			return
		var eixo := entre.normalized() if entre.length() > 0.001 else a.direcao
		a.posicao -= eixo * falta / 2.0
		b.posicao += eixo * falta / 2.0
		_prender(g, a)
		_prender(g, b)
