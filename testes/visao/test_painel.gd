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
