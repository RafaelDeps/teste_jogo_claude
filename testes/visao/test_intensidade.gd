extends GdUnitTestSuite
## A musica sobe quando alguem chega a 30% da vida (US5, cenario 3).


func test_limite_de_30_por_cento() -> void:
	var l := AjudaLuta.luta()
	assert_float(Intensidade.da_luta(l)).is_equal(0.0)
	l.lutadores[1].vida = l.gerais.vida * 0.31
	assert_float(Intensidade.da_luta(l)).is_equal(0.0)
	l.lutadores[1].vida = l.gerais.vida * 0.3
	assert_float(Intensidade.da_luta(l)).is_equal(1.0)
	l.lutadores[1].vida = l.gerais.vida
	l.lutadores[0].vida = l.gerais.vida * 0.1
	assert_float(Intensidade.da_luta(l)).is_equal(1.0)


func test_volta_ao_calmo_no_round_seguinte() -> void:
	var l := AjudaLuta.luta()
	l.lutadores[0].vida = 1.0
	l.partida.preparar_round(l)
	assert_float(Intensidade.da_luta(l)).is_equal(0.0)
