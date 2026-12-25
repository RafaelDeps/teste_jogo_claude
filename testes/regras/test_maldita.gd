extends GdUnitTestSuite
## A Maldita e a fera: raiva, troca de corpo e os poderes das duas formas (013).

const A := Comando.Acao
const E := Lutador.Estado


func test_as_duas_fichas_sao_validas_e_combinam() -> void:
	var ela := _ficha()
	assert_array(ela.validar()).is_empty()
	assert_object(ela.outra).is_not_null()
	assert_array(ela.outra.validar()).is_empty()
	assert_object(ela.outra.especial).is_same(ela.especial)
	assert_float(ela.outra.fator_vida).is_equal(ela.fator_vida)
	assert_float(ela.outra.fator_dash).is_equal(ela.fator_dash)
	assert_float(ela.outra.fator_dano).is_greater(ela.fator_dano)
	assert_float(ela.outra.fator_velocidade).is_greater(ela.fator_velocidade)


func test_ficha_com_outra_forma_que_nao_combina_nao_passa() -> void:
	for campo: String in ["fator_vida", "fator_dash", "passiva"]:
		var d: DadosLutador = _ficha().duplicate()
		d.outra = d.outra.duplicate()
		d.outra.set(campo, &"x" if campo == "passiva" else 1.21)
		assert_array(d.validar()).override_failure_message(campo).is_not_empty()


func test_bater_e_apanhar_da_raiva() -> void:
	var l := _luta(1.6)
	var ela := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 12)
	assert_float(ela.furia).is_equal_approx((1000.0 - l.lutadores[1].vida) * KitMaldita.POR_DANO_FEITO, 0.01)
	assert_float(ela.furia).is_greater(0.0)
	AjudaLuta.passar(l, 40)
	var antes := ela.furia
	var vida := ela.vida
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 12)
	assert_float(vida - ela.vida).is_greater(0.0)
	assert_float(ela.furia - antes).is_equal_approx((vida - ela.vida) * KitMaldita.POR_DANO_RECEBIDO, 0.01)


func test_quem_nao_e_maldito_nao_junta_raiva() -> void:
	var l := AjudaLuta.luta(1.6)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 12)
	assert_float(l.lutadores[0].furia + l.lutadores[1].furia).is_equal(0.0)


func test_sem_raiva_nao_vira() -> void:
	var l := _luta(6.0)
	l.lutadores[0].furia = KitMaldita.MINIMO - 1.0
	var negou := false
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	for i in 20:
		AjudaLuta.passar(l, 1)
		negou = negou or AjudaLuta.teve(l, Evento.Tipo.PODER_NEGADO)
	assert_bool(negou).is_true()
	assert_bool(l.lutadores[0].fera()).is_false()


func test_vira_troca_tudo_e_guarda_vida_e_especial() -> void:
	var l := _luta(6.0)
	var ela := l.lutadores[0]
	ela.vida = 512.0
	ela.especial = 63.0
	_virar(l)
	assert_bool(ela.fera()).is_true()
	assert_object(ela.dados).is_same(_ficha().outra)
	assert_float(ela.vida).is_equal(512.0)
	assert_float(ela.especial).is_equal(63.0)
	AjudaLuta.passar(l, 30)
	assert_int(ela.estado).is_equal(E.LIVRE)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_str(ela.golpe_atual.nome).is_equal("bote")


func test_o_surto_empurra_quem_esta_perto_para_longe_dela() -> void:
	for lado: float in [1.0, -1.0]:
		var l := _luta(6.0)
		l.lutadores[0].posicao = Vector3.ZERO
		l.lutadores[1].posicao = Vector3(2.0 * lado, 0, 0)
		_virar(l)
		AjudaLuta.passar(l, 20)
		assert_float(l.lutadores[1].vida).is_less(1000.0)
		assert_float(l.lutadores[1].posicao.x * lado).is_greater(2.8)


