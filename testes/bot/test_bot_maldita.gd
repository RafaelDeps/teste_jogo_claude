extends GdUnitTestSuite
## O bot joga com as duas formas, vira na hora certa e nao tenta se defender como fera (013).

const A := Comando.Acao


func test_usa_as_duas_formas_inteiras() -> void:
	var usados := {}
	for quem: Array in [["elementos", "medio"], ["ronin", "dificil"]]:
		for p: Array in LutasDeTeste.jogar(8, "maldita", quem[0], quem[1], quem[1]):
			for e: Evento in p[1]:
				if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU, Evento.Tipo.EFEITO_NASCEU]:
					usados[e.nome] = usados.get(e.nome, 0) + 1
	print("DURACAO: maldita em 16 partidas: ", usados)
	for nome: StringName in [&"rasgo", &"coice", &"virou_fera", &"voltou_a_si", &"bote", &"uivo", &"fome"]:
		assert_int(usados.get(nome, 0)).override_failure_message(nome).is_greater_equal(12)


## SC-002, medido na luta.
func test_passa_boa_parte_da_luta_como_fera() -> void:
	var fera := 0
	var todos := 0
	for semente in 12:
		var c := ConfigLuta.new()
		c.gerais = load("res://dados/geral.tres")
		c.lutadores = [load("res://dados/lutadores/maldita.tres"), load("res://dados/lutadores/ronin.tres")]
		var l := Luta.new(c, semente)
		var x := Bot.new(load("res://dados/bot/dificil.tres"), semente)
		var y := Bot.new(load("res://dados/bot/dificil.tres"), semente + 50)
		while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 12000:
			l.avancar(x.decidir(l, 0), y.decidir(l, 1))
			if l.partida.fase == Partida.Fase.LUTANDO:
				todos += 1
				fera += 1 if l.lutadores[0].fera() else 0
	print("DURACAO: parte da luta como fera ", float(fera) / todos)
	assert_float(float(fera) / todos).is_between(0.25, 0.6)


func test_como_fera_o_bot_nao_defende() -> void:
	var rosnou := 0
	var saiu := 0
	for semente in 10:
		var l := AjudaLuta.luta_com("maldita", 3.0, semente)
		var ela := l.lutadores[0]
		ela.furia = 100.0
		l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
		AjudaLuta.passar(l, 40)
		var x := Bot.new(load("res://dados/bot/dificil.tres"), semente)
		var y := Bot.new(load("res://dados/bot/medio.tres"), semente)
		for i in 400:
			var c := x.decidir(l, 0)
			if ela.fera():
				assert_bool(c.defender).is_false()
			saiu += 1 if ela.fera() and c.acao == A.DASH else 0
			l.avancar(c, y.decidir(l, 1))
			for e in l.eventos:
				rosnou += 1 if e.nome == &"rosnou" else 0
	assert_int(rosnou).is_equal(0)
	assert_int(saiu).is_greater(5)


func test_foge_da_boca() -> void:
	for caso: Array in [["facil", 0.0, 0.8], ["medio", 0.3, 0.98], ["dificil", 0.5, 1.0]]:
		var livres := 0
		for semente in 30:
			var l := AjudaLuta.luta_com("maldita", 5.0, semente)
			l.lutadores[0].especial = 100.0
			var y := Bot.new(load("res://dados/bot/%s.tres" % caso[0]), semente)
			y._mudar_plano(Bot.Plano.ESPERAR, 300)
			l.avancar(AjudaLuta.pedir(A.ESPECIAL), y.decidir(l, 1))
			var pegou := false
			for i in 120:
				l.avancar(Comando.new(), y.decidir(l, 1))
				pegou = pegou or l.eventos.any(func(e: Evento) -> bool: return e.nome == &"fome" and e.tipo == Evento.Tipo.ACERTO)
			livres += 0 if pegou else 1
		print("DURACAO: ", caso[0], " escapou da boca ", livres, " de 30")
		assert_float(livres / 30.0).is_between(caso[1], caso[2])


## So o dificil: ergue o inimigo e abre a boca onde ele vai cair.
func test_o_dificil_ergue_e_abre_a_boca_embaixo() -> void:
	for caso: Array in [["medio", false], ["dificil", true]]:
		var emendou := false
		for semente in 12:
			var l := AjudaLuta.luta_com("maldita", 1.4, semente)
			var nivel: DadosBot = load("res://dados/bot/%s.tres" % caso[0]).duplicate()
			nivel.erro = 0.0
			var x := Bot.new(nivel, semente)
			for i in 200:
				var ela := l.lutadores[0]
				ela.especial = 100.0 if ela.golpe_atual and BotCombos.sobe(ela, ela.combo_no) else 0.0
				l.avancar(x.decidir(l, 0), AjudaLuta.pedir())
				emendou = emendou or (ela.golpe_atual != null and ela.golpe_atual.nome == &"fome")
		assert_bool(emendou).override_failure_message(caso[0]).is_equal(caso[1])
