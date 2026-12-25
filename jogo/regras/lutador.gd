class_name Lutador
extends RefCounted
## Estado de um lutador. So a simulacao muda estes valores.

enum Estado {
	LIVRE, ATACANDO, DASH, DEFENDENDO, ATORDOADO, ARREMESSADO, LEVANTANDO, EXPOSTO, PROVOCANDO,
	MERGULHADO, EM_ESPECIAL, DERROTADO, PUXADO, AGARRADO, APARANDO,
}

var indice: int
var time := 0
## Inimigo que ele mira. Solto, e o que mais esta no olhar, e so serve para o que precisa de alguem.
var alvo := 0
var solto := false
var olhar := Vector3.FORWARD
var dados: DadosLutador

var posicao := Vector3.ZERO
var velocidade := Vector3.ZERO
var direcao := Vector3.FORWARD
var vida := 0.0
var especial := 0.0

var estado := Estado.LIVRE
## 1 no passo em que o estado comeca.
var passos_no_estado := 0
## Duracao dos estados de tempo variavel, como ATORDOADO.
var duracao := 0

var golpe_atual: DadosGolpe
## Combo: no da arvore em que ele esta (0 e nenhum), passos desde o fim do golpe e o inimigo que o golpe pegou. Ver combos.gd.
var combo_no := 0
var combo_espera := 0
var combo_em := -1
var ja_acertou := false
## Ultima batida que pegou alguem, em golpe proprio de varias. Ver assinatura.gd.
var batida := -1
## Acertou sem ser defendido: libera os cancelamentos.
var conectou := false

## A primeira batida do especial pegou: as outras tambem pegam.
var prendeu := false

## Tiros da acao atual que contam como um acerto so.
var salva: Array[bool] = [false]
## Mergulho: onde vai sair, e se ja saiu.
var destino := Vector3.ZERO
var emergiu := false
## Troca quente: ultima arma que acertou e quanto tempo ela ainda vale.
var ultima_arma := &""
var passos_arma := 0
## Quem a acao de agora ja feriu, para golpes que passam por varios.
var feridos := PackedInt32Array()
## Contra-corte: em quem ele vai. -1 e o alvo de sempre.
var corte_em := -1
## Lamina acesa por um parry: passos que faltam. Ver KitRonin.
var fio := 0
## Passos correndo sem parar, e passos que os patins ainda deixam rastro. Ver KitEntregadora.
var embalo := 0
var trilha := 0
## Adrenalina guardada, em passos, e a acao que ela blindou. Ver KitMedica.
var firme := 0
var blindado := -1
## Agarrao: quem ele segura, quem o segura, quem o jogou por ultimo (-1 se ninguem) e se a armadura ja levou o golpe dela.
var segurando := -1
var preso_a := -1
var jogado_por := -1
var couro := false
## Sucata em volta dele: quantos golpes ainda leva, por quanto tempo, e a ultima acao que bateu nela. Ver KitSucateiro.
var chapas := 0
var chapas_passos := 0
var chapa_vez := 0
var chapa_passo := -1000
## Puxado pelo ima: passos que faltam e metros por passo.
var arrasto := 0
var arrasto_por_passo := Vector3.ZERO
## Golpes diferentes em seguida, quantos o de agora ja levou em conta, o ultimo, a acao dele e quanto falta para parar. Ver KitCapoeirista.
var ginga := 0
var ginga_vale := 0
var ginga_golpe := &""
var ginga_acao := -1
var ginga_passos := 0
## Raiva de 0 a 100, a ficha de humana enquanto ela e fera, e as recargas da forma que esta guardada. Ver KitMaldita.
var furia := 0.0
var humana: DadosLutador
var recargas_outra := PackedInt32Array([0, 0, 0])
## Vida gasta que ainda da para trazer de volta batendo. Ver KitVocalista.
var fiado := 0.0
## Quanto ja trouxe de volta na partida, para medir.
var curado := 0.0
## Direcao pedida neste passo, para mirar um arremesso.
var pedido := Vector2.ZERO
## Numero da acao, para um golpe nao ferir a mesma torreta duas vezes.
var acao := 0

var pulos_restantes := 0
var cargas_dash := 0
var recarga_dash := 0
## Corrente: uma por tempo no ar. A janela diz por quantos passos ela ainda segue o rumo do dash.
var corrente_usada := false
var rumo_corrente := Vector3.ZERO
var janela_corrente := 0
var recargas := PackedInt32Array([0, 0, 0])
## Quantos usos de cada poder estao guardados.
var guardados := PackedInt32Array([1, 1, 1])
## Velocidade extra por um tempo.
var pressa := 0
var pressa_fator := 1.0
## Vida com que comecou o round: nenhuma cura passa disso.
var vida_maxima := 0.0

var comando_guardado := Comando.Acao.NENHUMA
var passos_guardado := 0
## Dado pedido no meio de um golpe: espera a parte, para nao apagar o proximo golpe.
var dado_guardado := Comando.Acao.NENHUMA
var passos_dado := 0

