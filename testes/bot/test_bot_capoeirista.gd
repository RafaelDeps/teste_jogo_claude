extends GdUnitTestSuite
## O bot joga de Capoeirista, gira por dentro de tiros, e o rival foge dos chutes da roda (008, US2).

const A := Comando.Acao


func test_usa_o_kit_inteiro_e_ginga() -> void:
	var usados := {}
	var maior := 0.0
	for p: Array in LutasDeTeste.jogar(8, "capoeirista", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
			if e.quem == 0 and e.nome == &"ginga":
				maior = maxf(maior, e.forca)
	print("DURACAO: capoeirista em 8 partidas: ", usados, " maior ginga ", maior)
	for nome: StringName in [&"rasteira", &"au", &"au_chute", &"meia_lua", &"roda"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(8)
	assert_float(maior).is_greater_equal(3.0)


func test_gira_por_dentro_do_tiro() -> void:
	var passou := 0
	for semente in 30:
		var l := AjudaLuta.luta_com_todos(["medica", "capoeirista"], [0, 1], semente)
		l.lutadores[0].posicao = Vector3(0, 0, 7)
		l.lutadores[1].posicao = Vector3(0, 0, -7)
		var y := Bot.new(load("res://dados/bot/dificil.tres"), semente)
		y._mudar_plano(Bot.Plano.ESPERAR, 300)
		l.avancar(AjudaLuta.pedir(A.PODER_1), y.decidir(l, 1))
		var girou := false
		for i in 50:
			l.avancar(Comando.new(), y.decidir(l, 1))
			girou = girou or (l.lutadores[1].golpe_atual != null and l.lutadores[1].golpe_atual.nome == &"au")
		passou += 1 if girou and l.lutadores[1].vida == 1000.0 else 0
	print("DURACAO: girou por dentro do tiro ", passou, " de 30")
	assert_int(passou).is_greater_equal(10)


func test_foge_dos_chutes_da_roda() -> void:
	for caso: Array in [["facil", 0, 2.6], ["medio", 1.0, 3.9], ["dificil", 2.0, 4.0]]:
		var livres := 0.0
		for semente in 20:
			var l := AjudaLuta.luta_com("capoeirista", 4.0, semente)
			l.lutadores[0].especial = 100.0
			var y := Bot.new(load("res://dados/bot/%s.tres" % caso[0]), semente)
			y._mudar_plano(Bot.Plano.ESPERAR, 400)
			l.avancar(AjudaLuta.pedir(A.ESPECIAL), y.decidir(l, 1))
			var pegou := 0
			for i in 240:
				l.avancar(Comando.new(), y.decidir(l, 1))
				for e in l.eventos:
					pegou += 1 if e.tipo in [Evento.Tipo.ACERTO, Evento.Tipo.DEFENDIDO] and e.nome == &"roda" else 0
			livres += 4 - pegou
		print("DURACAO: ", caso[0], " escapou de ", livres / 20.0, " dos 4 chutes")
		assert_float(livres / 20.0).is_between(caso[1], caso[2])
