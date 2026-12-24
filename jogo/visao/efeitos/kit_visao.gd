class_name KitVisao
extends RefCounted
## Efeitos que saem do corpo de um lutador, sem existir na arena.

## Lutadores que cabem numa luta: cada kit guarda um jogo de pecas para cada um.
const LUGARES := 4

var casa: EfeitosPoder


func montar(em: EfeitosPoder) -> void:
	casa = em


## Outra luta vai comecar: nada da anterior pode sobrar.
func limpar() -> void:
	pass


func reagir(_e: Evento, _luta: Luta) -> void:
	pass


func acompanhar(_l: Lutador, _luta: Luta, _tempo: float, _delta: float) -> void:
	pass
