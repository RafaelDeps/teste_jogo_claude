extends GdUnitTestSuite


func test_mover_nunca_passa_de_tamanho_1() -> void:
	var c := Comando.new()
	c.mover = Vector2(3, 4)
	assert_float(c.mover.length()).is_equal_approx(1.0, 0.0001)
	c.mover = Vector2(0.3, 0)
	assert_float(c.mover.length()).is_equal_approx(0.3, 0.0001)


func test_comeca_sem_pedir_nada() -> void:
	var c := Comando.new()
	assert_vector(c.mover).is_equal(Vector2.ZERO)
	assert_bool(c.defender).is_false()
	assert_int(c.acao).is_equal(Comando.Acao.NENHUMA)


func test_apertar_varias_no_mesmo_passo_fica_com_a_mais_importante() -> void:
	var c := Comando.new()
	c.apertar(Comando.Acao.LEVE)
	c.apertar(Comando.Acao.DASH)
	c.apertar(Comando.Acao.PULO)
	assert_int(c.acao).is_equal(Comando.Acao.DASH)
