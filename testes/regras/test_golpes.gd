extends GdUnitTestSuite

const A := Comando.Acao


func test_acerta_so_depois_do_preparo() -> void:
	var l := AjudaLuta.luta(1.6)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.ATACANDO)
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.GOLPE_INICIOU)).is_true()
	AjudaLuta.passar(l, 4)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	AjudaLuta.passar(l, 1)
	assert_float(l.lutadores[1].vida).is_equal(970.0)
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.ATORDOADO)
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.ACERTO)).is_true()


func test_acerta_uma_vez_so_e_termina_livre() -> void:
	var l := AjudaLuta.luta(1.6)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 17)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.ATACANDO)
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.LIVRE)
	assert_float(l.lutadores[1].vida).is_equal(970.0)


func test_de_longe_nao_acerta() -> void:
	var l := AjudaLuta.luta(5.0)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 20)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_alto_demais_nao_acerta() -> void:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[1].posicao.y = 5.0
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 7)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_golpes_no_mesmo_passo_acertam_os_dois() -> void:
	var l := AjudaLuta.luta(1.6)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 5)
	assert_float(l.lutadores[0].vida).is_equal(970.0)
	assert_float(l.lutadores[1].vida).is_equal(970.0)


func test_dash_no_tempo_certo_escapa() -> void:
	var l := AjudaLuta.luta(1.6)
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 13)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.DASH, Vector2(0, 1)))
	AjudaLuta.passar(l, 30)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_no_ar_o_leve_vira_golpe_aereo() -> void:
	var l := AjudaLuta.luta(1.6)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 3)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("aereo")


func test_golpear_avanca_a_distancia_dos_dados() -> void:
	var l := AjudaLuta.luta(9.0)
	l.lutadores[0].dados.leves[0].avanco = 0.8
	var antes := l.lutadores[0].posicao
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 17)
	assert_float(l.lutadores[0].posicao.distance_to(antes)).is_equal_approx(0.8, 0.02)
