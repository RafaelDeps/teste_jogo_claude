extends GdUnitTestSuite
## Fluxo das telas: pausa, fim e revanche. Roda a cena de verdade, sem janela.

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.dificuldade = "medio"
	LutaVisao.escolhidos = ["elementos", "tinta"]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)


func test_pausar_mostra_o_menu_e_continuar_esconde() -> void:
	_cena.pausar(true)
	assert_bool(_cena.menu.visible).is_true()
	assert_bool(_cena.pausada).is_true()
	_cena.menu.escolheu.emit(&"continuar")
	assert_bool(_cena.menu.visible).is_false()
	assert_bool(_cena.pausada).is_false()


func test_menus_aceitam_o_a_e_o_b_do_controle() -> void:
	for par: Array in [[&"ui_accept", JOY_BUTTON_A], [&"ui_cancel", JOY_BUTTON_B]]:
		var b := InputEventJoypadButton.new()
		b.button_index = par[1]
		b.pressed = true
		assert_bool(b.is_action_pressed(par[0])).override_failure_message(par[0]).is_true()
	for tecla: Key in [KEY_ENTER, KEY_SPACE]:
		var t := InputEventKey.new()
		t.keycode = tecla
		t.pressed = true
		assert_bool(t.is_action_pressed(&"ui_accept")).is_true()


func test_controle_desconectado_pausa_e_diz_o_motivo() -> void:
	_cena.leitor.controle_perdido.emit()
	assert_bool(_cena.pausada).is_true()
	assert_str(_cena.menu.titulo.text).contains("CONTROLE")


func test_fim_de_partida_mostra_revanche_depois_de_um_instante() -> void:
	_acabar()
	assert_bool(_cena.menu.visible).is_false()
	for i in LutaVisao.ESPERA_DO_FIM:
		_cena.avancar_tela()
	assert_bool(_cena.menu.visible).is_true()
	# SC-008: do fim ate a revanche passam no maximo 5 segundos.
	assert_int(LutaVisao.ESPERA_DO_FIM).is_less(120)


func test_revanche_comeca_outra_luta_com_vida_cheia() -> void:
	_acabar()
	for i in LutaVisao.ESPERA_DO_FIM:
		_cena.avancar_tela()
	var velha := _cena.luta
	_cena.menu.escolheu.emit(&"revanche")
	assert_object(_cena.luta).is_not_same(velha)
	assert_int(_cena.luta.partida.fase).is_equal(Partida.Fase.ABERTURA)
	assert_bool(_cena.menu.visible).is_false()


func test_trocar_dificuldade_vale_na_proxima_luta() -> void:
	_acabar()
	_cena.menu.escolheu.emit(&"dificuldade")
	assert_str(LutaVisao.dificuldade).is_equal("dificil")
	_cena.menu.escolheu.emit(&"revanche")
	assert_int(_cena.bot.dados.atraso).is_equal((load("res://dados/bot/dificil.tres") as DadosBot).atraso)


func test_nao_pausa_depois_do_fim() -> void:
	_acabar()
	_cena.pausar(true)
	assert_bool(_cena.pausada).is_false()


func test_inicio_tem_jogar_dificuldade_e_sair_com_foco_no_jogar() -> void:
	var inicio: Control = auto_free((load("res://jogo/telas/inicio.tscn") as PackedScene).instantiate())
	add_child(inicio)
	await get_tree().process_frame
	var textos: Array = inicio.find_children("*", "Button", true, false).map(func(b: Button) -> String: return b.text)
	assert_array(textos).contains(["JOGAR", "BOT: MÉDIO", "MÚSICA: NENHUMA", "SAIR"])
	assert_str((get_viewport().gui_get_focus_owner() as Button).text).is_equal("JOGAR")


func test_voltar_a_tela_inicial_usa_a_mesma_luta_de_fundo() -> void:
	var antes: Control = (load("res://jogo/telas/inicio.tscn") as PackedScene).instantiate()
	add_child(antes)
	var fundo: LutaVisao = antes.get("_luta")
	(fundo.get_node(^"Tela") as CanvasLayer).hide()
	antes.call("guardar")
	antes.free()
	var depois: Control = auto_free((load("res://jogo/telas/inicio.tscn") as PackedScene).instantiate())
	add_child(depois)
	assert_object(depois.get("_luta")).is_same(fundo)
	assert_bool((fundo.get_node(^"Tela") as CanvasLayer).visible).is_true()
	assert_int(fundo.luta.passo).is_equal(0)


func test_fim_oferece_trocar_de_lutador() -> void:
	_acabar()
	for i in LutaVisao.ESPERA_DO_FIM:
		_cena.avancar_tela()
	var nomes: Array = _cena.menu.find_children("*", "Button", true, false).map(func(b: Button) -> String: return b.name)
	assert_array(nomes).contains(["revanche", "trocar", "dificuldade", "inicio"])


func test_iguais_ganham_cores_diferentes() -> void:
	LutaVisao.escolhidos = ["arsenal", "arsenal"]
	_cena.comecar(1)
	assert_bool(_cena.painel.cores[0] == _cena.painel.cores[1]).is_false()


func test_todo_par_de_lutadores_luta_sem_quebrar() -> void:
	for a: String in Escolha.LUTADORES:
		for b: String in Escolha.LUTADORES:
			LutaVisao.escolhidos = [a, b]
			_cena.comecar(3)
			for i in 30:
				_cena.passo(Comando.new(), Comando.new())
			assert_str(_cena.luta.lutadores[0].dados.nome).is_equal((load(LutaVisao.LUTADORES % a) as DadosLutador).nome)
			assert_str(_cena.luta.lutadores[1].dados.nome).is_equal((load(LutaVisao.LUTADORES % b) as DadosLutador).nome)


func _acabar() -> void:
	_cena.luta.partida.fase = Partida.Fase.FIM_DE_PARTIDA
	_cena.luta.partida.vencedor = 0
