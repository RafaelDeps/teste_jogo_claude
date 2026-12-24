class_name Formatos
extends RefCounted
## Quem luta contra quem. O primeiro lutador e sempre do jogador.

const DUELO := "duelo"
const ORDEM: Array[String] = ["duelo", "todos", "2x2", "1x3", "1x2"]
const ROTULOS := { "duelo": "DUELO", "todos": "TODOS CONTRA TODOS", "2x2": "2 CONTRA 2", "1x3": "1 CONTRA 3", "1x2": "1 CONTRA 2" }
const TIMES := { "duelo": [0, 1], "todos": [0, 1, 2, 3], "2x2": [0, 0, 1, 1], "1x3": [0, 1, 1, 1], "1x2": [0, 1, 1] }


static func times(formato: String) -> PackedInt32Array:
	return PackedInt32Array(TIMES[formato])


static func proximo(atual: String) -> String:
	return ORDEM[(ORDEM.find(atual) + 1) % ORDEM.size()]
