extends GdUnitTestSuite
## A marca que diz se a placa de video ja preparou os desenhos deste jogo neste computador (009).

const PROVISORIO := "user://teste_preparo.cfg"


func before_test() -> void:
	Preparo.arquivo = PROVISORIO
	DirAccess.remove_absolute(PROVISORIO)


func after_test() -> void:
	DirAccess.remove_absolute(PROVISORIO)
	Preparo.arquivo = Preparo.ARQUIVO


func test_sem_marca_precisa_preparar() -> void:
	assert_bool(Preparo.precisa()).is_true()


func test_com_a_marca_igual_nao_precisa() -> void:
	Preparo.anotar()
	assert_bool(Preparo.precisa()).is_false()


func test_jogo_ou_placa_diferente_precisa_de_novo() -> void:
	for chave: String in ["jogo", "placa"]:
		Preparo.anotar()
		var c := ConfigFile.new()
		c.load(PROVISORIO)
		c.set_value("preparo", chave, "outro")
		c.save(PROVISORIO)
		assert_bool(Preparo.precisa()).override_failure_message(chave).is_true()


func test_marca_estragada_precisa_de_novo() -> void:
	var f := FileAccess.open(PROVISORIO, FileAccess.WRITE)
	f.store_string("[[[ nao e isso")
	f.close()
	assert_bool(Preparo.precisa()).is_true()


func test_o_preparo_passa_por_todos_os_lutadores_e_mapas() -> void:
	var lutadores := {}
	var mapas := {}
	for p: Array in Preparo.pares():
		mapas[p[0]] = true
		for nome: String in p[1]:
			lutadores[nome] = true
	assert_int(lutadores.size()).is_equal(Escolha.LUTADORES.size())
	assert_int(mapas.size()).is_equal(Mapas.ORDEM.size())
