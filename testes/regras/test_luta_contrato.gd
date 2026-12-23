extends GdUnitTestSuite


func test_cada_chamada_anda_um_passo_e_troca_os_eventos() -> void:
	var l := AjudaLuta.luta()
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
	assert_int(l.passo).is_equal(1)
	var antes := l.eventos
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
	assert_int(l.passo).is_equal(2)
	assert_bool(is_same(antes, l.eventos)).is_false()


func test_comeca_com_os_dois_de_frente_e_vida_cheia() -> void:
	var l := AjudaLuta.luta(6.0)
	var a := l.lutadores[0]
	var b := l.lutadores[1]
	assert_float(a.posicao.distance_to(b.posicao)).is_equal_approx(6.0, 0.001)
	assert_float(a.vida).is_equal(1000.0)
	assert_float(a.direcao.dot((b.posicao - a.posicao).normalized())).is_equal_approx(1.0, 0.001)
	assert_float(b.direcao.dot((a.posicao - b.posicao).normalized())).is_equal_approx(1.0, 0.001)


func test_mesma_semente_e_comandos_dao_o_mesmo_resumo_em_todo_passo() -> void:
	var x := AjudaLuta.luta(3.0, 7)
	var y := AjudaLuta.luta(3.0, 7)
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	for i in 900:
		var ca := _sorteado(rng)
		var cb := _sorteado(rng)
		x.avancar(ca, cb)
		y.avancar(ca, cb)
		if x.resumo() != y.resumo():
			fail("divergiu no passo %d" % i)
			return


func test_resumo_muda_quando_o_estado_muda() -> void:
	var l := AjudaLuta.luta()
	var antes := l.resumo()
	l.lutadores[0].vida -= 1.0
	assert_int(l.resumo()).is_not_equal(antes)


func test_comando_impossivel_nunca_da_erro() -> void:
	var l := AjudaLuta.luta()
	for acao: int in Comando.Acao.values():
		l.avancar(AjudaLuta.pedir(acao), AjudaLuta.pedir(acao))
		AjudaLuta.passar(l, 40)
	assert_int(l.passo).is_equal(Comando.Acao.size() * 41)


func _sorteado(rng: RandomNumberGenerator) -> Comando:
	var mover := Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1))
	var acao := rng.randi_range(0, 4) if rng.randf() < 0.2 else 0
	return AjudaLuta.pedir(acao, mover, rng.randf() < 0.2)
