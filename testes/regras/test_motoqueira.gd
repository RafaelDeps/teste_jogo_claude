extends GdUnitTestSuite
## A Motoqueira: atropelar com direcao, laco, empinada, gasolina e o globo da morte (016).

const A := Comando.Acao
const E := Lutador.Estado


func test_a_ficha_e_valida() -> void:
	var d := _ficha()
	assert_array(d.validar()).is_empty()
	assert_array(d.poderes.map(func(p: DadosPoder) -> String: return p.nome)).is_equal(["arrancada", "laco", "empinada"])
	assert_str(d.especial.nome).is_equal("globo")
	assert_int(d.combos.size()).is_equal(7)


func test_a_moto_avisa_antes_de_correr() -> void:
	var l := _luta(6.0)
	var ela := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_ficha().poderes[0].preparo).is_greater_equal(12)
	var de := ela.posicao
	AjudaLuta.passar(l, 11)
	assert_float(ela.posicao.distance_to(de)).is_less(0.1)
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(3)
	assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)


func test_atropela_e_segue_em_frente_ferindo_uma_vez_so() -> void:
	var l := _luta(4.0)
	var ela := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)
	var onde := ela.posicao
	AjudaLuta.passar(l, 16)
	assert_float(ela.posicao.distance_to(onde)).is_greater(1.5)
	assert_float(1000.0 - l.lutadores[1].vida).is_less(_ficha().poderes[0].dano + l.gerais.muro_dano + 1.0)


func test_cada_inimigo_do_caminho_e_atropelado() -> void:
	var l := AjudaLuta.luta_com_todos(["motoqueira"], [0, 1, 1])
	l.lutadores[0].posicao = Vector3(-8, 0, 0)
	l.lutadores[1].posicao = Vector3(-3, 0, 0)
	l.lutadores[2].posicao = Vector3(2, 0, 0)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.PODER_1) })
	AjudaLuta.passar_todos(l, 70)
	assert_float(l.lutadores[1].vida).is_less(1000.0)
	assert_float(l.lutadores[2].vida).is_less(1000.0)


func test_quem_dirige_e_o_jogador_e_a_curva_tem_limite() -> void:
	var l := _luta(6.0)
	var ela := l.lutadores[0]
	l.lutadores[1].posicao = Vector3(0, 0, -11)
	ela.posicao = Vector3(-4, 0, 0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, _ficha().poderes[0].preparo)
	var rumo := ela.direcao
	var contra := Vector2(-rumo.x, -rumo.z)
	var passos := 0
	while ela.direcao.angle_to(-rumo) > 0.1 and passos < 90:
		var antes := ela.direcao
		AjudaLuta.passar(l, 1, AjudaLuta.pedir(A.NENHUMA, contra))
		assert_float(rad_to_deg(antes.angle_to(ela.direcao))).is_less(4.0)
		if KitMotoqueira.correndo(ela):
			passos += 1
		else:
			break
	assert_int(passos).is_greater_equal(45)


func test_sem_direcao_a_moto_vai_reto() -> void:
	var l := _luta(6.0)
	var ela := l.lutadores[0]
	ela.posicao = Vector3(-9, 0, 0)
	l.lutadores[1].posicao = Vector3(0, 0, 0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 20)
	var rumo := ela.direcao
	l.lutadores[1].posicao = Vector3(0, 0, 8)
	AjudaLuta.passar(l, 20)
	assert_float(rad_to_deg(rumo.angle_to(ela.direcao))).is_less(0.5)


func test_na_parede_ela_freia() -> void:
	var l := _luta(3.0)
	var ela := l.lutadores[0]
	ela.posicao = Vector3(8, 0, 0)
	l.lutadores[1].posicao = Vector3(11.4, 0, 0)
	l.lutadores[1].imune = true
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 60)
	assert_int(ela.estado).is_equal(E.LIVRE)
	assert_float(ela.vida).is_equal(_vida())


func test_na_beirada_ela_freia_e_nao_cai() -> void:
	for freia: bool in [false, true]:
		var l := _luta(4.0)
		l.config.mapa = _ilha()
		var ela := l.lutadores[0]
		ela.posicao = Vector3(-2, 0, 0)
		l.lutadores[1].posicao = Vector3(9, 0, 0)
		l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
		for i in 80:
			l.avancar(AjudaLuta.pedir(A.PODER_1 if freia and i == 22 else A.NENHUMA), AjudaLuta.pedir())
			assert_float(ela.chao).is_not_equal(Mapa.VAZIO)


func test_defendida_a_moto_para_ali() -> void:
	var l := _luta(5.0)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	l.avancar(AjudaLuta.pedir(A.PODER_1), guarda)
	var ela := l.lutadores[0]
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return AjudaLuta.teve(l, Evento.Tipo.DEFENDIDO), null, guarda)).is_greater(0)
	AjudaLuta.passar(l, 12, null, guarda)
	assert_bool(KitMotoqueira.correndo(ela)).is_false()
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(_ficha().poderes[0].dano * 0.3, 0.1)


