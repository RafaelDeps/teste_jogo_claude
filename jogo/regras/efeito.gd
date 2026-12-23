class_name Efeito
extends RefCounted
## Algo que um poder deixou na arena: tiro, pedra, poca, lata ou torreta.

enum Tipo { POCA, LATA, RAJADA, PEDRA, TORRETA }

var tipo: Tipo
var dono: int
var golpe: DadosPoder
var posicao := Vector3.ZERO
var velocidade := Vector3.ZERO
var raio := 0.0
var passos_restantes := 0
var idade := 0
## Batida que conta como acerto no combo; as outras da mesma acao nao contam.
var primeira := true
var acertou := false
## So na torreta.
var vida := 0.0


func _init(t: Tipo, de: int, g: DadosPoder, onde: Vector3, r: float, passos: int) -> void:
	tipo = t
	dono = de
	golpe = g
	posicao = onde
	raio = r
	passos_restantes = passos


func resumo() -> int:
	return hash([tipo, dono, posicao, velocidade, raio, passos_restantes, primeira, acertou, vida])
