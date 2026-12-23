class_name Poder
extends RefCounted
## Uso, recarga e execucao dos poderes. O que cada um faz mora no kit do lutador.


static func espaco(acao: Comando.Acao) -> int:
	return acao - Comando.Acao.PODER_1


static func pode(luta: Luta, l: Lutador, acao: Comando.Acao) -> bool:
	var i := espaco(acao)
	return i < l.dados.poderes.size() and l.recargas[i] == 0 and _condicao(luta, l, l.dados.poderes[i])


static func usar(luta: Luta, l: Lutador, acao: Comando.Acao) -> void:
	var i := espaco(acao)
	var p := l.dados.poderes[i]
	Combate.golpear(luta, l, p)
	l.recargas[i] = p.recarga
	luta.avisar(Evento.Tipo.PODER_SAIU, l.indice, l.posicao, p.dano, p.nome)
	match p.nome:
		&"terra":
			KitElementos.marcar_terra(luta, l, p)


## Um passo do poder ou especial em andamento.
static func agir(luta: Luta, l: Lutador) -> void:
	if l.estado == Lutador.Estado.EM_ESPECIAL:
		Especial.agir(luta, l)
		return
	var p := l.golpe_atual as DadosPoder
	if l.estado != Lutador.Estado.ATACANDO or p == null:
		return
	match p.nome:
		&"fogo":
			KitElementos.fogo(luta, l, p)
		&"agua":
			KitElementos.agua(luta, l, p)


## Primeiro passo depois do preparo.
static func na_hora(l: Lutador, p: DadosPoder) -> bool:
	return l.passos_no_estado == p.preparo + 1


static func _condicao(_luta: Luta, _l: Lutador, _p: DadosPoder) -> bool:
	return true
