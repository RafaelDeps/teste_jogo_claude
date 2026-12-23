extends GdUnitTestSuite
## O bot troca de arma no meio do combo e derruba torretas (T089).


func test_usa_o_kit_inteiro_e_a_troca_quente() -> void:
	var usados := {}
	var trocas := 0
	for p: Array in LutasDeTeste.jogar(8, "arsenal", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
			trocas += 1 if e.tipo == Evento.Tipo.TROCA_QUENTE else 0
	print("DURACAO: arsenal em 8 partidas: ", usados, " trocas quentes: ", trocas)
	for nome: StringName in [&"escopeta", &"marreta", &"torreta", &"todas_as_armas"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(8)
	assert_int(trocas).is_greater_equal(8)


func test_derruba_torreta_que_esta_no_caminho() -> void:
	var derrubou := 0
	for semente in 16:
		var c := ConfigLuta.new()
		c.gerais = load("res://dados/geral.tres").duplicate()
		c.gerais.passos_abertura = 0
		c.gerais.distancia_inicial = 14.0
		c.lutadores = [load("res://dados/lutadores/arsenal.tres"), load("res://dados/lutadores/boneco.tres")]
		var l := Luta.new(c, semente)
		var arma := l.lutadores[0].dados.poderes[2]
		var t := Efeito.new(Efeito.Tipo.TORRETA, 0, arma, Vector3(0.5, 0, -2.5), arma.efeito_raio, 900)
		t.vida = arma.efeito_vida
		Efeitos.criar(l, t)
		var y := Bot.new(load("res://dados/bot/medio.tres"), semente)
		for i in 300:
			l.avancar(Comando.new(), y.decidir(l, 1))
			if t.vida <= 0.0:
				derrubou += 1
				break
	assert_int(derrubou).is_greater_equal(10)
