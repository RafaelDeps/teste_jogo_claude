extends GdUnitTestSuite
## O que o jogador le fica em portugues do Brasil: nada de "tu", "teu" ou "ganhaste".

const FORA := "(?i)\\b(tu|teu|teus|tua|tuas|contigo|(?!guindaste\\b)[a-z]+aste|[a-z]+este[!?]|ecrã|equipa|utilizador|escolhe o)\\b"


func test_nenhum_texto_de_portugal() -> void:
	var texto := RegEx.create_from_string("\"([^\"]*)\"")
	var fora := RegEx.create_from_string(FORA)
	var achados := PackedStringArray()
	for caminho in _arquivos("res://jogo") + _arquivos("res://dados"):
		var numero := 0
		for linha in FileAccess.get_file_as_string(caminho).split("\n"):
			numero += 1
			for t in texto.search_all(linha):
				if fora.search(t.get_string(1)):
					achados.append("%s:%d %s" % [caminho, numero, t.get_string(1)])
	assert_array(achados).is_empty()


func _arquivos(pasta: String) -> PackedStringArray:
	var saida := PackedStringArray()
	for nome in DirAccess.get_files_at(pasta):
		if nome.get_extension() in ["gd", "tscn", "tres"]:
			saida.append(pasta.path_join(nome))
	for nome in DirAccess.get_directories_at(pasta):
		saida.append_array(_arquivos(pasta.path_join(nome)))
	return saida
