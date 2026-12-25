extends GdUnitTestSuite
## O bot provoca de vez em quando, com o inimigo longe, e quase sempre termina.


func test_provoca_as_vezes_e_quase_sempre_completa() -> void:
	var contas := EmPartes.rodar("res://testes/bot/test_bot_provocacao.gd", [[1], [9], [17]])
	assert_array(contas).not_contains([null])
	if null in contas:
		return
	var completas := 0
	var falhas := 0
	var rounds := 0
	for c: Array in contas:
		completas += int(c[0])
		falhas += int(c[1])
		rounds += int(c[2])
	print("DURACAO: provocacoes em %d rounds: %d completas, %d perdidas" % [rounds, completas, falhas])
	assert_int(completas).is_between(rounds / 4, rounds * 2)
	assert_int(falhas).is_less(completas)


## Oito partidas a partir da semente dada: provocacoes completas, perdidas e rounds.
static func parte(args: PackedStringArray) -> Array:
	var partidas := LutasDeTeste.jogar(8, "tinta", "arsenal", "medio", "medio", int(args[0]))
	return [LutasDeTeste.contar(partidas, Evento.Tipo.PROVOCOU), LutasDeTeste.contar(partidas, Evento.Tipo.PROVOCACAO_FALHOU),
			LutasDeTeste.contar(partidas, Evento.Tipo.ROUND_ACABOU)]
