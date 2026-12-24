extends GdUnitTestSuite
## Visual da Invocadora (006, T006): lanca, coleiras, feras e condicoes.

const A := Comando.Acao

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = ["invocadora", "elementos"] as Array[String]
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	_cena.luta.lutadores[0].posicao = Vector3(0, 0, 4)
	_cena.luta.lutadores[1].posicao = Vector3(0, 0, -4)
	_passar(6)


func test_toda_fera_tem_as_partes_e_pisa_no_chao(qual: String, test_parameters := [["lobo"], ["urso"], ["unica"]]) -> void:
	var b: Bicho = auto_free(Bicho.new(qual))
	add_child(b)
	assert_int(b.triangulos()).is_between(6000, 30000)
	for passo in 90:
		b.andar(8.0, 1.0 / 60.0)
		assert_float(b.pata_mais_baixa()).override_failure_message("%s no quadro %d" % [qual, passo]).is_between(-0.12, 0.25)


func test_a_fera_aparece_onde_a_regra_diz_e_some_com_ela(acao: Comando.Acao, nome: StringName, test_parameters := [[A.PODER_2, &"lobo"], [A.PODER_3, &"urso"]]) -> void:
	_cena.passo(AjudaLuta.pedir(acao), AjudaLuta.pedir())
	_passar(40)
	var e := KitInvocadora.dela(_cena.luta, 0, nome)
	assert_object(e).is_not_null()
	var v: EfeitoVisao = _cena.poderes._ativos[e]
	assert_float(v.global_position.distance_to(e.posicao)).is_less(0.4)
	# Olha para onde anda.
	assert_float((-v.global_transform.basis.z).normalized().dot(e.direcao)).is_greater(0.5)
	e.vida = 0.0
	_passar(60)
	assert_bool(v.visible).is_false()


func test_a_coleira_voa_da_mao_antes_da_fera_nascer() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	var preparo := _cena.luta.lutadores[0].dados.poderes[1].preparo
	_passar(preparo - 3)
	assert_bool(_kit().coleira(0).visible).is_true()
	_passar(12)
	assert_bool(_kit().coleira(0).visible).is_false()


func test_a_lanca_sai_das_costas_e_volta_quando_recarrega() -> void:
	assert_float(_cena.bonecos[0].corpo.guardada("lanca")).is_equal_approx(1.0, 0.01)
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	_passar(6)
	assert_bool(_kit().lanca(0).visible).is_true()
	assert_float(_cena.bonecos[0].corpo.guardada("lanca")).is_less(0.5)
	_passar(20)
	assert_bool(_kit().lanca(0).visible).is_false()
	assert_float(_cena.bonecos[0].corpo.guardada("lanca")).is_equal_approx(0.0, 0.02)
	_passar(_cena.luta.lutadores[0].recargas[0] + 30)
	assert_float(_cena.bonecos[0].corpo.guardada("lanca")).is_equal_approx(1.0, 0.02)


func test_a_lanca_voa_de_ponta_para_a_frente_e_na_mao_tambem_aponta() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	_passar(8)
	assert_float(_rumo(_kit().lanca(0)).z).is_less(-0.8)
	_passar(8)
	var no: Node3D = _cena.poderes._ativos.values()[0]
	assert_float(_rumo(no.find_children("*", "MeshInstance3D", true, false)[0]).z).is_less(-0.95)


## Para onde a ponta olha no mundo: a haste vai mais longe para esse lado.
func _rumo(m: MeshInstance3D) -> Vector3:
	var caixa := m.mesh.get_aabb()
	var eixo := caixa.get_longest_axis()
	var ponta := 1.0 if absf(caixa.end.dot(eixo)) > absf(caixa.position.dot(eixo)) else -1.0
	return (m.global_basis * eixo * ponta).normalized()


func test_quem_esta_marcado_tem_sinal_no_chao_ate_a_marca_acabar() -> void:
	var c := _cena.poderes.condicoes
	assert_bool(c.sinal(1).visible).is_false()
	_cena.luta.lutadores[1].marca = 40
	_passar(3)
	assert_bool(c.sinal(1).visible).is_true()
	assert_bool(c.sinal(0).visible).is_false()
	_passar(60)
	assert_bool(c.sinal(1).visible).is_false()


func test_o_especial_mostra_a_fera_unica_atravessando() -> void:
	var l := _cena.luta.lutadores[0]
	l.especial = 100.0
	_cena.passo(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	var viu := false
	for i in 120:
		_passar(1)
		for e: Efeito in _cena.poderes._ativos:
			viu = viu or e.golpe.nome == &"fera_unica"
	assert_bool(viu).is_true()


func test_luta_nova_comeca_sem_nada_da_antiga() -> void:
	_cena.passo(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	_cena.luta.lutadores[1].marca = 200
	_passar(20)
	_cena.poderes.limpar()
	assert_bool(_kit().coleira(0).visible).is_false()
	assert_bool(_kit().lanca(0).visible).is_false()
	assert_bool(_cena.poderes.condicoes.sinal(1).visible).is_false()


func _kit() -> InvocadoraVisao:
	return _cena.poderes._kits[&"invocadora"]


func _passar(passos: int) -> void:
	for i in passos:
		_cena.passo(AjudaLuta.pedir(), AjudaLuta.pedir())
		_cena._process(1.0 / 60.0)
