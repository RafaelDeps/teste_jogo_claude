extends GdUnitTestSuite
## Onde o golpe proprio pega, quantas vezes, e o que nao pode fazer (011, historia 2).

const A := Comando.Acao
const E := Lutador.Estado


func test_a_frente_nao_pega_quem_esta_atras_e_em_volta_pega() -> void:
	for caso: Array in [[DadosAssinatura.Lugar.FRENTE, false], [DadosAssinatura.Lugar.EM_VOLTA, true]]:
		var g := _golpe()
		g.lugar = caso[0]
		g.raio = 2.0
		var l := _quatro(g, [Vector3(0, 0, -1.4), Vector3(0, 0, 1.4), Vector3(9, 0, 9)])
		AjudaLuta.passar_todos(l, 14)
		assert_float(l.lutadores[1].vida).is_less(1000.0)
		assert_bool(l.lutadores[2].vida < 1000.0).is_equal(caso[1])
		if caso[1]:
			assert_float(l.lutadores[2].velocidade.z).is_greater(1.0)
		assert_float(l.lutadores[3].vida).is_equal(1000.0)


func test_no_chao_nasce_debaixo_do_inimigo_ate_a_distancia() -> void:
	for caso: Array in [[3.5, true], [6.0, false]]:
		var l := _sozinho(_do_chao(), caso[0])
		AjudaLuta.passar(l, 14)
		assert_bool(l.lutadores[1].vida < 1000.0).override_failure_message(str(caso)).is_equal(caso[1])


func test_no_chao_o_lugar_e_marcado_no_comeco_e_da_para_sair() -> void:
	var l := _sozinho(_do_chao(), 3.0)
	AjudaLuta.passar(l, 1)
	l.lutadores[1].posicao += Vector3(3, 0, 0)
	AjudaLuta.passar(l, 14)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_no_chao_nao_pega_quem_esta_no_alto() -> void:
	var l := _sozinho(_do_chao(), 3.0)
	l.lutadores[1].posicao.y = 3.0
	AjudaLuta.passar(l, 11)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_varias_batidas_contam_como_um_acerto_e_so_a_ultima_arremessa() -> void:
	var l := _sozinho(_tres_batidas(), 1.4)
	AjudaLuta.passar(l, 9 + 8)
	assert_int(l.lutadores[1].estado).is_equal(E.ATORDOADO)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - 40.0, 0.01)
	AjudaLuta.passar(l, 6)
	assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - 40.0 - 50.0, 0.01)
	assert_int(l.lutadores[1].acertos_recebidos).is_equal(1)


func test_na_luta_de_quatro_cada_um_leva_cada_batida_uma_vez() -> void:
	var g := _tres_batidas()
	g.lugar = DadosAssinatura.Lugar.EM_VOLTA
	g.raio = 2.0
	var l := _quatro(g, [Vector3(0, 0, -1.4), Vector3(1.4, 0, 0), Vector3(-1.4, 0, 0)])
	AjudaLuta.passar_todos(l, 30)
	for i: int in [1, 2, 3]:
		assert_float(l.lutadores[i].vida).is_equal_approx(910.0, 0.01)


func test_cada_batida_quebra_o_que_e_quebravel_uma_vez() -> void:
	var l := AjudaLuta.luta_com_todos(["", "arsenal"], [0, 1])
	l.lutadores[1].posicao = Vector3(8, 0, 8)
	var p: DadosPoder = l.lutadores[1].dados.poderes[2]
	var torreta := Efeito.new(Efeito.Tipo.TORRETA, 1, p, l.lutadores[0].posicao + l.lutadores[0].direcao * 1.3, 0.5, 600)
	torreta.vida = 1000.0
	Efeitos.criar(l, torreta)
	Combate.golpear(l, l.lutadores[0], _tres_batidas())
	AjudaLuta.passar(l, 30)
	assert_float(torreta.vida).is_equal_approx(910.0, 0.01)


