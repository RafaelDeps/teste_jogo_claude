extends GdUnitTestSuite
## O bot provoca de vez em quando, com o inimigo longe, e quase sempre termina.


func test_provoca_as_vezes_e_quase_sempre_completa() -> void:
	var completas := 0
	var falhas := 0
	var rounds := 0
	for p: Array in LutasDeTeste.jogar(8, "tinta", "arsenal", "medio", "medio"):
		for e: Evento in p[1]:
			completas += 1 if e.tipo == Evento.Tipo.PROVOCOU else 0
			falhas += 1 if e.tipo == Evento.Tipo.PROVOCACAO_FALHOU else 0
			rounds += 1 if e.tipo == Evento.Tipo.ROUND_ACABOU else 0
	print("DURACAO: provocacoes em %d rounds: %d completas, %d perdidas" % [rounds, completas, falhas])
	assert_int(completas).is_between(rounds / 4, rounds * 2)
	assert_int(falhas).is_less(completas)
