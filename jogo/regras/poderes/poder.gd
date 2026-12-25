class_name Poder
extends RefCounted
## Uso, recarga e execucao dos poderes. O que cada um faz mora no kit do lutador.


static func espaco(acao: Comando.Acao) -> int:
	return acao - Comando.Acao.PODER_1


static func pode(luta: Luta, l: Lutador, acao: Comando.Acao) -> bool:
	var i := espaco(acao)
	if i >= l.dados.poderes.size():
		return false
	if KitMotoqueira.freia(l, acao):
		return true
	var p := l.dados.poderes[i]
	var tem := l.guardados[i] > 0 if p.cargas > 1 else l.recargas[i] == 0
	return tem and _condicao(luta, l, p)


## Poder guardado aceita outro aperto assim que o anterior saiu da mao.
static func repete(l: Lutador, acao: Comando.Acao) -> bool:
	if KitMotoqueira.freia(l, acao):
		return true
	var p := l.golpe_atual as DadosPoder
	if p == null or p.cargas <= 1 or acao < Comando.Acao.PODER_1 or acao > Comando.Acao.PODER_3:
		return false
	return l.dados.poderes[espaco(acao)] == p and l.passos_no_estado > p.preparo + 1


## Dado no meio de outro golpe, poder ou especial: sai junto, sem parar o que ele faz.
static func em_paralelo(l: Lutador, acao: Comando.Acao) -> bool:
	if acao < Comando.Acao.PODER_1 or acao > Comando.Acao.PODER_3 or not l.estado in [Lutador.Estado.ATACANDO, Lutador.Estado.EM_ESPECIAL]:
		return false
	var i := espaco(acao)
	return i < l.dados.poderes.size() and l.dados.poderes[i] is DadosDado and l.golpe_atual != l.dados.poderes[i]


static func jogar_junto(luta: Luta, l: Lutador, acao: Comando.Acao) -> void:
	var p: DadosDado = l.dados.poderes[espaco(acao)]
	_gastar(l, espaco(acao), p)
	luta.avisar(Evento.Tipo.PODER_SAIU, l.indice, l.posicao, p.dano, p.nome)
	KitApostador.lancar_dado(luta, l, p)


static func _gastar(l: Lutador, i: int, p: DadosPoder) -> void:
	if p.cargas > 1:
		l.guardados[i] -= 1
	if p.cargas <= 1 or l.recargas[i] == 0:
		l.recargas[i] = p.recarga


static func recarregar(l: Lutador) -> void:
	for i in l.recargas.size():
		if l.recargas[i] == 0:
			continue
		l.recargas[i] -= 1
		if l.recargas[i] > 0 or i >= l.dados.poderes.size() or l.dados.poderes[i].cargas <= 1:
			continue
		l.guardados[i] += 1
		if l.guardados[i] < l.dados.poderes[i].cargas:
			l.recargas[i] = l.dados.poderes[i].recarga


static func usar(luta: Luta, l: Lutador, acao: Comando.Acao) -> void:
	var i := espaco(acao)
	var p := KitVocalista.escolher(luta, l, KitMotoqueira.escolher(l, KitEntregadora.escolher(luta, l, KitArsenal.escolher(luta, l, l.dados.poderes[i]))))
	var vinha := l.direcao
	Combate.golpear(luta, l, p)
	_gastar(l, i, p)
	luta.avisar(Evento.Tipo.PODER_SAIU, l.indice, l.posicao, p.dano, p.nome)
	match p.nome:
		&"terra":
			KitElementos.marcar_terra(luta, l, p)
		&"atalho":
			l.recargas[i] = KitEntregadora.ENTRE
		&"pedestal":
			l.recargas[i] = KitVocalista.ENTRE
		&"cavalo_de_pau":
			KitMotoqueira.escorregar(luta, l, vinha)
		&"surto", &"voltar":
			# Interrompida, nao gasta nada. O descanso comeca quando ela troca.
			l.recargas[i] = 0


