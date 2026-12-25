extends GdUnitTestSuite
## Tudo que o jogo usa fica na memoria desde a abertura, para nada travar no meio (009).


func before_test() -> void:
	Estoque.esvaziar()


func after_test() -> void:
	Estoque.esvaziar()


func test_acha_tudo_que_a_luta_e_as_telas_usam() -> void:
	var todos := Estoque.achar()
	for nome in Escolha.LUTADORES:
		assert_array(todos).contains([LutadorVisao.MODELOS % nome, CorpoOssos.COR % nome, CorpoOssos.RELEVO % nome, LutaVisao.LUTADORES % nome])
	for nome in Mapas.ORDEM:
		assert_array(todos).contains([Mapas.foto(nome)])
	assert_array(todos).contains(["res://arte/modelos/efeitos/feras.glb", "res://arte/modelos/efeitos/efeitos.glb", "res://jogo/visao/mapas/porto.tscn", "res://dados/mapas/porto.tres",
			"res://arte/sons/gongo.wav", "res://jogo/visao/shaders/pintado.gdshader", "res://jogo/telas/luta.tscn"])
	for caminho in todos:
		assert_bool(ResourceLoader.exists(caminho)).override_failure_message(caminho).is_true()


func test_modelos_guardados_ficam_de_fora() -> void:
	assert_array(Array(Estoque.achar()).filter(func(c: String) -> bool: return "guardados" in c)).is_empty()


func test_carrega_aos_poucos_e_guarda() -> void:
	assert_float(Estoque.pronto).is_equal(0.0)
	var antes := 0.0
	var voltas := 0
	while Estoque.pronto < 1.0 and voltas < 3000:
		Estoque.passar()
		assert_float(Estoque.pronto).is_greater_equal(antes)
		antes = Estoque.pronto
		voltas += 1
		await get_tree().process_frame
	assert_float(Estoque.pronto).is_equal(1.0)
	assert_int(voltas).is_greater(1)
	var cor := CorpoOssos.COR % "ronin"
	assert_object(load(cor)).is_same(Estoque.guardado[cor])
	# De novo nao carrega nada.
	var quantos := Estoque.guardado.size()
	Estoque.passar()
	assert_int(Estoque.guardado.size()).is_equal(quantos)


func test_pedir_antes_da_hora_tambem_funciona() -> void:
	Estoque.passar()
	assert_object(load(LutaVisao.LUTADORES % "dj")).is_not_null()
