extends GdUnitTestSuite

const A := Comando.Acao


func test_defender_corta_80_por_cento_e_nao_atordoa() -> void:
	var l := AjudaLuta.luta(1.6)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	AjudaLuta.passar(l, 10, null, guarda)
	l.avancar(AjudaLuta.pedir(A.LEVE), guarda)
	AjudaLuta.passar(l, 5, null, guarda)
	assert_float(l.lutadores[1].vida).is_equal_approx(994.0, 0.01)
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.DEFENDENDO)
	assert_bool(l.lutadores[0].conectou).is_false()
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.DEFENDIDO)).is_true()


func test_apos_defender_fica_preso_8_passos() -> void:
	var l := AjudaLuta.luta(1.6)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	AjudaLuta.passar(l, 10, null, guarda)
	l.avancar(AjudaLuta.pedir(A.LEVE), guarda)
	AjudaLuta.passar(l, 5, null, guarda)
	AjudaLuta.passar(l, 7)
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.DEFENDENDO)
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.LIVRE)


func test_defesa_no_ultimo_instante_anula_e_expoe_o_atacante() -> void:
	var l := _defesa_perfeita()
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.EXPOSTO)
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.DEFESA_PERFEITA)).is_true()
	AjudaLuta.passar(l, 29)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.EXPOSTO)
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.LIVRE)


func test_defesa_perfeita_libera_contra_ataque_imediato() -> void:
	var l := _defesa_perfeita()
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PESADO))
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.ATACANDO)
	AjudaLuta.passar(l, 14)
	assert_float(l.lutadores[0].vida).is_less(1000.0)


func test_ficar_apertando_defesa_nao_da_defesa_perfeita() -> void:
	var l := AjudaLuta.luta(1.6)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	for i in 5:
		AjudaLuta.passar(l, 3, null, guarda)
		AjudaLuta.passar(l, 1)
	l.avancar(AjudaLuta.pedir(A.LEVE), guarda)
	AjudaLuta.passar(l, 5, null, guarda)
	assert_int(l.lutadores[0].estado).is_not_equal(Lutador.Estado.EXPOSTO)
	assert_float(l.lutadores[1].vida).is_equal_approx(994.0, 0.01)


func test_nao_defende_no_ar() -> void:
	var l := AjudaLuta.luta()
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 3, AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true))
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.LIVRE)


func test_da_para_sair_da_defesa_com_dash() -> void:
	var l := AjudaLuta.luta()
	AjudaLuta.passar(l, 10, AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true))
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0), true), AjudaLuta.pedir())
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.DASH)


func _defesa_perfeita() -> Luta:
	var l := AjudaLuta.luta(1.6)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 2)
	AjudaLuta.passar(l, 3, null, guarda)
	return l
