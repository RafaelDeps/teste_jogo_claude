extends GdUnitTestSuite
## PAUSA > COMBOS: os comandos do lutador do jogador, desenhados com os botoes do aparelho em uso (011, historia 5).

const TELA := Vector2(1920, 1080)

var _cena: LutaVisao


func _abrir(quem: String) -> ListaCombos:
	LutaVisao.escolhidos = [quem, "tinta"]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.pausar(true)
	_cena.menu.escolheu.emit(&"combos")
	return _cena.menu.lista


func test_mostra_o_que_esta_nos_dados_do_lutador_do_jogador() -> void:
	for quem: String in ["apostador", "arsenal"]:
		var lista := _abrir(quem)
		assert_bool(lista.visible).is_true()
		var combos := _cena.luta.lutadores[0].dados.combos
		var linhas := lista.linhas()
		assert_int(linhas.size()).is_equal(7)
		for i in 7:
			assert_str(linhas[i].titulo).is_equal(combos[i].titulo)
			assert_array(linhas[i].toques).is_equal(combos[i].toques())
			var marcas: Array = linhas[i].marcas
			assert_bool("NO AR" in marcas).is_equal(combos[i].comando.begins_with(DadosCombo.NO_AR))
			assert_bool("SOBE" in marcas).is_equal(combos[i].papel == DadosCombo.Papel.SOBE)
			assert_bool("DESCE" in marcas).is_equal(combos[i].papel == DadosCombo.Papel.DESCE)


func test_botoes_de_cada_aparelho() -> void:
	var lista := _abrir("apostador")
	_cena.leitor.usando_controle = false
	assert_str(lista.botao(Comando.Acao.LEVE)).is_equal(ListaCombos.MOUSE_ESQUERDO)
	assert_str(lista.botao(Comando.Acao.PESADO)).is_equal(ListaCombos.MOUSE_DIREITO)
	var b := InputEventJoypadButton.new()
	b.button_index = JOY_BUTTON_DPAD_DOWN
	b.pressed = true
	_cena._input(b)
	assert_str(lista.botao(Comando.Acao.LEVE)).is_equal("X")
	assert_str(lista.botao(Comando.Acao.PESADO)).is_equal("Y")
	# Mexer no direcional com a lista aberta nao pode virar comando na luta.
	assert_int(_cena.leitor.comando(0.0).acao).is_equal(Comando.Acao.NENHUMA)


func test_volta_para_a_pausa_com_teclado_controle_e_botao() -> void:
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	esc.keycode = KEY_ESCAPE
	var voltar := InputEventJoypadButton.new()
	voltar.button_index = JOY_BUTTON_B
	var comecar := InputEventJoypadButton.new()
	comecar.button_index = JOY_BUTTON_START
	var lista := _abrir("arsenal")
	for e: InputEvent in [esc, voltar, comecar]:
		e.pressed = true
		_cena._input(e)
		assert_bool(lista.visible).override_failure_message(e.as_text()).is_false()
		assert_bool(_cena.pausada).is_true()
		assert_bool(_cena.menu.visible).is_true()
		assert_str((get_viewport().gui_get_focus_owner() as Control).name).is_equal("combos")
		_cena.menu.escolheu.emit(&"combos")
	lista.sair.pressed.emit()
	assert_bool(lista.visible).is_false()
	_cena._input(esc)
	assert_bool(_cena.pausada).is_false()
	_cena.pausar(true)
	assert_bool(lista.visible).is_false()


func test_quem_nao_tem_lista_mostra_os_comandos_de_hoje() -> void:
	var linhas := _abrir("boneco").linhas()
	assert_int(linhas.size()).is_greater_equal(3)
	for linha in linhas:
		assert_str(linha.titulo).is_not_empty()
		assert_array(linha.toques).is_not_empty()


func test_cabe_na_tela_e_nada_se_encosta() -> void:
	for quem: String in Escolha.LUTADORES + ["boneco"]:
		var lista := _abrir(quem)
		lista.size = TELA
		for controle: bool in [false, true]:
			_cena.leitor.usando_controle = controle
			var fim := 0.0
			for i in lista.linhas().size():
				var r := lista.lugar(i)
				assert_bool(Rect2(Vector2.ZERO, TELA).encloses(r)).is_true()
				assert_float(r.position.y).is_greater_equal(fim)
				fim = r.end.y
				var linha: Dictionary = lista.linhas()[i]
				assert_float(lista.fim_do_titulo(linha)).override_failure_message(linha.titulo).is_less(ListaCombos.X_BOTOES)
				assert_float(ListaCombos.X_BOTOES + lista.largura_dos_toques(linha)).override_failure_message(linha.titulo).is_less(ListaCombos.X_MARCAS)
			assert_float(lista.sair.get_combined_minimum_size().y + fim).is_less(TELA.y - 60.0)


func test_quem_tem_duas_formas_mostra_as_duas_listas() -> void:
	var lista := _abrir("maldita")
	lista.size = TELA
	var dela := _cena.luta.lutadores[0].dados
	assert_bool(lista.virar.visible).is_true()
	assert_str(lista.linhas()[0].titulo).is_equal(dela.combos[0].titulo)
	lista.virar.pressed.emit()
	assert_str(lista.linhas()[0].titulo).is_equal(dela.outra.combos[0].titulo)
	assert_int(lista.linhas().size()).is_equal(7)
	for linha in lista.linhas():
		assert_float(lista.fim_do_titulo(linha)).override_failure_message(linha.titulo).is_less(ListaCombos.X_BOTOES)
	assert_bool(lista.virar.get_rect().intersects(lista.sair.get_rect())).is_false()
	lista.virar.pressed.emit()
	assert_str(lista.linhas()[0].titulo).is_equal(dela.combos[0].titulo)
	assert_bool(_abrir("tinta").virar.visible).is_false()
