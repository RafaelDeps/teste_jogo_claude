extends GdUnitTestSuite
## Kit do Elementos e dano continuo (T062, FR-026).

const A := Comando.Acao


func test_o_nome_dele_e_elementalista() -> void:
	assert_str(AjudaLuta.luta_com("elementos").lutadores[0].dados.nome).is_equal("Elementalista")


func test_ar_da_um_terceiro_pulo() -> void:
	var l := AjudaLuta.luta_com("elementos")
	for i in 3:
		l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
		assert_bool(AjudaLuta.teve(l, Evento.Tipo.PULO)).is_true()
		AjudaLuta.passar(l, 8)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.PULO)).is_false()


func test_fogo_fere_e_queima_aos_poucos_sem_prender() -> void:
	var l := AjudaLuta.luta_com("elementos", 5.0)
	var fogo := l.lutadores[0].dados.poderes[0]
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	var levou := AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_int(levou).is_greater_equal(fogo.preparo)
	assert_float(l.lutadores[1].vida).is_equal(1000.0 - fogo.dano)
	AjudaLuta.passar(l, 40)
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.LIVRE)
	AjudaLuta.passar(l, 140)
	assert_float(l.lutadores[1].vida).is_equal(1000.0 - fogo.dano - fogo.queima_dano * fogo.queima_vezes)


func test_fogo_nao_passa_do_alcance() -> void:
	var l := AjudaLuta.luta_com("elementos", 11.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 80)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.efeitos.size()).is_equal(0)


func test_fogo_defendido_nao_queima() -> void:
	var l := AjudaLuta.luta_com("elementos", 5.0)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	l.avancar(AjudaLuta.pedir(A.PODER_1), guarda)
	AjudaLuta.passar(l, 80, null, guarda)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - l.lutadores[0].dados.poderes[0].dano * l.gerais.defesa_passa_poder, 0.01)


func test_queimadura_pode_vencer_o_round_e_enche_o_especial() -> void:
	var l := AjudaLuta.luta_com("elementos", 5.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)
	var antes := l.lutadores[0].especial
	l.lutadores[1].vida = 5.0
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[0].especial).is_greater(antes)
	assert_int(l.partida.vitorias[0]).is_equal(1)


func test_agua_puxa_para_perto() -> void:
	var l := AjudaLuta.luta_com("elementos", 8.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 34)
	assert_float(l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao)).is_between(1.0, 2.0)
	assert_float(l.lutadores[1].vida).is_equal(1000.0 - l.lutadores[0].dados.poderes[1].dano)


func test_agua_erra_quem_da_dash_de_lado_na_hora() -> void:
	var l := AjudaLuta.luta_com("elementos", 8.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 9)
	AjudaLuta.passar(l, 30, null, AjudaLuta.pedir(A.DASH, Vector2(1, 0)))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_terra_avisa_e_joga_para_o_alto() -> void:
	var l := AjudaLuta.luta_com("elementos", 7.0)
	var terra := l.lutadores[0].dados.poderes[2]
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	assert_int(l.efeitos.size()).is_equal(1)
	assert_vector(l.efeitos[0].posicao).is_equal_approx(l.lutadores[1].posicao, Vector3.ONE * 0.01)
	AjudaLuta.passar(l, terra.preparo - 1)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	AjudaLuta.passar(l, 12)
	assert_float(l.lutadores[1].vida).is_equal(1000.0 - terra.dano)
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.ARREMESSADO)
	assert_float(l.lutadores[1].posicao.y).is_greater(0.5)


func test_terra_erra_quem_saiu_do_aviso() -> void:
	var l := AjudaLuta.luta_com("elementos", 7.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40, null, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.efeitos.size()).is_equal(0)


func test_terra_some_se_quem_usou_for_atingido() -> void:
	var l := AjudaLuta.luta_com("elementos", 1.6)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 30)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.efeitos.size()).is_equal(0)
