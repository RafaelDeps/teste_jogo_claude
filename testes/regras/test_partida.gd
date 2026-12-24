extends GdUnitTestSuite

const F := Partida.Fase


func test_abertura_segura_os_comandos_e_depois_comeca() -> void:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	c.gerais.passos_abertura = 5
	c.lutadores = [AjudaLuta.lutador(), AjudaLuta.lutador()]
	var l := Luta.new(c, 1)
	assert_int(l.partida.fase).is_equal(F.ABERTURA)
	l.avancar(AjudaLuta.pedir(Comando.Acao.PULO), AjudaLuta.pedir())
	assert_bool(l.lutadores[0].no_ar()).is_false()
	var comecou := false
	for i in 5:
		AjudaLuta.passar(l, 1)
		comecou = comecou or AjudaLuta.teve(l, Evento.Tipo.ROUND_COMECOU)
	assert_bool(comecou).is_true()
	assert_int(l.partida.fase).is_equal(F.LUTANDO)


func test_relogio_anda_um_por_passo() -> void:
	var l := AjudaLuta.luta()
	AjudaLuta.passar(l, 10)
	assert_int(l.partida.relogio).is_equal(5390)


func test_vida_zero_da_o_round_e_o_proximo_comeca_limpo() -> void:
	var l := AjudaLuta.luta()
	_nocautear(l, 1)
	assert_int(l.partida.fase).is_equal(F.FIM_DE_ROUND)
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.DERROTADO)
	assert_array(Array(l.partida.vitorias)).is_equal([1, 0])
	AjudaLuta.passar(l, 11)
	assert_int(l.partida.fase).is_equal(F.LUTANDO)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.lutadores[1].estado).is_equal(Lutador.Estado.LIVRE)
	assert_float(l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao)).is_equal_approx(6.0, 0.01)


func test_o_dado_pedido_num_round_nao_sai_no_seguinte() -> void:
	var l := AjudaLuta.luta()
	l.lutadores[0].dado_guardado = Comando.Acao.PODER_1
	l.lutadores[0].passos_dado = 5
	l.partida.preparar_round(l)
	assert_int(l.lutadores[0].dado_guardado).is_equal(Comando.Acao.NENHUMA)
	assert_int(l.lutadores[0].passos_dado).is_equal(0)


## O veneno derrubou o outro enquanto ele estava debaixo da tinta: quem ganhou tem que aparecer.
func test_quem_ganha_mergulhado_volta_a_aparecer() -> void:
	var l := AjudaLuta.luta()
	l.lutadores[0].mudar(Lutador.Estado.MERGULHADO)
	_nocautear(l, 1)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.LIVRE)


func test_quem_faz_2_rounds_vence_a_partida() -> void:
	var l := AjudaLuta.luta()
	_nocautear(l, 1)
	AjudaLuta.passar(l, 11)
	_nocautear(l, 0)
	AjudaLuta.passar(l, 11)
	_nocautear(l, 1)
	assert_int(l.partida.fase).is_equal(F.FIM_DE_PARTIDA)
	assert_int(l.partida.vencedor).is_equal(0)
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.PARTIDA_ACABOU)).is_true()
	AjudaLuta.passar(l, 200)
	assert_int(l.partida.fase).is_equal(F.FIM_DE_PARTIDA)


func test_tempo_esgotado_da_a_quem_tem_mais_vida() -> void:
	var l := AjudaLuta.luta()
	l.lutadores[0].vida = 400.0
	l.partida.relogio = 1
	AjudaLuta.passar(l, 1)
	assert_array(Array(l.partida.vitorias)).is_equal([0, 1])


func test_empate_nao_pontua_e_refaz_o_round() -> void:
	var l := AjudaLuta.luta()
	_empatar(l)
	assert_int(l.partida.fase).is_equal(F.FIM_DE_ROUND)
	assert_array(Array(l.partida.vitorias)).is_equal([0, 0])
	AjudaLuta.passar(l, 11)
	assert_int(l.partida.fase).is_equal(F.LUTANDO)
	assert_float(l.lutadores[0].vida).is_equal(1000.0)


func test_dois_empates_seguidos_comecam_com_pouca_vida() -> void:
	var l := AjudaLuta.luta()
	_empatar(l)
	AjudaLuta.passar(l, 11)
	_empatar(l)
	AjudaLuta.passar(l, 11)
	assert_float(l.lutadores[0].vida).is_equal(200.0)
	assert_float(l.lutadores[1].vida).is_equal(200.0)
	_nocautear(l, 0)
	AjudaLuta.passar(l, 11)
	assert_float(l.lutadores[0].vida).is_equal(1000.0)


func test_revanche_e_uma_luta_nova_e_limpa_com_a_mesma_configuracao() -> void:
	var l := AjudaLuta.luta()
	_nocautear(l, 1)
	var outra := Luta.new(l.config, 2)
	assert_array(Array(outra.partida.vitorias)).is_equal([0, 0])
	assert_float(outra.lutadores[1].vida).is_equal(1000.0)


func _nocautear(l: Luta, quem: int) -> void:
	l.lutadores[quem].vida = 0.0
	AjudaLuta.passar(l, 1)


func _empatar(l: Luta) -> void:
	l.lutadores[0].vida = 0.0
	l.lutadores[1].vida = 0.0
	AjudaLuta.passar(l, 1)
