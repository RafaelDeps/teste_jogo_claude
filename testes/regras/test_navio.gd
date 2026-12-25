extends GdUnitTestSuite
## Navio no Gelo (015): as duas metades do navio, o lago e o que nele se mexe.

const E := Lutador.Estado
## O pulo duplo chega a 4,1 m; com folga.
const ALCANCE := 3.9


func test_esta_na_lista_e_e_grande() -> void:
	assert_array(Mapas.ORDEM).contains(["navio"])
	var m := Mapas.carregar("navio")
	assert_float(4.0 * m.limite.x * m.limite.y).is_greater_equal(415.0 * 2.5)
	assert_int(m.lugares.size()).is_equal(6)
	assert_array(m.validar()).is_empty()


## O lago e o unico buraco, e toma menos de um sexto do lugar.
func test_so_o_lago_nao_tem_chao() -> void:
	var l := _luta()
	var m := l.config.mapa
	var sem := 0
	var total := 0
	for x in range(-int(m.limite.x) + 1, int(m.limite.x)):
		for z in range(-int(m.limite.y) + 1, int(m.limite.y)):
			total += 1
			if Mapa.chao(l, Vector3(x, 0, z), 12.0) == Mapa.VAZIO:
				sem += 1
				assert_bool(x > 3 and x < 22 and z > 3 and z < 18).override_failure_message("buraco em %d, %d" % [x, z]).is_true()
	assert_int(sem).is_greater(20)
	assert_float(float(sem) / total).is_less(1.0 / 6.0)


func test_ninguem_comeca_dentro_de_nada_nem_na_agua() -> void:
	var l := _luta()
	for p in l.config.mapa.lugares:
		assert_float(Mapa.chao(l, p, p.y + 0.1)).is_equal_approx(p.y, 0.05)
		assert_vector(Mapa.empurrar(l, p, l.gerais.raio_corpo, l.gerais.altura_corpo)[1]).is_equal(Vector3.ZERO)


## De cada altura pisavel ate 7 m se chega vindo de outra mais baixa, por perto, com um pulo duplo.
func test_todo_nivel_do_navio_se_alcanca() -> void:
	var l := _luta()
	for b in l.config.mapa.blocos:
		var alto := b.centro.y + b.tamanho.y
		if b.mexe() or b.rampa != 0.0 or alto < 0.5 or alto > 7.0 or b.tamanho.x < 1.5 or b.tamanho.z < 1.5:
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
				var y := Mapa.chao(l, Vector3(p.x, 0, p.z), alto - 0.5)
				if y != Mapa.VAZIO:
					perto = minf(perto, alto - y)
		assert_float(perto).override_failure_message("alto demais em %s" % topo).is_less(ALCANCE)


func test_atravessa_o_navio_pelo_meio_partido() -> void:
	var l := _luta()
	var eu := l.lutadores[0]
	eu.posicao = Vector3(-1.5, 0, -8.0)
	eu.chao = 0.0
	for z in range(-19, -8):
		var p := Vector3(-1.5, 0, z)
		assert_float(Mapa.chao(l, p, 0.4)).is_between(-0.01, 0.45)
		assert_vector(Mapa.empurrar(l, p, l.gerais.raio_corpo, l.gerais.altura_corpo)[1]).override_failure_message(str(p)).is_equal(Vector3.ZERO)
		assert_float(Mapa.teto(l, p, l.gerais.altura_corpo)).is_greater(l.gerais.altura_corpo + 0.2)


func test_a_proa_sobe_e_o_pe_acompanha() -> void:
	var l := _luta()
	var proa: BlocoMapa = null
	for b in l.config.mapa.blocos:
		if b.rampa > 1.0 and (proa == null or b.tamanho.x > proa.tamanho.x):
			proa = b
	assert_object(proa).is_not_null()
	var antes := -INF
	for i in 9:
		var p := proa.centro + Vector3((i - 4) * proa.tamanho.x / 10.0, 0, proa.tamanho.z * 0.38)
		var y := Mapa.chao(l, p, 6.0)
		assert_float(y).is_greater(antes)
		antes = y


func test_a_baleia_sobe_e_desce_com_quem_esta_nela_sem_afundar() -> void:
	var l := _luta()
	var b := _baleia(l)
	assert_object(b).is_not_null()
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
	assert_float(maior - menor).is_greater_equal(0.8)
	# A agua fica em -0,45 no desenho.
	assert_float(menor).is_greater(-0.3)
	assert_float(maior).is_less(ALCANCE)


func test_a_placa_de_gelo_gira_e_leva_junto() -> void:
	var l := _luta()
	var b: BlocoMapa = null
	for x in l.config.mapa.blocos:
		if x.gira != 0.0 and x.redondo and x.tamanho.x > 3.0:
			b = x
	assert_object(b).is_not_null()
	var eu := l.lutadores[0]
	eu.posicao = b.centro + Vector3(0, b.tamanho.y, b.tamanho.z / 2.0 - 0.8)
	eu.chao = eu.posicao.y
	var antes := eu.posicao
	AjudaLuta.passar(l, 90)
	assert_bool(eu.no_ar()).is_false()
	assert_float(eu.posicao.distance_to(antes)).is_greater(0.8)


func test_pelo_menos_tres_coisas_se_mexem() -> void:
	var quantas := 0
	for b in _luta().config.mapa.blocos:
		quantas += 1 if b.mexe() else 0
	assert_int(quantas).is_greater_equal(3)


func test_dois_bots_acabam_a_luta() -> void:
	var l := _luta(load("res://dados/geral.tres"))
	var a := Bot.new(load("res://dados/bot/medio.tres"), 3)
	var b := Bot.new(load("res://dados/bot/medio.tres"), 4)
	while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 40000:
		l.avancar(a.decidir(l, 0), b.decidir(l, 1))
	assert_int(l.partida.fase).is_equal(Partida.Fase.FIM_DE_PARTIDA)


func _baleia(l: Luta) -> BlocoMapa:
	var maior: BlocoMapa = null
	for b in l.config.mapa.blocos:
		if b.periodo > 0 and b.balanca.y > 0.3 and (maior == null or b.tamanho.x > maior.tamanho.x):
			maior = b
	return maior


func _luta(gerais: DadosGerais = AjudaLuta.gerais()) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = gerais
	c.lutadores = [load("res://dados/lutadores/tinta.tres"), load("res://dados/lutadores/ronin.tres")]
	c.mapa = Mapas.carregar("navio")
	return Luta.new(c, 1)
