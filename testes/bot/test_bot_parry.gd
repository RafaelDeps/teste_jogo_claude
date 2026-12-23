extends GdUnitTestSuite
## specs/002-parry, historia 4: quem ataca e sempre o bot medio.

const ROUNDS := 24


func test_quanto_mais_dificil_mais_parry() -> void:
	var facil := _por_round("facil")
	var medio := _por_round("medio")
	var dificil := _por_round("dificil")
	print("DURACAO: parry por round: facil %.2f, medio %.2f, dificil %.2f" % [facil, medio, dificil])
	assert_float(medio).is_greater(facil)
	assert_float(dificil).is_greater_equal(medio * 2.0)
	assert_float(medio).is_between(0.2, 3.0)


func _por_round(nivel: String) -> float:
	var conta := 0
	var rounds := 0
	var semente := 0
	while rounds < ROUNDS:
		semente += 1
		var c := ConfigLuta.new()
		c.gerais = load("res://dados/geral.tres")
		c.lutadores = [load("res://dados/lutadores/boneco.tres"), load("res://dados/lutadores/boneco.tres")]
		var l := Luta.new(c, semente)
		var x := Bot.new(load("res://dados/bot/medio.tres"), semente)
		var y := Bot.new(load("res://dados/bot/%s.tres" % nivel), semente + 300)
		while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 60000:
			l.avancar(x.decidir(l, 0), y.decidir(l, 1))
			for e in l.eventos:
				if e.tipo == Evento.Tipo.DEFESA_PERFEITA and e.quem == 1:
					conta += 1
				elif e.tipo == Evento.Tipo.ROUND_ACABOU:
					rounds += 1
	return float(conta) / rounds
