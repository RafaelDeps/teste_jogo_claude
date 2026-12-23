extends GdUnitTestSuite
## Kit do Tinta (T077).

const A := Comando.Acao
const E := Lutador.Estado


func test_tinta_fresca_acelera_o_dono_e_freia_o_inimigo() -> void:
	var l := AjudaLuta.luta_com("tinta", 10.0)
	for q in l.lutadores:
		_poca(l, q.posicao, 2.4)
	var lado := AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0))
	AjudaLuta.passar(l, 8, lado, lado)
	assert_float(l.lutadores[0].velocidade.x).is_equal_approx(8.0 * 1.25, 0.01)
	assert_float(l.lutadores[1].velocidade.x).is_equal_approx(8.0 * 0.7, 0.01)


func test_no_ar_a_tinta_nao_muda_nada() -> void:
	var l := AjudaLuta.luta_com("tinta", 10.0)
	_poca(l, l.lutadores[1].posicao, 2.4)
	var lado := AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0))
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PULO, Vector2(1, 0)))
	AjudaLuta.passar(l, 14, null, lado)
	assert_float(l.lutadores[1].velocidade.x).is_equal_approx(8.0, 0.01)


func test_rajada_acerta_5_jatos_conta_um_acerto_e_pinta() -> void:
	var l := AjudaLuta.luta_com("tinta", 3.0)
	var rajada := l.lutadores[0].dados.poderes[0]
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	var maior := 0
	for i in 70:
		AjudaLuta.passar(l, 1)
		maior = maxi(maior, l.lutadores[1].acertos_recebidos)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - rajada.dano, 0.01)
	assert_int(maior).is_equal(1)
	assert_int(_pocas(l)).is_equal(5)


func test_rajada_no_vazio_tambem_pinta() -> void:
	var l := AjudaLuta.luta_com("tinta", 11.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 80)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(_pocas(l)).is_equal(5)


func test_lata_explode_depois_de_um_tempo_e_deixa_poca_grande() -> void:
	var l := AjudaLuta.luta_com("tinta", 5.0)
	var lata := l.lutadores[0].dados.poderes[1]
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, lata.preparo + 40)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	AjudaLuta.passar(l, 16)
	assert_float(l.lutadores[1].vida).is_equal(1000.0 - lata.dano)
	assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)
	assert_int(_pocas(l)).is_equal(1)
	assert_float(l.efeitos[0].raio).is_equal(lata.efeito_raio)


func test_da_para_sair_de_perto_da_lata() -> void:
	var l := AjudaLuta.luta_com("tinta", 5.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 80, null, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_mergulho_sem_poca_nao_sai_nem_gasta() -> void:
	var l := AjudaLuta.luta_com("tinta", 8.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)
	assert_int(l.lutadores[0].recargas[2]).is_equal(0)


func test_mergulho_some_e_ataca_pela_poca_mais_perto_do_inimigo() -> void:
	var l := AjudaLuta.luta_com("tinta", 10.0)
	var golpe := l.lutadores[0].dados.poderes[2]
	_poca(l, Vector3(0, 0, 4), 1.0)
	_poca(l, Vector3(0.5, 0, -4.6), 1.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, golpe.preparo + 1)
	assert_int(l.lutadores[0].estado).is_equal(E.MERGULHADO)
	assert_bool(l.lutadores[0].vulneravel(l.gerais)).is_false()
	AjudaLuta.passar(l, 24)
	assert_float(l.lutadores[0].posicao.distance_to(Vector3(0.5, 0, -4.6))).is_less(1.1)
	assert_float(l.lutadores[1].vida).is_equal(1000.0 - golpe.dano)
	AjudaLuta.passar(l, 40)
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)


func test_mergulho_avisa_onde_vai_sair() -> void:
	var l := AjudaLuta.luta_com("tinta", 10.0)
	_poca(l, Vector3(0, 0, -4.6), 1.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	var avisou := -1
	var saiu := -1
	for i in 60:
		AjudaLuta.passar(l, 1)
		for e in l.eventos:
			if e.nome == &"borbulha":
				avisou = i
		if saiu < 0 and avisou >= 0 and l.lutadores[0].estado == E.ATACANDO:
			saiu = i
	assert_int(saiu - avisou).is_equal(12)


func test_explosao_acerta_quem_esta_na_tinta_mesmo_longe() -> void:
	var l := _especial(10.0)
	_poca(l, l.lutadores[1].posicao, 2.5)
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - 320.0, 0.01)
	assert_int(_pocas(l)).is_equal(0)


func test_explosao_cresce_com_a_tinta_sob_o_inimigo() -> void:
	var l := _especial(2.0)
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - 180.0, 0.01)


func test_explosao_nao_pega_quem_esta_longe_e_fora_da_tinta() -> void:
	var l := _especial(10.0)
	_poca(l, Vector3(6, 0, 0), 1.0)
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func _especial(distancia: float) -> Luta:
	var l := AjudaLuta.luta_com("tinta", distancia)
	l.lutadores[0].especial = 100.0
	return l


func _poca(l: Luta, onde: Vector3, raio: float) -> void:
	Efeitos.pintar(l, 0, l.lutadores[0].dados.poderes[1], onde, raio)


func _pocas(l: Luta) -> int:
	return l.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.POCA).size()