func test_apanhar_no_meio_do_surto_nao_gasta_nada() -> void:
	var l := _luta(1.6)
	var ela := l.lutadores[0]
	ela.furia = 60.0
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 12)
	assert_int(ela.estado).is_equal(E.ATORDOADO)
	assert_bool(ela.fera()).is_false()
	assert_float(ela.furia).is_greater_equal(60.0)
	AjudaLuta.passar(l, 40)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	assert_str(ela.golpe_atual.nome).is_equal("surto")


func test_a_raiva_cheia_dura_o_combinado_e_acaba_com_ela_aberta() -> void:
	var l := _luta(9.0)
	var ela := l.lutadores[0]
	_virar(l, 100.0)
	var passos := AjudaLuta.ate(l, 900, func() -> bool: return not ela.fera())
	assert_int(passos).is_between(KitMaldita.DURA - 4, KitMaldita.DURA + 4)
	assert_int(ela.estado).is_equal(E.EXPOSTO)
	assert_float(ela.furia).is_equal(0.0)
	AjudaLuta.passar(l, KitMaldita.ABERTA + 1)
	assert_int(ela.estado).is_equal(E.LIVRE)


func test_acertar_como_fera_devolve_um_pouco() -> void:
	var l := _luta(6.0)
	var ela := l.lutadores[0]
	_virar(l, 60.0)
	AjudaLuta.passar(l, 30)
	ela.posicao = l.lutadores[1].posicao + Vector3(1.5, 0, 0)
	var antes := ela.furia
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	var passos := AjudaLuta.ate(l, 30, func() -> bool: return ela.conectou)
	assert_int(passos).is_greater(0)
	assert_float(ela.furia).is_greater(antes)
	assert_float(ela.furia).is_less_equal(antes + KitMaldita.POR_ACERTO)


func test_voltar_a_si_e_na_hora_e_guarda_a_raiva_que_sobrou() -> void:
	var l := _luta(9.0)
	var ela := l.lutadores[0]
	_virar(l, 80.0)
	AjudaLuta.passar(l, 100)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.ate(l, 30, func() -> bool: return not ela.fera())
	assert_float(ela.furia).is_between(50.0, 78.0)
	AjudaLuta.passar(l, 12)
	assert_int(ela.estado).is_equal(E.LIVRE)
	# O surto descansa: nao da para ficar trocando so pela pancada.
	assert_int(ela.recargas[2]).is_greater(60)


func test_apertar_o_surto_duas_vezes_nao_desfaz() -> void:
	var l := _luta(9.0)
	l.lutadores[0].furia = 100.0
	for i in 40:
		l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	assert_bool(l.lutadores[0].fera()).is_true()


func test_a_fera_nao_defende_nem_apara() -> void:
	var l := _luta(6.0)
	var ela := l.lutadores[0]
	_virar(l)
	AjudaLuta.passar(l, 30)
	AjudaLuta.passar(l, 5, AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true))
	assert_int(ela.estado).is_equal(E.LIVRE)
	l.avancar(AjudaLuta.pedir(A.APARAR), AjudaLuta.pedir())
	assert_bool(l.eventos.any(func(e: Evento) -> bool: return e.nome == &"rosnou")).is_true()
	AjudaLuta.passar(l, 3)
	assert_int(ela.estado).is_equal(E.LIVRE)
	assert_int(ela.janela_parry).is_equal(0)


## Ela nao se defende, entao aguenta mais. O couro nao vale para a mulher.
func test_o_couro_da_fera_segura_parte_do_dano() -> void:
	var tirou: Array[float] = []
	for vira: bool in [false, true]:
		var l := _fera(1.6) if vira else _luta(1.6)
		var ela := l.lutadores[0]
		ela.acertos_recebidos = 0
		var antes := ela.vida
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.LEVE))
		AjudaLuta.passar(l, 12)
		tirou.append(antes - ela.vida)
	assert_float(tirou[0]).is_greater(0.0)
	assert_float(tirou[1]).is_equal_approx(tirou[0] * KitMaldita.COURO, 0.01)


