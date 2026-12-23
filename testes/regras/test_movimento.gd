extends GdUnitTestSuite

const A := Comando.Acao


func test_corrida_chega_ao_maximo_em_6_passos_e_para() -> void:
	var l := AjudaLuta.luta()
	var eu := l.lutadores[0]
	AjudaLuta.passar(l, 3, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(eu.velocidade.x).is_equal_approx(4.0, 0.01)
	AjudaLuta.passar(l, 3, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(eu.velocidade.x).is_equal_approx(8.0, 0.01)
	AjudaLuta.passar(l, 6)
	assert_float(eu.velocidade.length()).is_equal_approx(0.0, 0.01)
	assert_float(eu.posicao.x).is_greater(0.3)


func test_pulo_sobe_perto_de_2_metros_e_volta() -> void:
	var l := AjudaLuta.luta()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_bool(eu.no_ar()).is_true()
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.PULO)).is_true()
	var topo := 0.0
	var aterrissou := false
	for i in 60:
		AjudaLuta.passar(l, 1)
		topo = maxf(topo, eu.posicao.y)
		aterrissou = aterrissou or AjudaLuta.teve(l, Evento.Tipo.ATERRISSOU)
	assert_float(topo).is_between(1.8, 2.2)
	assert_float(eu.posicao.y).is_equal(0.0)
	assert_bool(aterrissou).is_true()


func test_dois_pulos_e_so_volta_no_chao() -> void:
	var l := AjudaLuta.luta()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 15)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_float(eu.velocidade.y).is_greater(10.0)
	assert_int(eu.pulos_restantes).is_equal(0)
	AjudaLuta.passar(l, 15)
	var antes := eu.velocidade.y
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_float(eu.velocidade.y).is_less(antes)
	AjudaLuta.passar(l, 90)
	assert_int(eu.pulos_restantes).is_equal(2)


func test_livre_olha_sempre_para_o_inimigo() -> void:
	var l := AjudaLuta.luta()
	AjudaLuta.passar(l, 40, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	var eu := l.lutadores[0]
	var rumo := l.lutadores[1].posicao - eu.posicao
	rumo.y = 0
	assert_float(eu.direcao.dot(rumo.normalized())).is_greater(0.999)
