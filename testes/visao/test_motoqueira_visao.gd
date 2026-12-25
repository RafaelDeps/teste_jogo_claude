extends GdUnitTestSuite
## Visual da Motoqueira (016, T010 e T011): a moto embaixo dela, a curva, o cavalo de pau, o laco, a empinada e o globo.

const A := Comando.Acao

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["motoqueira", "campea"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_por(4.0)
	_passar(5)


func test_a_moto_so_aparece_quando_ela_monta() -> void:
	assert_bool(_moto().is_visible_in_tree()).is_false()
	_correr()
	assert_bool(_moto().is_visible_in_tree()).is_true()
	assert_vector(_moto().global_position).is_equal_approx(_cena.bonecos[0].global_position, Vector3.ONE * 0.15)
	# Sentada: o quadril desce ate o banco e as duas maos chegam ao guidao.
	var c := _cena.bonecos[0].corpo
	assert_float(c.junta("quadril").origin.y).is_between(0.7, 0.95)
	for lado: String in ["mao_e", "mao_d"]:
		var punho := MotoqueiraVisao.PUNHO * Vector3(-1.0 if lado == "mao_e" else 1.0, 1, 1)
		assert_float(c.junta(lado).origin.distance_to(punho)).override_failure_message("%s a %.2f" % [lado, c.junta(lado).origin.distance_to(punho)]).is_less(0.2)
	assert_int(_ate(130, func() -> bool: return not _moto().is_visible_in_tree())).is_greater(0)


func test_as_rodas_giram_e_a_moto_deita_na_curva() -> void:
	_correr()
	var roda := _moto().get_node("roda_t") as Node3D
	var antes := roda.rotation.x
	_passar(1)
	assert_float(absf(angle_difference(antes, roda.rotation.x))).is_greater(0.05)
	for i in 14:
		_cena.passo(AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)), AjudaLuta.pedir())
		_cena._process(1.0 / 60.0)
	assert_float(absf(_moto().global_basis.orthonormalized().y.angle_to(Vector3.UP))).is_greater(0.2)
	# Ela deita junto.
	assert_float(_cena.bonecos[0].global_basis.y.angle_to(_moto().global_basis.y)).is_less(0.05)


func test_no_cavalo_de_pau_ela_e_a_moto_dao_uma_volta() -> void:
	_correr()
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	var lados := {}
	for i in 30:
		_passar(1)
		if _moto().is_visible_in_tree():
			lados[int(floorf(rad_to_deg(wrapf(_moto().global_rotation.y, 0, TAU)) / 90.0))] = true
	assert_int(lados.size()).is_equal(4)
	_passar(30)
	assert_float(_cena.bonecos[0].global_basis.y.angle_to(Vector3.UP)).is_less(0.05)


func test_o_laco_gira_no_alto_vai_e_volta() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	_passar(8)
	assert_bool(_kit().laco(0).is_visible_in_tree()).is_true()
	_passar(80)
	assert_bool(_kit().laco(0).is_visible_in_tree()).is_false()


func test_na_empinada_a_frente_sobe_e_a_roda_de_tras_fica_no_chao() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	_passar(20)
	var frente := (_moto().get_node("roda_f") as Node3D).global_position.y
	var tras := (_moto().get_node("roda_t") as Node3D).global_position.y
	assert_float(frente).is_greater(tras + 0.9)
	assert_float(tras).is_between(0.3, 0.5)
	_passar(70)
	assert_bool(_moto().is_visible_in_tree()).is_false()


func test_o_globo_cai_por_cima_e_ela_roda_de_cabeca_para_baixo() -> void:
	_por(2.0)
	_cena.luta.lutadores[0].especial = 100.0
	_cena.passo(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(_ate(80, func() -> bool: return _globo() != null)).is_greater(0)
	_passar(1)
	var v := _cena.poderes._ativos[_globo()] as GloboVisao
	assert_bool(v.aviso().is_visible_in_tree()).is_true()
	assert_bool(v.grade().is_visible_in_tree()).is_false()
	var e := _globo()
	assert_int(_ate(80, func() -> bool: return e.fase == KitMotoqueira.Globo.FECHADO)).is_greater(0)
	_passar(2)
	assert_bool(v.grade().is_visible_in_tree()).is_true()
	assert_float(v.grade().position.y).is_equal_approx(KitMotoqueira.VOLTA, 0.05)
	var virou := 1.0
	var camera := []
	for i in 40:
		_passar(1)
		virou = minf(virou, _cena.bonecos[0].global_basis.orthonormalized().y.y)
		camera.append(_cena.camera.contas.alvo.y)
	assert_float(virou).is_less(-0.9)
	# A camera olha para o globo, sem subir e descer com ela.
	assert_float((camera.max() as float) - (camera.min() as float)).is_less(0.6)
	assert_int(_ate(120, func() -> bool: return _globo() == null)).is_greater(0)
	_passar(80)
	assert_bool(v.is_visible_in_tree()).is_false()
	assert_float(_cena.bonecos[0].global_basis.orthonormalized().y.y).is_greater(0.99)


func test_outra_luta_comeca_sem_sobras() -> void:
	_correr()
	_cena.poderes.limpar()
	assert_bool(_moto().is_visible_in_tree()).is_false()
	assert_bool(_kit().laco(0).is_visible_in_tree()).is_false()


func test_cada_poder_tem_icone() -> void:
	for nome: StringName in [&"arrancada", &"cavalo_de_pau", &"laco", &"empinada"]:
		assert_bool(Icones.FORMAS.has(nome) and Icones.CORES.has(nome)).override_failure_message(String(nome)).is_true()


func test_no_meio_da_corrida_o_icone_vira_o_freio() -> void:
	assert_str(String(_cena.painel._nome_do_poder(0))).is_equal("arrancada")
	_correr()
	assert_str(String(_cena.painel._nome_do_poder(0))).is_equal("cavalo_de_pau")


func _correr() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_ate(40, func() -> bool: return KitMotoqueira.correndo(_cena.luta.lutadores[0]))).is_greater(0)
	_passar(5)


func _kit() -> MotoqueiraVisao:
	return _cena.poderes._kits[&"motoqueira"]


func _moto() -> Node3D:
	return _kit().moto(0)


func _globo() -> Efeito:
	for e in _cena.luta.efeitos:
		if e.tipo == Efeito.Tipo.GLOBO:
			return e
	return null


func _por(longe: float) -> void:
	_cena.luta.lutadores[0].posicao = Vector3(0, 0, longe)
	_cena.luta.lutadores[1].posicao = Vector3(0, 0, -longe)


func _ate(passos: int, foi: Callable) -> int:
	for i in passos:
		if foi.call():
			return i + 1
		_passar(1)
	return 0


func _passar(passos: int) -> void:
	for i in passos:
		_cena.passo(AjudaLuta.pedir(), AjudaLuta.pedir())
		_cena._process(1.0 / 60.0)
