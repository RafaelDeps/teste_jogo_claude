extends GdUnitTestSuite
## Laje das Pipas (017): as duas casas, o beco, a pipa que leva gente e o elevador de obra.

const E := Lutador.Estado
## O pulo duplo chega a 4,1 m; com folga.
const ALCANCE := 3.9


func test_esta_na_lista_e_e_grande() -> void:
	assert_array(Mapas.ORDEM).contains(["laje"])
	var m := Mapas.carregar("laje")
	assert_float(4.0 * m.limite.x * m.limite.y).is_greater_equal(415.0 * 2.5)
	assert_int(m.lugares.size()).is_equal(6)
	assert_array(m.validar()).is_empty()


## O beco e o unico buraco, toma menos de um sexto do lugar, e um pulo atravessa em qualquer ponto.
func test_so_o_beco_nao_tem_chao_e_ele_e_estreito() -> void:
	var l := _luta()
	var m := l.config.mapa
	var sem := 0
	var total := 0
	for x in range(-int(m.limite.x) + 1, int(m.limite.x)):
		for z in range(-int(m.limite.y) + 1, int(m.limite.y)):
			total += 1
			if not _tem_chao(l, x, z):
				sem += 1
				var lado := INF
				for q in 12:
					var rumo := Vector2.RIGHT.rotated(q * PI / 12.0)
					var largo := 0.0
					for sinal: float in [-1.0, 1.0]:
						var d := 0.0
						while d < 9.0 and not _tem_chao(l, x + rumo.x * d * sinal, z + rumo.y * d * sinal):
							d += 0.1
						largo += d
					lado = minf(lado, largo)
				assert_float(lado).override_failure_message("beco com %.1f em %d, %d" % [lado, x, z]).is_less(5.2)
	assert_int(sem).is_greater(60)
	assert_float(float(sem) / total).is_less(1.0 / 6.0)


func test_ha_duas_passagens_fixas_longe_uma_da_outra() -> void:
	var l := _luta()
	var onde: Array[int] = []
	for z in range(-19, 20):
		var passa := true
		for i in 12:
			passa = passa and _tem_chao(l, -3.0 + i * 0.5, z)
		if passa:
			onde.append(z)
	assert_int(onde.size()).is_greater_equal(3)
	assert_int(onde[-1] - onde[0]).is_greater(20)


func test_ninguem_comeca_dentro_de_nada_nem_no_beco() -> void:
	var l := _luta()
	for p in l.config.mapa.lugares:
		assert_float(Mapa.chao(l, p, p.y + 0.1)).is_equal_approx(p.y, 0.05)
		assert_vector(Mapa.empurrar(l, p, l.gerais.raio_corpo, l.gerais.altura_corpo)[1]).is_equal(Vector3.ZERO)


## De cada altura pisavel ate 7 m se chega vindo de outra mais baixa, por perto, com um pulo duplo.
func test_todo_nivel_se_alcanca() -> void:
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


func test_a_escada_sobe_ate_o_telhado_da_casa() -> void:
	var l := _luta()
	var escada: BlocoMapa = null
	for b in l.config.mapa.blocos:
		if b.rampa > 1.5:
			escada = b
	assert_object(escada).is_not_null()
	var antes := -INF
	for i in 9:
		var y := Mapa.chao(l, escada.centro + Vector3((i - 4) * escada.tamanho.x / 9.0, 0, 0), 6.0)
		assert_float(y).is_greater(antes)
		antes = y
	assert_float(antes).is_greater(2.0)


func test_a_pipa_gigante_leva_quem_esta_nela() -> void:
	var l := _luta()
	var b := _que_anda(l, Vector3.BACK)
	var eu := l.lutadores[0]
	eu.posicao = Mapa.centro_de(b, l.passo) + Vector3.UP * b.tamanho.y
	eu.chao = eu.posicao.y
	# Do piso sobe-se nela andando.
	assert_float(eu.posicao.y).is_between(0.0, Mapa.DEGRAU)
	var menor := INF
	var maior := -INF
	for i in b.periodo:
		AjudaLuta.passar(l, 1)
		assert_bool(eu.no_ar()).override_failure_message("caiu no passo %d" % l.passo).is_false()
		menor = minf(menor, eu.posicao.z)
		maior = maxf(maior, eu.posicao.z)
	assert_float(maior - menor).is_greater(10.0)


func test_o_elevador_encosta_nas_duas_casas_e_passa_por_cima_de_quem_esta_no_piso() -> void:
	var l := _luta()
	var b := _que_anda(l, Vector3.RIGHT)
	var alto := b.centro.y + b.tamanho.y
	for lado: float in [-1.0, 1.0]:
		var ponta := b.centro.x + lado * (absf(b.balanca.x) + b.tamanho.x / 2.0)
		assert_float(Mapa.chao(l, Vector3(ponta + lado * 0.9, 0, b.centro.z), alto + 0.4)).is_equal_approx(alto, 0.1)
	var eu := l.lutadores[0]
	eu.posicao = Vector3(6, 0, b.centro.z)
	eu.chao = 0.0
	for i in b.periodo:
		AjudaLuta.passar(l, 1)
		assert_vector(eu.posicao).is_equal_approx(Vector3(6, 0, b.centro.z), Vector3.ONE * 0.02)


func test_dois_bots_acabam_a_luta() -> void:
	var l := _luta(load("res://dados/geral.tres"))
	var a := Bot.new(load("res://dados/bot/medio.tres"), 3)
	var b := Bot.new(load("res://dados/bot/medio.tres"), 4)
	while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 40000:
		l.avancar(a.decidir(l, 0), b.decidir(l, 1))
	assert_int(l.partida.fase).is_equal(Partida.Fase.FIM_DE_PARTIDA)


func _tem_chao(l: Luta, x: float, z: float) -> bool:
	var y := Mapa.chao(l, Vector3(x, 0, z), 0.0, 0.0)
	if y == Mapa.VAZIO:
		return false
	var b := Mapa.bloco_do_chao(l, Vector3(x, 0, z), y)
	return b == null or not b.mexe()


## O bloco maior que vai e volta naquele rumo.
func _que_anda(l: Luta, rumo: Vector3) -> BlocoMapa:
	var maior: BlocoMapa = null
	for b in l.config.mapa.blocos:
		if b.periodo > 0 and absf(b.balanca.dot(rumo)) > 4.0 and b.centro.y > -2.0 and (maior == null or b.tamanho.x > maior.tamanho.x):
			maior = b
	assert_object(maior).is_not_null()
	return maior


func _luta(gerais: DadosGerais = AjudaLuta.gerais()) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = gerais
	c.lutadores = [load("res://dados/lutadores/tinta.tres"), load("res://dados/lutadores/ronin.tres")]
	c.mapa = Mapas.carregar("laje")
	return Luta.new(c, 1)
