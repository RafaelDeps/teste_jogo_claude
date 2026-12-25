extends GdUnitTestSuite
## Estufa Esquecida (019): o lago redondo, a passarela, as vitorias-regias que giram e a flor que sobe.

const E := Lutador.Estado
## O pulo duplo chega a 4,1 m; com folga.
const ALCANCE := 3.9


func test_esta_na_lista_e_e_grande() -> void:
	assert_array(Mapas.ORDEM).contains(["estufa"])
	var m := Mapas.carregar("estufa")
	assert_float(4.0 * m.limite.x * m.limite.y).is_greater_equal(415.0 * 2.5)
	assert_int(m.lugares.size()).is_equal(6)
	assert_array(m.validar()).is_empty()


## O lago e o unico buraco, toma menos de um sexto do lugar, e um pulo atravessa em qualquer ponto.
func test_so_o_lago_nao_tem_chao_e_ele_e_estreito() -> void:
	var l := _luta()
	var m := l.config.mapa
	var sem := 0
	var total := 0
	for x in range(-int(m.limite.x) + 1, int(m.limite.x)):
		for z in range(-int(m.limite.y) + 1, int(m.limite.y)):
			total += 1
			if _tem_chao(l, x, z):
				continue
			sem += 1
			assert_float(Vector2(x, z).length()).override_failure_message("buraco em %d, %d" % [x, z]).is_between(4.0, 9.0)
	assert_int(sem).is_greater(60)
	assert_float(float(sem) / total).is_less(1.0 / 6.0)
	for q in 48:
		var rumo := Vector2.RIGHT.rotated(q * TAU / 48.0)
		var largo := 0.0
		for i in 120:
			var p := rumo * i * 0.1
			if not _tem_chao(l, p.x, p.y):
				largo += 0.1
		assert_float(largo).override_failure_message("lago com %.1f no rumo %d" % [largo, q]).is_between(3.0, 4.6)


## Quem esta na vitoria-regia passa por baixo da passarela sem bater a cabeca.
func test_a_passarela_cruza_o_lago_dos_dois_lados() -> void:
	var l := _luta()
	for lado: float in [-1.0, 1.0]:
		for i in 9:
			var x := lado * (4.6 + i * 0.475)
			var y := Mapa.chao(l, Vector3(x, 0, 0), 4.0)
			assert_float(y).is_between(2.3, 2.9)
			var b := Mapa.bloco_do_chao(l, Vector3(x, 0, 0), y)
			assert_bool(b.mexe()).is_false()
			assert_float(b.centro.y).is_greater(l.gerais.altura_corpo + 0.3)


func test_ninguem_comeca_dentro_de_nada_nem_no_lago() -> void:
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


func test_a_escada_sobe_ate_a_galeria() -> void:
	var l := _luta()
	var escada: BlocoMapa = null
	for b in l.config.mapa.blocos:
		if b.rampa > 1.5:
			escada = b
	assert_object(escada).is_not_null()
	var antes := -INF
	for i in 9:
		var y := Mapa.chao(l, escada.centro + Vector3((i - 4) * escada.tamanho.x / 9.0, 0, 0).rotated(Vector3.UP, escada.giro), 6.0)
		assert_float(y).is_greater(antes)
		antes = y
	assert_float(antes).is_greater(2.1)


func test_as_vitorias_regias_levam_quem_esta_nelas_em_volta_da_ilha() -> void:
	var l := _luta()
	var folhas := l.config.mapa.blocos.filter(func(b: BlocoMapa) -> bool: return b.orbita and b.centro.y > -2.0)
	assert_int(folhas.size()).is_greater_equal(3)
	for b: BlocoMapa in folhas:
		var topo := b.centro.y + b.tamanho.y
		assert_float(topo).is_between(-Mapa.DEGRAU, Mapa.DEGRAU)
		for outra: BlocoMapa in folhas:
			if outra != b:
				assert_float(Mapa.centro_de(b, 0).distance_to(Mapa.centro_de(outra, 0))).is_greater(b.tamanho.x + 1.0)
	var folha: BlocoMapa = folhas[0]
	var eu := l.lutadores[0]
	eu.posicao = Mapa.centro_de(folha, l.passo) + Vector3.UP * folha.tamanho.y
	eu.chao = eu.posicao.y
	var andou := 0.0
	var volta := int(TAU / absf(folha.gira) * 60.0)
	for i in volta:
		var antes := eu.posicao
		AjudaLuta.passar(l, 1)
		andou += antes.distance_to(eu.posicao)
		assert_bool(eu.no_ar()).override_failure_message("caiu no passo %d" % l.passo).is_false()
	assert_float(andou).is_between(35.0, 46.0)


func test_a_flor_sobe_do_chao_ate_a_passarela() -> void:
	var l := _luta()
	var b := _flor(l)
	var embaixo := b.centro.y + b.tamanho.y - absf(b.balanca.y)
	var no_alto := b.centro.y + b.tamanho.y + absf(b.balanca.y)
	assert_float(embaixo).is_between(0.0, Mapa.DEGRAU)
	assert_float(no_alto).is_equal_approx(Mapa.chao(l, Vector3(5, 0, 0), 4.0), 0.15)
	var eu := l.lutadores[0]
	eu.posicao = Mapa.centro_de(b, l.passo) + Vector3.UP * b.tamanho.y
	eu.chao = eu.posicao.y
	for i in b.periodo:
		AjudaLuta.passar(l, 1)
		assert_float(eu.posicao.y).is_equal_approx(Mapa.centro_de(b, l.passo).y + b.tamanho.y, 0.08)
	# No alto ela fecha o meio da passarela: o que sobra dos lados e menor que um passo largo.
	for lado: float in [-1.0, 1.0]:
		assert_float(Mapa.chao(l, Vector3(lado * (b.tamanho.x / 2.0 + 0.5), 0, 0), 4.0)).is_greater(2.0)


## A base nunca sai do chao: ninguem fica embaixo dela.
func test_ninguem_fica_embaixo_da_flor() -> void:
	var l := _luta()
	var b := _flor(l)
	assert_float(b.centro.y + absf(b.balanca.y)).is_less_equal(0.0)
	var eu := l.lutadores[0]
	eu.posicao = Vector3(0, 0, b.tamanho.z / 2.0 + 0.7)
	eu.chao = 0.0
	for i in b.periodo:
		AjudaLuta.passar(l, 1)
		assert_float(eu.posicao.y).is_equal_approx(0.0, 0.02)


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


func _flor(l: Luta) -> BlocoMapa:
	var maior: BlocoMapa = null
	for b in l.config.mapa.blocos:
		if b.periodo > 0 and absf(b.balanca.y) > 1.0 and Vector2(b.centro.x, b.centro.z).length() < 1.0 and (maior == null or b.tamanho.x > maior.tamanho.x):
			maior = b
	assert_object(maior).is_not_null()
	return maior


func _luta(gerais: DadosGerais = AjudaLuta.gerais()) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = gerais
	c.lutadores = [load("res://dados/lutadores/tinta.tres"), load("res://dados/lutadores/ronin.tres")]
	c.mapa = Mapas.carregar("estufa")
	return Luta.new(c, 1)
