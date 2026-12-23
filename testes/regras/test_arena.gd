extends GdUnitTestSuite

const A := Comando.Acao


func test_ninguem_passa_do_muro() -> void:
	var l := AjudaLuta.luta()
	var maior := 0.0
	for i in 300:
		l.avancar(AjudaLuta.pedir(A.DASH if i % 20 == 0 else A.NENHUMA, Vector2(1, 0.3)), AjudaLuta.pedir())
		maior = maxf(maior, _raio(l.lutadores[0]))
	assert_float(maior).is_between(11.4, 11.501)


func test_corpos_nao_se_atravessam_andando() -> void:
	var l := AjudaLuta.luta()
	var menor := 99.0
	for i in 200:
		l.avancar(AjudaLuta.pedir(A.NENHUMA, Vector2(0, -1)), AjudaLuta.pedir(A.NENHUMA, Vector2(0, 1)))
		menor = minf(menor, l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao))
	assert_float(menor).is_between(0.99, 1.2)


func test_empurrado_contra_o_muro_nao_sai_nem_sobrepoe() -> void:
	var l := AjudaLuta.luta()
	l.lutadores[1].posicao = Vector3(0, 0, -11.5)
	l.lutadores[0].posicao = Vector3(0, 0, -10)
	AjudaLuta.passar(l, 60, AjudaLuta.pedir(A.NENHUMA, Vector2(0, -1)))
	assert_float(_raio(l.lutadores[1])).is_less_equal(11.501)
	assert_float(l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao)).is_greater_equal(0.99)


func test_exatamente_no_mesmo_lugar_se_separam() -> void:
	var l := AjudaLuta.luta()
	l.lutadores[0].posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3.ZERO
	AjudaLuta.passar(l, 1)
	assert_float(l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao)).is_greater_equal(0.99)
	assert_bool(l.lutadores[0].posicao.is_finite()).is_true()


func test_lancado_alto_demais_volta_para_dentro() -> void:
	var l := AjudaLuta.luta()
	var ele := l.lutadores[1]
	ele.mudar(Lutador.Estado.ARREMESSADO)
	ele.velocidade = Vector3(30, 60, 0)
	var topo := 0.0
	for i in 240:
		AjudaLuta.passar(l, 1)
		topo = maxf(topo, ele.posicao.y)
		assert_float(_raio(ele)).is_less_equal(11.501)
	assert_float(topo).is_between(7.0, 8.001)
	assert_float(ele.posicao.y).is_equal(0.0)


func _raio(l: Lutador) -> float:
	return Vector2(l.posicao.x, l.posicao.z).length()
