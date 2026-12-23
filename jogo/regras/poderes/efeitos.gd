class_name Efeitos
extends RefCounted
## Vida de tudo que os poderes deixam na arena.


static func criar(luta: Luta, e: Efeito) -> void:
	luta.efeitos.append(e)
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, e.raio, e.golpe.nome)


## Tiro mirado no corpo do inimigo.
static func atirar(luta: Luta, l: Lutador, p: DadosPoder, tipo: Efeito.Tipo) -> Efeito:
	var boca := l.posicao + l.direcao * p.alcance + Vector3.UP * p.altura
	var e := Efeito.new(tipo, l.indice, p, boca, p.raio, _passos(p, p.distancia))
	var mira := luta.inimigo_de(l).posicao + Vector3.UP * p.altura - boca
	e.velocidade = (mira.normalized() if mira.length() > 0.1 else l.direcao) * p.velocidade_tiro
	criar(luta, e)
	return e


static func avancar(luta: Luta) -> void:
	for e: Efeito in luta.efeitos.duplicate():
		e.idade += 1
		e.passos_restantes -= 1
		var continua := true
		match e.tipo:
			Efeito.Tipo.RAJADA:
				continua = _tiro(luta, e)
			Efeito.Tipo.PEDRA:
				continua = _pedra(luta, e)
		if not continua or e.passos_restantes <= 0:
			luta.efeitos.erase(e)
			luta.avisar(Evento.Tipo.EFEITO_ACABOU, e.dono, e.posicao, e.raio, e.golpe.nome)


static func toca(g: DadosGerais, onde: Vector3, raio: float, alvo: Lutador) -> bool:
	var baixo := alvo.posicao.y + g.raio_corpo
	var alto := alvo.posicao.y + g.altura_corpo - g.raio_corpo
	var perto := Vector3(alvo.posicao.x, clampf(onde.y, baixo, alto), alvo.posicao.z)
	return onde.distance_to(perto) <= raio + g.raio_corpo


static func _tiro(luta: Luta, e: Efeito) -> bool:
	e.posicao += e.velocidade / Movimento.PASSOS_POR_SEGUNDO
	var g := luta.gerais
	if e.posicao.y < 0.0 or Vector2(e.posicao.x, e.posicao.z).length() > g.raio_arena:
		return false
	var dono := luta.lutadores[e.dono]
	var alvo := luta.inimigo_de(dono)
	if not alvo.vulneravel(g) or not toca(g, e.posicao, e.raio, alvo):
		return true
	var rumo := Vector3(e.velocidade.x, 0, e.velocidade.z).normalized()
	match Combate.atingir(luta, dono, alvo, e.golpe, e.posicao, rumo, e.golpe.dano / e.golpe.batidas, e.primeira):
		Combate.Resultado.APARADO:
			_devolver(luta, e, alvo, dono)
			return true
		Combate.Resultado.ACERTOU:
			if dono.golpe_atual == e.golpe:
				dono.conectou = true
			alvo.queima_vezes = maxi(alvo.queima_vezes, e.golpe.queima_vezes)
			if e.golpe.queima_vezes > 0:
				alvo.queima_dano = e.golpe.queima_dano
				alvo.queima_intervalo = e.golpe.queima_intervalo
				alvo.queima_falta = e.golpe.queima_intervalo
	return false


## O tiro aparado troca de dono e volta com alcance para chegar.
static func _devolver(luta: Luta, e: Efeito, novo: Lutador, atirou: Lutador) -> void:
	e.dono = novo.indice
	e.primeira = true
	e.idade = 0
	var mira := atirou.posicao + Vector3.UP * e.golpe.altura - e.posicao
	e.velocidade = mira.normalized() * e.golpe.velocidade_tiro
	e.passos_restantes = _passos(e.golpe, mira.length() + 3.0)
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, e.raio, e.golpe.nome)


static func _pedra(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	if e.idade <= e.golpe.preparo:
		# Quem leva um golpe durante o aviso perde a pedra.
		return dono.golpe_atual == e.golpe
	if e.idade == e.golpe.preparo + 1:
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, e.raio, &"terra_subiu")
	if e.acertou:
		return true
	var g := luta.gerais
	var alvo := luta.inimigo_de(dono)
	var plano := Vector2(alvo.posicao.x - e.posicao.x, alvo.posicao.z - e.posicao.z)
	if plano.length() > e.raio + g.raio_corpo or alvo.posicao.y > KitElementos.ALTURA_DA_PEDRA or not alvo.vulneravel(g):
		return true
	e.acertou = true
	var r := Combate.atingir(luta, dono, alvo, e.golpe, e.posicao + Vector3.UP * 0.6, dono.direcao, e.golpe.dano)
	if r == Combate.Resultado.ACERTOU and dono.golpe_atual == e.golpe:
		dono.conectou = true
	return true


static func _passos(p: DadosPoder, metros: float) -> int:
	return ceili(metros / p.velocidade_tiro * Movimento.PASSOS_POR_SEGUNDO)
