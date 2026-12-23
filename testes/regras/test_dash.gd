extends GdUnitTestSuite

const A := Comando.Acao


func test_dash_anda_perto_de_4_metros_e_meio() -> void:
	var l := AjudaLuta.luta()
	var eu := l.lutadores[0]
	var inicio := eu.posicao
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(Lutador.Estado.DASH)
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.DASH)).is_true()
	AjudaLuta.passar(l, 13)
	assert_float(eu.posicao.distance_to(inicio)).is_equal_approx(14.0 / 60.0 * 20.0, 0.1)
	AjudaLuta.passar(l, 1)
	assert_int(eu.estado).is_equal(Lutador.Estado.LIVRE)
	assert_float(eu.velocidade.length()).is_less_equal(8.01)


func test_sem_direcao_vai_para_o_inimigo() -> void:
	var l := AjudaLuta.luta()
	l.avancar(AjudaLuta.pedir(A.DASH), AjudaLuta.pedir())
	assert_float(l.lutadores[0].velocidade.z).is_less(-19.0)


func test_no_ar_nao_cai_durante_o_dash() -> void:
	var l := AjudaLuta.luta()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 15)
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	var altura := eu.posicao.y
	AjudaLuta.passar(l, 10)
	assert_float(eu.posicao.y).is_equal_approx(altura, 0.001)


func test_imune_so_nos_6_primeiros_passos() -> void:
	var l := AjudaLuta.luta()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.DASH), AjudaLuta.pedir())
	assert_bool(eu.vulneravel(l.gerais)).is_false()
	AjudaLuta.passar(l, 5)
	assert_bool(eu.vulneravel(l.gerais)).is_false()
	AjudaLuta.passar(l, 1)
	assert_bool(eu.vulneravel(l.gerais)).is_true()


func test_duas_cargas_e_uma_volta_a_cada_45_passos() -> void:
	var l := AjudaLuta.luta()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	assert_int(eu.cargas_dash).is_equal(1)
	AjudaLuta.passar(l, 14)
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(-1, 0)), AjudaLuta.pedir())
	assert_int(eu.cargas_dash).is_equal(0)
	AjudaLuta.passar(l, 14)
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(Lutador.Estado.LIVRE)
	AjudaLuta.passar(l, 20)
	assert_int(eu.cargas_dash).is_equal(1)
	AjudaLuta.passar(l, 45)
	assert_int(eu.cargas_dash).is_equal(2)
	AjudaLuta.passar(l, 100)
	assert_int(eu.cargas_dash).is_equal(2)