func test_aparada_ela_fica_aberta() -> void:
	var l := _luta(5.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao) < 2.6)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.APARAR))
	assert_int(AjudaLuta.ate(l, 12, func() -> bool: return l.lutadores[0].estado == E.EXPOSTO)).is_greater_equal(0)


func test_quem_apanha_cai_da_moto() -> void:
	var l := _luta(1.6)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 9)
	assert_int(l.lutadores[0].estado).is_equal(E.ATORDOADO)
	assert_bool(KitMotoqueira.correndo(l.lutadores[0])).is_false()


func test_o_mesmo_botao_freia_no_cavalo_de_pau() -> void:
	var l := _luta(6.0)
	var ela := l.lutadores[0]
	ela.posicao = Vector3(-8, 0, 0)
	l.lutadores[1].posicao = Vector3(1, 0, 0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return ela.posicao.x > -3.0)
	# Do lado dela, fora do caminho da moto.
	l.lutadores[1].posicao = ela.posicao + Vector3(1.0, 0, 2.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_str(ela.golpe_atual.nome).is_equal("cavalo_de_pau")
	assert_int(AjudaLuta.ate(l, 20, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(3)
	assert_int(l.lutadores[1].queima_vezes).is_greater(0)
	assert_int(ela.recargas[0]).is_greater(200)
	AjudaLuta.passar(l, 40)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(ela.estado).is_equal(E.LIVRE)


func test_o_laco_joga_para_o_lado_pedido() -> void:
	for lado: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var l := _luta(5.0)
		var antes := l.lutadores[1].posicao
		l.avancar(AjudaLuta.pedir(A.PODER_2, lado), AjudaLuta.pedir())
		var pede := AjudaLuta.pedir(A.NENHUMA, lado)
		assert_int(AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[1].estado == E.ARREMESSADO, pede)).is_greater(8)
		AjudaLuta.passar(l, 14, pede)
		var andou := l.lutadores[1].posicao - antes
		assert_float(Vector2(andou.x, andou.z).normalized().dot(lado)).override_failure_message(str(lado)).is_greater(0.8)
		assert_int(l.lutadores[1].queima_vezes).is_greater(0)


func test_sem_lado_o_laco_traz_para_perto() -> void:
	for longe: float in [3.0, 5.0, 6.5]:
		var l := _luta(longe)
		l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
		AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[1].estado == E.ARREMESSADO)
		AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].estado != E.ARREMESSADO)
		assert_float(l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao)).override_failure_message("a %.1f m" % longe).is_between(1.0, 2.6)


func test_o_laco_nao_atravessa_parede_nem_vai_longe_demais() -> void:
	var l := _luta(9.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 50)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	l = _luta(5.0)
	var m := DadosMapa.new()
	var b := BlocoMapa.new()
	b.tamanho = Vector3(0.6, 3, 6)
	b.centro = Vector3.ZERO
	m.blocos = [b]
	m.preparar()
	l.config.mapa = m
	l.lutadores[0].posicao = Vector3(-2.5, 0, 0)
	l.lutadores[1].posicao = Vector3(2.5, 0, 0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 50)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_a_roda_segura_tiro_da_frente_e_nao_o_das_costas() -> void:
	for pelas_costas: bool in [false, true]:
		var l := _luta(7.0)
		var ela := l.lutadores[0]
		l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
		AjudaLuta.passar(l, 12)
		var rasgo: DadosPoder = load("res://dados/golpes/rasgo.tres")
		var vem := -ela.direcao if not pelas_costas else ela.direcao
		Efeitos.disparar(l, 1, rasgo, Efeito.Tipo.RAJADA, ela.posicao - vem * 3.0 + Vector3.UP, vem)
		var segurou := false
		for i in 20:
			AjudaLuta.passar(l, 1)
			segurou = segurou or l.eventos.any(func(e: Evento) -> bool: return e.nome == &"roda_segurou")
		assert_bool(segurou).is_equal(not pelas_costas)
		assert_bool(ela.vida < _vida()).is_equal(pelas_costas)


