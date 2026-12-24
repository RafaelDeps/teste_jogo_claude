extends GdUnitTestSuite
## Visual da Campea (006, T013): cinturao, quem esta preso na mao dela, aviso e onda do pisao, golpe final.

const A := Comando.Acao
const E := Lutador.Estado

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["campea", "tinta"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_por(0.75)
	_passar(20)


func test_o_cinturao_fica_na_cintura_e_sobe_na_vitoria() -> void:
	var cinto := _kit().cinturao(0)
	assert_bool(cinto.visible).is_true()
	assert_bool(_kit().cinturao(1).visible).is_false()
	assert_float(_meio(cinto).distance_to(_cena.bonecos[0]._onde("quadril").origin)).is_less(0.3)
	for i in 40:
		_cena.bonecos[0].encenar(Cenas.VITORIA, 0.0)
		_cena.bonecos[0].mostrar(_cena.luta.lutadores[0], Vector3(0, 0, 0.75), true, 1.0 / 60.0)
		_cena.poderes.acompanhar(_cena.luta, 1.0, 1.0 / 60.0)
	assert_float(_meio(cinto).y).is_greater(_cena.bonecos[0]._onde("cabeca").origin.y + 0.25)


func test_quem_ela_levanta_fica_deitado_nas_maos_dela() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_ate(40, func() -> bool: return _cena.luta.lutadores[1].estado == E.AGARRADO)).is_greater(0)
	_passar(17)
	var dela := _cena.bonecos[0]
	var dele := _cena.bonecos[1]
	var maos := (dela.mao(true) + dela.mao(false)) / 2.0
	assert_float(dele._onde("quadril").origin.distance_to(maos)).is_less(0.45)
	# Deitado: a cabeca quase na altura do quadril.
	assert_float(absf(dele._onde("cabeca").origin.y - dele._onde("quadril").origin.y)).is_less(0.35)
	assert_float(dele._onde("quadril").origin.y).is_greater(dela._onde("cabeca").origin.y)


func test_o_pisao_marca_no_chao_onde_ela_vai_cair() -> void:
	_por(2.5)
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_int(_ate(30, func() -> bool: return _kit().aviso(0).visible)).is_greater(0)
	var aviso := _kit().aviso(0)
	var onde := aviso.global_position
	assert_float(aviso.scale.x).is_equal_approx(_cena.luta.lutadores[0].dados.poderes[2].raio, 0.01)
	var faltava := _ate(90, func() -> bool: return _kit().ondas() > 0)
	assert_int(faltava).is_greater(8)
	assert_float(Vector2(onde.x, onde.z).distance_to(Vector2(_cena.luta.lutadores[0].posicao.x, _cena.luta.lutadores[0].posicao.z))).is_less(0.7)
	assert_bool(aviso.visible).is_false()
	_passar(120)
	assert_int(_kit().ondas()).is_equal(0)


func test_no_golpe_final_o_outro_fica_de_cabeca_para_baixo_sob_a_luz() -> void:
	var l := _cena.luta.lutadores[0]
	l.especial = 100.0
	_cena.passo(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	_passar(l.dados.especial.preparo - 4)
	assert_bool(_kit().aviso(0).visible).is_true()
	assert_float(_kit().luz(0)).is_greater(0.5)
	_passar(int(l.dados.especial.ativo * 0.6) + 4)
	assert_int(_cena.luta.lutadores[1].estado).is_equal(E.AGARRADO)
	assert_float(_cena.bonecos[1]._onde("cabeca").origin.y).is_less(_cena.bonecos[1]._onde("quadril").origin.y - 0.3)
	_passar(150)
	assert_float(_kit().luz(0)).is_equal_approx(0.0, 0.01)
	assert_bool(_kit().aviso(0).visible).is_false()


func test_outra_luta_comeca_sem_sobras() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	_passar(14)
	_cena.poderes.limpar()
	assert_bool(_kit().aviso(0).visible).is_false()
	assert_int(_kit().ondas()).is_equal(0)


func _kit() -> CampeaVisao:
	return _cena.poderes._kits[&"campea"]


func _meio(cinto: MeshInstance3D) -> Vector3:
	return cinto.global_transform * cinto.mesh.get_aabb().get_center()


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