func test_fera_aparada_se_solta_antes() -> void:
	var tempo: Array[int] = []
	for vira: bool in [false, true]:
		var l := _fera(1.5) if vira else _luta(1.5)
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir(A.APARAR))
		assert_int(AjudaLuta.ate(l, 30, func() -> bool: return l.lutadores[0].estado == E.EXPOSTO)).is_greater(0)
		tempo.append(l.lutadores[0].duracao)
	assert_int(tempo[0]).is_equal(_gerais().exposto)
	assert_int(tempo[1]).is_equal(int(_gerais().exposto * KitMaldita.SE_SOLTA))


func test_cada_forma_guarda_a_propria_recarga() -> void:
	var l := _luta(9.0)
	var ela := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	var dela := ela.recargas[0]
	assert_int(dela).is_greater(60)
	_virar(l, 80.0)
	assert_int(ela.recargas[0]).is_equal(0)
	AjudaLuta.passar(l, 70)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.ate(l, 30, func() -> bool: return not ela.fera())
	assert_int(ela.recargas[0]).is_less(dela - 60)


func test_fera_no_ar_so_volta_quando_pisa() -> void:
	var l := _luta(9.0)
	var ela := l.lutadores[0]
	_virar(l)
	AjudaLuta.passar(l, 30)
	ela.furia = 0.5
	ela.posicao.y = 3.0
	ela.velocidade = Vector3.ZERO
	AjudaLuta.passar(l, 6)
	assert_bool(ela.fera()).is_true()
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return not ela.fera())).is_greater(0)
	assert_bool(ela.no_ar()).is_false()


func test_round_novo_comeca_humana_e_sem_raiva() -> void:
	var l := _luta(6.0)
	var ela := l.lutadores[0]
	var antes := ela.dados
	_virar(l, 90.0)
	l.partida.preparar_round(l)
	assert_bool(ela.fera()).is_false()
	assert_object(ela.dados).is_same(antes)
	assert_float(ela.furia).is_equal(0.0)
	assert_array(Array(ela.recargas)).is_equal([0, 0, 0])
	assert_array(Array(ela.recargas_outra)).is_equal([0, 0, 0])


func test_rasgo_voa_e_fere_de_longe() -> void:
	var l := _luta(7.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 70, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(10)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(_ficha().poderes[0].dano, 0.1)


func test_rasgo_pode_ser_devolvido() -> void:
	var l := _luta(7.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return not l.efeitos.is_empty() and l.efeitos[0].posicao.distance_to(l.lutadores[1].posicao + Vector3.UP) < 2.0)
	AjudaLuta.aparar(l, 60)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_float(l.lutadores[0].vida).is_less(_vida())


func test_coice_afasta_os_dois() -> void:
	var l := _luta(1.6)
	var ela := l.lutadores[0].posicao
	var dele := l.lutadores[1].posicao
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_less(1000.0)
	assert_float(l.lutadores[0].posicao.distance_to(ela)).is_greater(2.0)
	assert_float(l.lutadores[1].posicao.distance_to(dele)).is_greater(2.0)
	assert_float(l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao)).is_greater(6.0)


func test_bote_chega_em_quem_esta_longe_e_derruba() -> void:
	for longe: float in [2.0, 5.0, 8.0]:
		var l := _fera(longe)
		l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
		assert_int(AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)).override_failure_message("a %.0f m" % longe).is_greater(8)
		assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)


func test_bote_nao_pega_quem_saiu_do_caminho() -> void:
	var l := _fera(7.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 14)
	l.lutadores[1].posicao += Vector3(4, 0, 0)
	AjudaLuta.passar(l, 50)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)
	assert_bool(l.lutadores[0].no_ar()).is_false()


func test_bote_e_coice_param_na_beirada() -> void:
	for caso: Array in [[A.PODER_1, true], [A.PODER_2, false]]:
		var l := _luta(4.0)
		l.config.mapa = _ilha()
		var ela := l.lutadores[0]
		var rumo := (l.lutadores[1].posicao - ela.posicao).normalized()
		ela.posicao = Vector3.ZERO
		l.lutadores[1].posicao = rumo * 7.0
		if caso[1]:
			_virar(l)
			AjudaLuta.passar(l, 30)
			l.lutadores[1].posicao = rumo * 7.0
			l.lutadores[1].velocidade = Vector3.ZERO
		l.avancar(AjudaLuta.pedir(caso[0]), AjudaLuta.pedir())
		for i in 45:
			AjudaLuta.passar(l, 1)
			assert_float(ela.chao).override_failure_message("%s caiu" % caso[0]).is_not_equal(Mapa.VAZIO)


