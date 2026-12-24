extends GdUnitTestSuite
## A seta do inimigo longe so aparece quando ha onde desenhar.


func _marcar(onde: Vector3, inclina: float) -> Painel:
	var camera: Camera3D = auto_free(Camera3D.new())
	add_child(camera)
	camera.rotation.x = inclina
	var painel: Painel = auto_free(Painel.new())
	painel.marcar_inimigo(camera, onde, 9.0)
	return painel


func test_inimigo_longe_a_frente_ganha_seta() -> void:
	assert_bool(_marcar(Vector3(0, -1, -9), 0.0)._longe).is_true()


func test_cabeca_atras_da_camera_nao_ganha_seta_mesmo_com_os_pes_na_frente() -> void:
	# Camera olhando para baixo: os pes passam na frente dela e a cabeca fica atras.
	assert_bool(_marcar(Vector3(0, -1.5, 0), -PI / 2)._longe).is_false()


func test_cabeca_quase_no_plano_da_camera_nao_vira_posicao_absurda() -> void:
	assert_bool(_marcar(Vector3(3, -2.3001, 0), -PI / 2)._longe).is_false()


func test_poder_guardado_fica_aceso_enquanto_sobrar_um() -> void:
	var l := AjudaLuta.luta_com("apostador")
	var eu := l.lutadores[0]
	for sobra: int in [3, 2, 1, 0]:
		eu.guardados[0] = sobra
		eu.recargas[0] = 0 if sobra == 3 else 200
		assert_bool(Painel.tem_poder(eu, 0)).is_equal(sobra > 0)
	eu.recargas[1] = 10
	assert_bool(Painel.tem_poder(eu, 1)).is_false()
	eu.recargas[1] = 0
	assert_bool(Painel.tem_poder(eu, 1)).is_true()


## Quantas vezes cada pedaco do painel foi desenhado nestes quadros.
func _desenhos(painel: Painel, quadros: int) -> Dictionary:
	var conta := {}
	for nome: String in painel.pedacos():
		conta[nome] = 0
		painel.pedacos()[nome].draw.connect(func() -> void: conta[nome] += 1)
	for i in quadros:
		await get_tree().process_frame
	return conta


func test_o_painel_so_desenha_de_novo_o_que_mudou() -> void:
	var painel: Painel = auto_free(Painel.new())
	add_child(painel)
	painel.size = Vector2(1920, 1080)
	painel.luta = AjudaLuta.luta_com("elementos")
	painel.luta.avancar(Comando.new(), Comando.new())
	await get_tree().process_frame
	await get_tree().process_frame
	var parado: Dictionary = await _desenhos(painel, 5)
	for nome: String in parado:
		assert_int(parado[nome]).override_failure_message("%s foi desenhado %d vezes sem mudar" % [nome, parado[nome]]).is_equal(5 if nome == "solto" else 0)
	painel.luta.lutadores[0].recargas[1] = 90
	var usou: Dictionary = await _desenhos(painel, 3)
	assert_int(usou["poder 1"]).is_greater(0)
	assert_int(usou["poder 0"]).is_equal(0)
	assert_int(usou["vida 0"]).is_equal(0)
	painel.luta.lutadores[0].vida *= 0.5
	var apanhou: Dictionary = await _desenhos(painel, 3)
	assert_int(apanhou["vida 0"]).is_greater(0)
	assert_int(apanhou["relogio"]).is_equal(0)
