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
	var p := KitArsenal.escolher(luta, l, l.dados.poderes[i])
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
	if p == null or not l.estado in [Lutador.Estado.ATACANDO, Lutador.Estado.MERGULHADO]:
		return
	match p.nome:
		&"fogo":
			KitElementos.fogo(luta, l, p)
		&"agua":
			KitElementos.agua(luta, l, p)
		&"rajada":
			KitTinta.rajada(luta, l, p)
		&"lata":
			KitTinta.lata(luta, l, p)
		&"mergulho":
			KitTinta.mergulhar(luta, l, p)
		&"escopeta":
			KitArsenal.escopeta(luta, l, p)
		&"torreta":
			KitArsenal.plantar(luta, l, p)


## Primeiro passo depois do preparo.
static func na_hora(l: Lutador, p: DadosPoder) -> bool:
	return l.passos_no_estado == p.preparo + 1


static func _condicao(luta: Luta, l: Lutador, p: DadosPoder) -> bool:
	if p.nome == &"mergulho":
		return KitTinta.mais_perto(luta, l.indice, l.posicao) != null
	return true
