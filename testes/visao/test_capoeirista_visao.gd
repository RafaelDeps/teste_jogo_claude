extends GdUnitTestSuite
## Visual do Capoeirista (008, T009): ginga parado, o giro do au, arcos dos chutes, cordas da ginga e a roda.

const A := Comando.Acao

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["capoeirista", "campea"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_por(4.0)
	_passar(5)


func test_parado_ele_ginga_de_um_lado_para_o_outro() -> void:
	var lados := {}
	var pes := {}
	for i in 150:
		_passar(1)
		var c := _cena.bonecos[0].corpo
		lados[signf(snappedf(c.junta("quadril").origin.x, 0.08))] = true
		pes["e" if c.junta("pe_e").origin.z > c.junta("pe_d").origin.z + 0.3 else "d" if c.junta("pe_d").origin.z > c.junta("pe_e").origin.z + 0.3 else ""] = true
	assert_bool(lados.has(-1.0) and lados.has(1.0)).is_true()
	assert_bool(pes.has("e") and pes.has("d")).is_true()


func test_no_au_ele_fica_de_cabeca_para_baixo_e_volta_de_pe() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	var baixo := 9.0
	var g := _cena.luta.lutadores[0].golpe_atual
	for i in g.preparo + g.ativo + g.recuperacao + 20:
		_passar(1)
		var c := _cena.bonecos[0].corpo
		var quanto := c.junta("cabeca").origin.y - c.junta("quadril").origin.y
		baixo = minf(baixo, quanto)
		# A mao do lado de baixo procura o chao, mas nao afunda.
		assert_float(minf(c.junta("mao_e").origin.y, c.junta("mao_d").origin.y)).is_greater(-0.05)
	assert_float(baixo).is_less(-0.35)
	var fim := _cena.bonecos[0].corpo
	assert_float(fim.junta("cabeca").origin.y).is_greater(fim.junta("quadril").origin.y + 0.4)
	assert_float(absf(_cena.bonecos[0]._pose.corpo.z)).is_less(0.2)


func test_o_chute_deixa_um_arco() -> void:
	assert_int(_kit().arcos()).is_equal(0)
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	assert_int(_ate(40, func() -> bool: return _kit().arcos() > 0)).is_greater(0)
	_passar(60)
	assert_int(_kit().arcos()).is_equal(0)


func test_cada_golpe_diferente_acende_mais_uma_corda() -> void:
	var l := _cena.luta.lutadores[0]
	assert_int(_kit().cordas(0)).is_equal(0)
	for quantas: int in [1, 3, 4]:
		l.ginga = quantas
		l.ginga_passos = 100
		_passar(12)
		assert_int(_kit().cordas(0)).is_equal(quantas)
	KitCapoeirista.parar(l)
	_passar(30)
	assert_int(_kit().cordas(0)).is_equal(0)


func test_a_roda_fecha_o_berimbau_toca_e_cada_chute_marca_o_chao() -> void:
	var l := _cena.luta.lutadores[0]
	l.especial = 100.0
	_por(2.0)
	_cena.passo(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(_ate(120, func() -> bool: return _efeito(Efeito.Tipo.RODA) != null)).is_greater(0)
	_passar(2)
	var e := _efeito(Efeito.Tipo.RODA)
	var v := _cena.poderes._ativos[e] as RodaVisao
	assert_bool(v.borda().is_visible_in_tree()).is_true()
	assert_float(v.borda().global_basis.x.length()).is_equal_approx(e.raio, 0.6)
	assert_bool(v.berimbau().is_visible_in_tree()).is_true()
	assert_bool(v.marca().is_visible_in_tree()).is_false()
	# O das costas saiu dali: e ele que esta tocando.
	_passar(10)
	assert_float(_cena.bonecos[0].corpo.guardada("berimbau")).is_less(0.1)
	var chute := _efeito(Efeito.Tipo.CHUTE)
	var m := _cena.poderes._ativos[chute] as RodaVisao
	assert_bool(m.marca().is_visible_in_tree()).is_true()
	assert_bool(m.borda().is_visible_in_tree()).is_false()
	assert_float(m.marca().scale.x).is_equal_approx(chute.raio, 0.01)
	_ate(260, func() -> bool: return _efeito(Efeito.Tipo.RODA) == null)
	_passar(90)
	assert_bool(v.borda().is_visible_in_tree()).is_false()
	assert_float(_cena.bonecos[0].corpo.guardada("berimbau")).is_greater(0.9)


func test_na_entrada_ele_toca_o_berimbau() -> void:
	var b := _cena.bonecos[0]
	b.encenar(Cenas.ENTRADA, 1.0)
	for i in 30:
		_cena.poderes.acompanhar(_cena.luta, 1.0, 1.0 / 60.0)
	assert_bool(_kit().berimbau(0).visible).is_true()
	assert_float(b.corpo.guardada("berimbau")).is_less(0.1)
	b.encenar(&"", 0.0)
	for i in 30:
		_cena.poderes.acompanhar(_cena.luta, 1.0, 1.0 / 60.0)
	assert_bool(_kit().berimbau(0).visible).is_false()


func test_outra_luta_comeca_sem_sobras() -> void:
	_cena.luta.lutadores[0].ginga = 4
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	_passar(22)
	_cena.poderes.limpar()
	assert_int(_kit().cordas(0)).is_equal(0)
	assert_int(_kit().arcos()).is_equal(0)
	assert_bool(_kit().berimbau(0).visible).is_false()


func _kit() -> CapoeiristaVisao:
	return _cena.poderes._kits[&"capoeirista"]


func _efeito(tipo: Efeito.Tipo) -> Efeito:
	for e in _cena.luta.efeitos:
		if e.tipo == tipo:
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
