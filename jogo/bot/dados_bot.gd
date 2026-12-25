class_name DadosBot
extends Resource
## O que muda entre as dificuldades. Vida e dano nunca mudam.

enum Repertorio { LEVES, SEM_PAUSA, TUDO }

## Passos entre algo acontecer e o bot enxergar.
@export var atraso := 0
## Chance de errar a escolha, de 0 a 1.
@export var erro := 0.0
## Chance de tentar aparar um golpe que viu a tempo, de 0 a 1.
@export var parry := 0.0
## Chance de usar um poder pronto que serve para a situacao, de 0 a 1.
@export var poder := 0.0
## Quantos golpes leves emenda.
@export var combo := 4
## Passos entre decisoes.
@export var ritmo := 12
## Quais comandos da lista de combos ele sabe. Quem nao tem lista ignora.
@export var repertorio := Repertorio.LEVES
## Ve o inimigo parado no meio de um combo e se protege do golpe que vem depois.
@export var le_pausa := false
