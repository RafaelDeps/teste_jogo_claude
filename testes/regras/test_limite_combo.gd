extends GdUnitTestSuite

const E := Lutador.Estado


func test_dano_cai_a_partir_do_terceiro_acerto_ate_o_minimo() -> void:
	var g := AjudaLuta.gerais()
	assert_float(Combate.fator(g, 1)).is_equal_approx(1.0, 0.001)
	assert_float(Combate.fator(g, 2)).is_equal_approx(1.0, 0.001)
	assert_float(Combate.fator(g, 3)).is_equal_approx(0.9, 0.001)
	assert_float(Combate.fator(g, 4)).is_equal_approx(0.8, 0.001)
	assert_float(Combate.fator(g, 40)).is_equal_approx(0.3, 0.001)


func test_varias_batidas_da_mesma_acao_contam_como_um_acerto() -> void:
	var l := AjudaLuta.luta(1.6)
	var golpe := l.lutadores[0].dados.leves[0]
	for i in 8:
		Combate.atingir(l, l.lutadores[0], l.lutadores[1], golpe, Vector3.UP, Vector3.FORWARD, 10.0, i == 0)
	assert_int(l.lutadores[1].acertos_recebidos).is_equal(1)
	assert_float(l.lutadores[1].vida).is_equal_approx(920.0, 0.01)


func test_no_limite_de_acertos_escapa_imune() -> void:
	var l := AjudaLuta.luta(1.6)
	var ele := l.lutadores[1]
	ele.mudar(E.ATORDOADO, 100)
	ele.acertos_recebidos = 15
	AjudaLuta.passar(l, 1)
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.ESCAPOU_DO_COMBO)).is_true()
	assert_bool(ele.vulneravel(l.gerais)).is_false()
	assert_int(AjudaLuta.ate(l, 90, func() -> bool: return ele.estado == E.LIVRE)).is_greater(0)
	assert_bool(ele.vulneravel(l.gerais)).is_true()
	assert_int(ele.acertos_recebidos).is_equal(0)


func test_no_limite_de_tempo_tambem_escapa() -> void:
	var l := AjudaLuta.luta(1.6)
	var ele := l.lutadores[1]
	ele.mudar(E.ATORDOADO, 400)
	ele.acertos_recebidos = 1
	AjudaLuta.passar(l, 148)
	assert_bool(ele.imune).is_false()
	AjudaLuta.passar(l, 3)
	assert_bool(ele.imune).is_true()


func test_ficar_livre_zera_o_combo() -> void:
	var l := AjudaLuta.luta(1.6)
	l.avancar(AjudaLuta.pedir(Comando.Acao.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 5)
	assert_int(l.lutadores[1].acertos_recebidos).is_equal(1)
	AjudaLuta.passar(l, 25)
	assert_int(l.lutadores[1].acertos_recebidos).is_equal(0)