## Um passo do poder ou especial em andamento.
static func agir(luta: Luta, l: Lutador) -> void:
	if l.estado == Lutador.Estado.EM_ESPECIAL:
		Especial.agir(luta, l)
		return
	var p := l.golpe_atual as DadosPoder
	if p == null or not l.estado in [Lutador.Estado.ATACANDO, Lutador.Estado.MERGULHADO]:
		return
	if p is DadosAssinatura:
		Assinatura.agir(luta, l, p)
		return
	KitVocalista.pagar(luta, l, p)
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
		&"dado":
			KitApostador.dado(luta, l, p)
		&"cartas":
			KitApostador.cartas(luta, l, p)
		&"corte":
			KitApostador.corte(luta, l, p)
		&"lanca_osso":
			KitInvocadora.lanca(luta, l, p)
		&"lobo", &"urso":
			KitInvocadora.chamar(luta, l, p)
		&"grave":
			KitDj.grave(luta, l, p)
		&"scratch":
			KitDj.scratch(luta, l, p)
		&"caixa_som":
			KitDj.plantar(luta, l, p)
		&"saque", &"contra_corte":
			KitRonin.saque(luta, l, p)
		&"crescente":
			KitRonin.crescente(luta, l, p)
		&"agarrao":
			KitCampea.agarrar(luta, l, p)
		&"arremesso":
			KitCampea.arremessar(luta, l, p)
		&"investida":
			KitCampea.investir(luta, l, p)
		&"pisao":
			KitCampea.pisar(luta, l, p)
		&"rastro":
			KitEntregadora.acender(l, p)
		&"encomenda":
			KitEntregadora.entregar(luta, l, p)
		&"atalho":
			KitEntregadora.marcar(luta, l, p)
		&"retorno":
			KitEntregadora.voltar(luta, l, p)
		&"seringa":
			if na_hora(l, p):
				Efeitos.atirar(luta, l, p, Efeito.Tipo.RAJADA)
		&"frasco":
			KitMedica.jogar(luta, l, p)
		&"adrenalina":
			KitMedica.injetar(luta, l, p)
		&"porta":
			KitSucateiro.jogar(luta, l, p)
		&"ima":
			KitSucateiro.puxar(luta, l, p)
		&"blindagem":
			KitSucateiro.blindar(luta, l, p)
		&"au":
			KitCapoeirista.au(luta, l, p)
		&"arrancada":
			KitMotoqueira.atropelar(luta, l, p)
		&"cavalo_de_pau":
			KitMotoqueira.girar(luta, l, p)
		&"laco":
			KitMotoqueira.lacar(luta, l, p)
		&"empinada":
			KitMotoqueira.empinar(luta, l, p)
		&"gutural":
			KitVocalista.gritar(luta, l, p)
		&"pedestal":
			KitVocalista.lancar(luta, l, p)
		&"volta_pedestal":
			KitVocalista.chamar(luta, l, p)
		&"sangria":
			KitVocalista.sangrar(luta, l, p)
		&"rasgo":
			if na_hora(l, p):
				Efeitos.atirar(luta, l, p, Efeito.Tipo.RAJADA)
		&"coice":
			KitMaldita.coice(luta, l, p)
		&"surto":
			KitMaldita.surtar(luta, l, p)
		&"bote":
			KitMaldita.bote(luta, l, p)
		&"uivo":
			KitDj.grave(luta, l, p)
		&"voltar":
			KitMaldita.voltar(luta, l, p)


## Primeiro passo depois do preparo.
static func na_hora(l: Lutador, p: DadosPoder) -> bool:
	return l.passos_no_estado == p.preparo + 1


static func _condicao(luta: Luta, l: Lutador, p: DadosPoder) -> bool:
	if p.nome == &"mergulho":
		return KitTinta.mais_perto(luta, l.indice, l.posicao) != null
	if p.nome in [&"lobo", &"urso"]:
		return KitInvocadora.dela(luta, l.indice, p.nome) == null
	if p.nome == &"caixa_som":
		return KitDj.dele(luta, l.indice) == null
	if p.nome == &"surto":
		return l.furia >= KitMaldita.MINIMO
	if p.nome == &"voltar":
		return l.fera()
	if p.nome == &"postura":
		return not l.no_ar()
	return true