func test_a_empinada_cai_em_quem_esta_na_frente() -> void:
	var l := _luta(3.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	var p := _ficha().poderes[2]
	var quando := AjudaLuta.ate(l, 70, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_int(quando).is_between(p.preparo + p.ativo - 3, p.preparo + p.ativo + 3)
	assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)
	l = _luta(9.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, 70)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_empinar_na_beirada_nao_derruba_ela() -> void:
	var l := _luta(4.0)
	l.config.mapa = _ilha()
	l.lutadores[0].posicao = Vector3(1.5, 0, 0)
	l.lutadores[1].posicao = Vector3(9, 0, 0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	for i in 70:
		AjudaLuta.passar(l, 1)
		assert_float(l.lutadores[0].chao).is_not_equal(Mapa.VAZIO)


func test_quem_pega_fogo_sofre_mais_e_o_fogo_reaviva() -> void:
	var tirou: Array[float] = []
	for queima: int in [0, 1]:
		var l := _luta(1.6)
		var ele := l.lutadores[1]
		ele.queima_vezes = queima
		ele.queima_falta = 500
		ele.queima_intervalo = 500
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
		AjudaLuta.ate(l, 20, func() -> bool: return ele.vida < 1000.0)
		tirou.append(1000.0 - ele.vida)
		assert_int(ele.queima_vezes).is_equal(0 if queima == 0 else KitMotoqueira.REAVIVA)
	assert_float(tirou[1] / tirou[0]).is_equal_approx(1.0 + KitMotoqueira.GASOLINA, 0.001)


func test_so_ela_tem_gasolina() -> void:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[1].queima_vezes = 1
	l.lutadores[1].queima_falta = 500
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.ate(l, 20, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(30.0, 0.01)


func test_o_globo_avisa_prende_e_joga_para_fora() -> void:
	var l := _luta(5.0)
	var ela := l.lutadores[0]
	ela.especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return not l.efeitos.is_empty())).is_greater(0)
	assert_int(l.efeitos[0].passos_restantes).is_greater_equal(40)
	var alto := 0.0
	for i in 200:
		AjudaLuta.passar(l, 1)
		alto = maxf(alto, ela.posicao.y)
	assert_float(alto).is_greater(3.0)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(_ficha().especial.dano, l.gerais.muro_dano + 0.1)
	assert_int(ela.estado).is_equal(E.LIVRE)
	assert_bool(ela.no_ar()).is_false()


func test_na_beira_do_lugar_o_globo_chega_para_dentro() -> void:
	for com_mapa: bool in [false, true]:
		var l := _luta(5.0)
		if com_mapa:
			l.config.mapa = DadosMapa.new()
			l.config.mapa.limite = Vector2(12, 12)
		var longe := 12.0 if com_mapa else l.gerais.raio_arena
		var ela := l.lutadores[0]
		l.lutadores[1].posicao = Vector3(longe - 0.5, 0, 0)
		ela.posicao = Vector3(longe - 5.0, 0, 0)
		ela.especial = 100.0
		l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
		var maior := 0.0
		for i in 200:
			AjudaLuta.passar(l, 1)
			maior = maxf(maior, absf(ela.posicao.x))
		assert_float(maior).is_less_equal(longe)
		assert_float(l.lutadores[1].vida).is_less(1000.0)


func test_quem_sai_da_marca_escapa_do_globo() -> void:
	var l := _luta(5.0)
	var ela := l.lutadores[0]
	ela.especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return not l.efeitos.is_empty())
	l.lutadores[1].posicao += Vector3(0, 0, 6)
	AjudaLuta.passar(l, 80)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_array(l.efeitos).is_empty()
	assert_int(ela.estado).is_equal(E.LIVRE)


func test_dois_no_globo_apanham_os_dois() -> void:
	var l := AjudaLuta.luta_com_todos(["motoqueira"], [0, 1, 1])
	l.lutadores[0].posicao = Vector3(-5, 0, 0)
	l.lutadores[1].posicao = Vector3(0, 0, 0)
	l.lutadores[2].posicao = Vector3(1.2, 0, 0)
	l.lutadores[0].especial = 100.0
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.ESPECIAL) })
	AjudaLuta.passar_todos(l, 200)
	for i in [1, 2]:
		assert_float(1000.0 - l.lutadores[i].vida).is_greater(_ficha().especial.dano * 0.9)


func test_o_globo_acaba_com_todos_em_lugar_firme() -> void:
	var l := _luta(4.0)
	l.config.mapa = _ilha()
	l.lutadores[0].posicao = Vector3(-2, 0, 0)
	l.lutadores[1].posicao = Vector3(2.2, 0, 0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 220, func() -> bool: return l.lutadores[0].estado == E.LIVRE)).is_greater(60)
	assert_float(l.lutadores[0].chao).is_not_equal(Mapa.VAZIO)
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)
	assert_float(l.lutadores[0].vida).is_equal(_vida())


func test_a_defesa_nao_impede_o_globo_de_fechar() -> void:
	var l := _luta(5.0)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), guarda)
	AjudaLuta.passar(l, 200, null, guarda)
	assert_float(1000.0 - l.lutadores[1].vida).is_greater(_ficha().especial.dano * 0.9)


func test_o_sombra_rouba_o_globo_e_nao_leva_a_gasolina() -> void:
	var l := AjudaLuta.luta_com_todos(["apostador", "motoqueira"], [0, 1])
	l.lutadores[0].posicao = Vector3(-3, 0, 0)
	l.lutadores[1].posicao = Vector3(3, 0, 0)
	l.lutadores[0].especial = 100.0
	var antes := l.lutadores[1].vida
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 330)
	assert_float(antes - l.lutadores[1].vida).is_greater(200.0)
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)


func _ficha() -> DadosLutador:
	return load("res://dados/lutadores/motoqueira.tres")


func _vida() -> float:
	return 1000.0


func _luta(distancia: float) -> Luta:
	return AjudaLuta.luta_com("motoqueira", distancia)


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
