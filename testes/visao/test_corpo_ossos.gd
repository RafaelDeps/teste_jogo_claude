extends GdUnitTestSuite
## Corpo com esqueleto (003, fase 10): o lutador novo usa as mesmas poses dos outros, sem quebrar o corpo.

const E := Lutador.Estado
const LADOS: Array[String] = ["e", "d"]

var _boneco: LutadorVisao


func before_test() -> void:
	_boneco = auto_free(LutadorVisao.new())
	add_child(_boneco)
	_boneco.montar("apostador", Color.WHITE)


func test_o_apostador_tem_esqueleto_e_os_outros_seguem_como_eram() -> void:
	assert_object(_boneco.corpo).is_not_null()
	for nome: String in ["elementos", "tinta", "arsenal"]:
		var outro: LutadorVisao = auto_free(LutadorVisao.new())
		add_child(outro)
		outro.montar(nome, Color.WHITE)
		assert_object(outro.corpo).is_null()


func test_a_malha_cabe_no_orcamento_e_tem_textura() -> void:
	var malha := _boneco.corpo.malha.mesh
	assert_int(malha.get_faces().size() / 3).is_less(65000)
	assert_int(malha.get_surface_count()).is_equal(1)
	var material := _boneco.corpo.malha.material_override as ShaderMaterial
	assert_object(material.get_shader_parameter("cor")).is_not_null()
	assert_object(material.get_shader_parameter("relevo")).is_not_null()


func test_cada_pedaco_da_malha_segue_um_osso_perto_dele_e_do_mesmo_lado() -> void:
	var malha := _boneco.corpo.malha
	var dados := malha.mesh.surface_get_arrays(0)
	var pontos: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
	var ossos: PackedInt32Array = dados[Mesh.ARRAY_BONES]
	var pesos: PackedFloat32Array = dados[Mesh.ARRAY_WEIGHTS]
	var por_ponto := ossos.size() / pontos.size()
	var fora := {}
	for i in pontos.size():
		for k in por_ponto:
			if pesos[i * por_ponto + k] < 0.08:
				continue
			var nome := String(malha.skin.get_bind_name(ossos[i * por_ponto + k]))
			var longe := pontos[i].distance_to(_boneco.corpo.onde_nasce(nome)) > 0.62
			var trocado := (nome.ends_with("_e") and pontos[i].x > 0.09) or (nome.ends_with("_d") and pontos[i].x < -0.09)
			if longe or trocado:
				fora[nome] = fora.get(nome, 0) + 1
	assert_dict(fora).is_empty()


func test_parado_na_pose_do_modelo_nenhum_osso_sai_do_lugar() -> void:
	_boneco.corpo.repousar()
	for i in _boneco.corpo.esqueleto.get_bone_count():
		assert_bool(_boneco.corpo.esqueleto.get_bone_pose(i).is_equal_approx(_boneco.corpo.repouso(i))).is_true()


func test_em_toda_pose_o_corpo_fica_inteiro() -> void:
	for nome: String in _poses():
		_boneco.corpo.posar(_poses()[nome], true)
		for lado in LADOS:
			for par: Array in [["braco_", "ante_"], ["ante_", "mao_"], ["coxa_", "canela_"], ["canela_", "pe_"]]:
				var antes := _boneco.corpo.distancia_no_repouso(par[0] + lado, par[1] + lado)
				var agora := _junta(par[0] + lado).distance_to(_junta(par[1] + lado))
				assert_float(agora / antes).override_failure_message("%s: %s%s mede %.2f do normal" % [nome, par[0], lado, agora / antes]) \
					.is_between(0.95, CorpoOssos.ESTICA_MAXIMO + 0.01)


