extends GdUnitTestSuite
## Status proprios de cada lutador (007).

const A := Comando.Acao
const TODOS := ["elementos", "tinta", "arsenal", "apostador", "invocadora", "dj", "ronin", "campea", "entregadora", "medica", "sucateiro", "capoeirista", "maldita", "motoqueira", "vocalista"]


func test_vida_do_round_segue_o_fator_e_o_desempate_e_igual_para_todos() -> void:
	var l := _luta({ "fator_vida": 0.8 })
	assert_float(l.lutadores[0].vida).is_equal_approx(l.gerais.vida * 0.8, 0.01)
	assert_float(l.lutadores[0].vida_maxima).is_equal_approx(l.gerais.vida * 0.8, 0.01)
	assert_float(l.lutadores[1].vida).is_equal(l.gerais.vida)
	l.partida.empates_seguidos = 2
	l.partida.preparar_round(l)
	assert_float(l.lutadores[0].vida).is_equal(l.gerais.vida_desempate)
	assert_float(l.lutadores[1].vida).is_equal(l.gerais.vida_desempate)


func test_velocidade_de_corrida_segue_o_fator() -> void:
	var l := _luta({ "fator_velocidade": 1.2 })
	var anda := AjudaLuta.pedir()
	anda.mover = Vector2(1, 0)
	for i in 30:
		l.avancar(anda, AjudaLuta.pedir())
	assert_float(Vector2(l.lutadores[0].velocidade.x, l.lutadores[0].velocidade.z).length()).is_equal_approx(l.gerais.velocidade * 1.2, 0.05)


func test_dano_de_golpe_defendido_continuo_e_em_objeto_segue_o_fator() -> void:
	for fator: float in [1.0, 1.25]:
		var l := _luta({ "fator_dano": fator })
		var g := AjudaLuta.golpe(&"x", 4, 2, 4, 100.0, 4)
		Combate.atingir(l, l.lutadores[0], l.lutadores[1], g, Vector3.UP, Vector3.FORWARD, 100.0)
		assert_float(l.gerais.vida - l.lutadores[1].vida).is_equal_approx(100.0 * fator, 0.01)
		var antes := l.lutadores[1].vida
		Combate.dano_continuo(l, l.lutadores[0], l.lutadores[1], 20.0, &"veneno")
		assert_float(antes - l.lutadores[1].vida).is_equal_approx(20.0 * fator, 0.01)


func test_dash_volta_no_tempo_do_fator() -> void:
	var l := _luta({ "fator_dash": 0.6 })
	l.avancar(AjudaLuta.pedir(A.DASH), AjudaLuta.pedir())
	assert_int(l.lutadores[0].recarga_dash).is_between(roundi(l.gerais.dash_recarga * 0.6) - 1, roundi(l.gerais.dash_recarga * 0.6))


func test_fatores_dentro_do_combinado_e_ninguem_igual_a_ninguem() -> void:
	var vistos := {}
	for nome: String in TODOS:
		var d := _dados(nome)
		assert_array(d.validar()).is_empty()
		var status := [d.fator_vida, d.fator_velocidade, d.fator_dano, d.fator_dash]
		assert_bool(vistos.has(status)).override_failure_message(nome).is_false()
		for outro: Array in vistos:
			var difere := range(4).filter(func(i: int) -> bool: return not is_equal_approx(outro[i], status[i])).size()
			assert_int(difere).override_failure_message("%s parecido com %s" % [nome, vistos[outro]]).is_greater_equal(2)
		vistos[status] = nome


func test_fator_fora_da_faixa_nao_passa() -> void:
	for ruim: Dictionary in [{ "fator_vida": 0.5 }, { "fator_velocidade": 1.4 }, { "fator_dano": 2.0 }, { "fator_dash": 0.0 }]:
		var d := AjudaLuta.lutador()
		d.treino = true
		assert_array(d.validar()).is_empty()
		for campo: String in ruim:
			d.set(campo, ruim[campo])
		assert_array(d.validar()).is_not_empty()


func test_entregadora_corre_mais_que_todos_e_campea_aguenta_mais() -> void:
	for nome: String in TODOS:
		if nome != "entregadora":
			assert_float(_dados("entregadora").fator_velocidade).is_greater(_dados(nome).fator_velocidade)
		if nome != "campea":
			assert_float(_dados("campea").fator_vida).is_greater(_dados(nome).fator_vida)


func test_sombra_bate_mais_corre_mais_e_aguenta_menos() -> void:
	var sombra := _dados("apostador")
	assert_str(sombra.nome).is_equal("Sombra")
	for nome: String in TODOS:
		if nome == "apostador":
			continue
		var d := _dados(nome)
		assert_float(sombra.fator_dano).is_greater(d.fator_dano)
		if nome != "entregadora":
			assert_float(sombra.fator_velocidade).is_greater(d.fator_velocidade)
		assert_float(sombra.fator_vida).is_less(d.fator_vida)


func test_quem_rouba_o_especial_bate_com_a_forca_dele() -> void:
	var l := _luta({ "fator_dano": 1.3 })
	var p: DadosPoder = (load("res://dados/lutadores/elementos.tres") as DadosLutador).especial
	Combate.atingir(l, l.lutadores[0], l.lutadores[1], p, Vector3.UP, Vector3.FORWARD, 50.0)
	assert_float(l.gerais.vida - l.lutadores[1].vida).is_equal_approx(65.0, 0.01)


func test_marcas_vao_de_uma_a_cinco() -> void:
	var d := AjudaLuta.lutador()
	assert_array(d.marcas()).is_equal([3, 3, 3, 3])
	d.fator_vida = 0.7
	d.fator_velocidade = 1.25
	d.fator_dano = 1.4
	d.fator_dash = 1.4
	assert_array(d.marcas()).is_equal([1, 5, 5, 1])


func _dados(nome: String) -> DadosLutador:
	return load(LutaVisao.LUTADORES % nome)


## O primeiro lutador com os fatores pedidos contra um comum.
func _luta(fatores: Dictionary) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	var d := AjudaLuta.lutador()
	for campo: String in fatores:
		d.set(campo, fatores[campo])
	c.lutadores = [d, AjudaLuta.lutador()]
	return Luta.new(c, 1)