## Passos em que o parry ainda vale. Cada acerto renova, para um aperto segurar uma rajada.
var janela_parry := 0
var preso_na_defesa := 0
## Para onde vai o golpe lancado, com altura e tudo.
var mira := Vector3.ZERO
var recuo := Vector3.ZERO
var passos_recuo := 0

## Queimadura: dano aos poucos, sem prender.
var queima_vezes := 0
var queima_falta := 0
var queima_intervalo := 0
var queima_dano := 0.0
var queima_de := 0

## Condicoes: ver condicoes.gd.
var lento := 0
var lento_fator := 1.0
var veneno_vezes := 0
var veneno_falta := 0
var veneno_intervalo := 0
var veneno_dano := 0.0
var veneno_de := 0
var marca := 0
var marca_de := 0

var acertos_recebidos := 0
var passos_preso := 0
## Quem acertou por ultimo.
var preso_por := 0
## Quem o tirou do lugar por ultimo, ate ele pisar firme de novo: se cair do mapa, a queda vale para esse.
var derrubado_por := -1
var bateu_no_muro := false
## Escapou do combo: ninguem acerta ate voltar a ficar livre.
var imune := false


## Altura do chao embaixo dele, ou -INF sobre um vao.
var chao := 0.0
## Ultimo lugar firme em que pisou: quem cai volta para ca.
var seguro := Vector3.ZERO


## Vida de uma barra cheia, mesmo no desempate.
func vida_cheia(g: DadosGerais) -> float:
	return g.vida * dados.fator_vida


## Metros por segundo correndo.
func corrida(g: DadosGerais) -> float:
	return g.velocidade * dados.fator_velocidade


## Passos ate uma carga de dash voltar.
func recarga_do_dash(g: DadosGerais) -> int:
	return maxi(1, roundi(g.dash_recarga * dados.fator_dash))


func fera() -> bool:
	return humana != null


func no_ar() -> bool:
	return posicao.y > chao


## Metros dos pes ao chao.
func altura() -> float:
	return posicao.y - chao


func de_pe() -> bool:
	return vida > 0.0 and estado != Estado.DERROTADO


func mudar(novo: Estado, passos := 0) -> void:
	estado = novo
	acao += 1
	passos_no_estado = 1
	duracao = passos
	segurando = -1
	preso_a = -1
	jogado_por = -1
	couro = false
	if not novo in [Estado.LIVRE, Estado.ATACANDO]:
		Combos.largar(self)
	if not novo in [Estado.ATACANDO, Estado.EM_ESPECIAL, Estado.MERGULHADO]:
		golpe_atual = null
		conectou = false
	if novo == Estado.LIVRE:
		acertos_recebidos = 0
		passos_preso = 0
		bateu_no_muro = false
		imune = false


func vulneravel(g: DadosGerais) -> bool:
	if imune:
		return false
	match estado:
		Estado.DASH:
			return passos_no_estado > g.dash_imune
		Estado.LEVANTANDO, Estado.MERGULHADO, Estado.EM_ESPECIAL, Estado.DERROTADO, Estado.AGARRADO:
			return false
	return true


## Correndo por dentro dos outros no meio de um golpe?
func atravessando() -> bool:
	var p := golpe_atual as DadosPoder
	return p != null and p.atravessa and (passos_recuo > 0 or KitMotoqueira.correndo(self))


## Um golpe que chegar agora e aparado?
func aparando() -> bool:
	return janela_parry > 0 and estado in [Estado.APARANDO, Estado.LIVRE, Estado.DEFENDENDO]


func golpe_ativo() -> bool:
	return (estado == Estado.ATACANDO and passos_no_estado > golpe_atual.preparo
			and passos_no_estado <= golpe_atual.preparo + golpe_atual.ativo)


func resumo() -> int:
	return hash([posicao, velocidade, direcao, vida, especial, estado, passos_no_estado, duracao,
			combo_no, combo_espera, combo_em, batida, ja_acertou, conectou, prendeu, pulos_restantes, cargas_dash, recarga_dash, recargas,
			comando_guardado, passos_guardado, dado_guardado, passos_dado, mira, janela_parry, preso_na_defesa,
			recuo, passos_recuo, destino, emergiu, ultima_arma, passos_arma, queima_vezes, queima_falta, acertos_recebidos, passos_preso, bateu_no_muro, imune,
			corrente_usada, rumo_corrente, janela_corrente, guardados, pressa, pressa_fator, vida_maxima, alvo, solto, olhar, queima_de, preso_por, derrubado_por, chao, seguro,
			feridos, corte_em, fio, embalo, trilha, firme, blindado, segurando, preso_a, jogado_por, couro, pedido, lento, lento_fator, veneno_vezes, veneno_falta, veneno_dano, veneno_de, marca, marca_de, chapas, chapas_passos, chapa_vez, chapa_passo, arrasto, arrasto_por_passo, ginga, ginga_vale, ginga_golpe, ginga_acao, ginga_passos, furia, fera(), recargas_outra, fiado])
