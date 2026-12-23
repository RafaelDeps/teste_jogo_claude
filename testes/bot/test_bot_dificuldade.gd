extends GdUnitTestSuite
## Partidas inteiras: a dificuldade precisa aparecer no resultado.


func test_dificil_vence_facil_na_maioria() -> void:
	assert_int(_vitorias("dificil", "facil")).is_greater_equal(9)


func test_medio_vence_facil_na_maioria() -> void:
	assert_int(_vitorias("medio", "facil")).is_greater_equal(7)


func _vitorias(um: String, outro: String) -> int:
	var vitorias := 0
	for semente in 12:
		var l := AjudaLuta.luta(6.0, semente)
		var lado := semente % 2
		var x := Bot.new(load("res://dados/bot/%s.tres" % um), semente)
		var y := Bot.new(load("res://dados/bot/%s.tres" % outro), semente + 500)
		while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 40000:
			var cx := x.decidir(l, lado)
			var cy := y.decidir(l, 1 - lado)
			l.avancar(cx if lado == 0 else cy, cy if lado == 0 else cx)
		vitorias += 1 if l.partida.vencedor == lado else 0
	return vitorias
