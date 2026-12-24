class_name Partida
extends RefCounted
## Rounds, relogio, empates e vencedor.

enum Fase { ABERTURA, LUTANDO, FIM_DE_ROUND, FIM_DE_PARTIDA }

const EMPATES_PARA_DECIDIR := 2
const NUNCA_DEFENDEU := 9999
## Quanto a roda de tres ou quatro e maior que a distancia do duelo.
const AFASTA_A_RODA := 1.7
const RODA_DO_MAPA := [0, 2, 1, 3]

var fase := Fase.LUTANDO
var passos_na_fase := 0
var relogio := 0
## Por time. No duelo, o time e o indice do lutador.
var vitorias := PackedInt32Array([0, 0])
var empates_seguidos := 0
## Time que levou o ultimo round, ou -1.
var levou_o_round := -1
## Time que ganhou.
var vencedor := -1


func preparar_round(luta: Luta) -> void:
	var g := luta.gerais
	relogio = g.passos_round
	passos_na_fase = 0
	luta.pausa = 0
	luta.efeitos.clear()
	luta.rastro.clear()
	while vitorias.size() < luta.quantos_times():
		vitorias.append(0)
	_por_no_lugar(luta)
	for l in luta.lutadores:
		l.velocidade = Vector3.ZERO
		l.vida = g.vida_desempate if empates_seguidos >= EMPATES_PARA_DECIDIR else l.vida_cheia(g)
		l.pulos_restantes = l.dados.pulos
		Corrente.renovar(l)
		l.cargas_dash = g.dash_cargas
		l.recarga_dash = 0
		l.recargas.fill(0)
		for i in l.dados.poderes.size():
			l.guardados[i] = l.dados.poderes[i].cargas
		l.pressa = 0
		l.vida_maxima = l.vida
		l.comando_guardado = Comando.Acao.NENHUMA
		l.dado_guardado = Comando.Acao.NENHUMA
		l.passos_dado = 0
		l.passos_sem_defender = NUNCA_DEFENDEU
		l.janela_parry = 0
		l.parry_livre = false
		l.queima_vezes = 0
		Condicoes.limpar(l)
		l.passos_arma = 0
		l.fio = 0
		l.embalo = 0
		l.trilha = 0
		l.firme = 0
		l.blindado = -1
		l.chapas = 0
		l.arrasto = 0
		KitCapoeirista.parar(l)
		l.preso_na_defesa = 0
		l.passos_recuo = 0
		l.proximo_leve = 0
		l.mudar(Lutador.Estado.LIVRE)
	for l in luta.lutadores:
		l.alvo = Alvo.mais_perto(luta, l)
	if g.passos_abertura > 0:
		fase = Fase.ABERTURA
	else:
		_comecar(luta)


func avancar(luta: Luta) -> void:
	passos_na_fase += 1
	match fase:
		Fase.ABERTURA:
			if passos_na_fase >= luta.gerais.passos_abertura:
				_comecar(luta)
		Fase.LUTANDO:
			relogio -= 1
			_conferir(luta)
		Fase.FIM_DE_ROUND:
			if passos_na_fase >= luta.gerais.passos_fim_round:
				preparar_round(luta)


func resumo() -> int:
	return hash([fase, passos_na_fase, relogio, vitorias, empates_seguidos, vencedor])


func _comecar(luta: Luta) -> void:
	fase = Fase.LUTANDO
	passos_na_fase = 0
	luta.avisar(Evento.Tipo.ROUND_COMECOU, -1)


## O duelo comeca frente a frente. Com mais gente, em roda, com os aliados lado a lado.
func _por_no_lugar(luta: Luta) -> void:
	if luta.config.mapa:
		_nos_lugares_do_mapa(luta)
		return
	var meia := luta.gerais.distancia_inicial / 2.0
	if luta.lutadores.size() > 2:
		meia = minf(meia * AFASTA_A_RODA, luta.gerais.raio_arena - luta.gerais.raio_corpo * 3.0)
	var fila := luta.lutadores.duplicate()
	fila.sort_custom(func(a: Lutador, b: Lutador) -> bool: return a.time < b.time if a.time != b.time else a.indice < b.indice)
	for i in fila.size():
		var l: Lutador = fila[i]
		var fora := Vector3(0, 0, 1.0 if i == 0 else -1.0)
		if fila.size() > 2:
			fora = fora.abs().rotated(Vector3.UP, TAU * i / fila.size())
		l.posicao = fora * meia
		l.direcao = -fora


## Os lugares 0 e 1 sao os do duelo, frente a frente; 2 e 3 ficam entre eles, um de cada lado.
func _nos_lugares_do_mapa(luta: Luta) -> void:
	var lugares := luta.config.mapa.lugares
	var fila := luta.lutadores.duplicate()
	fila.sort_custom(func(a: Lutador, b: Lutador) -> bool: return a.time < b.time if a.time != b.time else a.indice < b.indice)
	for i in fila.size():
		var l: Lutador = fila[i]
		l.posicao = lugares[i if fila.size() == 2 else (i + 2 if lugares.size() >= 6 else RODA_DO_MAPA[i])]
		l.chao = l.posicao.y
		l.seguro = l.posicao
		l.derrubado_por = -1
	for l in luta.lutadores:
		var meio := Vector3.ZERO
		for x in luta.lutadores:
			if x != l:
				meio += x.posicao / (luta.lutadores.size() - 1)
		Movimento.olhar_para(l, meio)


func _conferir(luta: Luta) -> void:
	for l in luta.lutadores:
		if l.vida <= 0.0 and l.estado != Lutador.Estado.DERROTADO:
			l.mudar(Lutador.Estado.DERROTADO)
	var de_pe := {}
	for l in luta.lutadores:
		if l.vida > 0.0:
			de_pe[l.time] = true
	if de_pe.size() > 1 and relogio > 0:
		for l in luta.lutadores:
			if l.vida <= 0.0 and l.passos_no_estado == 1:
				Efeitos.levar_embora(luta, l)
		return
	var ganhou := _quem_guardou_mais(luta)
	for l in luta.lutadores:
		l.comando_guardado = Comando.Acao.NENHUMA
		if l.estado == Lutador.Estado.MERGULHADO:
			# Ninguem mais o tiraria de baixo da tinta.
			l.mudar(Lutador.Estado.LIVRE)
	passos_na_fase = 0
	levou_o_round = ganhou
	fase = Fase.FIM_DE_ROUND
	KitApostador.recolher(luta)
	luta.avisar(Evento.Tipo.ROUND_ACABOU, ganhou)
	if ganhou < 0:
		empates_seguidos += 1
		return
	empates_seguidos = 0
	vitorias[ganhou] += 1
	if vitorias[ganhou] >= luta.gerais.rounds_para_vencer:
		fase = Fase.FIM_DE_PARTIDA
		vencedor = ganhou
		luta.avisar(Evento.Tipo.PARTIDA_ACABOU, ganhou)


## Time com a maior parte da vida que tinha, ou -1 se os melhores empataram.
func _quem_guardou_mais(luta: Luta) -> int:
	var melhor := -1
	var maior := -1.0
	for t in luta.quantos_times():
		var tem := 0.0
		var tinha := 0.0
		for l in luta.lutadores:
			if l.time == t:
				tem += l.vida
				tinha += l.vida_maxima
		var parte := tem / maxf(1.0, tinha)
		if parte == maior:
			melhor = -1
		elif parte > maior:
			maior = parte
			melhor = t
	return melhor
