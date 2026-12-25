extends GdUnitTestSuite
## Barracao (012): a luta entre os carros alegoricos e o que neles se mexe.

const E := Lutador.Estado
## O pulo duplo chega a 4,1 m; com folga.
const ALCANCE := 3.9


func test_esta_na_lista_e_e_grande() -> void:
	assert_array(Mapas.ORDEM).contains(["barracao"])
	var m := Mapas.carregar("barracao")
	assert_float(4.0 * m.limite.x * m.limite.y).is_greater_equal(415.0 * 2.5)
	assert_int(m.lugares.size()).is_equal(6)
	assert_array(m.validar()).is_empty()


func test_o_chao_e_inteiro() -> void:
	var l := _luta()
	var m := l.config.mapa
	for x in range(-int(m.limite.x), int(m.limite.x) + 1, 2):
		for z in range(-int(m.limite.y), int(m.limite.y) + 1, 2):
			assert_float(Mapa.chao(l, Vector3(x, 0, z), 10.0)).is_greater(-0.01)


## De cada altura pisavel ate 6 m se chega vindo de outra mais baixa, por perto, com um pulo duplo.
func test_todo_nivel_dos_carros_se_alcanca() -> void:
	var l := _luta()
	for b in l.config.mapa.blocos:
		var alto := b.centro.y + b.tamanho.y
		if b.mexe() or alto < 0.5 or alto > 6.0 or b.tamanho.x < 1.5 or b.tamanho.z < 1.5:
			continue
		var topo := b.centro + Vector3.UP * b.tamanho.y
		if not is_equal_approx(Mapa.chao(l, topo, 13.0), topo.y):
			continue
		var perto := INF
		for q in 24:
			for longe: float in [0.5, 2.0, 3.5]:
				var borda := Vector3(cos(q * TAU / 24.0), 0, sin(q * TAU / 24.0)) * (maxf(b.tamanho.x, b.tamanho.z) / 2.0 + longe)
				var p := b.centro + borda
				if absf(p.x) > l.config.mapa.limite.x or absf(p.z) > l.config.mapa.limite.y:
					continue
				perto = minf(perto, alto - Mapa.chao(l, Vector3(p.x, 0, p.z), alto - 0.5))
		assert_float(perto).override_failure_message("alto demais em %s" % topo).is_less(ALCANCE)


func test_passa_em_pe_por_baixo_da_serpente_e_corre_por_cima() -> void:
	var l := _luta()
	var arco := _arco(l)
	assert_object(arco).is_not_null()
	var embaixo := Vector3(arco.centro.x, 0, arco.centro.z)
	assert_float(Mapa.chao(l, embaixo, 0.0)).is_equal_approx(0.0, 0.01)
	assert_vector(Mapa.empurrar(l, embaixo, l.gerais.raio_corpo, l.gerais.altura_corpo)[1]).is_equal(Vector3.ZERO)
	assert_float(Mapa.teto(l, embaixo, l.gerais.altura_corpo)).is_greater(l.gerais.altura_corpo + 0.2)
	assert_float(Mapa.chao(l, embaixo, 10.0)).is_greater(2.0)


func test_o_elevador_sobe_e_desce_com_quem_esta_nele() -> void:
	var l := _luta()
	var b := _elevador(l)
	var eu := l.lutadores[0]
	eu.posicao = Mapa.centro_de(b, l.passo) + Vector3.UP * b.tamanho.y
	eu.chao = eu.posicao.y
	var menor := INF
	var maior := -INF
	for i in b.periodo:
		AjudaLuta.passar(l, 1)
		assert_bool(eu.no_ar()).override_failure_message("saiu do chao no passo %d" % l.passo).is_false()
		menor = minf(menor, eu.posicao.y)
		maior = maxf(maior, eu.posicao.y)
	assert_float(maior - menor).is_greater(3.0)
	assert_float(maior).is_greater(ALCANCE + 0.5)


