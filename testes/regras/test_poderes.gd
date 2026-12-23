extends GdUnitTestSuite
## Regras que valem para qualquer poder (T058).

const A := Comando.Acao


func test_poder_sai_avisa_e_entra_em_recarga() -> void:
	var l := AjudaLuta.luta_com("elementos")
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.PODER_SAIU)).is_true()
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.ATACANDO)
	assert_int(l.lutadores[0].recargas[0]).is_equal(_p(l, 0).recarga)
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[0].recargas[0]).is_equal(_p(l, 0).recarga - 1)


func test_poder_em_recarga_e_negado_sem_gastar_nada() -> void:
	var l := AjudaLuta.luta_com("elementos")
	l.lutadores[0].recargas[0] = 100
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.LIVRE)
	var negou := false
	for i in 10:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
		negou = negou or AjudaLuta.teve(l, Evento.Tipo.PODER_NEGADO)
	assert_bool(negou).is_true()
	assert_int(l.lutadores[0].recargas[0]).is_equal(89)


func test_recargas_sao_independentes() -> void:
	var l := AjudaLuta.luta_com("elementos", 9.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(l.lutadores[0].recargas[1]).is_equal(0)
	assert_int(l.lutadores[0].recargas[2]).is_equal(0)


func test_golpe_que_acertou_cancela_em_poder() -> void:
	var l := AjudaLuta.luta_com("elementos", 1.6)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.ate(l, 20, func() -> bool: return l.lutadores[0].conectou)
	AjudaLuta.passar(l, 3)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	assert_that(l.lutadores[0].golpe_atual).is_equal(_p(l, 2))


func test_golpe_no_vazio_nao_cancela_em_poder() -> void:
	var l := AjudaLuta.luta_com("elementos", 9.0)
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 4)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_that(l.lutadores[0].golpe_atual.nome).is_equal(&"pesado")


func test_lutador_de_treino_ignora_poder_e_especial() -> void:
	var l := AjudaLuta.luta()
	l.lutadores[0].especial = 100.0
	for acao: int in [A.PODER_1, A.PODER_2, A.PODER_3, A.ESPECIAL]:
		l.avancar(AjudaLuta.pedir(acao), AjudaLuta.pedir())
		AjudaLuta.passar(l, 10)
		assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.LIVRE)
	assert_float(l.lutadores[0].especial).is_equal(100.0)


func test_tomar_golpe_no_preparo_corta_o_poder() -> void:
	var l := AjudaLuta.luta_com("elementos", 1.6)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 30)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_novo_round_limpa_efeitos_recargas_e_queimadura() -> void:
	var l := AjudaLuta.luta_com("elementos")
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	l.lutadores[0].vida = 0.0
	AjudaLuta.passar(l, 14)
	assert_int(l.efeitos.size()).is_equal(0)
	assert_int(l.lutadores[0].recargas[0]).is_equal(0)
	assert_int(l.lutadores[1].queima_vezes).is_equal(0)


func _p(l: Luta, i: int) -> DadosPoder:
	return l.lutadores[0].dados.poderes[i]
