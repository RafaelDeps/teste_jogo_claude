extends GdUnitTestSuite
## specs/002-parry, historia 1.

const A := Comando.Acao


func test_qualquer_aperto_dentro_da_janela_apara() -> void:
	# O leve acerta no 6o passo. Janela de teste: 6 passos.
	for antes in 6:
		var l := _apertar_antes(antes)
		assert_float(l.lutadores[1].vida).is_equal(1000.0)
		assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.EXPOSTO)


func test_aperto_cedo_demais_e_defesa_comum() -> void:
	var l := AjudaLuta.luta(1.6)
	AjudaLuta.passar(l, 1, null, _guarda())
	l.avancar(AjudaLuta.pedir(A.LEVE), _guarda())
	AjudaLuta.passar(l, 5, null, _guarda())
	assert_float(l.lutadores[1].vida).is_equal_approx(994.0, 0.01)


func test_parry_da_especial_e_carga_de_dash() -> void:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[1].cargas_dash = 0
	l.lutadores[1].recarga_dash = 40
	_golpe_aparado(l)
	assert_int(l.lutadores[1].cargas_dash).is_equal(1)
	assert_float(l.lutadores[1].especial).is_equal(10.0)


func test_ganhos_do_parry_respeitam_os_limites() -> void:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[1].especial = 95.0
	_golpe_aparado(l)
	assert_int(l.lutadores[1].cargas_dash).is_equal(2)
	assert_float(l.lutadores[1].especial).is_equal(100.0)


func test_segurar_durante_o_atordoamento_nao_da_parry() -> void:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[1].mudar(Lutador.Estado.ATORDOADO, 20)
	AjudaLuta.passar(l, 17, null, _guarda())
	l.avancar(AjudaLuta.pedir(A.LEVE), _guarda())
	AjudaLuta.passar(l, 5, null, _guarda())
	assert_int(l.lutadores[0].estado).is_not_equal(Lutador.Estado.EXPOSTO)
	assert_float(l.lutadores[1].vida).is_equal_approx(994.0, 0.01)


func test_depois_de_um_parry_o_proximo_nao_precisa_esperar() -> void:
	var l := AjudaLuta.luta(1.6)
	_golpe_aparado(l)
	AjudaLuta.passar(l, 2)
	l.lutadores[0].mudar(Lutador.Estado.LIVRE)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 2)
	AjudaLuta.passar(l, 3, null, _guarda())
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.EXPOSTO)


func test_apara_no_ar() -> void:
	var l := _no_ar()
	AjudaLuta.passar(l, 3, null, _guarda())
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.EXPOSTO)
	assert_bool(l.lutadores[1].no_ar()).is_true()


func test_no_ar_nao_existe_defesa_comum() -> void:
	var l := AjudaLuta.luta()
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 6, _guarda())
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.DEFENDENDO)
	AjudaLuta.passar(l, 1, _guarda())
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.LIVRE)
	AjudaLuta.passar(l, 8, _guarda())
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.LIVRE)


func test_parry_no_ar_mantem_o_embalo() -> void:
	var l := AjudaLuta.luta()
	l.avancar(AjudaLuta.pedir(A.PULO, Vector2(1, 0)), AjudaLuta.pedir())
	AjudaLuta.passar(l, 12, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	var embalo := l.lutadores[0].velocidade.x
	AjudaLuta.passar(l, 1, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0), true))
	assert_float(l.lutadores[0].velocidade.x).is_equal_approx(embalo, 0.01)


func test_golpe_que_nao_da_para_aparar_so_e_defendido() -> void:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[0].dados.leves[0].aparavel = false
	_golpe_aparado(l)
	assert_int(l.lutadores[0].estado).is_not_equal(Lutador.Estado.EXPOSTO)
	assert_float(l.lutadores[1].vida).is_equal_approx(994.0, 0.01)


func test_golpe_que_nao_da_para_aparar_acerta_em_cheio_no_ar() -> void:
	var l := _no_ar()
	l.lutadores[0].golpe_atual.aparavel = false
	AjudaLuta.passar(l, 3, null, _guarda())
	assert_float(l.lutadores[1].vida).is_equal(970.0)


func test_segurar_depois_do_parry_renova_a_janela() -> void:
	var l := AjudaLuta.luta(1.6)
	_golpe_aparado(l)
	AjudaLuta.passar(l, 1, null, _guarda())
	assert_int(l.lutadores[1].janela_parry).is_greater_equal(l.gerais.defesa_perfeita - 1)


func test_parry_congela_a_luta() -> void:
	var l := AjudaLuta.luta(1.6)
	l.gerais.parry_pausa = 10
	_golpe_aparado(l)
	assert_int(l.pausa).is_equal(10)


func _guarda() -> Comando:
	return AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)


## Leve de quem ataca, com a defesa apertada `antes` passos antes do acerto.
func _apertar_antes(antes: int) -> Luta:
	var l := AjudaLuta.luta(1.6)
	l.avancar(AjudaLuta.pedir(A.LEVE), _guarda() if antes == 5 else AjudaLuta.pedir())
	for passo in range(2, 7):
		l.avancar(AjudaLuta.pedir(), _guarda() if 6 - passo <= antes else AjudaLuta.pedir())
	return l


func _golpe_aparado(l: Luta) -> void:
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 2)
	AjudaLuta.passar(l, 3, null, _guarda())


## Defensor a um palmo do chao e um leve a 3 passos de acertar.
func _no_ar() -> Luta:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[1].posicao.y = 0.6
	l.lutadores[1].velocidade.y = 1.0
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 2)
	return l
