extends GdUnitTestSuite
## specs/002-parry, historia 4: quem ataca e sempre o bot medio.

const PARTIDAS := 20


func test_quanto_mais_dificil_mais_parry() -> void:
	var facil := _por_round("facil")
	var medio := _por_round("medio")
	var dificil := _por_round("dificil")
	print("DURACAO: parry por round: facil %.2f, medio %.2f, dificil %.2f" % [facil, medio, dificil])
	assert_float(medio).is_greater(facil)
	assert_float(dificil).is_greater_equal(medio * 2.0)
	assert_float(medio).is_between(0.2, 3.0)


func _por_round(nivel: String) -> float:
	var jogadas := LutasDeTeste.jogar(PARTIDAS, "boneco", "boneco", "medio", nivel)
	var aparou := LutasDeTeste.contar(jogadas, Evento.Tipo.DEFESA_PERFEITA, 1)
	return float(aparou) / LutasDeTeste.contar(jogadas, Evento.Tipo.ROUND_ACABOU)
