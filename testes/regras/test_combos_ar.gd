extends GdUnitTestSuite
## Jogar para cima, bater no ar e derrubar (011, historia 2).

const A := Comando.Acao
const E := Lutador.Estado
const LISTA := ["L L L L", "L ... L L", "L L P", "L L ... P", "L P", "ar: L L L", "ar: L ... P"]


func test_gancho_joga_para_cima_e_o_pulo_vai_atras() -> void:
	var l := _luta()
	l.lutadores[0].dados.combos[4].golpe.arremesso = Vector2(0, 11)
	AjudaLuta.fazer(l, "L P")
	assert_int(AjudaLuta.ate(l, 20, func() -> bool: return l.lutadores[1].estado == E.ARREMESSADO)).is_greater(0)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 10)
	assert_bool(l.lutadores[0].no_ar() and l.lutadores[1].no_ar()).is_true()
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("aereo")
	AjudaLuta.passar(l, 9)
	assert_int(l.lutadores[1].acertos_recebidos).is_equal(3)


func test_acertar_no_ar_segura_os_dois_e_errar_nao_segura_ninguem() -> void:
	var quedas := []
	for distancia: float in [1.4, 8.0]:
		var l := _luta(distancia)
		AjudaLuta.erguer(l, 3.0)
		AjudaLuta.fazer(l, "ar: L")
		AjudaLuta.passar(l, 20)
		quedas.append(3.0 - l.lutadores[0].posicao.y)
		if distancia < 2.0:
			assert_float(absf(l.lutadores[0].posicao.y - l.lutadores[1].posicao.y)).is_less(0.9)
	assert_float(quedas[0]).is_less(quedas[1] - 0.5)


func test_o_combo_do_ar_inteiro_conecta_seguido_e_com_pausa() -> void:
	for caso: Array in [["ar: L L L", "teste_5"], ["ar: L ... P", "teste_6"]]:
		var l := _luta(1.4)
		AjudaLuta.erguer(l, 2.2)
		AjudaLuta.fazer(l, caso[0])
		assert_str(l.lutadores[0].golpe_atual.nome).is_equal(caso[1])
		AjudaLuta.passar(l, 12)
		assert_bool(l.lutadores[0].conectou).override_failure_message(str(caso)).is_true()


func test_na_pausa_no_ar_a_queda_e_lenta_so_para_quem_acertou() -> void:
	var l := _luta(1.4)
	AjudaLuta.erguer(l, 3.0)
	AjudaLuta.fazer(l, "ar: L")
	AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[0].estado == E.LIVRE)
	var antes := l.lutadores[0].velocidade.y
	AjudaLuta.passar(l, 1)
	assert_float(antes - l.lutadores[0].velocidade.y).is_equal_approx(32.0 * 0.4 / 60.0, 0.001)
	l = _luta(8.0)
	AjudaLuta.erguer(l, 3.0)
	AjudaLuta.fazer(l, "ar: L")
	AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[0].estado == E.LIVRE)
	antes = l.lutadores[0].velocidade.y
	AjudaLuta.passar(l, 1)
	assert_float(antes - l.lutadores[0].velocidade.y).is_equal_approx(32.0 / 60.0, 0.001)


func test_o_golpe_que_desce_leva_os_dois_ao_chao() -> void:
	var l := _luta(1.4)
	var g := l.lutadores[0].dados.combos[6].golpe
	g.arremesso = Vector2(3, -18)
	g.puxa = true
	AjudaLuta.erguer(l, 3.0)
	AjudaLuta.fazer(l, "ar: L ... P")
	AjudaLuta.passar(l, 24)
	for i in 2:
		assert_bool(l.lutadores[i].no_ar()).is_false()
	assert_int(l.lutadores[1].estado).is_equal(E.LEVANTANDO)


func test_pousar_acaba_o_combo() -> void:
	var l := _luta(8.0)
	AjudaLuta.erguer(l, 0.6)
	AjudaLuta.fazer(l, "ar: L")
	AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[0].estado == E.LIVRE)
	assert_bool(l.lutadores[0].no_ar()).is_false()
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[0].combo_no).is_equal(0)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("leve_1")


## Quem aperta sem parar no ar solta o inimigo no limite de sempre.
func test_no_ar_o_limite_do_combo_continua() -> void:
	var l := _luta(1.4)
	l.lutadores[0].dados.pulos = 1000
	AjudaLuta.erguer(l, 5.0)
	var preso := 0
	var mais := 0
	for i in 900:
		l.lutadores[0].posicao = l.lutadores[1].posicao + Vector3(0, 0, 1.2)
		l.lutadores[1].vida = 1000.0
		l.avancar(AjudaLuta.pedir(A.LEVE if i % 40 else A.PULO), AjudaLuta.pedir())
		preso = preso + 1 if l.lutadores[1].estado == E.ATORDOADO else 0
		mais = maxi(mais, preso)
		assert_int(l.lutadores[1].acertos_recebidos).is_less_equal(15)
	assert_int(mais).is_between(20, 151)


func test_lutador_sem_lista_cai_como_antes() -> void:
	var l := AjudaLuta.luta(1.4)
	AjudaLuta.erguer(l, 3.0)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 12)
	assert_float(l.lutadores[0].velocidade.y).is_less(0.0)


func _luta(distancia := 1.6) -> Luta:
	return AjudaLuta.luta_combos(LISTA, distancia)
