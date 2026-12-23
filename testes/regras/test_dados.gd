extends GdUnitTestSuite
## Valida os arquivos de equilibrio de verdade, em dados/.


func test_todos_os_arquivos_sao_validos() -> void:
	var problemas: Array[String] = []
	var total := 0
	for pasta: String in ["res://dados", "res://dados/golpes", "res://dados/lutadores"]:
		for arquivo in DirAccess.get_files_at(pasta):
			if not arquivo.ends_with(".tres"):
				continue
			total += 1
			var r := load(pasta + "/" + arquivo)
			assert_object(r).is_not_null()
			for p: String in r.validar():
				problemas.append(arquivo + ": " + p)
	assert_int(total).is_greater_equal(8)
	assert_array(problemas).is_empty()


func test_validacao_acusa_golpe_sem_tempo() -> void:
	var g := DadosGolpe.new()
	g.preparo = 0
	assert_array(Array(g.validar())).is_not_empty()


func test_so_lutador_de_treino_pode_nao_ter_poderes() -> void:
	var l: DadosLutador = load("res://dados/lutadores/boneco.tres").duplicate()
	assert_array(Array(l.validar())).is_empty()
	l.treino = false
	assert_array(Array(l.validar())).is_not_empty()


func test_combo_de_4_leves_encaixa_com_os_tempos_reais() -> void:
	var l: DadosLutador = load("res://dados/lutadores/boneco.tres")
	assert_int(l.leves.size()).is_equal(4)
	for i in 3:
		var atual := l.leves[i]
		var chegada := (atual.ativo - 1) + l.leves[i + 1].preparo + 1
		assert_int(chegada).is_less(atual.atordoamento)
