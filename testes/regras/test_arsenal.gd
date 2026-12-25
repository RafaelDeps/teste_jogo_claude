extends GdUnitTestSuite
## Kit do Arsenal (T087).

const A := Comando.Acao
const E := Lutador.Estado


func test_escopeta_de_perto_machuca_mais_do_que_de_longe() -> void:
	var e := (load("res://dados/lutadores/arsenal.tres") as DadosLutador).poderes[0]
	assert_float(_tiro(1.4)).is_equal_approx(e.dano, 0.01)
	assert_float(_tiro(3.9)).is_between(e.dano_minimo, e.dano_minimo + 20.0)
	assert_float(_tiro(6.0)).is_equal(0.0)


func test_escopeta_empurra_o_proprio_arsenal() -> void:
	var l := AjudaLuta.luta_com("arsenal", 6.0)
	var antes := l.lutadores[0].posicao.z
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 30)
	assert_float(l.lutadores[0].posicao.z - antes).is_equal_approx(3.0, 0.1)


func test_marreta_avanca_e_arremessa() -> void:
	var l := AjudaLuta.luta_com("arsenal", 6.5)
	var m := l.lutadores[0].dados.poderes[1]
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, m.preparo - 1)
	assert_float(l.lutadores[0].posicao.z).is_equal_approx(3.25, 0.01)
	AjudaLuta.ate(l, 30, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_float(l.lutadores[1].vida).is_equal(1000.0 - m.dano)
	assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)


func test_marreta_no_vazio_anda_6_metros() -> void:
	var l := AjudaLuta.luta_com("arsenal", 10.0)
	l.lutadores[1].posicao = Vector3(0, 7.9, -11)
	l.lutadores[0].posicao = Vector3(0, 0, 8)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 45)
	assert_float(l.lutadores[0].posicao.z).is_equal_approx(2.0, 0.1)


func test_torreta_atira_sem_prender_e_acaba() -> void:
	var l := AjudaLuta.luta_com("arsenal", 5.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	var preso := 0
	for i in 420:
		AjudaLuta.passar(l, 1)
		preso += 1 if l.lutadores[1].estado != E.LIVRE else 0
	assert_int(preso).is_equal(0)
	var tiro := l.lutadores[0].dados.poderes[2].filho.dano
	assert_float(1000.0 - l.lutadores[1].vida).is_between(tiro * 10, tiro * 13)
	assert_int(l.efeitos.size()).is_equal(0)


func test_torreta_nasce_ao_lado_para_nao_sumir_atras_do_corpo() -> void:
	var l := AjudaLuta.luta_com("arsenal", 9.0)
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, 26)
	var ate := l.efeitos[0].posicao - eu.posicao
	assert_float(absf(ate.dot(eu.direcao.cross(Vector3.UP)))).is_greater_equal(1.0)
	assert_float(ate.dot(eu.direcao)).is_greater(0.5)


func test_torreta_pode_ser_destruida_no_soco() -> void:
	var l := AjudaLuta.luta_com("arsenal", 9.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, 26)
	var torreta := l.efeitos[0]
	assert_int(torreta.tipo).is_equal(Efeito.Tipo.TORRETA)
	# O inimigo encosta de lado: o golpe vira para a torreta porque ela esta mais perto.
	l.lutadores[1].posicao = torreta.posicao + Vector3(1.4, 0, 0)
	for i in 3:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.LEVE))
		AjudaLuta.passar(l, 20)
	assert_bool(torreta in l.efeitos).is_false()


func test_troca_quente_deixa_a_segunda_arma_mais_rapida_e_forte() -> void:
	var l := AjudaLuta.luta_com("arsenal", 1.6)
	var marreta := l.lutadores[0].dados.poderes[1]
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.ate(l, 30, func() -> bool: return l.lutadores[0].conectou)
	AjudaLuta.passar(l, 8)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.TROCA_QUENTE)).is_true()
	assert_int(l.lutadores[0].golpe_atual.preparo).is_equal(11)
	assert_float(l.lutadores[0].golpe_atual.dano).is_equal_approx(marreta.dano * 1.2, 0.01)


func test_arma_do_combo_conta_para_a_troca_quente() -> void:
	for caso: Array in [["L L P", "marreta", true], ["L L P", "escopeta", false], ["P ... P", "escopeta", true], ["L L L", "marreta", true], ["L L", "marreta", false]]:
		var l := AjudaLuta.luta_com("arsenal", 1.6)
		AjudaLuta.fazer(l, caso[0])
		AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[0].conectou)
		var poder: DadosPoder = l.lutadores[0].dados.poderes[0 if caso[1] == "escopeta" else 1]
		assert_bool(KitArsenal.escolher(l, l.lutadores[0], poder) != poder).override_failure_message(str(caso)).is_equal(caso[2])


func test_troca_quente_nunca_avisa_menos_de_8_passos() -> void:
	for p in (load("res://dados/lutadores/arsenal.tres") as DadosLutador).poderes:
		assert_int(p.quente().preparo).is_greater_equal(DadosPoder.AVISO_MINIMO)


func test_depois_de_30_passos_esfria() -> void:
	var l := AjudaLuta.luta_com("arsenal", 1.6)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 60)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.TROCA_QUENTE)).is_false()
	assert_int(l.lutadores[0].golpe_atual.preparo).is_equal(l.lutadores[0].dados.poderes[1].preparo)


func test_todas_as_armas_batem_8_vezes() -> void:
	var l := AjudaLuta.luta_com("arsenal", 5.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	var batidas := 0
	for i in 200:
		AjudaLuta.passar(l, 1)
		for e in l.eventos:
			batidas += 1 if e.tipo == Evento.Tipo.ACERTO and e.nome == &"todas_as_armas" else 0
	assert_int(batidas).is_equal(8)
	assert_float(1000.0 - l.lutadores[1].vida).is_greater_equal(l.lutadores[0].dados.especial.dano - 0.1)


func _tiro(distancia: float) -> float:
	var l := AjudaLuta.luta_com("arsenal", distancia)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 13)
	return 1000.0 - l.lutadores[1].vida