func test_em_toda_pose_de_pe_o_corpo_fica_acima_do_chao() -> void:
	for nome: String in _poses():
		_boneco.corpo.posar(_poses()[nome], false)
		for lado in LADOS:
			assert_float(_junta("pe_" + lado).y).override_failure_message("%s: pe %s" % [nome, lado]).is_greater(0.05)
			assert_float(_junta("mao_" + lado).y).override_failure_message("%s: mao %s" % [nome, lado]).is_greater(0.05)


func test_golpe_bate_onde_a_regra_diz() -> void:
	# A mao do soco chega perto do alcance que os outros lutadores tem.
	for caso: Array in [[&"leve_1", "mao_d"], [&"leve_2", "mao_e"], [&"corte", "mao_d"], [&"cartas", "mao_d"], [&"dado", "mao_d"]]:
		var pose: Dictionary = Poses.completa(Poses.GOLPES[caso[0]].acerto[0])
		_boneco.corpo.posar(pose, false)
		var pedido: Vector3 = pose[caso[1]]
		var frente := Vector2(_junta(caso[1]).x, _junta(caso[1]).z)
		assert_float(frente.length()).override_failure_message("%s chega a %.2f" % [caso[0], frente.length()]) \
			.is_greater(Vector2(pedido.x, pedido.z).length() * 0.7)


func test_joelho_dobra_para_a_frente_e_cotovelo_para_tras() -> void:
	_boneco.corpo.posar(Poses.DESCANSO.duplicate(), false)
	for lado in LADOS:
		var meio := _junta("coxa_" + lado).lerp(_junta("pe_" + lado), 0.5)
		assert_float(_junta("canela_" + lado).z).is_less(meio.z)
	_boneco.corpo.posar(Poses.completa(Poses.GUARDA), false)
	for lado in LADOS:
		var meio := _junta("braco_" + lado).lerp(_junta("mao_" + lado), 0.5)
		assert_float(_junta("ante_" + lado).y).is_less(meio.y)


func test_a_mao_fecha_no_soco_e_abre_no_roubo() -> void:
	var fechada := Poses.completa(Poses.GOLPES[&"leve_1"].acerto[0])
	var aberta := Poses.completa(Poses.GOLPES[&"roubo"].preparo)
	_boneco.corpo.posar(fechada, false)
	var punho := _junta("mao_d").distance_to(_junta("pontas_d"))
	var polegar := _boneco.corpo.junta("polegar_d").basis.orthonormalized() * _boneco.corpo.junta("mao_d").basis.orthonormalized().inverse()
	assert_float(polegar.get_rotation_quaternion().get_angle()).is_greater(0.5)
	_boneco.corpo.posar(aberta, false)
	assert_float(_junta("mao_d").distance_to(_junta("pontas_d"))).is_greater(punho + 0.005)


func test_o_casaco_balanca_mas_nunca_rasga_nem_entra_no_chao() -> void:
	var l := _lutador()
	for i in 240:
		# Anda, para, da um pulo e e jogado longe de uma vez.
		var x := sin(i * 0.08) * 4.0 + (9.0 if i > 180 else 0.0)
		l.velocidade = Vector3(cos(i * 0.08) * 6.0, 0, 0)
		_boneco.mostrar(l, Vector3(x, maxf(0.0, sin(i * 0.1)) * 2.0, 0), false, 1.0 / 60.0)
		for tira: Array in _boneco.corpo.tiras():
			for k in range(1, tira.size()):
				var falta: float = (tira[k] as Vector3).distance_to(tira[k - 1])
				assert_float(falta).is_between(0.02, 0.32)
				assert_float((tira[k] as Vector3).y).is_greater(0.0)


