extends GdUnitTestSuite
## O bot joga de Ronin, respeita a postura e sai da linha dos mil cortes (006, US3).

const A := Comando.Acao


func test_usa_o_kit_inteiro() -> void:
	var usados := {}
	for p: Array in LutasDeTeste.jogar(8, "ronin", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
	print("DURACAO: ronin em 8 partidas: ", usados)
	for nome: StringName in [&"saque", &"postura", &"crescente", &"mil_cortes"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(8)
	# Este so sai quando o outro bate na postura.
	assert_int(usados.get(&"contra_corte", 0)).is_greater_equal(4)


func test_dificil_escapa_mais_que_o_facil(acao: Comando.Acao, distancia: float, test_parameters := [[A.PODER_1, 5.0], [A.PODER_3, 7.0], [A.ESPECIAL, 5.0]]) -> void:
	assert_float(_levou("dificil", acao, distancia)).is_less(_levou("facil", acao, distancia) * 0.8)


func _levou(nivel: String, acao: Comando.Acao, distancia: float) -> float:
	var perdeu := 0.0
	for semente in 30:
		var l := AjudaLuta.luta_com("ronin", distancia, semente)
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


func test_dificil_bate_menos_na_postura_que_o_facil() -> void:
	assert_float(_caiu("dificil")).is_less(_caiu("facil") * 0.7)


func _caiu(nivel: String) -> float:
	var vezes := 0.0
	for semente in 40:
		var l := AjudaLuta.luta_com("ronin", 2.0, semente)
		var y := Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)
		l.avancar(AjudaLuta.pedir(A.PODER_2), y.decidir(l, 1))
		y._mudar_plano(Bot.Plano.ESPERAR, 16)
		for i in 60:
			l.avancar(Comando.new(), y.decidir(l, 1))
		vezes += 1.0 if l.lutadores[1].vida < 1000.0 else 0.0
	return vezes
