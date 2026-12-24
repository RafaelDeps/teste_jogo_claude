class_name ConfigLuta
extends RefCounted

var gerais: DadosGerais
var lutadores: Array[DadosLutador] = []
## Time de cada lutador. Vazio, cada um por si.
var times := PackedInt32Array()
## Sem mapa, a luta e no coliseu.
var mapa: DadosMapa
