extends GdUnitTestSuite
## Visual do Ronin (006, T011): espada na mao e na bainha, cortes de luz, crescente e os mil cortes.

const A := Comando.Acao

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["ronin", "tinta"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_cena.luta.lutadores[0].posicao = Vector3(0, 0, 2)
	_cena.luta.lutadores[1].posicao = Vector3(0, 0, -2)
	_passar(20)


func test_a_espada_fica_na_mao_direita_e_aponta_para_longe_do_corpo() -> void:
	var espada := _kit().espada(0)
	assert_bool(espada.visible).is_true()
	assert_float(espada.global_position.distance_to(_cena.bonecos[0].mao(true))).is_less(0.25)
	var meio := _cena.bonecos[0].global_position + Vector3.UP
	var ponta := espada.global_transform * Vector3(0, 0, -1.0)
	assert_float(Vector2(ponta.x - meio.x, ponta.z - meio.z).length()).is_greater(0.7)
	# Quem nao e ele nao ganha espada.
	assert_bool(_kit().espada(1).visible).is_false()


func test_guarda_a_espada_antes_do_saque_e_ela_sai_no_corte() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	_passar(12)
	assert_float(_kit().guardada(0)).is_greater(0.8)
	assert_bool(_kit().lamina(0).visible).is_false()
	_passar(10)
	assert_float(_kit().guardada(0)).is_less(0.2)
	assert_bool(_kit().lamina(0).visible).is_true()
	assert_int(_kit().acesos()).is_greater(0)
	_passar(90)
	assert_int(_kit().acesos()).is_equal(0)


func test_cada_golpe_desenha_um_corte() -> void:
	_cena.passo(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	var viu := 0
	for i in 20:
		_passar(1)
		viu = maxi(viu, _kit().acesos())
	assert_int(viu).is_equal(1)


func test_a_crescente_tem_a_largura_que_corta() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	_passar(24)
	var achados := _cena.luta.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.ONDA)
	assert_int(achados.size()).is_equal(1)
	var e: Efeito = achados[0]
	var v := _cena.poderes._ativos[e] as CrescenteVisao
	assert_float(v.meia_largura()).is_equal_approx(e.golpe.meia_largura + e.raio, 0.1)
	assert_float(v.global_position.distance_to(e.posicao)).is_less(0.5)


func test_o_fio_aceso_deixa_a_lamina_mais_forte() -> void:
	var antes := _kit().forca(0)
	_cena.luta.lutadores[0].fio = 200
	_passar(20)
	assert_float(_kit().forca(0)).is_greater(antes + 0.4)


func test_nos_mil_cortes_escurece_e_os_riscos_somem_no_fim() -> void:
	var l := _cena.luta.lutadores[0]
	l.especial = 100.0
	_cena.passo(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	_passar(l.dados.especial.preparo + 40)
	assert_float(_kit().escuro()).is_greater(0.3)
	assert_int(_kit().acesos()).is_greater(6)
	_passar(120)
	assert_float(_kit().escuro()).is_equal_approx(0.0, 0.01)
	assert_int(_kit().acesos()).is_equal(0)


func _kit() -> RoninVisao:
	return _cena.poderes._kits[&"ronin"]


func _passar(passos: int) -> void:
	for i in passos:
		_cena.passo(AjudaLuta.pedir(), AjudaLuta.pedir())
		_cena._process(1.0 / 60.0)
