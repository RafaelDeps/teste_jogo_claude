extends GdUnitTestSuite
## Visual da Entregadora (006, T015): patins, rastro no chao, caixa que gruda, alfinete do atalho e a entrega expressa.

const A := Comando.Acao

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["entregadora", "campea"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_por(3.0)
	_passar(5)


func test_correndo_ela_patina_com_o_corpo_mais_baixo_que_os_outros() -> void:
	var baixa := 0.0
	var alta := 0.0
	for i in 40:
		_cena.passo(AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)), AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
		_cena._process(1.0 / 60.0)
		if i >= 15:
			baixa += float(_cena.bonecos[0]._pose.quadril.y)
			alta += float(_cena.bonecos[1]._pose.quadril.y)
	assert_float(baixa / 25.0).is_less(alta / 25.0 - 0.04)


func test_o_rastro_aparece_onde_queima_e_some_com_ele() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	for i in 60:
		_cena.passo(AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)), AjudaLuta.pedir())
		_cena._process(1.0 / 60.0)
	var riscos := _cena.luta.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.TRILHA)
	assert_int(riscos.size()).is_greater(3)
	assert_int(_kit().trilha.acesos()).is_equal(riscos.size())
	_passar(420)
	assert_int(_kit().trilha.acesos()).is_equal(0)


func test_a_caixa_sai_da_mao_gruda_no_peito_e_avisa_ate_onde_explode() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	_passar(4)
	assert_bool(_kit().na_mao(0).visible).is_true()
	assert_int(_ate(60, func() -> bool: return _pacote() != null and _pacote().fase == KitEntregadora.Pacote.GRUDADO)).is_greater(0)
	assert_bool(_kit().na_mao(0).visible).is_false()
	_passar(3)
	var v := _cena.poderes._ativos[_pacote()] as EncomendaVisao
	assert_float(v.caixa().global_position.distance_to(_cena.bonecos[1]._onde("peito").origin)).is_less(0.6)
	assert_bool(v.aviso().visible).is_true()
	assert_float(v.aviso().scale.x).is_equal_approx(_pacote().golpe.filho.raio, 0.01)


func test_o_alfinete_marca_o_lugar_e_a_volta_risca_o_caminho() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	_passar(14)
	var marca := KitEntregadora.marca_de(_cena.luta, 0)
	assert_object(marca).is_not_null()
	assert_bool((_cena.poderes._ativos[marca] as EfeitoVisao).visible).is_true()
	assert_float((_cena.poderes._ativos[marca] as EfeitoVisao).position.distance_to(marca.posicao)).is_less(0.1)
	for i in 40:
		_cena.passo(AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)), AjudaLuta.pedir())
		_cena._process(1.0 / 60.0)
	assert_int(_kit().riscos()).is_equal(0)
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	assert_int(_ate(20, func() -> bool: return _kit().riscos() > 0)).is_greater(0)


func test_a_expressa_avisa_o_alcance_e_risca_cada_passada() -> void:
	var l := _cena.luta.lutadores[0]
	l.especial = 100.0
	_cena.passo(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	_passar(l.dados.especial.preparo - 4)
	assert_bool(_kit().aviso(0).visible).is_true()
	assert_float(_kit().aviso(0).scale.x).is_equal_approx(l.dados.especial.distancia, 0.01)
	_passar(30)
	assert_bool(_kit().aviso(0).visible).is_false()
	assert_int(_kit().riscos()).is_greater(1)


func test_na_vitoria_ela_entrega_a_caixa() -> void:
	for i in 20:
		_cena.bonecos[0].encenar(Cenas.VITORIA, 0.7)
		_cena.bonecos[0].mostrar(_cena.luta.lutadores[0], Vector3.ZERO, true, 1.0 / 60.0)
		_cena.poderes.acompanhar(_cena.luta, 1.0, 1.0 / 60.0)
	assert_bool(_kit().na_mao(0).visible).is_true()


func test_outra_luta_comeca_sem_sobras() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	for i in 40:
		_cena.passo(AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)), AjudaLuta.pedir())
		_cena._process(1.0 / 60.0)
	assert_int(_kit().trilha.acesos()).is_greater(0)
	_cena.poderes.limpar()
	assert_int(_kit().trilha.acesos()).is_equal(0)
	assert_int(_kit().riscos()).is_equal(0)


func _kit() -> EntregadoraVisao:
	return _cena.poderes._kits[&"entregadora"]


func _pacote() -> Efeito:
	for e in _cena.luta.efeitos:
		if e.tipo == Efeito.Tipo.PACOTE:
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
