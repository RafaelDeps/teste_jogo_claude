class_name DadosGerais
extends Resource
## Valores que valem para todos. Os numeros moram em dados/geral.tres.

@export var vida := 0.0
@export_group("Movimento")
@export var velocidade := 0.0
@export var passos_aceleracao := 0
@export var passos_aceleracao_ar := 0
@export var gravidade := 0.0
## Parte da gravidade que vale para quem golpeia no ar.
@export var gravidade_golpeando := 0.0
@export var forca_pulo := 0.0
@export var altura_maxima := 0.0
@export_group("Dash")
@export var dash_passos := 0
@export var dash_velocidade := 0.0
@export var dash_imune := 0
@export var dash_cargas := 0
@export var dash_recarga := 0
## Passo do dash a partir do qual ele aceita golpe.
@export var dash_cancela := 0
@export_group("Combate")
## Depois do golpe: passos em que o proximo ainda conta como seguido, e passos da pausa que vem em seguida.
@export var ritmo_folga := 4
@export var ritmo_pausa := 18
## Subida, em m/s, de quem acerta no ar no meio de um combo. Segura os dois la em cima.
@export var ar_sustenta := 4.0
@export var guarda_comando := 0
## Parte do dano que passa pela defesa: de habilidade, e de golpe comum.
@export var defesa_passa_poder := 0.0
@export var defesa_passa_comum := 0.0
@export var defesa_presa := 0
## Passos em que o parry vale, e passos aberto se nada veio.
@export var parry_janela := 0
@export var parry_erro := 0
## Ganho de especial e congelada de um parry.
@export var parry_especial := 0.0
@export var parry_pausa := 0
@export var exposto := 0
@export var levantar := 0
@export_group("Muro")
@export var muro_dano := 0.0
@export var muro_volta := 0.0
@export var muro_subida := 0.0
@export_group("Provocacao")
@export var provocar_passos := 0
## Quanto da barra de especial ganha quem termina de provocar.
@export var provocar_especial := 0.0
@export_group("Combo")
## Acertos com dano cheio antes de a queda comecar.
@export var combo_livre := 0
@export var combo_queda := 0.0
@export var combo_minimo := 0.0
@export var combo_max_acertos := 0
@export var combo_max_passos := 0
@export_group("Arena")
@export var raio_arena := 0.0
@export var raio_corpo := 0.0
@export var altura_corpo := 0.0
@export var distancia_inicial := 0.0
@export_group("Partida")
@export var passos_round := 0
@export var passos_abertura := 0
@export var passos_fim_round := 0
@export var rounds_para_vencer := 0
@export var vida_desempate := 0.0


func validar() -> PackedStringArray:
	var p := PackedStringArray()
	for campo: StringName in [&"vida", &"velocidade", &"gravidade", &"forca_pulo", &"dash_passos",
			&"dash_cargas", &"raio_arena", &"raio_corpo", &"altura_corpo", &"passos_round",
			&"rounds_para_vencer", &"vida_desempate", &"passos_aceleracao", &"passos_aceleracao_ar", &"parry_janela"]:
		if get(campo) <= 0:
			p.append("%s deve ser maior que zero" % campo)
	for campo: StringName in [&"defesa_passa_poder", &"defesa_passa_comum"]:
		if get(campo) < 0.0 or get(campo) > 1.0:
			p.append("%s deve ficar entre 0 e 1" % campo)
	if parry_erro < 0:
		p.append("parry_erro nao pode ser negativo")
	return p
