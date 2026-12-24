extends GdUnitTestSuite
## O bot joga de Campea, foge do agarrao em vez de defender e sai da frente do resto (006, US4).

const A := Comando.Acao


func test_usa_o_kit_inteiro() -> void:
	var usados := {}
	var agarrou := 0
	for p: Array in LutasDeTeste.jogar(8, "campea", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
			if e.quem == 0 and e.tipo == Evento.Tipo.AGARROU:
				agarrou += 1
	print("DURACAO: campea em 8 partidas: ", usados, " agarrou ", agarrou)
	for nome: StringName in [&"agarrao", &"investida", &"pisao", &"cravada"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(8)
	assert_int(agarrou).is_greater_equal(8)


func test_dificil_escapa_mais_que_o_facil(acao: Comando.Acao, distancia: float, test_parameters := [[A.PODER_1, 1.6], [A.PODER_2, 6.0], [A.PODER_3, 5.0], [A.ESPECIAL, 2.5]]) -> void:
	assert_float(_levou("dificil", acao, distancia)).is_less(_levou("facil", acao, distancia) * 0.8)


func _levou(nivel: String, acao: Comando.Acao, distancia: float) -> float:
	var perdeu := 0.0
	for semente in 30:
		var l := AjudaLuta.luta_com("campea", distancia, semente)
		l.lutadores[0].especial = 100.0
		var y := Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)
		y._mudar_plano(Bot.Plano.ESPERAR, 300)
		for i in 30:
			l.avancar(Comando.new(), y.decidir(l, 1))
		y._mudar_plano(Bot.Plano.ESPERAR, 300)
		l.lutadores[1].vida = 1000.0
		l.avancar(AjudaLuta.pedir(acao), y.decidir(l, 1))
		for i in 100:
			l.avancar(Comando.new(), y.decidir(l, 1))
			if l.lutadores[1].vida < 975.0:
				break
		perdeu += 1.0 if l.lutadores[1].vida < 975.0 else 0.0
	return perdeu


func test_joga_para_o_muro_mais_perto() -> void:
	var l := AjudaLuta.luta_com("campea", 1.5)
	l.lutadores[0].posicao = Vector3(6.0, 0, 0.75)
	l.lutadores[1].posicao = Vector3(6.0, 0, -0.75)
	var x := Bot.new(load("res://dados/bot/medio.tres"), 3)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	for i in 90:
		l.avancar(x.decidir(l, 0), AjudaLuta.pedir())
		if l.lutadores[1].bateu_no_muro:
			break
	assert_bool(l.lutadores[1].bateu_no_muro).is_true()
	assert_float(l.lutadores[1].posicao.x).is_greater(9.0)
