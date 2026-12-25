class_name Assinatura
extends RefCounted
## Golpe proprio no fim de um combo: onde pega, quantas batidas da e como leva o corpo de quem bate.


static func comecar(luta: Luta, l: Lutador, p: DadosAssinatura) -> void:
	if p.chama > 0.0:
		KitSucateiro.chamar(luta, l, p.chama, p.chama)
	if p.lugar != DadosAssinatura.Lugar.NO_CHAO:
		return
	# O lugar fica marcado no comeco: quem sai de cima escapa.
	var alvo := luta.inimigo_de(l)
	var ate := Alvo.plano(alvo.posicao - l.posicao).limit_length(p.distancia)
	var chao := alvo.chao if alvo.chao != Mapa.VAZIO else l.posicao.y
	l.destino = Vector3(l.posicao.x + ate.x, chao, l.posicao.z + ate.z)


static func agir(luta: Luta, l: Lutador, p: DadosAssinatura) -> void:
	if Poder.na_hora(l, p) and (p.atravessa or p.impulso < 0.0):
		l.recuo = l.direcao * p.impulso
		l.passos_recuo = Movimento.PASSOS_RECUO
	if p.puxa and l.golpe_ativo() and l.no_ar():
		l.velocidade.y = minf(l.velocidade.y, p.arremesso.y)
	if p.efeito_passos > 0 and not l.emergiu and l.passos_no_estado > p.preparo and not (p.puxa and l.no_ar()):
		# Quem cai so pinta quando chega no chao.
		l.emergiu = true
		var onde := centro(l, p)
		Efeitos.pintar(luta, l.indice, p, Vector3(onde.x, l.destino.y if p.lugar == DadosAssinatura.Lugar.NO_CHAO else l.posicao.y, onde.z), p.efeito_raio)


static func centro(l: Lutador, p: DadosAssinatura) -> Vector3:
	match p.lugar:
		DadosAssinatura.Lugar.EM_VOLTA:
			return l.posicao + Vector3.UP * p.altura
		DadosAssinatura.Lugar.NO_CHAO:
			return l.destino + Vector3.UP * p.altura
	return l.posicao + l.direcao * p.alcance + Vector3.UP * p.altura


## `em` acabou de ser jogado por `de` para tras: passa por cima, sem esbarrar.
static func por_cima(de: Lutador, em: Lutador) -> bool:
	var p := de.golpe_atual as DadosAssinatura
	return p != null and p.arremesso.x < 0.0 and em.estado == Lutador.Estado.ARREMESSADO and em.preso_por == de.indice and de.feridos.has(em.indice)


## Em volta dele, cada um e jogado para o seu lado.
static func rumo(de: Lutador, em: Lutador, p: DadosAssinatura) -> Vector3:
	var fora := Alvo.plano(em.posicao - de.posicao)
	return fora.normalized() if p.lugar == DadosAssinatura.Lugar.EM_VOLTA and fora.length() > 0.05 else de.direcao


## Qual batida esta valendo agora, contando de zero.
static func batida(l: Lutador, p: DadosAssinatura) -> int:
	return 0 if p.batidas <= 1 else clampi((l.passos_no_estado - p.preparo - 1) / p.intervalo, 0, p.batidas - 1)
