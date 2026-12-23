extends GdUnitTestSuite
## O bot usa o chao pintado (T079).


func test_busca_a_propria_tinta_quando_nao_esta_atacando() -> void:
	var chegou := 0
	for semente in 20:
		var l := _luta("tinta", "boneco", semente)
		Efeitos.pintar(l, 0, l.lutadores[0].dados.poderes[1], l.lutadores[0].posicao + Vector3(3.5, 0, 0), 1.5)
		var x := _bot(semente)
		x._mudar_plano(Bot.Plano.RODEAR, 60)
		for i in 45:
			l.avancar(x.decidir(l, 0), Comando.new())
		chegou += 1 if KitTinta.sobre(l, 0, l.lutadores[0].posicao) else 0
	assert_int(chegou).is_greater_equal(16)


func test_sai_da_tinta_do_inimigo_quando_nao_esta_atacando() -> void:
	var saiu := 0
	for semente in 20:
		var l := _luta("tinta", "boneco", semente)
		Efeitos.pintar(l, 0, l.lutadores[0].dados.poderes[1], l.lutadores[1].posicao + Vector3(0.3, 0, 0), 2.0)
		var y := _bot(semente)
		y._mudar_plano(Bot.Plano.ESPERAR, 60)
		for i in 45:
			l.avancar(Comando.new(), y.decidir(l, 1))
		saiu += 0 if KitTinta.sobre(l, 0, l.lutadores[1].posicao) else 1
	assert_int(saiu).is_greater_equal(16)


func test_usa_o_kit_inteiro() -> void:
	var usados := {}
	for p: Array in LutasDeTeste.jogar(8, "tinta", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
	print("DURACAO: tinta em 8 partidas: ", usados)
	for nome: StringName in [&"rajada", &"lata", &"mergulho", &"explosao_tinta"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(8)


func _luta(a: String, b: String, semente: int) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres").duplicate()
	c.gerais.passos_abertura = 0
	c.gerais.distancia_inicial = 12.0
	c.lutadores = [load("res://dados/lutadores/%s.tres" % a), load("res://dados/lutadores/%s.tres" % b)]
	return Luta.new(c, semente)


func _bot(semente: int) -> Bot:
	return Bot.new(load("res://dados/bot/dificil.tres"), semente)
