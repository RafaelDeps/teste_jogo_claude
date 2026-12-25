extends GdUnitTestSuite
## Kit do Sucateiro: porta, ima, blindagem, o ferro-velho e a prensa (008, US1).

const A := Comando.Acao
const E := Lutador.Estado


func test_porta_fere_e_fica_no_chao() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 6.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(8)
	AjudaLuta.passar(l, 10)
	assert_int(_no_chao(l).size()).is_equal(1)
	assert_float(_no_chao(l)[0].posicao.y).is_equal_approx(0.0, 0.01)


func test_porta_que_erra_para_no_fim_do_alcance() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 6.0)
	l.lutadores[1].posicao = Vector3(9, 0, 0)
	var de := l.lutadores[0].posicao
	l.avancar(AjudaLuta.solto(Vector3.FORWARD), AjudaLuta.pedir())
	var c := AjudaLuta.solto(Vector3.FORWARD)
	c.apertar(A.PODER_1)
	l.avancar(c, AjudaLuta.pedir())
	AjudaLuta.passar(l, 80, AjudaLuta.solto(Vector3.FORWARD))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(_no_chao(l).size()).is_equal(1)
	assert_float(_no_chao(l)[0].posicao.distance_to(de)).is_between(5.0, _poder(l, 0).distancia + 1.5)


func test_porta_aparada_volta_e_nao_fica_no_chao_de_quem_nao_tem_ima() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 6.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return not l.efeitos.is_empty() and l.efeitos[0].posicao.distance_to(l.lutadores[1].posicao + Vector3.UP) < 2.0)
	AjudaLuta.aparar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_float(l.lutadores[0].vida).is_less(1000.0)
	AjudaLuta.passar(l, 60)
	assert_array(_no_chao(l)).is_empty()


func test_ima_traz_a_sucata_por_dentro_do_inimigo() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 8.0)
	var dele := l.lutadores[1].posicao
	KitSucateiro.largar(l, 0, dele + (dele - l.lutadores[0].posicao).normalized() * 2.5)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(8)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(_poder(l, 1).filho.dano, 0.1)
	AjudaLuta.passar(l, 90)
	assert_array(l.efeitos).is_empty()
	# Cada uma fere uma vez so.
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(_poder(l, 1).filho.dano, 0.1)


func test_sucata_que_volta_adianta_a_proxima_porta() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 10.0)
	l.lutadores[0].recargas[0] = 200
	KitSucateiro.largar(l, 0, l.lutadores[0].posicao + Vector3(3, 0, 0))
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return l.efeitos.is_empty())
	assert_int(l.lutadores[0].recargas[0]).is_less(200 - KitSucateiro.ADIANTA)


func test_ima_puxa_quem_esta_na_frente_sem_prender() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 4.0)
	var antes := _longe(l)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 1).preparo + 30)
	assert_float(antes - _longe(l)).is_greater(1.0)
	assert_float(_longe(l)).is_greater(0.95)
	assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)
	# De longe nao alcanca ninguem.
	l = AjudaLuta.luta_com("sucateiro", 10.0)
	antes = _longe(l)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 60)
	assert_float(_longe(l)).is_equal_approx(antes, 0.01)


func test_dash_solta_do_ima() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 4.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[1].arrasto > 0)).is_greater(0)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.DASH, Vector2(1, 0)))
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[1].estado).is_equal(E.DASH)
	assert_int(l.lutadores[1].arrasto).is_equal(0)


func test_ima_so_chama_a_sucata_dele() -> void:
	var l := AjudaLuta.luta_com_todos(["sucateiro", "sucateiro"], [0, 1])
	KitSucateiro.largar(l, 1, Vector3(0, 0, 6))
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 60)
	assert_int(_no_chao(l).size()).is_equal(1)
	assert_vector(_no_chao(l)[0].posicao).is_equal_approx(Vector3(0, 0, 6), Vector3.ONE * 0.01)


func test_blindagem_usa_a_sucata_do_chao_ou_uma_das_costas() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 8.0)
	_blindar(l)
	assert_int(l.lutadores[0].chapas).is_equal(1)
	l = AjudaLuta.luta_com("sucateiro", 8.0)
	for i in 4:
		KitSucateiro.largar(l, 0, Vector3(i - 2, 0, 0))
	_blindar(l)
	assert_int(l.lutadores[0].chapas).is_equal(3)
	assert_int(_no_chao(l).size()).is_equal(1)
	AjudaLuta.passar(l, _poder(l, 2).efeito_passos + 2)
	assert_int(l.lutadores[0].chapas).is_equal(0)


func test_cada_chapa_leva_um_golpe_no_lugar_dele() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 1.5)
	l.lutadores[0].chapas = 2
	l.lutadores[0].chapas_passos = 600
	for i in 3:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PESADO))
		AjudaLuta.passar(l, 60)
		if i < 2:
			assert_float(l.lutadores[0].vida).is_equal(1000.0)
			assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)
			assert_int(l.lutadores[0].chapas).is_equal(1 - i)
			l.lutadores[1].posicao = l.lutadores[0].posicao + Vector3(0, 0, -1.5)
	assert_float(l.lutadores[0].vida).is_less(1000.0)


func test_tiros_da_mesma_salva_gastam_uma_chapa_so() -> void:
	var l := AjudaLuta.luta_com_todos(["sucateiro", "arsenal"], [0, 1])
	l.lutadores[1].posicao = l.lutadores[0].posicao + Vector3(0, 0, -3.0)
	l.lutadores[0].chapas = 3
	l.lutadores[0].chapas_passos = 600
	var qual := range(3).filter(func(i: int) -> bool: return l.lutadores[1].dados.poderes[i].nome == &"escopeta")[0] as int
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir((A.PODER_1 + qual) as Comando.Acao))
	AjudaLuta.passar(l, 50)
	assert_int(l.lutadores[0].chapas).is_equal(2)
	assert_float(l.lutadores[0].vida).is_equal(1000.0)


