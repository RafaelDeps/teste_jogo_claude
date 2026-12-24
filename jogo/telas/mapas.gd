class_name Mapas
extends RefCounted
## Os lugares onde se luta. O nome vazio e o coliseu, que nao precisa de dados.

const COLISEU := ""
const SURPRESA := "surpresa"
const ORDEM: Array[String] = [""]


static func carregar(nome: String) -> DadosMapa:
	return null if nome.is_empty() else load("res://dados/mapas/%s.tres" % nome)


static func rotulo(nome: String) -> String:
	if nome == SURPRESA:
		return "SURPRESA"
	return "COLISEU" if nome.is_empty() else carregar(nome).nome.to_upper()
