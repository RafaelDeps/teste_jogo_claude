extends GdUnitTestSuite

const A := Comando.Acao


func test_para_a_frente_segue_a_camera() -> void:
	# giro 0: camera olha para -z
	assert_vector(Leitor.para_arena(Vector2(0, -1), 0.0)).is_equal_approx(Vector2(0, -1), Vector2.ONE * 0.001)
	assert_vector(Leitor.para_arena(Vector2(1, 0), 0.0)).is_equal_approx(Vector2(1, 0), Vector2.ONE * 0.001)
	# giro de 90 graus: camera olha para -x
	assert_vector(Leitor.para_arena(Vector2(0, -1), PI / 2)).is_equal_approx(Vector2(-1, 0), Vector2.ONE * 0.001)


func test_tecla_e_botao_viram_a_mesma_acao() -> void:
	var leitor := Leitor.new()
	var tecla := InputEventKey.new()
	tecla.physical_keycode = KEY_SPACE
	tecla.pressed = true
	leitor.receber(tecla)
	assert_int(leitor.comando(0.0).acao).is_equal(A.PULO)
	var botao := InputEventJoypadButton.new()
	botao.button_index = JOY_BUTTON_A
	botao.pressed = true
	leitor.receber(botao)
	assert_int(leitor.comando(0.0).acao).is_equal(A.PULO)


func test_acao_sai_em_um_comando_so() -> void:
	var leitor := Leitor.new()
	var clique := InputEventMouseButton.new()
	clique.button_index = MOUSE_BUTTON_LEFT
	clique.pressed = true
	leitor.receber(clique)
	assert_int(leitor.comando(0.0).acao).is_equal(A.LEVE)
	assert_int(leitor.comando(0.0).acao).is_equal(A.NENHUMA)


func test_segurar_a_tecla_nao_repete() -> void:
	var leitor := Leitor.new()
	var tecla := InputEventKey.new()
	tecla.physical_keycode = KEY_SHIFT
	tecla.pressed = true
	tecla.echo = true
	leitor.receber(tecla)
	assert_int(leitor.comando(0.0).acao).is_equal(A.NENHUMA)


func test_lembra_o_ultimo_aparelho_e_avisa_se_o_controle_cair() -> void:
	var leitor := Leitor.new()
	var avisos := [0]
	leitor.controle_perdido.connect(func() -> void: avisos[0] += 1)
	leitor.controle_mudou(0, false)
	assert_int(avisos[0]).is_equal(0)
	var botao := InputEventJoypadButton.new()
	botao.button_index = JOY_BUTTON_X
	botao.pressed = true
	leitor.receber(botao)
	assert_bool(leitor.usando_controle).is_true()
	leitor.controle_mudou(0, false)
	assert_int(avisos[0]).is_equal(1)


func test_pulo_e_dash_juntos_nao_se_perdem() -> void:
	for ordem: Array in [[KEY_SPACE, KEY_SHIFT], [KEY_SHIFT, KEY_SPACE]]:
		var leitor := Leitor.new()
		for k: Key in ordem:
			var tecla := InputEventKey.new()
			tecla.physical_keycode = k
			tecla.pressed = true
			leitor.receber(tecla)
		assert_int(leitor.comando(0.0).acao).is_equal(A.DASH)
		assert_int(leitor.comando(0.0).acao).is_equal(A.PULO)
		assert_int(leitor.comando(0.0).acao).is_equal(A.NENHUMA)
