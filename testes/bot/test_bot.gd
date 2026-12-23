extends GdUnitTestSuite

const A := Comando.Acao


func test_as_tres_dificuldades_existem_e_so_mudam_reacao_e_escolha() -> void:
	var facil := _dados("facil")
	var medio := _dados("medio")
	var dificil := _dados("dificil")
	assert_int(facil.atraso).is_greater(medio.atraso)
	assert_int(medio.atraso).is_greater(dificil.atraso)
	assert_float(facil.erro).is_greater(dificil.erro)
	for campo: Dictionary in facil.get_property_list():
		assert_bool(String(campo.name) in ["vida", "dano"]).is_false()


func test_so_reage_depois_do_atraso() -> void:
	var l := AjudaLuta.luta(2.0)
	var bot := Bot.new(_certeiro(18), 3)
	for i in 40:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
		bot.decidir(l, 1)
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	bot.decidir(l, 1)
	for i in 17:
		assert_int(bot.visto().estado).is_not_equal(Lutador.Estado.ATACANDO)
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
		bot.decidir(l, 1)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
	bot.decidir(l, 1)
	assert_int(bot.visto().estado).is_equal(Lutador.Estado.ATACANDO)


func test_nao_altera_a_luta() -> void:
	var l := AjudaLuta.luta(2.0)
	var bot := Bot.new(_dados("dificil"), 3)
	for i in 120:
		var antes := l.resumo()
		var c := bot.decidir(l, 1)
		assert_int(l.resumo()).is_equal(antes)
		l.avancar(AjudaLuta.pedir(), c)


func test_mesma_semente_joga_igual() -> void:
	assert_int(_jogar(5, 1200)).is_equal(_jogar(5, 1200))
	assert_int(_jogar(5, 1200)).is_not_equal(_jogar(6, 1200))


func test_chega_perto_e_machuca_quem_fica_parado() -> void:
	for nome: String in ["facil", "medio", "dificil"]:
		var l := AjudaLuta.luta(6.0)
		var bot := Bot.new(_dados(nome), 11)
		for i in 900:
			l.avancar(AjudaLuta.pedir(), bot.decidir(l, 1))
		assert_bool(l.lutadores[0].vida < 1000.0 or l.partida.vitorias[1] > 0).is_true()


func test_usa_tudo_que_um_jogador_usa() -> void:
	var usadas := {}
	var defendeu := false
	for semente in 6:
		var l := AjudaLuta.luta(6.0)
		var x := Bot.new(_dados("medio"), semente)
		var y := Bot.new(_dados("medio"), semente + 100)
		for i in 1500:
			var c := y.decidir(l, 1)
			usadas[c.acao] = true
			defendeu = defendeu or c.defender
			l.avancar(x.decidir(l, 0), c)
	for acao: int in [A.LEVE, A.PESADO, A.PULO, A.DASH]:
		assert_bool(usadas.has(acao)).is_true()
	assert_bool(defendeu).is_true()


func _jogar(semente: int, passos: int) -> int:
	var l := AjudaLuta.luta(6.0, 1)
	var x := Bot.new(_dados("medio"), semente)
	var y := Bot.new(_dados("medio"), semente + 50)
	for i in passos:
		l.avancar(x.decidir(l, 0), y.decidir(l, 1))
	return l.resumo()


func _dados(nome: String) -> DadosBot:
	return load("res://dados/bot/%s.tres" % nome)


func _certeiro(atraso: int) -> DadosBot:
	var d := DadosBot.new()
	d.atraso = atraso
	return d
