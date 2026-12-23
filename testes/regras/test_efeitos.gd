extends GdUnitTestSuite
## O que os poderes deixam na arena (T075).

const T := Efeito.Tipo


func test_poca_tem_dono_raio_e_acaba_no_tempo() -> void:
	var l := AjudaLuta.luta_com("tinta", 9.0)
	var lata := l.lutadores[0].dados.poderes[1]
	Efeitos.pintar(l, 0, lata, Vector3(3, 1.2, 0), 2.5)
	assert_int(l.efeitos.size()).is_equal(1)
	assert_int(l.efeitos[0].tipo).is_equal(T.POCA)
	assert_int(l.efeitos[0].dono).is_equal(0)
	assert_float(l.efeitos[0].posicao.y).is_equal(0.0)
	AjudaLuta.passar(l, lata.efeito_passos - 1)
	assert_int(l.efeitos.size()).is_equal(1)
	AjudaLuta.passar(l, 1)
	assert_int(l.efeitos.size()).is_equal(0)


func test_poca_nasce_dentro_da_arena() -> void:
	var l := AjudaLuta.luta_com("tinta")
	Efeitos.pintar(l, 0, l.lutadores[0].dados.poderes[1], Vector3(30, 0, 0), 1.0)
	assert_float(l.efeitos[0].posicao.length()).is_less_equal(l.gerais.raio_arena)


func test_no_maximo_40_pocas_e_a_mais_antiga_sai() -> void:
	var l := AjudaLuta.luta_com("tinta")
	var p := l.lutadores[0].dados.poderes[1]
	for i in 45:
		Efeitos.pintar(l, i % 2, p, Vector3(i * 0.1, 0, 0), 1.0)
	assert_int(l.efeitos.size()).is_equal(40)
	assert_float(l.efeitos[0].posicao.x).is_equal_approx(0.5, 0.001)


func test_fim_do_round_limpa_tudo() -> void:
	var l := AjudaLuta.luta_com("tinta")
	Efeitos.pintar(l, 0, l.lutadores[0].dados.poderes[1], Vector3.ZERO, 1.0)
	l.lutadores[1].vida = 0.0
	AjudaLuta.passar(l, 14)
	assert_int(l.efeitos.size()).is_equal(0)
