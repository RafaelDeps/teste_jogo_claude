class_name DadosDado
extends DadosPoder
## Dado de sombra: como ele rola e o que cada numero faz. Tempos em passos, distancias em metros.

## O numero precisa ficar a vista por 0,4 s.
const MOSTRA_MINIMO := 24

@export_group("Rolagem")
## Parte da velocidade para cima que sobra num quique.
@export var quique := 0.0
## Parte da velocidade para os lados que sobra em cada toque no chao.
@export var atrito := 0.0
## Contados do primeiro toque no chao: depois disso ele para de qualquer jeito.
@export var passos_rolando := 0
@export var passos_mostrando := 0
@export_group("1, azar")
@export var azar_recuo := 0.0
@export var azar_salto := 0.0
@export var azar_passos := 0
@export_group("2, pressa")
@export var pressa_fator := 0.0
@export var pressa_passos := 0
@export_group("3, cura")
@export var cura := 0.0
@export_group("4, 5 e 6")
@export var leque: DadosPoder
@export var explosao: DadosPoder
@export var buraco: DadosPoder


func validar() -> PackedStringArray:
	var p := super()
	if quique < 0.0 or quique >= 1.0 or atrito < 0.0 or atrito >= 1.0:
		p.append("quique e atrito vao de 0 a menos de 1")
	if passos_rolando < 1:
		p.append("passos_rolando deve ser maior que zero")
	if passos_mostrando < MOSTRA_MINIMO:
		p.append("numero a vista por menos de %d passos" % MOSTRA_MINIMO)
	if azar_passos < 1 or pressa_fator <= 1.0 or pressa_passos < 1 or cura <= 0.0:
		p.append("resultado 1, 2 ou 3 sem efeito")
	if leque == null or explosao == null or buraco == null:
		p.append("falta o poder do 4, do 5 ou do 6")
		return p
	if not leque.aparavel or explosao.aparavel or buraco.aparavel:
		p.append("so as cartas do 4 podem ser aparadas")
	for filho_do_dado: DadosPoder in [leque, explosao, buraco]:
		p.append_array(filho_do_dado.validar())
	return p
