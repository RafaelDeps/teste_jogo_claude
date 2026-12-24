extends GdUnitTestSuite
## O azul no corpo e so do parry, e acende exatamente enquanto ele vale (010, historia 2).

const E := Lutador.Estado
const A := Comando.Acao
const QUADRO := 1.0 / 60.0


func test_azul_acende_junto_com_o_parry_e_apaga_junto() -> void:
	for nome: String in Escolha.LUTADORES:
		var l := AjudaLuta.luta_com(nome)
		var boneco := _boneco(nome)
		_mostrar(boneco, l)
		var contorno := _contorno(boneco)
		assert_bool(boneco.com_energia()).is_false()
		l.avancar(AjudaLuta.pedir(A.APARAR), AjudaLuta.pedir())
		for i in 40:
			_mostrar(boneco, l)
			assert_bool(boneco.com_energia()).override_failure_message("%s passo %d" % [nome, i]).is_equal(l.lutadores[0].aparando())
			var cor: Color = boneco.material().get_shader_parameter("cor_clarao")
			if l.lutadores[0].aparando():
				assert_float(boneco.material().get_shader_parameter("clarao")).is_greater(0.2)
				assert_float(cor.b).is_greater(cor.r + 0.5)
			AjudaLuta.passar(l, 1)
		assert_float(boneco.material().get_shader_parameter("clarao")).is_equal_approx(0.0, 0.01)
		assert_array(_contorno(boneco)).is_equal(contorno)


func test_defesa_nao_tem_azul_no_corpo_nem_nas_faiscas() -> void:
	var l := AjudaLuta.luta_com("ronin")
	var boneco := _boneco("ronin")
	for i in 20:
		AjudaLuta.passar(l, 1, AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true))
		_mostrar(boneco, l)
		assert_bool(boneco.com_energia()).is_false()
	for forca: float in [0.0, 30.0]:
		for cor in EfeitosImpacto.cores_da_defesa(forca):
			assert_float(cor.r).is_greater_equal(cor.b)


func test_parry_tem_pose_propria_e_o_erro_tambem() -> void:
	var guarda := Poses.completa(Poses.GUARDA)
	var parry := Poses.completa(Poses.PARRY)
	var errou := Poses.completa(Poses.PARRY_ERROU)
	for par: Array in [[guarda, parry], [parry, errou], [guarda, errou]]:
		var longe: float = (par[0].mao_d as Vector3).distance_to(par[1].mao_d) + (par[0].mao_e as Vector3).distance_to(par[1].mao_e)
		assert_float(longe).is_greater(0.7)


func test_a_pose_responde_em_tres_quadros() -> void:
	var l := AjudaLuta.luta_com("campea")
	var boneco := _boneco("campea")
	for i in 30:
		_mostrar(boneco, l)
	var antes := boneco.mao(true)
	l.avancar(AjudaLuta.pedir(A.APARAR), AjudaLuta.pedir())
	for i in 3:
		_mostrar(boneco, l)
	assert_float(boneco.mao(true).distance_to(antes)).is_greater(0.2)


func test_dano_na_defesa_pisca_laranja_e_apaga() -> void:
	var l := AjudaLuta.luta_com("dj")
	var boneco := _boneco("dj")
	boneco.brilhar(0.8, LutadorVisao.DOEU)
	_mostrar(boneco, l)
	var cor: Color = boneco.material().get_shader_parameter("cor_clarao")
	assert_float(cor.r).is_greater(cor.b + 0.5)
	for i in 30:
		_mostrar(boneco, l)
	assert_float(boneco.material().get_shader_parameter("clarao")).is_equal(0.0)


func _boneco(nome: String) -> LutadorVisao:
	var b: LutadorVisao = auto_free(LutadorVisao.new())
	add_child(b)
	b.montar(nome, Color.WHITE)
	return b


func _mostrar(b: LutadorVisao, l: Luta) -> void:
	b.mostrar(l.lutadores[0], l.lutadores[0].posicao, false, QUADRO)


func _contorno(b: LutadorVisao) -> Array:
	var casca := b.material().next_pass as ShaderMaterial
	return [casca.get_shader_parameter("cor"), casca.get_shader_parameter("espessura")]
