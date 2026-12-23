extends GdUnitTestSuite

const A := Comando.Acao
const E := Lutador.Estado


func test_pesado_arremessa_para_longe_e_ele_levanta_imune() -> void:
	var l := AjudaLuta.luta(1.6)
	var ele := l.lutadores[1]
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 14)
	assert_int(ele.estado).is_equal(E.ARREMESSADO)
	assert_int(AjudaLuta.ate(l, 90, func() -> bool: return ele.estado == E.LEVANTANDO)).is_greater(10)
	assert_float(ele.posicao.z).is_less(-6.0)
	assert_bool(ele.vulneravel(l.gerais)).is_false()
	AjudaLuta.passar(l, 19)
	assert_int(ele.estado).is_equal(E.LEVANTANDO)
	AjudaLuta.passar(l, 1)
	assert_int(ele.estado).is_equal(E.LIVRE)


func test_bater_no_muro_machuca_e_quica_uma_vez_por_combo() -> void:
	var l := AjudaLuta.luta(1.6)
	var ele := l.lutadores[1]
	ele.posicao = Vector3(0, 0, -10.0)
	l.lutadores[0].posicao = Vector3(0, 0, -8.4)
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	var batidas := 0
	var volta := Vector3.ZERO
	for i in 90:
		AjudaLuta.passar(l, 1)
		if AjudaLuta.teve(l, Evento.Tipo.BATEU_NO_MURO):
			batidas += 1
			volta = ele.velocidade
			assert_int(ele.estado).is_equal(E.ARREMESSADO)
			assert_bool(ele.vulneravel(l.gerais)).is_true()
	assert_int(batidas).is_equal(1)
	assert_float(volta.z).is_equal_approx(18.0 * 0.4, 0.1)
	assert_float(volta.y).is_greater(6.0)
	assert_float(ele.vida).is_equal_approx(1000.0 - 110.0 - 40.0, 0.01)


func test_segunda_batida_no_mesmo_combo_nao_machuca() -> void:
	var l := AjudaLuta.luta()
	var ele := l.lutadores[1]
	ele.mudar(E.ARREMESSADO)
	ele.bateu_no_muro = true
	ele.posicao = Vector3(0, 1, -11)
	ele.velocidade = Vector3(0, 5, -20)
	AjudaLuta.passar(l, 5)
	assert_float(ele.vida).is_equal(1000.0)


func test_da_para_acertar_quem_esta_no_ar() -> void:
	var l := AjudaLuta.luta(1.6)
	var ele := l.lutadores[1]
	ele.mudar(E.ARREMESSADO)
	ele.posicao.y = 1.0
	ele.velocidade = Vector3(0, 4, 0)
	l.lutadores[0].posicao.y = 1.0
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 6)
	assert_float(ele.vida).is_equal(955.0)
	assert_float(ele.velocidade.y).is_greater(3.0)
