extends GdUnitTestSuite
## O bot joga de Sucateiro, chama a sucata na hora certa e sai de baixo da prensa (008, US1).

const A := Comando.Acao


func test_usa_o_kit_inteiro() -> void:
	var usados := {}
	var voltou := 0
	for p: Array in LutasDeTeste.jogar(8, "sucateiro", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
			if e.quem == 0 and e.tipo == Evento.Tipo.ACERTO and e.nome == &"sucata_volta":
				voltou += 1
	print("DURACAO: sucateiro em 8 partidas: ", usados, " sucata acertou voltando ", voltou)
	for nome: StringName in [&"porta", &"ima", &"blindagem", &"prensa"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(8)
	assert_int(voltou).is_greater_equal(8)


func test_chama_a_sucata_quando_o_inimigo_esta_no_caminho() -> void:
	var l := AjudaLuta.luta_com("sucateiro", 9.0)
	var eu := l.lutadores[0]
	assert_bool(BotPoderes.sucata_no_caminho(l, eu)).is_false()
	KitSucateiro.largar(l, 0, eu.posicao + Vector3(4, 0, 0))
	assert_bool(BotPoderes.sucata_no_caminho(l, eu)).is_false()
	KitSucateiro.largar(l, 0, l.lutadores[1].posicao + (l.lutadores[1].posicao - eu.posicao).normalized() * 2.0)
	assert_bool(BotPoderes.sucata_no_caminho(l, eu)).is_true()


func test_sai_de_baixo_da_prensa() -> void:
	for caso: Array in [["facil", 0, 24], ["medio", 12, 30], ["dificil", 20, 30]]:
		var saiu := 0
		for semente in 30:
			var l := AjudaLuta.luta_com("sucateiro", 7.0, semente)
			l.lutadores[0].especial = 100.0
			var y := Bot.new(load("res://dados/bot/%s.tres" % caso[0]), semente)
			y._mudar_plano(Bot.Plano.ESPERAR, 300)
			l.avancar(AjudaLuta.pedir(A.ESPECIAL), y.decidir(l, 1))
			for i in 130:
				l.avancar(Comando.new(), y.decidir(l, 1))
			saiu += 1 if l.lutadores[1].vida > 900.0 else 0
		print("DURACAO: ", caso[0], " saiu da prensa ", saiu, " de 30")
		assert_int(saiu).is_between(caso[1], caso[2])
