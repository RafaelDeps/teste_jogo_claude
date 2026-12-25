extends GdUnitTestSuite
## Golpes proprios dos combos na tela (011, historia 3): cada um tem gesto, desenho e som so seus, e nada fica para tras.

const A := Comando.Acao
const E := Lutador.Estado

var _cena: LutaVisao


func after_test() -> void:
	LutaVisao.formato = Formatos.DUELO


func test_cada_golpe_tem_gesto_e_som_so_seus() -> void:
	var gestos := {}
	for quem in _com_lista():
		var d := _dados(quem)
		for c in d.combos:
			var nome := c.golpe.nome
			assert_bool(Poses.GOLPES.has(nome)).override_failure_message("%s sem gesto" % nome).is_true()
			var gesto := var_to_str(Poses.GOLPES.get(nome))
			assert_bool(gestos.has(gesto)).override_failure_message("%s repete o gesto de %s" % [nome, gestos.get(gesto)]).is_false()
			gestos[gesto] = nome
			assert_bool(String(nome) in SomLuta.NOMES).override_failure_message("%s sem som" % nome).is_true()


func test_quem_tem_lista_tem_golpes_comuns_so_seus() -> void:
	for quem in _com_lista():
		var d := _dados(quem)
		var dele: Dictionary = Poses.DE_QUEM.get(d.passiva, {})
		var faltam: Array[StringName] = []
		for no in d.arvore().nos:
			if no.golpe and not no.golpe is DadosAssinatura and not dele.has(no.golpe.nome) and not no.golpe.nome in faltam:
				faltam.append(no.golpe.nome)
		assert_array(faltam).override_failure_message("%s usa o gesto de todos em %s" % [quem, faltam]).is_empty()


func test_cada_golpe_mostra_alguma_coisa_e_guarda_no_fim() -> void:
	for quem in _com_lista():
		_montar([quem, "elementos"])
		for c in _dados(quem).combos:
			_soltar(0, c.golpe)
			var antes := _aparecendo()
			var mais := 0
			for i in c.golpe.preparo + c.golpe.ativo:
				_passar(1)
				mais = maxi(mais, _aparecendo() - antes)
			assert_int(mais).override_failure_message("%s nao mostra nada" % c.golpe.nome).is_greater(0)
			_passar(110)
			assert_int(_aparecendo()).override_failure_message("%s deixou algo na tela" % c.golpe.nome).is_less_equal(antes)
		_cena.free()


func test_nada_sobra_se_o_golpe_for_cortado_ou_a_luta_recomecar() -> void:
	for quem in _com_lista():
		_montar([quem, quem, quem, quem])
		var limpo := _aparecendo()
		for c in _dados(quem).combos:
			for lugar in 4:
				_soltar(lugar, c.golpe)
				_passar(c.golpe.preparo + 2)
				_cena.luta.lutadores[lugar].mudar(E.ATORDOADO, 30)
			_passar(70)
			assert_int(_aparecendo()).override_failure_message("%s cortado deixou algo" % c.golpe.nome).is_less_equal(limpo)
			for lugar in 4:
				_soltar(lugar, c.golpe)
			_passar(c.golpe.preparo + 2)
			_cena.poderes.limpar()
			for l in _cena.luta.lutadores:
				l.mudar(E.LIVRE)
			assert_int(_aparecendo()).override_failure_message("%s sobrou na luta nova" % c.golpe.nome).is_less_equal(limpo)
		_cena.free()


func test_o_braco_gigante_chega_onde_a_regra_diz() -> void:
	_montar(["apostador", "elementos"])
	var g := _golpe("apostador", "L L ... P")
	_soltar(0, g)
	_passar(g.preparo + 3)
	var l := _cena.luta.lutadores[0]
	var kit: ApostadorVisao = _cena.poderes._kits[&"apostador"]
	assert_float((kit.punho_do_braco(0) - l.posicao).dot(l.direcao)).is_between(g.alcance, g.alcance + g.raio + 0.6)


