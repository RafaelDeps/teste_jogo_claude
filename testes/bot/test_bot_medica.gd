extends GdUnitTestSuite
## O bot joga de Medica, socorre o aliado e sabe sair da fumaca dela (006, US6).

const A := Comando.Acao


func test_usa_o_kit_inteiro() -> void:
	var usados := {}
	for p: Array in LutasDeTeste.jogar(8, "medica", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
	print("DURACAO: medica em 8 partidas: ", usados)
	for nome: StringName in [&"seringa", &"frasco", &"adrenalina", &"overdose"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(8)


func test_socorre_o_aliado_ferido_com_a_seringa() -> void:
	var curou := 0
	for semente in 10:
		var l := AjudaLuta.luta_com_todos(["medica"], [0, 0, 1], semente)
		l.lutadores[0].posicao = Vector3.ZERO
		l.lutadores[1].posicao = Vector3(6, 0, 0)
		l.lutadores[2].posicao = Vector3(-10, 0, 0)
		l.lutadores[1].vida = 300.0
		var b := Bot.new(load("res://dados/bot/medio.tres"), semente)
		for i in 240:
			l.avancar_todos([b.decidir(l, 0), Comando.new(), Comando.new()] as Array[Comando])
		curou += 1 if l.lutadores[1].vida > 300.0 else 0
	assert_int(curou).is_greater_equal(7)


func test_sai_da_fumaca() -> void:
	for nivel: String in ["medio", "dificil"]:
		var saiu := 0
		for semente in 20:
			var l := AjudaLuta.luta_com("medica", 9.0, semente)
			KitMedica.quebrar(l, 0, l.lutadores[0].dados.poderes[1], l.lutadores[1].posicao)
			var y := Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)
			y._mudar_plano(Bot.Plano.ESPERAR, 300)
			for i in 75:
				l.avancar(Comando.new(), y.decidir(l, 1))
			var nuvem := l.efeitos[0]
			saiu += 1 if l.lutadores[1].posicao.distance_to(nuvem.posicao) > nuvem.raio else 0
		assert_int(saiu).is_greater_equal(12)