func test_impulso_para_tras_e_atravessar() -> void:
	var coice := _golpe()
	coice.impulso = -1.0
	var l := _sozinho(coice, 1.6)
	var de := l.lutadores[0].posicao
	var rumo := l.lutadores[0].direcao
	AjudaLuta.passar(l, 24)
	assert_float((l.lutadores[0].posicao - de).dot(rumo)).is_between(-1.4, -0.6)
	var punho := _golpe()
	punho.impulso = 2.6
	punho.atravessa = true
	punho.arremesso = Vector2.ZERO
	punho.atordoamento = 30
	l = _sozinho(punho, 1.4)
	AjudaLuta.passar(l, 24)
	var ate := l.lutadores[1].posicao - l.lutadores[0].posicao
	assert_float(ate.dot(rumo)).is_less(-0.5)
	assert_float(l.lutadores[1].vida).is_less(1000.0)


## Investir na beira de um telhado para no ultimo lugar firme.
func test_o_impulso_nao_leva_para_dentro_do_vao() -> void:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	c.lutadores = [AjudaLuta.lutador(), AjudaLuta.lutador()]
	c.mapa = Mapas.carregar("telhados_cidade")
	var l := Luta.new(c, 1)
	var ele := l.lutadores[0]
	var punho := _golpe()
	punho.impulso = 3.0
	punho.atravessa = true
	var provas := 0
	for i in 16:
		var rumo := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0)
		var onde := ele.seguro if ele.seguro != Vector3.ZERO else ele.posicao
		while Mapa.chao(l, onde + rumo * 0.3, onde.y + Mapa.DEGRAU, -0.4) != Mapa.VAZIO and onde.distance_to(ele.posicao) < 30.0:
			onde += rumo * 0.3
		if Mapa.chao(l, onde + rumo * 2.5, onde.y + 0.1) != Mapa.VAZIO or absf(Mapa.chao(l, onde, onde.y + Mapa.DEGRAU) - onde.y) > 0.05:
			continue
		provas += 1
		ele.mudar(E.LIVRE)
		ele.posicao = onde
		ele.velocidade = Vector3.ZERO
		l.lutadores[1].posicao = onde + rumo * 6.0
		Combate.golpear(l, ele, punho)
		ele.direcao = rumo
		for passo in 30:
			ele.direcao = rumo
			AjudaLuta.passar(l, 1)
			l.lutadores[1].posicao = onde + rumo * 6.0
			assert_bool(ele.no_ar()).override_failure_message("rumo %d, passo %d" % [i, passo]).is_false()
	assert_int(provas).is_greater(3)


func test_o_limite_do_combo_tambem_corta_o_golpe_proprio() -> void:
	var l := _sozinho(_tres_batidas(), 1.4)
	AjudaLuta.passar(l, 11)
	assert_int(l.lutadores[1].estado).is_equal(E.ATORDOADO)
	l.lutadores[1].acertos_recebidos = 15
	AjudaLuta.passar(l, 1)
	assert_bool(l.lutadores[1].imune).is_true()


func test_parry_no_golpe_proprio_deixa_aberto_e_no_chao_nao_vale() -> void:
	var l := _sozinho(_golpe(), 1.4)
	AjudaLuta.aparar(l, 12)
	assert_int(l.lutadores[0].estado).is_equal(E.EXPOSTO)
	l = _sozinho(_do_chao(), 1.6)
	AjudaLuta.aparar(l, 12)
	assert_float(l.lutadores[1].vida).is_less(1000.0)


func test_o_inicio_do_golpe_diz_o_nome() -> void:
	var l := _sozinho(_golpe(), 1.4)
	assert_str(l.eventos[-1].nome).is_equal("soco_x")


func test_arremesso_para_tras_passa_por_cima_de_quem_bate() -> void:
	var g := _golpe()
	g.arremesso = Vector2(-12, 8)
	var l := _sozinho(g, 1.5)
	AjudaLuta.passar(l, 30)
	var fora := l.lutadores[1].posicao - l.lutadores[0].posicao
	assert_float(fora.dot(l.lutadores[0].direcao)).is_less(-1.5)
	assert_float(absf(l.lutadores[0].posicao.z - 0.75)).override_failure_message("o corpo jogado empurrou quem jogou").is_less(0.1)


