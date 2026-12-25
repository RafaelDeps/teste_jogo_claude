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
			var alvo := Vector3(c.mover.x, 0, c.mover.y) * l.corrida(g) * KitTinta.ritmo(luta, l) * Condicoes.ritmo(l) * KitEntregadora.ritmo(l)
			if l.pressa > 0:
				alvo *= l.pressa_fator
			plano = plano.move_toward(alvo, l.corrida(g) / passos)
		Lutador.Estado.ATACANDO:
			if not l.no_ar() and not ((KitCampea.pisando(l) or KitMaldita.saltando(l)) and l.velocidade.y > 0.0):
				var passos := l.golpe_atual.preparo + l.golpe_atual.ativo
				var andando := l.passos_no_estado <= passos
				plano = l.direcao * (l.golpe_atual.avanco * PASSOS_POR_SEGUNDO / passos if andando else 0.0)
			plano = _impulso(l, plano)
			if KitMotoqueira.correndo(l):
				plano = KitMotoqueira.rodar(luta, l)
			if (l.golpe_atual is DadosAssinatura or KitMotoqueira.empinando(l)) and luta.config.mapa and not l.no_ar() and plano != Vector3.ZERO:
				var ali := l.posicao + plano / PASSOS_POR_SEGUNDO
				if Mapa.chao(luta, ali, ali.y + Mapa.DEGRAU, 0.0) == Mapa.VAZIO:
					plano = Vector3.ZERO
		Lutador.Estado.DASH:
			l.velocidade.y = 0.0
		Lutador.Estado.APARANDO when l.no_ar():
			pass
		Lutador.Estado.ARREMESSADO, Lutador.Estado.PUXADO:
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
	if not luta.efeitos.is_empty():
		var puxao := KitApostador.puxao(luta, l)
		if puxao != Vector3.ZERO:
			l.posicao += puxao / PASSOS_POR_SEGUNDO
			l.derrubado_por = KitApostador.buraco_perto(luta, l).dono
	l.posicao += KitSucateiro.arrastar(l)


## Avanco de uma arma durante o golpe, ou coice depois do tiro.
static func _impulso(l: Lutador, plano: Vector3) -> Vector3:
	if l.passos_recuo > 0:
		l.passos_recuo -= 1
		return l.recuo * PASSOS_POR_SEGUNDO / PASSOS_RECUO
	var p := l.golpe_atual as DadosPoder
	if p == null or p.impulso <= 0.0 or (p is DadosAssinatura and p.atravessa):
		return plano
	if l.golpe_ativo() and not l.ja_acertou:
		return l.direcao * p.impulso * PASSOS_POR_SEGUNDO / p.ativo
	return Vector3.ZERO


static func pular(luta: Luta, l: Lutador) -> void:
	l.pulos_restantes -= 1
	Combos.largar(l)
	l.mudar(Lutador.Estado.LIVRE)
	l.velocidade.y = luta.gerais.forca_pulo
	luta.avisar(Evento.Tipo.PULO, l.indice, l.posicao)


static func dash(luta: Luta, l: Lutador, c: Comando) -> void:
	var g := luta.gerais
	gastar_dash(g, l)
	l.mudar(Lutador.Estado.DASH, g.dash_passos)
	l.velocidade = rumo_do_dash(l, c) * g.dash_velocidade
	Corrente.mirar(l)
	luta.avisar(Evento.Tipo.DASH, l.indice, l.posicao)


static func gastar_dash(g: DadosGerais, l: Lutador) -> void:
	l.cargas_dash -= 1
	if l.recarga_dash == 0:
		l.recarga_dash = l.recarga_do_dash(g)


## Sem direcao apertada, o dash vai para a frente.
static func rumo_do_dash(l: Lutador, c: Comando) -> Vector3:
	var rumo := Vector3(c.mover.x, 0, c.mover.y)
	return rumo.normalized() if rumo.length() > 0.1 else l.direcao


static func olhar_para(l: Lutador, alvo: Vector3) -> void:
	var rumo := Vector3(alvo.x - l.posicao.x, 0, alvo.z - l.posicao.z)
	if rumo.length() > 0.05:
		l.direcao = rumo.normalized()


static func _cair(g: DadosGerais, l: Lutador) -> void:
	if l.estado in [Lutador.Estado.DASH, Lutador.Estado.PUXADO, Lutador.Estado.AGARRADO]:
		return
	var parado := not l.no_ar() and l.velocidade.y <= 0.0
	if parado and l.estado != Lutador.Estado.ARREMESSADO:
		l.velocidade.y = 0.0
		return
	if KitCampea.pisando(l):
		l.velocidade.y -= g.gravidade * KitCampea.peso(l) / PASSOS_POR_SEGUNDO
		return
	var flutua := l.no_ar() and (l.estado in [Lutador.Estado.ATACANDO, Lutador.Estado.ATORDOADO] or Combos.no_alto(l))
	l.velocidade.y -= g.gravidade * (g.gravidade_golpeando if flutua else 1.0) / PASSOS_POR_SEGUNDO
