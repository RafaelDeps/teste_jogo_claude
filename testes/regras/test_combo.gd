extends GdUnitTestSuite

const A := Comando.Acao


func test_apertar_leve_em_sequencia_faz_4_golpes_e_arremessa() -> void:
	var l := AjudaLuta.luta(1.6)
	var arremessou := false
	for i in 60:
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
		if l.lutadores[1].estado == Lutador.Estado.ARREMESSADO:
			arremessou = true
			break
	assert_bool(arremessou).is_true()
	assert_int(l.lutadores[1].acertos_recebidos).is_equal(4)
	# 30 + 30 + 30 x 0,9 + 70 x 0,8
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - 143.0, 0.01)


func test_acerto_libera_cancelar_na_hora() -> void:
	for caso: Array in [[A.DASH, Lutador.Estado.DASH], [A.PULO, Lutador.Estado.LIVRE], [A.PESADO, Lutador.Estado.ATACANDO]]:
		var l := AjudaLuta.luta(1.6)
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
		AjudaLuta.passar(l, 7)
		l.avancar(AjudaLuta.pedir(caso[0]), AjudaLuta.pedir())
		assert_int(l.lutadores[0].estado).is_equal(caso[1])
		if caso[0] == A.PESADO:
			assert_str(l.lutadores[0].golpe_atual.nome).is_equal("pesado")


func test_golpe_no_vazio_nao_cancela() -> void:
	var l := AjudaLuta.luta(6.0)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 7)
	l.avancar(AjudaLuta.pedir(A.DASH), AjudaLuta.pedir())
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.ATACANDO)


func test_comando_cedo_demais_fica_guardado_8_passos() -> void:
	var l := AjudaLuta.luta(6.0)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 12)
	l.avancar(AjudaLuta.pedir(A.DASH), AjudaLuta.pedir())
	AjudaLuta.passar(l, 5)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.DASH)


func test_comando_velho_demais_e_esquecido() -> void:
	var l := AjudaLuta.luta(6.0)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 4)
	l.avancar(AjudaLuta.pedir(A.DASH), AjudaLuta.pedir())
	AjudaLuta.passar(l, 20)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.LIVRE)
	assert_int(l.lutadores[0].cargas_dash).is_equal(2)


func test_no_vazio_a_sequencia_continua_so_no_fim_do_golpe() -> void:
	var l := AjudaLuta.luta(6.0)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 14)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("leve_1")
	AjudaLuta.passar(l, 3)
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("leve_2")


func test_dash_aceita_golpe_a_partir_do_passo_8() -> void:
	var l := AjudaLuta.luta(6.0)
	l.avancar(AjudaLuta.pedir(A.DASH), AjudaLuta.pedir())
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 5)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.DASH)
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.ATACANDO)
