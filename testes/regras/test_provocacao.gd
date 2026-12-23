extends GdUnitTestSuite
## Provocar rende especial para quem termina; quem apanha no meio nao ganha nada (US5, cenario 2).

const A := Comando.Acao
const E := Lutador.Estado


func test_completar_da_especial_e_avisa() -> void:
	var l := AjudaLuta.luta(8.0)
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PROVOCAR), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(E.PROVOCANDO)
	AjudaLuta.passar(l, l.gerais.provocar_passos - 1)
	assert_float(eu.especial).is_equal(0.0)
	AjudaLuta.passar(l, 1)
	assert_int(eu.estado).is_equal(E.LIVRE)
	assert_float(eu.especial).is_equal(l.gerais.provocar_especial)
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.PROVOCOU)).is_true()


func test_apanhar_no_meio_perde_tudo() -> void:
	var l := AjudaLuta.luta(1.5)
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PROVOCAR), AjudaLuta.pedir(A.LEVE))
	var falhou := false
	for i in 20:
		AjudaLuta.passar(l, 1)
		falhou = falhou or AjudaLuta.teve(l, Evento.Tipo.PROVOCACAO_FALHOU)
	assert_bool(falhou).is_true()
	# So o pouco que todo golpe recebido rende.
	assert_float(eu.especial).is_equal_approx(30.0 * Especial.POR_DANO_RECEBIDO, 0.01)


func test_fica_parado_e_nao_faz_mais_nada() -> void:
	var l := AjudaLuta.luta(8.0)
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PROVOCAR), AjudaLuta.pedir())
	var de := eu.posicao
	for i in 30:
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(E.PROVOCANDO)
	assert_vector(eu.posicao).is_equal_approx(de, Vector3.ONE * 0.01)


func test_nao_provoca_no_ar_nem_no_meio_de_golpe() -> void:
	var l := AjudaLuta.luta(8.0)
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 4)
	l.avancar(AjudaLuta.pedir(A.PROVOCAR), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(E.LIVRE)
	var m := AjudaLuta.luta(8.0)
	m.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	m.avancar(AjudaLuta.pedir(A.PROVOCAR), AjudaLuta.pedir())
	assert_int(m.lutadores[0].estado).is_equal(E.ATACANDO)


func test_fim_do_round_no_meio_nao_da_nada() -> void:
	var l := AjudaLuta.luta(8.0)
	l.avancar(AjudaLuta.pedir(A.PROVOCAR), AjudaLuta.pedir())
	AjudaLuta.passar(l, 5)
	l.lutadores[1].vida = 0.0
	AjudaLuta.passar(l, l.gerais.passos_fim_round + 2)
	assert_float(l.lutadores[0].especial).is_equal(0.0)
