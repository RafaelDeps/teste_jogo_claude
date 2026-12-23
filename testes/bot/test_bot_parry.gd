extends GdUnitTestSuite
## specs/002-parry, historia 4: quem ataca e sempre o bot medio.

const PARTIDAS := 20


func test_quanto_mais_dificil_mais_parry() -> void:
	var contas := EmPartes.rodar("res://testes/bot/test_bot_parry.gd", [["facil"], ["medio"], ["dificil"]])
	assert_array(contas).not_contains([null])
	if null in contas:
		return
	var facil: float = contas[0]
	var medio: float = contas[1]
	var dificil: float = contas[2]
	print("DURACAO: parry por round: facil %.2f, medio %.2f, dificil %.2f" % [facil, medio, dificil])
	assert_float(medio).is_greater(facil)
	assert_float(dificil).is_greater_equal(medio * 2.0)
	assert_float(medio).is_between(0.2, 3.0)


static func parte(args: PackedStringArray) -> float:
	var jogadas := LutasDeTeste.jogar(PARTIDAS, "boneco", "boneco", "medio", args[0])
	var aparou := LutasDeTeste.contar(jogadas, Evento.Tipo.DEFESA_PERFEITA, 1)
	return float(aparou) / LutasDeTeste.contar(jogadas, Evento.Tipo.ROUND_ACABOU)
