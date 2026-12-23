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


func test_escolhe_o_seu_e_depois_o_do_bot() -> void:
	assert_int(_tela.vez).is_equal(0)
	_tela.confirmar("arsenal")
	assert_int(_tela.vez).is_equal(1)
	assert_bool(_tela.pronta).is_false()
	_tela.confirmar("arsenal")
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
