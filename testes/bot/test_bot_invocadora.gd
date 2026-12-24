extends GdUnitTestSuite
## O bot usa as feras, e sabe apanhar delas (006, US1).


func test_usa_o_kit_inteiro() -> void:
	var usados := {}
	for p: Array in LutasDeTeste.jogar(8, "invocadora", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
	print("DURACAO: invocadora em 8 partidas: ", usados)
	for nome: StringName in [&"lanca_osso", &"lobo", &"urso", &"fera_unica"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(8)


func test_bot_dificil_apara_mais_mordidas_que_o_facil() -> void:
	assert_float(_levou("dificil")).is_less(_levou("facil"))


## Vida perdida so para o lobo, com a dona parada longe.
func _levou(nivel: String) -> float:
	var perdeu := 0.0
	for semente in 12:
		var c := ConfigLuta.new()
		c.gerais = load("res://dados/geral.tres").duplicate()
		c.gerais.passos_abertura = 0
		c.gerais.distancia_inicial = 14.0
		c.lutadores = [load("res://dados/lutadores/invocadora.tres"), load("res://dados/lutadores/boneco.tres")]
		var l := Luta.new(c, semente)
		var y := Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)
		l.avancar(AjudaLuta.pedir(Comando.Acao.PODER_2), Comando.new())
		for i in 440:
			l.avancar(Comando.new(), y.decidir(l, 1))
		perdeu += c.gerais.vida - l.lutadores[1].vida
	return perdeu
