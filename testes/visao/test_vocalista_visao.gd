extends GdUnitTestSuite
## Visual do Vocalista (018, T010 e T011): a vida devida na barra, o pedestal, o grito, a sangria e o muro da morte.

const A := Comando.Acao

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["vocalista", "campea"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_por(4.0)
	_passar(5)


func test_a_vida_devida_muda_o_desenho_da_barra() -> void:
	var painel := _cena.painel
	painel._conferir()
	var antes: Variant = painel._visto["vida 0"]
	_cena.luta.lutadores[0].fiado = 60.0
	painel._conferir()
	assert_bool(painel._visto["vida 0"] == antes).is_false()


func test_com_o_pedestal_longe_o_botao_vira_o_da_volta() -> void:
	assert_str(String(_cena.painel._nome_do_poder(1))).is_equal("pedestal")
	_lancar()
	assert_str(String(_cena.painel._nome_do_poder(1))).is_equal("volta_pedestal")
	assert_bool(Icones.FORMAS.has(&"volta_pedestal")).is_true()


func test_o_pedestal_mora_nas_costas_e_vai_para_a_mao_no_golpe() -> void:
	var p := _kit().pedestal(0)
	assert_bool(p.is_visible_in_tree()).is_true()
	# Nas costas: atras do peito.
	assert_float(_na_frente(p.global_position)).is_less(-0.08)
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	_passar(16)
	assert_float(_na_frente(p.global_position)).is_greater(0.15)
	assert_float(p.global_basis.y.angle_to(Vector3.UP)).is_less(0.5)
	_passar(80)
	assert_float(_na_frente(p.global_position)).is_less(-0.08)


func test_lancado_ele_some_das_costas_finca_e_volta() -> void:
	var p := _kit().pedestal(0)
	_lancar()
	assert_bool(p.is_visible_in_tree()).is_false()
	assert_int(_ate(90, func() -> bool: return _mastro() != null and _mastro().fase == KitVocalista.Mastro.FINCADO)).is_greater(0)
	_passar(20)
	var v := _cena.poderes._ativos[_mastro()] as PedestalVisao
	# Em pe, com as garras no chao.
	assert_float(v.ferro().global_basis.y.angle_to(Vector3.UP)).is_less(0.35)
	assert_float((v.ferro().global_transform * Vector3(0, -0.72, 0)).y).is_between(-0.2, 0.1)
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_int(_ate(120, func() -> bool: return _mastro() == null)).is_greater(0)
	_passar(30)
	assert_bool(p.is_visible_in_tree()).is_true()


func test_cada_batida_do_grito_solta_um_anel() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	var visto := 0
	for i in 60:
		_passar(1)
		visto = maxi(visto, _kit().voz().acesos())
	assert_int(visto).is_greater(1)
	_passar(60)
	assert_int(_kit().voz().acesos()).is_equal(0)


func test_o_muro_avisa_e_as_duas_paredes_se_encontram() -> void:
	_cena.luta.lutadores[0].especial = 100.0
	_cena.passo(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(_ate(80, func() -> bool: return _muro() != null)).is_greater(0)
	_passar(2)
	var v := _cena.poderes._ativos[_muro()] as MuroVisao
	assert_bool(v.risco().is_visible_in_tree()).is_true()
	var longe := v.vao()
	assert_int(_ate(120, func() -> bool: return _muro() != null and _muro().idade > _muro().golpe.estopim + 15)).is_greater(0)
	assert_float(v.vao()).is_less(longe)
	# A frente desenhada e a frente da regra.
	assert_float(v.vao()).is_equal_approx(KitVocalista.frente(_muro().idade - _muro().golpe.estopim), 0.5)
	_passar(90)
	assert_bool(is_instance_valid(v) and v.is_visible_in_tree()).is_false()


func test_o_pedestal_aparece_nas_cenas_e_some_com_a_luta_limpa() -> void:
	_cena.bonecos[0].encenar(Cenas.ENTRADA, 1.0)
	_cena._process(1.0 / 60.0)
	assert_bool(_kit().pedestal(0).is_visible_in_tree()).is_true()
	_kit().limpar()
	assert_int(_kit().voz().acesos()).is_equal(0)


func _lancar() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_int(_ate(40, func() -> bool: return _mastro() != null)).is_greater(0)
	_passar(1)


func _na_frente(onde: Vector3) -> float:
	return (onde - _cena.bonecos[0].global_position).dot(_cena.luta.lutadores[0].direcao)


func _kit() -> VocalistaVisao:
	return _cena.poderes._kits["vocalista"] as VocalistaVisao


func _mastro() -> Efeito:
	return KitVocalista.mastro_de(_cena.luta, 0)


func _muro() -> Efeito:
	for e in _cena.luta.efeitos:
		if e.tipo == Efeito.Tipo.MURO:
			return e
	return null


func _por(distancia: float) -> void:
	_cena.luta.lutadores[0].posicao = Vector3(0, 0, distancia / 2.0)
	_cena.luta.lutadores[0].direcao = Vector3.FORWARD
	_cena.luta.lutadores[1].posicao = Vector3(0, 0, -distancia / 2.0)
	_cena.luta.lutadores[1].direcao = Vector3.BACK


func _passar(quantos: int) -> void:
	for i in quantos:
		_cena.passo(AjudaLuta.pedir(), AjudaLuta.pedir())
		_cena._process(1.0 / 60.0)


func _ate(quantos: int, chegou: Callable) -> int:
	for i in quantos:
		_passar(1)
		if chegou.call():
			return i + 1
	return -1