func test_a_perna_empurra_o_casaco_em_vez_de_atravessar() -> void:
	for nome: String in ["descanso", "leve_1 acerto 0", "corte acerto 0", "corte preparo", "guarda", "descendo"]:
		var pose: Dictionary = _poses()[nome]
		for i in 90:
			_boneco.corpo.posar(pose, false)
			_boneco.corpo.balancar(i / 60.0, 1.0 / 60.0)
		var meio := _junta("quadril")
		var tiras: Array = _boneco.corpo.tiras()
		for t in 7:
			if t == 3:
				continue  # A fenda das costas abre de proposito.
			for k: int in [1, 2]:
				# O pano no meio de duas tiras tambem cobre a coxa que esta na frente dele.
				for quanto: float in [0.0, 0.5]:
					var pano: Vector3 = (tiras[t][k] as Vector3).lerp(tiras[t + 1][k], quanto)
					var fora := ((tiras[t][0] as Vector3).lerp(tiras[t + 1][0], quanto) - meio) * Vector3(1, 0, 1)
					fora = fora.normalized()
					for lado in LADOS:
						var perto := Geometry3D.get_closest_point_to_segment(pano, _junta("coxa_" + lado), _junta("canela_" + lado))
						var d := pano - perto
						if (d - fora * d.dot(fora)).length() < 0.05:
							assert_float(d.dot(fora)).override_failure_message("%s: tira %d.%d meio %.1f, perna %s: %.2f" % [nome, t, k, quanto, lado, d.dot(fora)]).is_greater(0.07)


func test_o_casaco_igual_em_qualquer_taxa_de_quadros() -> void:
	var outro: LutadorVisao = auto_free(LutadorVisao.new())
	add_child(outro)
	outro.montar("apostador", Color.WHITE)
	var l := _lutador()
	for i in 60:
		_boneco.mostrar(l, Vector3.ZERO, false, 1.0 / 60.0)
	for i in 120:
		outro.mostrar(l, Vector3.ZERO, false, 1.0 / 120.0)
	assert_vector(_boneco.corpo.tiras()[0][3]).is_equal_approx(outro.corpo.tiras()[0][3], Vector3.ONE * 0.05)


func test_a_mao_diz_onde_os_efeitos_saem() -> void:
	var l := _lutador()
	for i in 30:
		_boneco.mostrar(l, Vector3(2, 0, 1), false, 1.0 / 60.0)
	for direita: bool in [true, false]:
		assert_float(_boneco.mao(direita).distance_to(Vector3(2, 1.3, 1))).is_less(0.9)
	assert_bool(_boneco.arma_na_mao(true).basis.is_finite()).is_true()


func _junta(nome: String) -> Vector3:
	return _boneco.corpo.junta(nome).origin


func _lutador() -> Lutador:
	LutaVisao.escolhidos = ["apostador", "elementos"] as Array[String]
	var cena: LutaVisao = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	cena.manual = true
	add_child(cena)
	var l := cena.luta.lutadores[0]
	l.estado = E.LIVRE
	return l


## Toda pose do jogo que este corpo pode fazer.
func _poses() -> Dictionary:
	var todas := { "descanso": Poses.DESCANSO.duplicate() }
	for golpe: StringName in Poses.GOLPES:
		todas["%s preparo" % golpe] = Poses.completa(Poses.GOLPES[golpe].preparo)
		for i in (Poses.GOLPES[golpe].acerto as Array).size():
			todas["%s acerto %d" % [golpe, i]] = Poses.completa(Poses.GOLPES[golpe].acerto[i])
	for solta: Array in [["dash", Poses.DASH], ["puxado", Poses.PUXADO], ["guarda", Poses.GUARDA], ["atordoado", Poses.ATORDOADO], ["exposto", Poses.EXPOSTO],
			["subindo", Poses.SUBINDO], ["descendo", Poses.DESCENDO], ["aparando", Poses.APARANDO], ["vitoria", Poses.VITORIA]]:
		todas[solta[0]] = Poses.completa(solta[1])
	for cena: StringName in [&"entrada", &"provocacao", &"vitoria"]:
		for t: float in [0.0, 0.5, 0.9, 1.4]:
			todas["%s %.1f" % [cena, t]] = Cenas.pose("apostador", cena, t)
	return todas
