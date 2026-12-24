extends GdUnitTestSuite
## Chao, parede, vao, rampa e coisas que se mexem num mapa (005).

const A := Comando.Acao
const E := Lutador.Estado


func test_anda_em_cima_de_um_bloco_e_cai_para_o_chao() -> void:
	var l := _luta([_bloco(Vector3(0, 0, 3), Vector3(4, 1, 4))], true)
	l.lutadores[0].posicao = Vector3(0, 1, 3)
	AjudaLuta.passar(l, 5)
	assert_float(l.lutadores[0].posicao.y).is_equal(1.0)
	assert_bool(l.lutadores[0].no_ar()).is_false()
	AjudaLuta.passar(l, 40, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(l.lutadores[0].posicao.y).is_equal(0.0)


func test_degrau_baixo_sobe_andando_e_alto_segura() -> void:
	for caso: Array in [[0.4, true], [1.2, false]]:
		var l := _luta([_bloco(Vector3(3, 0, 0), Vector3(3, caso[0], 6))], true)
		l.lutadores[0].posicao = Vector3.ZERO
		AjudaLuta.passar(l, 15, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
		assert_bool(l.lutadores[0].posicao.y > 0.1).is_equal(caso[1])
		if not caso[1]:
			assert_float(l.lutadores[0].posicao.x).is_equal_approx(1.0, 0.02)


func test_pulando_sobe_no_alto() -> void:
	var l := _luta([_bloco(Vector3(3, 0, 0), Vector3(3, 1.6, 6))], true)
	l.lutadores[0].posicao = Vector3(0.6, 0, 0)
	l.avancar(AjudaLuta.pedir(A.PULO, Vector2(1, 0)), Comando.new())
	AjudaLuta.passar(l, 32, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(l.lutadores[0].posicao.y).is_equal_approx(1.6, 0.01)


func test_quem_cai_no_vao_perde_um_pouco_e_volta_para_onde_estava() -> void:
	var l := _telhados()
	var eu := l.lutadores[0]
	AjudaLuta.passar(l, 5)
	var firme := eu.posicao
	var caiu := false
	for i in 200:
		AjudaLuta.passar(l, 1, AjudaLuta.pedir(A.NENHUMA, Vector2(0, -1)) if not caiu else null)
		if AjudaLuta.teve(l, Evento.Tipo.CAIU):
			caiu = true
			break
	assert_bool(caiu).is_true()
	assert_float(eu.vida).is_equal(1000.0 - l.config.mapa.queda_dano)
	assert_float(eu.posicao.y).is_equal(0.0)
	assert_float(eu.posicao.distance_to(firme)).is_less(5.0)
	assert_bool(eu.vulneravel(l.gerais)).is_false()
	AjudaLuta.passar(l, 40)
	assert_int(eu.estado).is_equal(E.LIVRE)
	assert_bool(eu.no_ar()).is_false()


func test_jogado_no_vao_recupera_o_controle_e_pode_voltar() -> void:
	var l := _telhados()
	var eu := l.lutadores[0]
	eu.posicao = Vector3(0, 0, 2.6)
	AjudaLuta.passar(l, 12)
	eu.mudar(E.ARREMESSADO)
	eu.velocidade = Vector3(0, 5, -8)
	var livre := AjudaLuta.ate(l, 60, func() -> bool: return eu.estado == E.LIVRE)
	assert_int(livre).is_greater(0)
	assert_bool(eu.no_ar()).is_true()
	l.avancar(AjudaLuta.pedir(A.PULO, Vector2(0, 1)), Comando.new())
	AjudaLuta.passar(l, 12, AjudaLuta.pedir(A.NENHUMA, Vector2(0, 1)))
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(0, 1)), Comando.new())
	AjudaLuta.passar(l, 40, AjudaLuta.pedir(A.NENHUMA, Vector2(0, 1)))
	assert_float(eu.vida).is_equal(1000.0)
	assert_float(eu.posicao.y).is_equal(0.0)


func test_a_queda_nunca_tira_o_ultimo_fio_de_vida() -> void:
	var l := _telhados()
	AjudaLuta.passar(l, 3)
	l.lutadores[0].vida = 10.0
	l.lutadores[0].posicao = Vector3(0, -6.9, 0)
	l.lutadores[0].velocidade.y = -20.0
	l.lutadores[0].chao = Mapa.VAZIO
	AjudaLuta.passar(l, 2)
	assert_float(l.lutadores[0].vida).is_equal(1.0)
	assert_int(l.partida.fase).is_equal(Partida.Fase.LUTANDO)


func test_pulo_com_dash_cruza_o_vao() -> void:
	var l := _telhados()
	var eu := l.lutadores[0]
	eu.posicao = Vector3(0, 0, 2.6)
	AjudaLuta.passar(l, 1)
	l.avancar(AjudaLuta.pedir(A.PULO, Vector2(0, -1)), Comando.new())
	AjudaLuta.passar(l, 60, AjudaLuta.pedir(A.NENHUMA, Vector2(0, -1)))
	assert_float(eu.posicao.z).is_less(-1.9)
	assert_float(eu.posicao.y).is_equal(0.0)
	assert_float(eu.vida).is_equal(1000.0)


func test_rampa_sobe_e_desce_sem_sair_do_chao() -> void:
	var r := _bloco(Vector3(0, 0, 0), Vector3(10, 1, 6))
	r.rampa = 2.5
	var l := _luta([r], true)
	var eu := l.lutadores[0]
	eu.posicao = Vector3(-3, 1.5, 0)
	AjudaLuta.passar(l, 2)
	for lado: float in [1.0, -1.0]:
		for i in 35:
			AjudaLuta.passar(l, 1, AjudaLuta.pedir(A.NENHUMA, Vector2(lado, 0)))
			assert_bool(eu.no_ar()).is_false()
	assert_float(eu.posicao.y).is_between(1.0, 3.5)


func test_arremessado_contra_um_bloco_quica_e_paga_o_muro() -> void:
	var l := _luta([_bloco(Vector3(4, 0, 0), Vector3(2, 5, 6))], true)
	var eu := l.lutadores[0]
	eu.posicao = Vector3(1, 0.5, 0)
	eu.mudar(E.ARREMESSADO)
	eu.velocidade = Vector3(18, 6, 0)
	for i in 20:
		AjudaLuta.passar(l, 1)
		if AjudaLuta.teve(l, Evento.Tipo.BATEU_NO_MURO):
			break
	assert_float(eu.vida).is_equal(960.0)
	assert_float(eu.velocidade.x).is_less(0.0)


func test_a_borda_do_mapa_segura() -> void:
	var l := _luta([], true)
	l.config.mapa.limite = Vector2(6, 9)
	l.lutadores[0].posicao = Vector3(4, 0, 0)
	AjudaLuta.passar(l, 60, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(l.lutadores[0].posicao.x).is_equal_approx(5.5, 0.01)


func test_plataforma_que_gira_leva_quem_esta_em_cima() -> void:
	var b := _bloco(Vector3.ZERO, Vector3(8, 0.4, 8))
	b.redondo = true
	b.gira = 1.0
	var l := _luta([b], true)
	var eu := l.lutadores[0]
	eu.posicao = Vector3(3, 0.4, 0)
	AjudaLuta.passar(l, 60)
	assert_float(Vector2(eu.posicao.x, eu.posicao.z).length()).is_equal_approx(3.0, 0.1)
	assert_float(eu.posicao.x).is_less(2.2)


func test_carga_que_balanca_derruba() -> void:
	var b := _bloco(Vector3(0, 0, 0), Vector3(3, 2.5, 3))
	b.balanca = Vector3(6, 0, 0)
	b.periodo = 180
	var l := _luta([b], true)
	var eu := l.lutadores[0]
	eu.posicao = Vector3(4, 0, 0)
	var caiu := AjudaLuta.ate(l, 90, func() -> bool: return eu.estado == E.ARREMESSADO)
	assert_int(caiu).is_greater(0)
	assert_float(eu.vida).is_less(1000.0)


func test_tiro_para_no_bloco() -> void:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	c.lutadores = [load("res://dados/lutadores/elementos.tres"), AjudaLuta.lutador()]
	c.mapa = _mapa([_bloco(Vector3(0, 0, 0), Vector3(4, 4, 1))], true)
	var l := Luta.new(c, 1)
	l.lutadores[0].posicao = Vector3(0, 0, 4)
	l.lutadores[1].posicao = Vector3(0, 0, -4)
	l.avancar(AjudaLuta.pedir(A.PODER_1), Comando.new())
	AjudaLuta.passar(l, 70)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_array(l.efeitos).is_empty()


func test_o_que_cai_no_chao_fica_na_altura_do_telhado() -> void:
	for kit: Array in [["tinta", A.PODER_2, Efeito.Tipo.POCA], ["arsenal", A.PODER_3, Efeito.Tipo.TORRETA], ["elementos", A.PODER_3, Efeito.Tipo.PEDRA]]:
		var c := ConfigLuta.new()
		c.gerais = AjudaLuta.gerais()
		c.lutadores = [load("res://dados/lutadores/%s.tres" % kit[0]), AjudaLuta.lutador()]
		c.mapa = _mapa([_bloco(Vector3(0, -6, 0), Vector3(16, 8, 16))], false)
		c.mapa.lugares = PackedVector3Array([Vector3(0, 2, 3), Vector3(0, 2, -2), Vector3(3, 2, 0), Vector3(-3, 2, 0)])
		var l := Luta.new(c, 1)
		l.avancar(AjudaLuta.pedir(kit[1]), Comando.new())
		var achou := AjudaLuta.ate(l, 150, func() -> bool: return l.efeitos.any(func(e: Efeito) -> bool: return e.tipo == kit[2]))
		assert_int(achou).override_failure_message("%s nao deixou nada" % kit[0]).is_greater(-1)
		for e in l.efeitos:
			if e.tipo == kit[2]:
				assert_float(e.posicao.y).override_failure_message("%s em %s" % [kit[0], e.posicao]).is_equal_approx(2.0, 0.01)


func test_golpe_no_mesmo_telhado_alto_funciona_igual() -> void:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	c.lutadores = [AjudaLuta.lutador(), AjudaLuta.lutador()]
	c.mapa = _mapa([_bloco(Vector3(0, -6, 0), Vector3(36, 9, 36))], false)
	c.mapa.lugares = PackedVector3Array([Vector3(0, 3, 0.8), Vector3(0, 3, -0.8), Vector3(3, 3, 0), Vector3(-3, 3, 0)])
	var l := Luta.new(c, 1)
	l.avancar(AjudaLuta.pedir(A.PESADO), Comando.new())
	AjudaLuta.passar(l, 16)
	assert_float(l.lutadores[1].vida).is_equal(890.0)
	AjudaLuta.passar(l, 100)
	assert_float(l.lutadores[1].posicao.y).is_equal(3.0)
	assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)


func test_comecam_nos_lugares_do_mapa_frente_a_frente() -> void:
	var l := _telhados()
	assert_vector(l.lutadores[0].posicao).is_equal(l.config.mapa.lugares[0])
	assert_vector(l.lutadores[1].posicao).is_equal(l.config.mapa.lugares[1])
	assert_float(l.lutadores[0].direcao.z).is_less(-0.9)


func test_o_bot_cruza_o_vao_e_raramente_cai() -> void:
	var quedas := 0
	var cruzou := 0
	for semente in 6:
		var l := _telhados(semente + 1)
		var a := Bot.new(load("res://dados/bot/medio.tres"), semente)
		var b := Bot.new(load("res://dados/bot/medio.tres"), semente + 50)
		var lado := 1.0
		for passo in 1800:
			l.avancar(a.decidir(l, 0), b.decidir(l, 1))
			quedas += l.eventos.filter(func(e: Evento) -> bool: return e.tipo == Evento.Tipo.CAIU).size()
			var z := l.lutadores[0].posicao.z
			if absf(z) > 2.0 and signf(z) != lado and not l.lutadores[0].no_ar():
				lado = signf(z)
				cruzou += 1
	assert_int(cruzou).is_greater(5)
	# 6 lutas de 30 s com dois bots: menos de uma queda por minuto de cada um, com folga para arremessos.
	assert_int(quedas).override_failure_message("%d quedas" % quedas).is_less(14)


func _bloco(centro: Vector3, tamanho: Vector3) -> BlocoMapa:
	var b := BlocoMapa.new()
	b.centro = centro
	b.tamanho = tamanho
	return b


func _mapa(blocos: Array, tem_chao: bool) -> DadosMapa:
	var m := DadosMapa.new()
	m.nome = "teste"
	m.blocos.assign(blocos)
	m.tem_chao = tem_chao
	m.lugares = PackedVector3Array([Vector3(0, 0, 5), Vector3(0, 0, -5), Vector3(-5, 0, 0), Vector3(5, 0, 0)])
	return m


func _luta(blocos: Array, tem_chao: bool, semente := 1) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	c.lutadores = [AjudaLuta.lutador(), AjudaLuta.lutador()]
	c.mapa = _mapa(blocos, tem_chao)
	return Luta.new(c, semente)


## Dois telhados de 12 por 10 com um vao de 4 metros no meio.
func _telhados(semente := 1) -> Luta:
	return _luta([_bloco(Vector3(0, -8, 7), Vector3(12, 8, 10)), _bloco(Vector3(0, -8, -7), Vector3(12, 8, 10))], false, semente)


func test_luta_de_quatro_usa_os_lugares_dela_quando_o_mapa_tem() -> void:
	var m := DadosMapa.new()
	m.nome = "seis"
	m.limite = Vector2(30, 30)
	m.lugares = PackedVector3Array([Vector3(-3, 0, 0), Vector3(3, 0, 0), Vector3(-9, 0, 0), Vector3(0, 0, -9), Vector3(9, 0, 0), Vector3(0, 0, 9)])
	for quantos: int in [2, 4]:
		var c := ConfigLuta.new()
		c.gerais = load("res://dados/geral.tres")
		c.mapa = m
		for i in quantos:
			c.lutadores.append(load("res://dados/lutadores/tinta.tres"))
		var l := Luta.new(c, 1)
		for i in quantos:
			assert_vector(l.lutadores[i].posicao).is_equal(m.lugares[i if quantos == 2 else i + 2])


## A grade de blocos e so um atalho: o resultado tem que ser o de olhar todos.
func test_a_grade_nao_esquece_nenhum_bloco() -> void:
	for nome in Mapas.ORDEM:
		var m := Mapas.carregar(nome)
		if m == null:
			continue
		m.preparar()
		var rng := RandomNumberGenerator.new()
		rng.seed = 4
		for i in 400:
			var p := Vector3(rng.randf_range(-m.limite.x, m.limite.x), 0, rng.randf_range(-m.limite.y, m.limite.y))
			var perto := m.perto(p)
			for b in m.blocos:
				if not b.longe_de(p, 1.0):
					assert_bool(b in perto).is_true()
