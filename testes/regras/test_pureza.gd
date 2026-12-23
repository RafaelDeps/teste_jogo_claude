extends GdUnitTestSuite
## As regras e o bot nao podem depender de tela, som, controle, relogio ou sorteio global.

const PROIBIDOS := [
	"extends Node", "extends CharacterBody", "extends Area", "\\bInput\\b", "\\bInputEvent",
	"\\bEngine\\.", "\\bTime\\.", "\\bOS\\.", "\\bget_tree\\b", "\\bDisplayServer\\b",
	"\\bRenderingServer\\b", "\\bAudioS", "\\brandomize\\(", "(?<![.\\w])randf", "(?<![.\\w])randi",
	"\\bPhysicsServer", "\\bload\\(", "\\bpreload\\(",
]


func test_regras_e_bot_sao_puros() -> void:
	var arquivos: Array[String] = []
	_listar("res://jogo/regras", arquivos)
	_listar("res://jogo/bot", arquivos)
	assert_int(arquivos.size()).is_greater(3)
	var problemas: Array[String] = []
	for caminho in arquivos:
		problemas.append_array(violacoes(FileAccess.get_file_as_string(caminho), caminho))
	assert_array(problemas).is_empty()


func test_o_proprio_detector_acusa_violacao() -> void:
	assert_array(violacoes("var t := Time.get_ticks_msec()", "x")).is_not_empty()
	assert_array(violacoes("var n := randf()", "x")).is_not_empty()
	assert_array(violacoes("var n := rng.randf()", "x")).is_empty()


func violacoes(texto: String, caminho: String) -> Array[String]:
	var achados: Array[String] = []
	for padrao: String in PROIBIDOS:
		if RegEx.create_from_string(padrao).search(texto) != null:
			achados.append("%s usa %s" % [caminho, padrao])
	return achados


func _listar(pasta: String, saida: Array[String]) -> void:
	for sub in DirAccess.get_directories_at(pasta):
		_listar(pasta + "/" + sub, saida)
	for arquivo in DirAccess.get_files_at(pasta):
		if arquivo.ends_with(".gd"):
			saida.append(pasta + "/" + arquivo)
