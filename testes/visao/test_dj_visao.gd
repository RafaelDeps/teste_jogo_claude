extends GdUnitTestSuite
## Visual do DJ (006, T009): aneis, imagem do scratch, caixa de som e a batida no chao.

const A := Comando.Acao

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["dj", "tinta"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_cena.luta.lutadores[0].posicao = Vector3(0, 0, 4)
	_cena.luta.lutadores[1].posicao = Vector3(0, 0, -4)
	_passar(6)


func test_o_anel_desenhado_tem_o_tamanho_do_que_machuca() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	_passar(30)
	var e := _achar(Efeito.Tipo.ANEL)
	assert_object(e).is_not_null()
	var v := _cena.poderes._ativos[e] as AnelSom
	assert_float(v.raio()).is_equal_approx(e.raio, 0.4)
	# A altura desenhada e a que se pula.
	assert_float(v.alto()).is_between(e.golpe.altura * 0.6, e.golpe.altura * 1.5)
	_passar(90)
	assert_bool(v.visible).is_false()


func test_o_scratch_mostra_o_corpo_do_alvo_no_lugar_da_volta() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	_passar(16)
	var e := _achar(Efeito.Tipo.ECO)
	assert_object(e).is_not_null()
	var v := _cena.poderes._ativos[e] as EcoVisao
	assert_bool(v.visible).is_true()
	assert_object(v.imagem()).is_not_null()
	assert_float(v.global_position.distance_to(e.posicao)).is_less(0.05)
	assert_object(v.imagem().mesh).is_same(_cena.bonecos[1].corpo.malha.mesh)
	_passar(90)
	assert_bool(v.visible).is_false()


func test_a_caixa_aparece_de_pe_no_chao_e_some_quebrada() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	_passar(40)
	var e := _achar(Efeito.Tipo.CAIXA)
	var v: EfeitoVisao = _cena.poderes._ativos[e]
	assert_float(v.global_position.distance_to(e.posicao)).is_less(0.05)
	e.vida = 0.0
	_passar(60)
	assert_bool(v.visible).is_false()


func test_a_batida_aparece_no_aro_so_de_quem_tem_ritmo() -> void:
	var fortes := [0.0, 0.0]
	var fracos := [9.0, 9.0]
	for i in KitDj.BATIDA + 2:
		_passar(1)
		for k in 2:
			var largo: float = _cena.bonecos[k].aro().scale.x
			fortes[k] = maxf(fortes[k], largo)
			fracos[k] = minf(fracos[k], largo)
			if k == 0 and _cena.luta.passo % KitDj.BATIDA == 0:
				assert_float(largo).is_greater(1.2)
	assert_float(fortes[0]).is_greater(fracos[0] + 0.2)
	assert_float(fortes[1]).is_equal_approx(fracos[1], 0.001)


func _achar(tipo: Efeito.Tipo) -> Efeito:
	for e in _cena.luta.efeitos:
		if e.tipo == tipo:
			return e
	return null


func _passar(n: int) -> void:
	for i in n:
		_cena.passo(AjudaLuta.pedir(), AjudaLuta.pedir())
		_cena._process(1.0 / 60.0)
