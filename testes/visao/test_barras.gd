extends GdUnitTestSuite
## Toda barra comeca cheia, seja qual for a vida total de cada um (007).


func test_barra_cheia_no_comeco_e_pouca_no_desempate() -> void:
	LutaVisao.escolhidos = ["apostador", "arsenal"] as Array[String]
	var cena: LutaVisao = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	cena.manual = true
	add_child(cena)
	for l in cena.luta.lutadores:
		assert_float(l.vida / l.vida_cheia(cena.luta.gerais)).is_equal_approx(1.0, 0.001)
	assert_float(cena.luta.lutadores[0].vida).is_less(cena.luta.lutadores[1].vida)
	cena.luta.partida.empates_seguidos = 2
	cena.luta.partida.preparar_round(cena.luta)
	for l in cena.luta.lutadores:
		assert_float(l.vida / l.vida_cheia(cena.luta.gerais)).is_less(0.2)
	assert_float(Intensidade.da_luta(cena.luta)).is_equal(1.0)