func test_chamar_puxa_quem_esta_na_frente_e_a_defesa_segura() -> void:
	for caso: Array in [[4.5, false, true], [4.5, true, false], [8.0, false, false]]:
		var g := _golpe()
		g.preparo = 16
		g.chama = 6.0
		var l := AjudaLuta.luta(caso[0])
		var ele := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, caso[1])
		AjudaLuta.passar(l, 2, null, ele)
		Combate.golpear(l, l.lutadores[0], g)
		AjudaLuta.passar(l, 24, null, ele)
		assert_bool(l.lutadores[1].vida < 1000.0).override_failure_message(str(caso)).is_equal(caso[2])


func test_golpe_que_queima() -> void:
	var g := _golpe()
	g.queima_dano = 5.0
	g.queima_vezes = 3
	g.queima_intervalo = 10
	var l := _sozinho(g, 1.4)
	l.gerais.muro_dano = 0.0
	AjudaLuta.passar(l, 60)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - 100.0 - 15.0, 0.01)


func test_golpe_que_pinta_deixa_uma_poca_onde_bate_ate_o_limite() -> void:
	var g := _golpe()
	g.efeito_passos = 3000
	g.efeito_raio = 1.2
	var l := _sozinho(g, 6.0)
	AjudaLuta.passar(l, 14)
	assert_int(l.efeitos.size()).is_equal(1)
	assert_float(l.efeitos[0].posicao.z).is_equal_approx(l.lutadores[0].posicao.z - g.alcance, 0.1)
	assert_float(l.efeitos[0].posicao.y).is_equal(0.0)
	for i in 50:
		Combate.golpear(l, l.lutadores[0], g)
		AjudaLuta.passar(l, 11)
	assert_int(l.efeitos.size()).is_equal(Efeitos.POCAS_MAXIMO)


func test_quem_cai_pintando_so_pinta_quando_chega_no_chao() -> void:
	var g := _golpe()
	g.puxa = true
	g.arremesso = Vector2(2, -18)
	g.efeito_passos = 300
	g.efeito_raio = 1.2
	var l := AjudaLuta.luta(1.5)
	AjudaLuta.erguer(l, 4.0)
	Combate.golpear(l, l.lutadores[0], g)
	AjudaLuta.passar(l, 11)
	assert_int(l.efeitos.size()).is_equal(0)
	AjudaLuta.passar(l, 30)
	assert_int(l.efeitos.size()).is_equal(1)


func _golpe() -> DadosAssinatura:
	return AjudaLuta.assinatura(&"soco_x")


func _do_chao() -> DadosAssinatura:
	var g := _golpe()
	g.lugar = DadosAssinatura.Lugar.NO_CHAO
	g.distancia = 4.0
	g.altura = 0.4
	g.raio = 0.7
	g.aparavel = false
	return g


## 20, 20 e 50.
func _tres_batidas() -> DadosAssinatura:
	var g := _golpe()
	g.dano = 20.0
	g.dano_final = 50.0
	g.batidas = 3
	g.intervalo = 5
	g.ativo = 13
	g.atordoamento = 20
	assert_array(Array(g.validar())).is_empty()
	return g


func _sozinho(g: DadosAssinatura, distancia: float) -> Luta:
	var l := AjudaLuta.luta(distancia)
	Combate.golpear(l, l.lutadores[0], g)
	return l


func _quatro(g: DadosAssinatura, onde: Array) -> Luta:
	var l := AjudaLuta.luta_de([0, 1, 2, 3])
	l.lutadores[0].posicao = Vector3.ZERO
	for i in 3:
		l.lutadores[i + 1].posicao = onde[i]
	l.lutadores[0].alvo = 1
	Combate.golpear(l, l.lutadores[0], g)
	return l
