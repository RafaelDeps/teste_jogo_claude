extends GdUnitTestSuite

const A := Comando.Acao


func test_tudo_congela_inclusive_o_relogio() -> void:
	var l := _luta_com_pausa()
	assert_int(l.pausa).is_equal(8)
	var antes := [l.lutadores[0].posicao, l.lutadores[1].posicao, l.partida.relogio, l.lutadores[0].passos_no_estado]
	AjudaLuta.passar(l, 8, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_array([l.lutadores[0].posicao, l.lutadores[1].posicao, l.partida.relogio, l.lutadores[0].passos_no_estado]).is_equal(antes)
	AjudaLuta.passar(l, 1)
	assert_int(l.partida.relogio).is_equal(antes[2] - 1)


func test_comando_apertado_na_pausa_sai_depois() -> void:
	var l := _luta_com_pausa()
	l.avancar(AjudaLuta.pedir(A.DASH), AjudaLuta.pedir())
	AjudaLuta.passar(l, 7)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.ATACANDO)
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.DASH)


func _luta_com_pausa() -> Luta:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[0].dados.pesado.pausa_impacto = 8
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 14)
	return l
