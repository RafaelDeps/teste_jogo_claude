class_name Movimento
extends RefCounted
## Velocidade e posicao de cada estado. Chao, muro e corpos ficam em Arena.

const PASSOS_POR_SEGUNDO := 60.0
## Passos em que o recuo de um golpe comum e distribuido.
const PASSOS_RECUO := 8


static func mover(luta: Luta, l: Lutador, c: Comando) -> void:
	var g := luta.gerais
	var plano := Vector3(l.velocidade.x, 0, l.velocidade.z)
	match l.estado:
		Lutador.Estado.LIVRE:
			var passos := g.passos_aceleracao_ar if l.no_ar() else g.passos_aceleracao
			var alvo := Vector3(c.mover.x, 0, c.mover.y) * g.velocidade * KitTinta.ritmo(luta, l)
			plano = plano.move_toward(alvo, g.velocidade / passos)
		Lutador.Estado.ATACANDO:
			if not l.no_ar():
				var passos := l.golpe_atual.preparo + l.golpe_atual.ativo
				var andando := l.passos_no_estado <= passos
				plano = l.direcao * (l.golpe_atual.avanco * PASSOS_POR_SEGUNDO / passos if andando else 0.0)
			plano = _impulso(l, plano)
		Lutador.Estado.DASH:
			l.velocidade.y = 0.0
		Lutador.Estado.DEFENDENDO when l.no_ar():
			pass
		Lutador.Estado.ARREMESSADO:
			pass
		Lutador.Estado.DERROTADO:
			if not l.no_ar():
				plano = plano.move_toward(Vector3.ZERO, g.velocidade / g.passos_aceleracao)
		_:
			plano = Vector3.ZERO
			if l.passos_recuo > 0:
				l.passos_recuo -= 1
				plano = l.recuo * PASSOS_POR_SEGUNDO / PASSOS_RECUO
	l.velocidade.x = plano.x
	l.velocidade.z = plano.z
	_cair(g, l)
	l.posicao += l.velocidade / PASSOS_POR_SEGUNDO


## Avanco de uma arma durante o golpe, ou coice depois do tiro.
static func _impulso(l: Lutador, plano: Vector3) -> Vector3:
	if l.passos_recuo > 0:
		l.passos_recuo -= 1
		return l.recuo * PASSOS_POR_SEGUNDO / PASSOS_RECUO
	var p := l.golpe_atual as DadosPoder
	if p == null or p.impulso <= 0.0:
		return plano
	if l.golpe_ativo() and not l.ja_acertou:
		return l.direcao * p.impulso * PASSOS_POR_SEGUNDO / p.ativo
	return Vector3.ZERO


static func pular(luta: Luta, l: Lutador) -> void:
	l.pulos_restantes -= 1
	l.mudar(Lutador.Estado.LIVRE)
	l.velocidade.y = luta.gerais.forca_pulo
	luta.avisar(Evento.Tipo.PULO, l.indice, l.posicao)


static func dash(luta: Luta, l: Lutador, c: Comando) -> void:
	var g := luta.gerais
	l.cargas_dash -= 1
	if l.recarga_dash == 0:
		l.recarga_dash = g.dash_recarga
	l.mudar(Lutador.Estado.DASH, g.dash_passos)
	var rumo := Vector3(c.mover.x, 0, c.mover.y)
	l.velocidade = (rumo.normalized() if rumo.length() > 0.1 else l.direcao) * g.dash_velocidade
	luta.avisar(Evento.Tipo.DASH, l.indice, l.posicao)


static func olhar_para(l: Lutador, alvo: Vector3) -> void:
	var rumo := Vector3(alvo.x - l.posicao.x, 0, alvo.z - l.posicao.z)
	if rumo.length() > 0.05:
		l.direcao = rumo.normalized()


static func _cair(g: DadosGerais, l: Lutador) -> void:
	if l.estado == Lutador.Estado.DASH:
		return
	var parado := not l.no_ar() and l.velocidade.y <= 0.0
	if parado and l.estado != Lutador.Estado.ARREMESSADO:
		l.velocidade.y = 0.0
		return
	var flutua := l.no_ar() and l.estado in [Lutador.Estado.ATACANDO, Lutador.Estado.ATORDOADO]
	l.velocidade.y -= g.gravidade * (g.gravidade_golpeando if flutua else 1.0) / PASSOS_POR_SEGUNDO
