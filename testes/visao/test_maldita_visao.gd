extends GdUnitTestSuite
## Visual da Maldita (013, T012): dois corpos e so um a vista, a raiva no corpo e no painel, os poderes das duas formas.

const A := Comando.Acao

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["maldita", "campea"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_por(4.0)
	_passar(5)


func test_so_um_corpo_aparece_e_a_troca_mostra_o_outro() -> void:
	var b := _cena.bonecos[0]
	assert_array(_a_vista()).is_equal([true, false])
	var mulher := b.corpo
	_virar()
	assert_array(_a_vista()).is_equal([false, true])
	assert_object(b.corpo).is_not_same(mulher)
	assert_object(b.material()).is_same(b.corpo.malha.material_override)
	_cena.luta.lutadores[0].furia = 0.0
	assert_int(_ate(60, func() -> bool: return _a_vista() == [true, false])).is_greater(0)
	assert_object(b.corpo).is_same(mulher)


func test_a_fera_tem_outro_tamanho() -> void:
	var b := _cena.bonecos[0]
	var mulher := b._corpos[0].malha.mesh.get_aabb().size
	var fera := b._corpos[1].malha.mesh.get_aabb().size
	assert_float(maxf(fera.x / mulher.x, fera.y / mulher.y)).is_greater(1.15)


func test_a_fera_anda_curvada() -> void:
	var b := _cena.bonecos[0]
	_passar(20)
	var antes := b.corpo.junta("peito").basis.get_euler().x
	_virar()
	_passar(90)
	assert_float(b.corpo.junta("peito").basis.get_euler().x).is_less(antes - 0.2)


func test_outro_round_comeca_com_a_mulher() -> void:
	_virar()
	KitMaldita.zerar(_cena.luta.lutadores[0])
	_passar(1)
	assert_array(_a_vista()).is_equal([true, false])


func test_a_raiva_acende_o_corpo_e_enche_a_barra() -> void:
	var b := _cena.bonecos[0]
	_passar(60)
	var calma: float = b.material().get_shader_parameter("acende")
	_cena.painel._process(0.0)
	assert_bool(_cena.painel.pedacos().has("raiva 0")).is_true()
	assert_bool(_cena.painel.pedacos().has("raiva 1")).is_false()
	_cena.luta.lutadores[0].furia = 100.0
	_passar(60)
	assert_float(b.material().get_shader_parameter("acende")).is_greater(calma + 0.4)


func test_os_icones_trocam_com_a_forma() -> void:
	assert_str(String(_cena.painel._nome_do_poder(0))).is_equal("rasgo")
	_virar()
	assert_str(String(_cena.painel._nome_do_poder(0))).is_equal("bote")
	for nome: StringName in [&"rasgo", &"coice", &"surto", &"bote", &"uivo", &"voltar"]:
		assert_bool(Icones.FORMAS.has(nome) and Icones.CORES.has(nome)).override_failure_message(String(nome)).is_true()


func test_a_boca_marca_o_chao_antes_de_fechar() -> void:
	_cena.luta.lutadores[0].especial = 100.0
	_cena.passo(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(_ate(80, func() -> bool: return _efeito(Efeito.Tipo.BOCA) != null)).is_greater(0)
	_passar(1)
	var v := _cena.poderes._ativos[_efeito(Efeito.Tipo.BOCA)] as BocaVisao
	assert_bool(v.aviso().is_visible_in_tree()).is_true()
	assert_float(v.fechada()).is_less(0.1)
	var passos := _ate(80, func() -> bool: return _efeito(Efeito.Tipo.BOCA) == null)
	assert_int(passos).is_greater_equal(40)
	_passar(3)
	assert_float(v.fechada()).is_greater(0.9)
	_passar(60)
	assert_bool(v.is_visible_in_tree()).is_false()


func test_o_rasgo_e_o_uivo_aparecem() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_ate(30, func() -> bool: return _desenho(&"rasgo") != null)).is_greater(0)
	_passar(60)
	_virar()
	_passar(40)
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_int(_ate(40, func() -> bool: return _desenho(&"uivo") != null)).is_greater(0)


func test_a_fera_abre_a_boca_no_uivo() -> void:
	_virar()
	_passar(40)
	var parada := _queixo()
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_int(_ate(40, func() -> bool: return _queixo() < parada - 0.25)).is_greater(0)


func test_outra_luta_comeca_sem_sobras() -> void:
	_virar()
	_passar(3)
	_cena.poderes.limpar()
	assert_bool(_kit().sobrou()).is_false()


## Quanto o queixo abriu em relacao a cabeca.
func _queixo() -> float:
	var c := _cena.bonecos[0].corpo
	return (c.junta("cabeca").basis.orthonormalized().inverse() * c.junta("queixo").basis.orthonormalized()).get_euler().x


func _virar() -> void:
	_cena.luta.lutadores[0].furia = 100.0
	_cena.luta.lutadores[0].recargas.fill(0)
	_cena.passo(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	assert_int(_ate(60, func() -> bool: return _cena.luta.lutadores[0].fera())).is_greater(0)
	_passar(1)


func _a_vista() -> Array:
	return _cena.bonecos[0]._corpos.map(func(c: CorpoOssos) -> bool: return c.esqueleto.is_visible_in_tree())


func _kit() -> MalditaVisao:
	return _cena.poderes._kits[&"maldita"]


func _desenho(nome: StringName) -> EfeitoVisao:
	for e: Efeito in _cena.poderes._ativos:
		if e.golpe.nome == nome:
			return _cena.poderes._ativos[e]
	return null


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