func test_ninguem_fica_embaixo_nem_dentro_do_elevador() -> void:
	var l := _luta()
	var b := _elevador(l)
	# A base nunca sai de dentro do piso.
	assert_float(b.centro.y + absf(b.balanca.y)).is_less(0.1)
	var eu := l.lutadores[0]
	var deque := Mapa.chao(l, b.centro + Vector3(b.tamanho.x / 2.0 + 0.7, 0, 0), 2.0)
	eu.posicao = Vector3(b.centro.x + b.tamanho.x / 2.0 + 0.55, deque, b.centro.z)
	eu.chao = deque
	for i in b.periodo:
		AjudaLuta.passar(l, 1)
		assert_vector(Mapa.empurrar(l, eu.posicao, l.gerais.raio_corpo * 0.7, l.gerais.altura_corpo)[1]).is_equal(Vector3.ZERO)


func test_o_pandeiro_gira_e_leva_junto() -> void:
	var l := _luta()
	var b: BlocoMapa = null
	for x in l.config.mapa.blocos:
		if x.gira != 0.0 and x.tamanho.y < 0.6:
			b = x
	assert_object(b).is_not_null()
	var eu := l.lutadores[0]
	eu.posicao = b.centro + Vector3(0, b.tamanho.y, b.tamanho.z / 2.0 - 0.8)
	eu.chao = eu.posicao.y
	var antes := eu.posicao
	AjudaLuta.passar(l, 90)
	assert_bool(eu.no_ar()).is_false()
	assert_float(eu.posicao.distance_to(antes)).is_greater(1.0)


func test_a_cabeca_da_onca_respira() -> void:
	var quantos := 0
	for b in _luta().config.mapa.blocos:
		if b.periodo > 0 and b.balanca.y > 0.1 and b.balanca.y < 0.6:
			quantos += 1
	assert_int(quantos).is_greater_equal(1)


func test_dois_bots_acabam_a_luta() -> void:
	var l := _luta(load("res://dados/geral.tres"))
	var a := Bot.new(load("res://dados/bot/medio.tres"), 3)
	var b := Bot.new(load("res://dados/bot/medio.tres"), 4)
	while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 40000:
		l.avancar(a.decidir(l, 0), b.decidir(l, 1))
	assert_int(l.partida.fase).is_equal(Partida.Fase.FIM_DE_PARTIDA)


func _elevador(l: Luta) -> BlocoMapa:
	for b in l.config.mapa.blocos:
		if b.periodo > 0 and b.balanca.y > 1.0:
			return b
	return null


## O ponto mais alto da curva mais alta: um bloco parado e fino com vao embaixo.
func _arco(l: Luta) -> BlocoMapa:
	var melhor: BlocoMapa = null
	for b in l.config.mapa.blocos:
		if b.mexe() or b.redondo or b.centro.x < 2.0 or b.centro.z < 3.0 or b.centro.y < 1.9 or b.centro.y > 4.0:
			continue
		if melhor == null or b.centro.y > melhor.centro.y:
			melhor = b
	return melhor


func _luta(gerais: DadosGerais = AjudaLuta.gerais()) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = gerais
	c.lutadores = [load("res://dados/lutadores/tinta.tres"), load("res://dados/lutadores/ronin.tres")]
	c.mapa = Mapas.carregar("barracao")
	return Luta.new(c, 1)


## Caindo de cima da caixa, ninguem fica enfiado entre ela e a parede.
func test_as_caixas_encostam_na_parede() -> void:
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres")
	c.mapa = Mapas.carregar("barracao")
	c.lutadores = [load("res://dados/lutadores/boneco.tres"), load("res://dados/lutadores/boneco.tres")]
	var l := Luta.new(c, 1)
	for de: Vector3 in [Vector3(-22.6, 0, 3.0), Vector3(-22.6, 0, 2.2), Vector3(22.6, 0, 2.6), Vector3(22.6, 0, 1.9)]:
		var onde := de
		for k in 12:
			onde = Mapa.empurrar(l, onde, l.gerais.raio_corpo, l.gerais.altura_corpo)[0]
		assert_vector(Mapa.empurrar(l, onde, l.gerais.raio_corpo * 0.7, l.gerais.altura_corpo)[1]).override_failure_message(str(de)).is_equal(Vector3.ZERO)
