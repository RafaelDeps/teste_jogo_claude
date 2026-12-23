class_name Partida
extends RefCounted
## Rounds, relogio, empates e vencedor.

enum Fase { ABERTURA, LUTANDO, FIM_DE_ROUND, FIM_DE_PARTIDA }

const EMPATES_PARA_DECIDIR := 2
const NUNCA_DEFENDEU := 9999

var fase := Fase.LUTANDO
var passos_na_fase := 0
var relogio := 0
var vitorias := PackedInt32Array([0, 0])
var empates_seguidos := 0
var vencedor := -1


func preparar_round(luta: Luta) -> void:
	var g := luta.gerais
	relogio = g.passos_round
	passos_na_fase = 0
	luta.pausa = 0
	luta.efeitos.clear()
	for l in luta.lutadores:
		var lado := 1.0 if l.indice == 0 else -1.0
		l.posicao = Vector3(0, 0, lado * g.distancia_inicial / 2.0)
		l.direcao = Vector3(0, 0, -lado)
		l.velocidade = Vector3.ZERO
		l.vida = g.vida_desempate if empates_seguidos >= EMPATES_PARA_DECIDIR else g.vida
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
		l.passos_sem_defender = NUNCA_DEFENDEU
		l.janela_parry = 0
		l.parry_livre = false
		l.queima_vezes = 0
		l.passos_arma = 0
		l.preso_na_defesa = 0
		l.passos_recuo = 0
		l.proximo_leve = 0
		l.mudar(Lutador.Estado.LIVRE)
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


func _conferir(luta: Luta) -> void:
	var a := luta.lutadores[0]
	var b := luta.lutadores[1]
	for l in luta.lutadores:
		if l.vida <= 0.0:
			l.mudar(Lutador.Estado.DERROTADO)
	if a.vida > 0.0 and b.vida > 0.0 and relogio > 0:
		return
	var ganhou := -1
	if a.vida != b.vida:
		ganhou = 0 if a.vida > b.vida else 1
	for l in luta.lutadores:
		l.comando_guardado = Comando.Acao.NENHUMA
	passos_na_fase = 0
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
