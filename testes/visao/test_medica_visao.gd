extends GdUnitTestSuite
## Visual da Medica (006, T017): seringa e frasco na mao, fumaca no chao, cruzes de cura, adrenalina e a overdose.

const A := Comando.Acao

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["medica", "campea"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_por(4.0)
	_passar(5)


func test_a_seringa_sai_da_mao_e_voa_de_ponta() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	_passar(4)
	assert_bool(_kit().na_mao(0, "seringa").visible).is_true()
	assert_int(_ate(40, func() -> bool: return _efeito(&"seringa") != null)).is_greater(0)
	_passar(1)
	assert_bool(_kit().na_mao(0, "seringa").visible).is_false()
	var v := _cena.poderes._ativos[_efeito(&"seringa")] as EfeitoVisao
	assert_float((-v.global_basis.z).normalized().dot(_efeito(&"seringa").velocidade.normalized())).is_greater(0.95)


func test_o_frasco_quebra_e_a_fumaca_mostra_ate_onde_pega() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	_passar(4)
	assert_bool(_kit().na_mao(0, "frasco").visible).is_true()
	assert_int(_ate(90, func() -> bool: return _efeito(&"fumaca") != null)).is_greater(0)
	_passar(2)
	var nuvem := _efeito(&"fumaca")
	var aro: AvisoChao = _cena.poderes._ativos[nuvem].aviso()
	assert_bool(aro.visible).is_true()
	assert_float(aro.scale.x).is_equal_approx(nuvem.raio, 0.01)
	_passar(nuvem.golpe.efeito_passos + 5)
	assert_bool(aro.is_visible_in_tree()).is_false()


func test_quem_e_curado_solta_cruzes() -> void:
	_cena.luta.lutadores[0].vida = 500.0
	assert_int(_kit().cruzes()).is_equal(0)
	KitMedica.quebrar(_cena.luta, 0, _cena.luta.lutadores[0].dados.poderes[1], _cena.luta.lutadores[0].posicao)
	_passar(34)
	assert_int(_kit().cruzes()).is_greater(0)


func test_a_adrenalina_acende_o_corpo_ate_ser_gasta() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	_passar(30)
	assert_int(_cena.luta.lutadores[0].firme).is_greater(0)
	assert_float(_cena.bonecos[0]._pulso).is_greater(0.0)
	_cena.luta.lutadores[0].firme = 0
	_passar(30)
	assert_float(_cena.bonecos[0]._pulso).is_equal(0.0)


func test_a_overdose_avisa_o_alcance_do_gas() -> void:
	var l := _cena.luta.lutadores[0]
	l.especial = 100.0
	_cena.passo(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	_passar(l.dados.especial.preparo - 4)
	assert_bool(_kit().aviso(0).visible).is_true()
	assert_float(_kit().aviso(0).scale.x).is_equal_approx(l.dados.especial.distancia, 0.01)
	_passar(20)
	assert_bool(_kit().aviso(0).visible).is_false()


func test_na_vitoria_ela_brinda_com_o_frasco() -> void:
	for i in 20:
		_cena.bonecos[0].encenar(Cenas.VITORIA, 0.7)
		_cena.bonecos[0].mostrar(_cena.luta.lutadores[0], Vector3.ZERO, true, 1.0 / 60.0)
		_cena.poderes.acompanhar(_cena.luta, 1.0, 1.0 / 60.0)
	assert_bool(_kit().na_mao(0, "frasco").visible).is_true()


func test_outra_luta_comeca_sem_sobras() -> void:
	_cena.luta.lutadores[0].vida = 500.0
	KitMedica.quebrar(_cena.luta, 0, _cena.luta.lutadores[0].dados.poderes[1], _cena.luta.lutadores[0].posicao)
	_passar(34)
	_cena.poderes.limpar()
	assert_int(_kit().cruzes()).is_equal(0)
	assert_bool(_kit().na_mao(0, "frasco").visible).is_false()


func _kit() -> MedicaVisao:
	return _cena.poderes._kits[&"medica"]


func _efeito(nome: StringName) -> Efeito:
	for e in _cena.luta.efeitos:
		if e.golpe.nome == nome:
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
