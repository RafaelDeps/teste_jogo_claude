class_name Provocacao
extends RefCounted
## Provocar: ficar parado e exposto por um instante em troca de especial.


static func pode(l: Lutador) -> bool:
	return l.estado == Lutador.Estado.LIVRE and not l.no_ar()


static func comecar(luta: Luta, l: Lutador) -> void:
	l.mudar(Lutador.Estado.PROVOCANDO, luta.gerais.provocar_passos)


## Chegou ao fim sem apanhar. Depois do gongo nao vale mais.
static func completar(luta: Luta, l: Lutador) -> void:
	if luta.partida.fase != Partida.Fase.LUTANDO:
		return
	Especial.ganhar(l, luta.gerais.provocar_especial)
	luta.avisar(Evento.Tipo.PROVOCOU, l.indice, l.posicao, luta.gerais.provocar_especial)


## Um golpe acertou: se ele provocava, perde tudo.
static func interromper(luta: Luta, l: Lutador) -> void:
	if l.estado == Lutador.Estado.PROVOCANDO:
		luta.avisar(Evento.Tipo.PROVOCACAO_FALHOU, l.indice, l.posicao)
