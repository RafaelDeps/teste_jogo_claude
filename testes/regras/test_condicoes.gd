extends GdUnitTestSuite
## Lento, veneno e marca, que varios lutadores novos usam (006, T001).


func test_lento_anda_menos_e_passa_sozinho() -> void:
	var l := AjudaLuta.luta(12.0)
	var livre := _anda(l, 30)
	l = AjudaLuta.luta(12.0)
	Condicoes.frear(l.lutadores[0], 60, 0.6)
	assert_float(_anda(l, 30)).is_equal_approx(livre * 0.6, livre * 0.05)
	AjudaLuta.passar(l, 31)
	assert_int(l.lutadores[0].lento).is_equal(0)
	assert_float(Condicoes.ritmo(l.lutadores[0])).is_equal(1.0)


func test_ninguem_fica_mais_lento_que_o_limite() -> void:
	var l := AjudaLuta.luta()
	Condicoes.frear(l.lutadores[0], 60, 0.1)
	assert_float(Condicoes.ritmo(l.lutadores[0])).is_equal(Condicoes.LENTO_MINIMO)


func test_lento_mais_fraco_nao_apaga_o_mais_forte() -> void:
	var l := AjudaLuta.luta()
	Condicoes.frear(l.lutadores[0], 60, 0.6)
	Condicoes.frear(l.lutadores[0], 90, 0.8)
	assert_float(Condicoes.ritmo(l.lutadores[0])).is_equal(0.6)
	assert_int(l.lutadores[0].lento).is_equal(90)


func test_veneno_tira_vida_aos_poucos_sem_prender() -> void:
	var l := AjudaLuta.luta()
	Condicoes.envenenar(l.lutadores[1], l.lutadores[0], 10.0, 4, 30)
	AjudaLuta.passar(l, 29)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	AjudaLuta.passar(l, 200)
	assert_float(l.lutadores[1].vida).is_equal(960.0)
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.LIVRE)
	assert_int(l.lutadores[1].veneno_vezes).is_equal(0)


func test_veneno_da_especial_a_quem_o_pos() -> void:
	var l := AjudaLuta.luta_de([0, 1, 2])
	Condicoes.envenenar(l.lutadores[1], l.lutadores[2], 50.0, 1, 5)
	AjudaLuta.passar_todos(l, 6)
	assert_float(l.lutadores[2].especial).is_greater(0.0)
	assert_float(l.lutadores[0].especial).is_equal(0.0)


func test_marca_e_do_time_de_quem_marcou_e_acaba() -> void:
	var l := AjudaLuta.luta_de([0, 0, 1])
	Condicoes.marcar(l.lutadores[2], l.lutadores[0], 30)
	assert_bool(Condicoes.marcado(l, l.lutadores[2], l.lutadores[0])).is_true()
	assert_bool(Condicoes.marcado(l, l.lutadores[2], l.lutadores[1])).is_true()
	assert_bool(Condicoes.marcado(l, l.lutadores[2], l.lutadores[2])).is_false()
	AjudaLuta.passar_todos(l, 30)
	assert_bool(Condicoes.marcado(l, l.lutadores[2], l.lutadores[0])).is_false()


func test_round_novo_comeca_limpo() -> void:
	var l := AjudaLuta.luta()
	var x := l.lutadores[0]
	Condicoes.frear(x, 60, 0.6)
	Condicoes.envenenar(x, l.lutadores[1], 10.0, 4, 30)
	Condicoes.marcar(x, l.lutadores[1], 300)
	l.partida.preparar_round(l)
	assert_int(x.lento + x.veneno_vezes + x.marca).is_equal(0)


func test_condicoes_entram_no_resumo() -> void:
	var l := AjudaLuta.luta()
	var antes := l.lutadores[0].resumo()
	Condicoes.frear(l.lutadores[0], 60, 0.6)
	var com_lento := l.lutadores[0].resumo()
	Condicoes.marcar(l.lutadores[0], l.lutadores[1], 60)
	assert_int(com_lento).is_not_equal(antes)
	assert_int(l.lutadores[0].resumo()).is_not_equal(com_lento)


func _anda(l: Luta, passos: int) -> float:
	var de := l.lutadores[0].posicao
	AjudaLuta.passar(l, passos, AjudaLuta.pedir(Comando.Acao.NENHUMA, Vector2.RIGHT))
	return l.lutadores[0].posicao.distance_to(de)
