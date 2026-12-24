extends GdUnitTestSuite
## Travar, soltar e trocar de inimigo (004). A camera fica atras do jogador, olhando para -z.

const ATRAS := Vector3(0, 2, 5)


func test_tab_trava_quem_esta_mais_no_meio_e_solta_de_novo() -> void:
	var l := _luta()
	var t := Trava.new()
	_tecla(t, KEY_TAB)
	t.passar(l, 0, ATRAS, 0.0)
	assert_int(t.alvo).is_equal(2)
	_tecla(t, KEY_TAB)
	t.passar(l, 0, ATRAS, 0.0)
	assert_int(t.alvo).is_equal(Comando.SOLTO)


func test_botao_do_meio_faz_o_mesmo_que_tab() -> void:
	var l := _luta()
	var t := Trava.new()
	_roda(t, MOUSE_BUTTON_MIDDLE)
	t.passar(l, 0, ATRAS, 0.0)
	assert_int(t.alvo).is_equal(2)


func test_ninguem_na_tela_trava_o_mais_perto_que_houver() -> void:
	var l := _luta()
	var t := Trava.new()
	_tecla(t, KEY_TAB)
	t.passar(l, 0, Vector3(0, 2, -5), PI)
	assert_int(t.alvo).is_not_equal(Comando.SOLTO)


func test_c_vai_para_o_da_direita_e_da_a_volta() -> void:
	var l := _luta()
	var t := Trava.new()
	t.alvo = 2
	var vistos := []
	for i in 3:
		_tecla(t, KEY_C)
		t.passar(l, 0, ATRAS, 0.0)
		vistos.append(t.alvo)
	assert_array(vistos).is_equal([3, 1, 2])


func test_c_solto_tambem_trava() -> void:
	var l := _luta()
	var t := Trava.new()
	_tecla(t, KEY_C)
	t.passar(l, 0, ATRAS, 0.0)
	assert_int(t.alvo).is_equal(2)


func test_um_gesto_da_roda_troca_uma_vez_so() -> void:
	var l := _luta()
	var t := Trava.new()
	t.alvo = 2
	# Dois dedos mandam dezenas de sinais seguidos.
	for i in 25:
		_roda(t, MOUSE_BUTTON_WHEEL_DOWN)
		t.passar(l, 0, ATRAS, 0.0)
	assert_int(t.alvo).is_equal(3)
	for i in Trava.DESCANSO + 1:
		t.passar(l, 0, ATRAS, 0.0)
	_roda(t, MOUSE_BUTTON_WHEEL_UP)
	t.passar(l, 0, ATRAS, 0.0)
	assert_int(t.alvo).is_equal(2)


func test_gesto_de_dois_dedos_que_chega_como_arrasto_tambem_troca() -> void:
	var l := _luta()
	var t := Trava.new()
	t.alvo = 2
	for i in 10:
		var e := InputEventPanGesture.new()
		e.delta = Vector2(0, 0.4)
		t.receber(e)
		t.passar(l, 0, ATRAS, 0.0)
	assert_int(t.alvo).is_equal(3)


func test_alvo_que_cai_passa_para_o_mais_perto_de_pe() -> void:
	var l := _luta()
	var t := Trava.new()
	t.alvo = 2
	l.lutadores[2].vida = 0.0
	t.passar(l, 0, ATRAS, 0.0)
	assert_int(t.alvo).is_equal(1)
	l.lutadores[1].vida = 0.0
	l.lutadores[3].vida = 0.0
	t.passar(l, 0, ATRAS, 0.0)
	assert_int(t.alvo).is_equal(Comando.SOLTO)


func test_travada_no_fim_do_round_volta_travada_no_proximo() -> void:
	var l := AjudaLuta.luta()
	var t := Trava.new()
	_tecla(t, KEY_TAB)
	t.passar(l, 0, Vector3(0, 2, 8), 0.0)
	l.lutadores[1].mudar(Lutador.Estado.DERROTADO)
	t.passar(l, 0, Vector3(0, 2, 8), 0.0)
	assert_int(t.alvo).is_equal(Comando.SOLTO)
	l.lutadores[1].mudar(Lutador.Estado.LIVRE)
	t.passar(l, 0, Vector3(0, 2, 8), 0.0)
	assert_int(t.alvo).is_equal(1)


func test_nunca_trava_em_aliado() -> void:
	var l := AjudaLuta.luta_de([0, 0, 1])
	l.lutadores[0].posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3(0, 0, -2)
	l.lutadores[2].posicao = Vector3(3, 0, -6)
	var t := Trava.new()
	for i in 3:
		_tecla(t, KEY_C)
		t.passar(l, 0, ATRAS, 0.0)
		assert_int(t.alvo).is_equal(2)


func test_analogico_direito_empurrado_troca_uma_vez() -> void:
	var l := _luta()
	var t := Trava.new()
	t.alvo = 2
	for forca: float in [0.5, 0.9, 1.0, 0.8, 0.1]:
		var e := InputEventJoypadMotion.new()
		e.axis = JOY_AXIS_RIGHT_X
		e.axis_value = forca
		t.receber(e)
		t.passar(l, 0, ATRAS, 0.0)
	assert_int(t.alvo).is_equal(3)


## 1 a esquerda e perto, 2 no meio, 3 a direita.
func _luta() -> Luta:
	var l := AjudaLuta.luta_de([0, 1, 2, 3])
	l.lutadores[0].posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3(-3, 0, -3)
	l.lutadores[2].posicao = Vector3(0.3, 0, -7)
	l.lutadores[3].posicao = Vector3(5, 0, -6)
	return l


func _tecla(t: Trava, k: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.pressed = true
	t.receber(e)


func _roda(t: Trava, b: MouseButton) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = true
	t.receber(e)
