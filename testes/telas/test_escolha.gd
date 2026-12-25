extends GdUnitTestSuite
## Tela de escolha: primeiro o lutador do jogador, depois o do bot (FR-017).

var _tela: Escolha


func before_test() -> void:
	LutaVisao.escolhidos = ["elementos", "tinta"]
	_tela = auto_free((load("res://jogo/telas/escolha.tscn") as PackedScene).instantiate())
	_tela.manual = true
	add_child(_tela)


func test_todo_lutador_da_tela_tem_kit_completo() -> void:
	for nome in Escolha.LUTADORES:
		var d: DadosLutador = load(LutaVisao.LUTADORES % nome)
		assert_bool(d.treino).is_false()
		assert_array(d.validar()).is_empty()
		assert_bool(Escolha.PASSIVAS.has(d.passiva)).is_true()


func test_o_cartao_mostra_o_nome_do_lutador() -> void:
	for nome in Escolha.LUTADORES:
		var d: DadosLutador = load(LutaVisao.LUTADORES % nome)
		assert_str((_tela._cartoes[nome] as Button).text).is_equal(d.nome.to_upper())


func test_o_jeito_de_lutar_cabe_numa_linha_da_ficha() -> void:
	for nome in Escolha.LUTADORES:
		var d: DadosLutador = load(LutaVisao.LUTADORES % nome)
		assert_bool(d.jeito.is_empty()).override_failure_message(nome).is_equal(d.combos.is_empty())
		var largo := Estilo.fonte().get_string_size(d.jeito, HORIZONTAL_ALIGNMENT_LEFT, -1, FichaLutador.LETRA_DO_JEITO).x
		assert_float(largo).override_failure_message(d.jeito).is_less_equal(FichaLutador.LARGURA + 10)


func test_escolhe_o_seu_e_depois_o_do_bot() -> void:
	assert_int(_tela.vez).is_equal(0)
	_tela.confirmar("arsenal")
	assert_int(_tela.vez).is_equal(1)
	assert_bool(_tela.pronta).is_false()
	_tela.confirmar("arsenal")
	assert_bool(_tela.no_mapa).is_true()
	_tela.confirmar_mapa(Mapas.COLISEU)
	assert_bool(_tela.pronta).is_true()
	assert_array(LutaVisao.escolhidos).is_equal(["arsenal", "arsenal"])


func test_passar_por_um_lutador_mostra_ele_sem_escolher() -> void:
	_tela.olhar("tinta")
	assert_str(_tela.mostrados[0]).is_equal("tinta")
	assert_int(_tela.vez).is_equal(0)


func test_voltar_desfaz_a_escolha() -> void:
	_tela.confirmar("tinta")
	_tela.voltar()
	assert_int(_tela.vez).is_equal(0)
	assert_bool(_tela.pronta).is_false()


func test_surpresa_escolhe_alguem_de_verdade() -> void:
	_tela.confirmar(Escolha.SURPRESA)
	assert_bool(_tela.mostrados[0] in Escolha.LUTADORES).is_true()


func test_confirmar_depois_de_pronta_nao_muda_nada() -> void:
	_tela.confirmar("tinta")
	_tela.confirmar("arsenal")
	_tela.confirmar("elementos")
	assert_array(LutaVisao.escolhidos).is_equal(["tinta", "arsenal"])


func test_apostador_aparece_para_os_dois_lados() -> void:
	assert_bool("apostador" in Escolha.LUTADORES).is_true()
	_tela.confirmar("apostador")
	_tela.confirmar("apostador")
	assert_array(LutaVisao.escolhidos).is_equal(["apostador", "apostador"])


func test_etiqueta_de_teste_so_em_quem_esta_em_teste() -> void:
	for nome in Escolha.LUTADORES:
		var d: DadosLutador = load(LutaVisao.LUTADORES % nome)
		assert_bool((_tela._cartoes[nome] as Button).has_node("Teste")).is_equal(d.em_teste)
	assert_bool((load(LutaVisao.LUTADORES % "invocadora") as DadosLutador).em_teste).is_false()
	assert_bool((load(LutaVisao.LUTADORES % "tinta") as DadosLutador).em_teste).is_false()


func test_tirar_a_etiqueta_nao_muda_a_luta() -> void:
	var saidas := []
	for em_teste: bool in [true, false]:
		var c := ConfigLuta.new()
		c.gerais = load("res://dados/geral.tres")
		var d: DadosLutador = load(LutaVisao.LUTADORES % "apostador").duplicate()
		d.em_teste = em_teste
		c.lutadores = [d, load(LutaVisao.LUTADORES % "tinta")]
		var l := Luta.new(c, 3)
		var x := Bot.new(load("res://dados/bot/medio.tres"), 1)
		var y := Bot.new(load("res://dados/bot/medio.tres"), 2)
		for i in 1500:
			l.avancar(x.decidir(l, 0), y.decidir(l, 1))
		saidas.append(l.resumo())
	assert_int(saidas[0]).is_equal(saidas[1])


func test_todos_os_cartoes_cabem_em_1080p() -> void:
	var fila := (_tela._cartoes.values()[0] as Button).get_parent() as GridContainer
	assert_float(fila.get_combined_minimum_size().x).is_less_equal(1920.0 - 2 * 40.0)
	assert_float(fila.get_combined_minimum_size().y).is_less_equal(190.0)
