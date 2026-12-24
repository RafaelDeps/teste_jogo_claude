extends GdUnitTestSuite
## O bot joga de DJ, pula o grave e foge do drop (006, US2).

const A := Comando.Acao


func test_usa_o_kit_inteiro() -> void:
	var usados := {}
	for p: Array in LutasDeTeste.jogar(8, "dj", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
	print("DURACAO: dj em 8 partidas: ", usados)
	for nome: StringName in [&"grave", &"scratch", &"caixa_som", &"drop"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(8)


func test_dificil_escapa_mais_que_o_facil(acao: Comando.Acao, distancia: float, test_parameters := [[A.PODER_1, 5.0], [A.PODER_2, 6.0], [A.ESPECIAL, 5.0]]) -> void:
	assert_float(_levou("dificil", acao, distancia)).is_less(_levou("facil", acao, distancia) * 0.8)


func _levou(nivel: String, acao: Comando.Acao, distancia: float) -> float:
	var perdeu := 0.0
	for semente in 30:
		var l := AjudaLuta.luta_com("dj", distancia, semente)
		l.lutadores[0].especial = 100.0
		var y := Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)
		y._mudar_plano(Bot.Plano.ESPERAR, 300)
		for i in 60:
			l.avancar(Comando.new(), y.decidir(l, 1))
		y._mudar_plano(Bot.Plano.ESPERAR, 300)
		l.lutadores[1].vida = 1000.0
		l.avancar(AjudaLuta.pedir(acao), y.decidir(l, 1))
		for i in 120:
			l.avancar(Comando.new(), y.decidir(l, 1))
			if l.lutadores[1].vida < 975.0:
				break
		perdeu += 1.0 if l.lutadores[1].vida < 975.0 else 0.0
	return perdeu
