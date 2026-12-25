class_name Efeito
extends RefCounted
## Algo que um poder deixou na arena: tiro, pedra, poca, lata ou torreta.

enum Tipo { POCA, LATA, RAJADA, PEDRA, TORRETA, DADO, EXPLOSAO, BURACO, FERA, TRAVESSIA, ANEL, ECO, CAIXA, ONDA, TRILHA, PACOTE, ATALHO, FRASCO, NUVEM, SUCATA, PRENSA, RODA, CHUTE, BOCA, GLOBO, MASTRO, MURO }

## O que fica na arena com vida propria e o inimigo pode quebrar.
const QUEBRAVEIS := [Tipo.TORRETA, Tipo.FERA, Tipo.CAIXA]

var tipo: Tipo
var dono: int
var golpe: DadosPoder
var posicao := Vector3.ZERO
var velocidade := Vector3.ZERO
var raio := 0.0
var passos_restantes := 0
var idade := 0
## Dividida entre os tiros da mesma acao: vira verdadeira quando um acerta, e so esse conta no combo.
var salva: Array[bool] = [false]
## Saiu junto com os outros da mesma salva: um parry vale para todos.
var leque := false
## Voltou num parry: e de quem aparou.
var devolvido := false
var acertou := false
## So no dado: de 1 a 6, se ja parou, e quantos passos a mais mostra antes de agir.
var numero := 0
var parado := false
var tocou := false
var espera := 0
## So no que se quebra.
var vida := 0.0
## Ultima acao que feriu a torreta.
var golpeada_na := -1
## Em que parte da vida dele esta, para feras, pacotes e sucata.
var fase := 0
var na_fase := 0
var direcao := Vector3.FORWARD
var de := Vector3.ZERO
var destino := Vector3.ZERO
## Quem este efeito ja feriu, quando so pode ferir cada um uma vez.
var feridos := PackedInt32Array()


func _init(t: Tipo, quem: int, g: DadosPoder, onde: Vector3, r: float, passos: int) -> void:
	tipo = t
	dono = quem
	golpe = g
	posicao = onde
	raio = r
	passos_restantes = passos


func quebravel() -> bool:
	return tipo in QUEBRAVEIS


func resumo() -> int:
	return hash([tipo, dono, posicao, velocidade, raio, passos_restantes, salva, devolvido, acertou, vida, numero, parado, tocou, espera, fase, na_fase, direcao, destino, feridos])