func test_a_sombra_repete_o_soco_e_nao_fica_parada_em_pe() -> void:
	_montar(["apostador", "elementos"])
	var g := _golpe("apostador", "L L L L")
	_soltar(0, g)
	_passar(g.preparo + g.intervalo + 3)
	var ossos: Skeleton3D = (_cena.poderes._kits[&"apostador"] as ApostadorVisao)._combos[0]._eco
	var pele: MeshInstance3D = ossos.get_child(0)
	assert_bool(ossos.is_visible_in_tree()).is_true()
	assert_object(pele.get_node_or_null(pele.skeleton)).is_same(ossos)
	var mao := ossos.find_bone("mao_d")
	assert_float(ossos.get_bone_global_pose(mao).origin.distance_to(ossos.get_bone_global_rest(mao).origin)).is_greater(0.4)


func test_a_mao_nasce_no_lugar_marcado() -> void:
	_montar(["apostador", "elementos"])
	var g := _golpe("apostador", "L L P")
	_soltar(0, g)
	_passar(g.preparo + 2)
	var kit: ApostadorVisao = _cena.poderes._kits[&"apostador"]
	var onde: Vector3 = kit.mao_do_chao(0)
	assert_float(Vector2(onde.x, onde.z).distance_to(Vector2(_cena.luta.lutadores[0].destino.x, _cena.luta.lutadores[0].destino.z))).is_less(0.3)


func test_a_arma_do_combo_sai_das_costas_e_volta() -> void:
	_montar(["arsenal", "elementos"])
	var kit: ArsenalVisao = _cena.poderes._kits[&"arsenal"]
	for c in _dados("arsenal").combos:
		var arma := String((c.golpe as DadosAssinatura).arma)
		_soltar(0, c.golpe)
		_passar(c.golpe.preparo)
		assert_str(kit.na_mao(0)).override_failure_message(c.golpe.nome).is_equal(arma)
		if _cena.bonecos[0].corpo.guardada(arma) > 0.0 or arma in ["escopeta", "marreta"]:
			assert_float(_cena.bonecos[0].corpo.guardada(arma)).is_equal_approx(0.0, 0.02)
		_passar(110)
		assert_str(kit.na_mao(0)).is_empty()
		for nas_costas: String in ["escopeta", "marreta", "torreta"]:
			assert_float(_cena.bonecos[0].corpo.guardada(nas_costas)).is_equal_approx(1.0, 0.01)


func _montar(nomes: Array) -> void:
	LutaVisao.escolhidos.assign(nomes)
	LutaVisao.formato = "todos" if nomes.size() == 4 else Formatos.DUELO
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	for l in _cena.luta.lutadores:
		_afastar(l)
	_passar(8)


## Longe um do outro: ninguem apanha e corta o golpe, nem depois de muito golpe que avanca.
func _afastar(l: Lutador) -> void:
	l.posicao = Vector3(6, 0, 0).rotated(Vector3.UP, TAU * l.indice / _cena.luta.lutadores.size())


## Pecas visiveis dos poderes, sem contar as bolotas nem a tinta do chao.
func _aparecendo() -> int:
	var n := 0
	for no in _cena.poderes.find_children("*", "MeshInstance3D", true, false):
		n += 1 if (no as MeshInstance3D).is_visible_in_tree() else 0
	return n


func _soltar(quem: int, golpe: DadosGolpe) -> void:
	var l := _cena.luta.lutadores[quem]
	l.mudar(E.LIVRE)
	_afastar(l)
	if golpe is DadosAssinatura and golpe.puxa:
		l.posicao.y = 2.5
	Combate.golpear(_cena.luta, l, golpe)


func _passar(n: int) -> void:
	for i in n:
		_cena.luta.partida.fase = Partida.Fase.LUTANDO
		_cena.luta.pausa = 0
		var parados: Array[Comando] = []
		for l in _cena.luta.lutadores:
			parados.append(AjudaLuta.pedir())
		_cena.passo_todos(parados)
		_cena._process(1.0 / 60.0)


func _golpe(quem: String, comando: String) -> DadosAssinatura:
	for c in _dados(quem).combos:
		if c.comando == comando:
			return c.golpe
	return null


func _com_lista() -> Array[String]:
	var nomes: Array[String] = []
	for nome: String in Escolha.LUTADORES:
		if not _dados(nome).combos.is_empty():
			nomes.append(nome)
	return nomes


func _dados(nome: String) -> DadosLutador:
	return load(LutaVisao.LUTADORES % nome)
