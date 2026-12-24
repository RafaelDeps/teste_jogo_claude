extends GdUnitTestSuite
## Visual do Sucateiro (008, T004): porta na mao, no ar e no chao, ondas do ima, chapas em volta e a prensa.

const A := Comando.Acao

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["sucateiro", "campea"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_por(4.0)
	_passar(5)


func test_a_porta_sai_da_mao_gira_no_ar_e_fica_deitada_no_chao() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	_passar(5)
	assert_bool(_kit().porta_na_mao(0).visible).is_true()
	assert_int(_ate(40, func() -> bool: return _efeito(KitSucateiro.Sucata.VOANDO) != null)).is_greater(0)
	_passar(1)
	assert_bool(_kit().porta_na_mao(0).visible).is_false()
	var voa := _desenho(_efeito(KitSucateiro.Sucata.VOANDO))
	assert_str(voa.qual()).is_equal("porta")
	var antes := voa.peca().rotation
	_passar(3)
	assert_bool(voa.peca().rotation.is_equal_approx(antes)).is_false()
	assert_int(_ate(90, func() -> bool: return _efeito(KitSucateiro.Sucata.NO_CHAO) != null)).is_greater(0)
	_passar(40)
	var caiu := _desenho(_efeito(KitSucateiro.Sucata.NO_CHAO))
	# A mesma porta que voou, agora com a face para cima e encostada no chao.
	assert_str(caiu.qual()).is_equal("porta")
	assert_float(absf(caiu.peca().global_basis.z.normalized().y)).is_greater(0.9)
	assert_float(caiu.peca().global_position.y).is_less(0.3)


func test_sucata_do_ferro_velho_nao_parece_a_porta() -> void:
	KitSucateiro.largar(_cena.luta, 0, Vector3(2, 0, 2))
	_passar(2)
	assert_str(_desenho(_efeito(KitSucateiro.Sucata.NO_CHAO)).qual()).is_equal("chapa")


func test_o_ima_solta_ondas_e_a_peca_volta_pelo_ar() -> void:
	KitSucateiro.largar(_cena.luta, 0, Vector3(0, 0, -3))
	_passar(5)
	assert_int(_kit().ondas(0)).is_equal(0)
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_int(_ate(30, func() -> bool: return _efeito(KitSucateiro.Sucata.VOLTANDO) != null)).is_greater(0)
	_passar(2)
	assert_int(_kit().ondas(0)).is_greater(0)
	assert_float(_desenho(_efeito(KitSucateiro.Sucata.VOLTANDO)).global_position.y).is_greater(0.4)
	_passar(60)
	assert_int(_kit().ondas(0)).is_equal(0)


func test_ha_uma_chapa_em_volta_dele_para_cada_uma_que_resta() -> void:
	var l := _cena.luta.lutadores[0]
	assert_int(_kit().chapas(0)).is_equal(0)
	l.chapas = 3
	l.chapas_passos = 300
	_passar(30)
	assert_int(_kit().chapas(0)).is_equal(3)
	l.chapas = 1
	_passar(2)
	assert_int(_kit().chapas(0)).is_equal(1)
	l.chapas = 0
	_passar(2)
	assert_int(_kit().chapas(0)).is_equal(0)


func test_a_prensa_avisa_no_chao_e_o_carro_cai_em_cima() -> void:
	var l := _cena.luta.lutadores[0]
	KitSucateiro.chamar_prensa(_cena.luta, l, l.dados.especial)
	_passar(2)
	var e := _cena.luta.efeitos[0]
	var v := _cena.poderes._ativos[e] as PrensaVisao
	assert_bool(v.aviso().is_visible_in_tree()).is_true()
	assert_float(v.aviso().scale.x).is_equal_approx(e.raio, 0.01)
	var pouca := v.sombra().scale.x
	_passar(e.passos_restantes - 12)
	assert_bool(v.sombra().is_visible_in_tree()).is_true()
	assert_float(v.sombra().scale.x).is_greater(pouca * 1.3)
	var alto := v.carro().global_position.y
	_passar(8)
	assert_float(v.carro().global_position.y).is_less(alto)
	_passar(8)
	assert_bool(v.aviso().is_visible_in_tree()).is_false()
	# O lado do pneu e do farol fica virado para quem chamou.
	assert_float((-v.carro().global_basis.z.normalized()).dot(Alvo.plano(l.posicao - v.global_position).normalized())).is_greater(0.85)
	assert_float(v.carro().global_position.y).is_less(2.0)
	_passar(120)
	assert_bool(v.carro().is_visible_in_tree()).is_false()


func test_outra_luta_comeca_sem_sobras() -> void:
	_cena.luta.lutadores[0].chapas = 3
	_cena.luta.lutadores[0].chapas_passos = 300
	_passar(10)
	_cena.poderes.limpar()
	assert_int(_kit().chapas(0)).is_equal(0)
	assert_int(_kit().ondas(0)).is_equal(0)
	assert_bool(_kit().porta_na_mao(0).visible).is_false()


func _kit() -> SucateiroVisao:
	return _cena.poderes._kits[&"sucateiro"]


func _desenho(e: Efeito) -> SucataVisao:
	return _cena.poderes._ativos[e]


func _efeito(fase: KitSucateiro.Sucata) -> Efeito:
	for e in _cena.luta.efeitos:
		if e.tipo == Efeito.Tipo.SUCATA and e.fase == fase:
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
