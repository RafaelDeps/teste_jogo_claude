class_name Combos
extends RefCounted
## Anda pela arvore de comandos de cada lutador: qual golpe sai agora, e por quanto tempo o combo ainda vale.


## O no que sai se `acao` for apertada agora, ou -1 se ele nao pode.
static func pedir(luta: Luta, l: Lutador, acao: Comando.Acao) -> int:
	var arvore := l.dados.arvore()
	var raiz := ArvoreCombos.AR if l.no_ar() else ArvoreCombos.CHAO
	var no := arvore.nos[l.combo_no]
	var segue := l.combo_no > 0 and no.no_ar == l.no_ar()
	if l.estado == Lutador.Estado.ATACANDO:
		if not l.conectou:
			return -1
		var proximo := arvore.depois(l.combo_no, acao, false) if segue else -1
		if proximo >= 0:
			return proximo
		return arvore.depois(raiz, acao, false) if _sai_da_lista(l, no, segue, acao) else -1
	if segue:
		var proximo := arvore.depois(l.combo_no, acao, l.combo_espera > luta.gerais.ritmo_folga)
		if proximo >= 0:
			return proximo
	return arvore.depois(raiz, acao, false)


## Cancelar para fora da lista so uma vez: um pesado depois de leves, ou um golpe no ar de quem saiu do chao batendo.
static func _sai_da_lista(l: Lutador, no: ArvoreCombos.No, segue: bool, acao: Comando.Acao) -> bool:
	if not (l.golpe_atual.cancela_em & Comando.bit(acao)):
		return false
	if acao == Comando.Acao.PESADO:
		return l.combo_no == 0 or (no.so_leves and not no.fim)
	return l.combo_no > 0 and not segue and not no.no_ar and not no.filhos.is_empty()


static func comecar(luta: Luta, l: Lutador, no: int) -> void:
	var arvore := l.dados.arvore()
	var preso := l.combo_em if arvore.nos[no].toques > 1 and _segurando(luta, l) else -1
	Combate.golpear(luta, l, arvore.nos[no].golpe)
	l.combo_no = no
	l.combo_em = preso


static func acertou(luta: Luta, de: Lutador, em: Lutador, golpe: DadosGolpe) -> void:
	if de.combo_no == 0:
		return
	de.combo_em = em.indice
	var no := de.dados.arvore().nos[de.combo_no]
	# No ar, acertar segura tambem quem bate: sem isto os dois se separam entre um golpe e outro.
	if de.no_ar() and no.no_ar and (no.fim or not no.filhos.is_empty()) and not (golpe is DadosAssinatura and golpe.puxa):
		de.velocidade.y = luta.gerais.ar_sustenta


## Entre um golpe e outro no ar, depois de acertar: cai devagar, como quem ainda bate.
static func no_alto(l: Lutador) -> bool:
	return l.combo_no > 0 and l.combo_espera > 0 and l.combo_em >= 0 and l.estado == Lutador.Estado.LIVRE


## Esperando com uma pausa ainda possivel?
static func esperando(l: Lutador) -> bool:
	return l.combo_no > 0 and l.combo_espera > 0 and l.estado == Lutador.Estado.LIVRE and l.dados.arvore().nos[l.combo_no].tem_pausa


## Enquanto `l` espera a primeira metade da pausa, e ate chegar o golpe que ele apertou nela, quem ele acertou nao se solta.
static func segurar(luta: Luta, l: Lutador) -> void:
	if l.combo_em < 0:
		return
	var golpeando := l.estado == Lutador.Estado.ATACANDO and not l.ja_acertou and l.passos_no_estado <= l.golpe_atual.preparo + l.golpe_atual.ativo
	if not golpeando and not _segurando(luta, l):
		return
	var preso := luta.lutadores[l.combo_em]
	if preso.estado == Lutador.Estado.ATORDOADO and preso.preso_por == l.indice:
		preso.duracao = maxi(preso.duracao, preso.passos_no_estado + 1)


static func _segurando(luta: Luta, l: Lutador) -> bool:
	return esperando(l) and l.combo_espera < luta.gerais.ritmo_folga + luta.gerais.ritmo_pausa / 2 + 1


## Um passo da espera entre um golpe e outro.
static func contar(luta: Luta, l: Lutador) -> void:
	if l.combo_no == 0 or l.estado != Lutador.Estado.LIVRE:
		return
	var no := l.dados.arvore().nos[l.combo_no]
	l.combo_espera += 1
	if no.no_ar != l.no_ar() or l.combo_espera > luta.gerais.ritmo_folga + (luta.gerais.ritmo_pausa if no.tem_pausa else 0):
		largar(l)
	elif no.tem_pausa and l.combo_espera == luta.gerais.ritmo_folga + 1:
		luta.avisar(Evento.Tipo.RITMO_ABRIU, l.indice, l.posicao)


## O golpe acabou sem outro em cima: comeca a espera, se ainda ha para onde ir.
static func acabou(l: Lutador, pegou: bool) -> void:
	l.combo_espera = 1
	if not pegou:
		l.combo_em = -1
	if l.combo_no > 0 and l.dados.arvore().nos[l.combo_no].filhos.is_empty():
		largar(l)


static func largar(l: Lutador) -> void:
	l.combo_no = 0
	l.combo_espera = 0
	l.combo_em = -1