func test_chapa_nao_segura_especial_nem_agarrao() -> void:
	var l := AjudaLuta.luta_com_todos(["sucateiro", "campea"], [0, 1])
	l.lutadores[1].posicao = l.lutadores[0].posicao + Vector3(0, 0, -1.2)
	l.lutadores[0].chapas = 3
	l.lutadores[0].chapas_passos = 600
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PODER_1))
	assert_int(AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[0].estado == E.AGARRADO)).is_greater(0)
	l = AjudaLuta.luta_com("sucateiro", 2.0)
	l.lutadores[0].chapas = 3
	l.lutadores[0].chapas_passos = 600
	l.lutadores[1].mudar(E.EM_ESPECIAL, 60)
	Combate.atingir(l, l.lutadores[1], l.lutadores[0], AjudaLuta.golpe(&"x", 4, 2, 4, 100.0, 4), Vector3.UP, Vector3.BACK, 100.0)
	assert_float(l.lutadores[0].vida).is_equal(900.0)


func test_golpe_forte_derruba_sucata_ate_quatro() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 2.0)
	var fraco := AjudaLuta.golpe(&"x", 4, 2, 4, 10.0, 4)
	Combate.atingir(l, l.lutadores[1], l.lutadores[0], fraco, Vector3.UP, Vector3.BACK, 10.0)
	assert_array(_no_chao(l)).is_empty()
	for i in 6:
		Combate.atingir(l, l.lutadores[1], l.lutadores[0], l.lutadores[1].dados.pesado, Vector3.UP, Vector3.BACK, 20.0)
	assert_int(_no_chao(l).size()).is_equal(KitSucateiro.MAXIMO)


func test_quinta_sucata_some_com_a_mais_velha() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 8.0)
	for i in 5:
		KitSucateiro.largar(l, 0, Vector3(i, 0, 0))
	assert_int(_no_chao(l).size()).is_equal(4)
	assert_float(_no_chao(l)[0].posicao.x).is_equal(1.0)


func test_prensa_cai_onde_a_sombra_parou_e_deixa_sucata() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 6.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return not l.efeitos.is_empty())).is_greater(0)
	var passos := AjudaLuta.ate(l, 200, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_int(passos).is_greater_equal(40)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(l.lutadores[0].dados.especial.dano, 0.1)
	assert_int(_no_chao(l).size()).is_equal(KitSucateiro.DA_PRENSA)


func test_quem_corre_da_sombra_escapa_da_prensa() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 6.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return not l.efeitos.is_empty() and l.efeitos[0].idade > KitSucateiro.SEGUE)
	AjudaLuta.passar(l, 120, null, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_sombra_rouba_a_prensa_mas_nao_deixa_sucata() -> void:
	var l := AjudaLuta.luta_com_todos(["apostador", "sucateiro"], [0, 1])
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 260, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(40)
	assert_array(_no_chao(l).filter(func(e: Efeito) -> bool: return e.dono == 0)).is_empty()


func test_fim_do_round_leva_tudo() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 8.0)
	KitSucateiro.largar(l, 0, Vector3.ZERO)
	l.lutadores[0].chapas = 2
	l.lutadores[0].chapas_passos = 600
	l.lutadores[1].arrasto = 5
	l.partida.preparar_round(l)
	assert_array(l.efeitos).is_empty()
	assert_int(l.lutadores[0].chapas).is_equal(0)
	assert_int(l.lutadores[1].arrasto).is_equal(0)


func test_sucata_que_cai_no_vao_se_perde() -> void:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	c.lutadores = [AjudaLuta.de_verdade("sucateiro"), AjudaLuta.lutador()]
	var m := DadosMapa.new()
	m.tem_chao = false
	m.queda_altura = -8.0
	m.limite = Vector2(30, 30)
	m.lugares = PackedVector3Array([Vector3(0, 0, 3), Vector3(0, 0, 0.6)])
	var b := BlocoMapa.new()
	b.centro = Vector3(0, -10, 3)
	b.tamanho = Vector3(12, 10, 10)
	m.blocos.append(b)
	c.mapa = m
	var l := Luta.new(c, 1)
	KitSucateiro.largar(l, 0, Vector3(0, 0, -10))
	assert_array(l.efeitos).is_empty()
	KitSucateiro.largar(l, 0, Vector3(0, 0, 4))
	assert_int(l.efeitos.size()).is_equal(1)


func _blindar(l: Luta) -> void:
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 2).preparo + 1)


func _longe(l: Luta) -> float:
	return l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao)


func _poder(l: Luta, i: int) -> DadosPoder:
	return l.lutadores[0].dados.poderes[i]


func _no_chao(l: Luta) -> Array:
	return l.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.SUCATA and e.fase == KitSucateiro.Sucata.NO_CHAO)


func test_no_combo_o_ima_traz_quem_ficou_longe() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 3.8)
	AjudaLuta.fazer(l, "L ... P")
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("sucateiro_cabecada")
	assert_int(AjudaLuta.ate(l, 30, func() -> bool: return l.lutadores[0].conectou)).is_greater_equal(0)


func test_sucata_na_cara_segura_para_o_motor() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 1.5)
	AjudaLuta.fazer(l, "P P")
	assert_int(AjudaLuta.ate(l, 30, func() -> bool: return l.lutadores[0].conectou)).is_greater_equal(0)
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.ATORDOADO)
