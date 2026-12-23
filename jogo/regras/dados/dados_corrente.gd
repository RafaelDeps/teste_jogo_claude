class_name DadosCorrente
extends Resource
## Terceiro pulo que puxa o lutador. Tempos em passos, velocidades em m/s.

@export_group("Para cima")
@export var passos_cima := 0
@export var velocidade_cima := 0.0
## Velocidade para cima que sobra quando a puxada acaba.
@export var saida_cima := 0.0
@export_group("Para o lado do dash")
@export var passos_lado := 0
@export var velocidade_lado := 0.0
## Passos depois do dash em que a corrente ainda vai para o lado dele.
@export var janela := 0
## Passos em que um dash ainda vira para o lado a corrente que saiu para cima.
@export var troca := 0


func validar() -> PackedStringArray:
	var p := PackedStringArray()
	for campo: StringName in [&"passos_cima", &"velocidade_cima", &"saida_cima", &"passos_lado", &"velocidade_lado"]:
		if get(campo) <= 0:
			p.append("corrente: %s deve ser maior que zero" % campo)
	if janela < 0 or troca < 0:
		p.append("corrente: janela ou troca negativa")
	return p
