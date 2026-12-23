class_name DadosBot
extends Resource
## O que muda entre as dificuldades. Vida e dano nunca mudam.

## Passos entre algo acontecer e o bot enxergar.
@export var atraso := 0
## Chance de errar a escolha, de 0 a 1.
@export var erro := 0.0
## Chance de tentar defender no ultimo instante um golpe que viu a tempo, de 0 a 1.
@export var defesa_perfeita := 0.0
## Chance de usar um poder pronto que serve para a situacao, de 0 a 1.
@export var poder := 0.0
## Quantos golpes leves emenda.
@export var combo := 4
## Passos entre decisoes.
@export var ritmo := 12
