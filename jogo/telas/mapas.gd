class_name Mapas
extends RefCounted
## Os lugares onde se luta. O nome vazio e o coliseu, que nao precisa de dados.

const COLISEU := ""
const SURPRESA := "surpresa"
const ORDEM: Array[String] = ["", "telhados_cidade", "telhados_japao", "parque", "drive_in", "porto", "barracao", "navio", "laje", "estufa"]


static func carregar(nome: String) -> DadosMapa:
	return null if nome.is_empty() else load("res://dados/mapas/%s.tres" % nome)


static func foto(nome: String) -> String:
	return "res://arte/texturas/mapas/foto_%s.png" % ("coliseu" if nome.is_empty() else nome)


static func rotulo(nome: String) -> String:
	if nome == SURPRESA:
		return "SURPRESA"
	return "COLISEU" if nome.is_empty() else carregar(nome).nome.to_upper()
