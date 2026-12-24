extends GdUnitTestSuite
## Quem cada lutador mira: travado, solto ou deixando a luta escolher (004).

const A := Comando.Acao


func test_sem_dizer_nada_mira_o_mais_perto_e_fica_nele() -> void:
	var l := AjudaLuta.luta_de([0, 1, 2])
	l.lutadores[0].posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3(5, 0, 0)
	l.lutadores[2].posicao = Vector3(-3, 0, 0)
	# Mirar em si mesmo nao vale: ele tem de escolher de novo.
	l.lutadores[0].alvo = 0
	AjudaLuta.passar_todos(l, 1)
	assert_int(l.lutadores[0].alvo).is_equal(2)
	l.lutadores[1].posicao = Vector3(2.5, 0, 0)
	AjudaLuta.passar_todos(l, 1)
	assert_int(l.lutadores[0].alvo).is_equal(2)


func test_troca_quando_o_alvo_cai() -> void:
	var l := AjudaLuta.luta_de([0, 1, 2])
	AjudaLuta.passar_todos(l, 1)
	var antes := l.lutadores[0].alvo
	l.lutadores[antes].vida = 0.0
	AjudaLuta.passar_todos(l, 2)
	assert_int(l.lutadores[0].alvo).is_equal(3 - antes)


func test_travado_segue_quem_foi_pedido_mesmo_longe() -> void:
	var l := AjudaLuta.luta_de([0, 1, 2])
	l.lutadores[0].posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3(9, 0, 0)
	l.lutadores[2].posicao = Vector3(-2, 0, 0)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1) })
	assert_object(l.inimigo_de(l.lutadores[0])).is_same(l.lutadores[1])
	assert_vector(l.lutadores[0].direcao).is_equal_approx(Vector3(1, 0, 0), Vector3.ONE * 0.01)


func test_trava_em_aliado_ou_caido_vira_o_inimigo_mais_perto() -> void:
	var l := AjudaLuta.luta_de([0, 0, 1])
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1) })
	assert_int(l.lutadores[0].alvo).is_equal(2)


func test_solto_olha_para_onde_anda() -> void:
	var l := AjudaLuta.luta()
	var c := AjudaLuta.solto(Vector3(0, 0, -1))
	c.mover = Vector2(1, 0)
	AjudaLuta.passar(l, 3, c)
	assert_vector(l.lutadores[0].direcao).is_equal_approx(Vector3(1, 0, 0), Vector3.ONE * 0.01)


func test_solto_e_parado_nao_vira_para_o_inimigo() -> void:
	var l := AjudaLuta.luta()
	l.lutadores[0].direcao = Vector3(1, 0, 0)
	AjudaLuta.passar(l, 10, AjudaLuta.solto(Vector3(0, 0, -1)))
	assert_vector(l.lutadores[0].direcao).is_equal_approx(Vector3(1, 0, 0), Vector3.ONE * 0.01)


func test_solto_o_poder_vai_para_onde_a_camera_olha() -> void:
	for kit: Array in [["elementos", 0], ["tinta", 0], ["apostador", 1], ["apostador", 2]]:
		var l := AjudaLuta.luta_com(kit[0], 6.0)
		var olhar := Vector3(1, 0.3, 0).normalized()
		var c := AjudaLuta.solto(olhar)
		c.apertar((A.PODER_1 + kit[1]) as A)
		l.avancar(c, Comando.new())
		AjudaLuta.ate(l, 40, func() -> bool: return not l.efeitos.is_empty(), AjudaLuta.solto(olhar))
		assert_bool(l.efeitos.is_empty()).is_false()
		var meio := Vector3.ZERO
		for e in l.efeitos:
			meio += e.velocidade.normalized()
		assert_float(meio.normalized().dot(olhar)).override_failure_message("%s foi para %s" % [kit, meio]).is_greater(0.98)
		assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_solto_o_golpe_ainda_acha_quem_esta_colado_na_frente() -> void:
	var l := AjudaLuta.luta(1.6)
	var c := AjudaLuta.solto(Vector3(0.6, 0, -1).normalized())
	c.apertar(A.LEVE)
	l.avancar(c, Comando.new())
	AjudaLuta.passar(l, 12, AjudaLuta.solto(c.olhar))
	assert_float(l.lutadores[1].vida).is_less(1000.0)


func test_solto_o_golpe_nao_vira_para_quem_esta_atras() -> void:
	var l := AjudaLuta.luta(1.6)
	var c := AjudaLuta.solto(Vector3(0, 0, 1))
	c.apertar(A.LEVE)
	l.avancar(c, Comando.new())
	AjudaLuta.passar(l, 12, AjudaLuta.solto(c.olhar))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_solto_a_pedra_sai_onde_a_camera_aponta_no_chao() -> void:
	var l := AjudaLuta.luta_com("elementos", 6.0)
	l.lutadores[0].posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3(0, 0, 9)
	var c := AjudaLuta.solto(Vector3(1, -0.4, 0).normalized())
	c.apertar(A.PODER_3)
	l.avancar(c, Comando.new())
	var pedra := l.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.PEDRA)[0] as Efeito
	assert_float(pedra.posicao.x).is_between(2.0, 6.0)
	assert_float(absf(pedra.posicao.z)).is_less(0.2)


func test_sem_inimigo_de_pe_nada_quebra() -> void:
	var l := AjudaLuta.luta_de([0, 1, 2])
	for i in [1, 2]:
		l.lutadores[i].vida = 0.0
	AjudaLuta.passar_todos(l, 5, { 0: AjudaLuta.solto(Vector3(1, 0, 0)) })
	assert_object(l.inimigo_de(l.lutadores[0])).is_not_null()