func test_uivo_fere_pouco_e_deixa_lento() -> void:
	var l := _fera(3.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(8)
	assert_float(1000.0 - l.lutadores[1].vida).is_less(100.0)
	assert_int(l.lutadores[1].lento).is_greater(60)


func test_uivo_passa_por_baixo_de_quem_pula() -> void:
	var l := _fera(3.0)
	l.lutadores[1].posicao.y = 3.0
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	for i in 50:
		l.lutadores[1].posicao.y = 3.0
		l.lutadores[1].velocidade = Vector3.ZERO
		AjudaLuta.passar(l, 1)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_a_boca_avisa_antes_e_enche_a_raiva() -> void:
	var l := _luta(6.0)
	var ela := l.lutadores[0]
	ela.especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return not l.efeitos.is_empty())).is_greater(0)
	assert_int(l.efeitos[0].passos_restantes).is_greater_equal(40)
	AjudaLuta.passar(l, 70)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(_ficha().especial.dano, 0.1)
	assert_float(ela.furia).is_equal(KitMaldita.CHEIA)


func test_quem_sai_da_boca_escapa() -> void:
	var l := _luta(6.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return not l.efeitos.is_empty())
	AjudaLuta.passar(l, 100, AjudaLuta.pedir(), AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_float(l.lutadores[0].furia).is_equal(0.0)


func test_boca_roubada_nao_da_raiva() -> void:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	c.lutadores = [AjudaLuta.de_verdade("apostador"), _ficha()]
	var l := Luta.new(c, 1)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 160)
	assert_float(l.lutadores[1].vida).is_less(_vida())
	assert_float(l.lutadores[0].furia).is_equal(0.0)


func test_duas_malditas_cada_uma_com_a_sua() -> void:
	var l := AjudaLuta.luta_com_todos(["maldita", "maldita"], [0, 1])
	_virar(l, 90.0)
	assert_bool(l.lutadores[0].fera()).is_true()
	assert_bool(l.lutadores[1].fera()).is_false()


func test_os_combos_mudam_com_a_forma() -> void:
	var ela := _ficha()
	assert_int(ela.combos.size()).is_equal(7)
	assert_int(ela.outra.combos.size()).is_equal(7)
	var iguais := 0
	for a in ela.combos:
		for b in ela.outra.combos:
			iguais += 1 if a.comando == b.comando else 0
	assert_int(iguais).is_less_equal(2)


func _ficha() -> DadosLutador:
	return load("res://dados/lutadores/maldita.tres")


func _gerais() -> DadosGerais:
	return load("res://dados/geral.tres")


func _vida() -> float:
	return 1000.0 * _ficha().fator_vida


func _luta(distancia: float) -> Luta:
	return AjudaLuta.luta_com("maldita", distancia)


## Enche a raiva e aperta o surto, ate o passo em que ela vira.
func _virar(l: Luta, furia := 100.0) -> void:
	l.lutadores[0].furia = furia
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[0].fera())).is_greater(0)


func _fera(distancia: float) -> Luta:
	var l := _luta(9.0)
	_virar(l)
	AjudaLuta.passar(l, 30)
	var rumo := (l.lutadores[1].posicao - l.lutadores[0].posicao).normalized()
	l.lutadores[1].posicao = l.lutadores[0].posicao + rumo * distancia
	AjudaLuta.passar(l, 1)
	return l


## Um chao redondo de tres metros no meio do nada.
func _ilha() -> DadosMapa:
	var m := DadosMapa.new()
	m.tem_chao = false
	var b := BlocoMapa.new()
	b.redondo = true
	b.tamanho = Vector3(6, 1, 6)
	b.centro = Vector3(0, -1, 0)
	m.blocos = [b]
	m.preparar()
	return m
