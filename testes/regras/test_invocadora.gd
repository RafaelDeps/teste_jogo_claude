extends GdUnitTestSuite
## Kit da Invocadora: lanca, lobo, urso, coleira e a fera unica (006, US1).

const A := Comando.Acao
const E := Lutador.Estado
const LANCA := 0
const LOBO := 1
const URSO := 2


func test_lanca_machuca_sozinha_e_marca() -> void:
	var l := AjudaLuta.luta_com("invocadora", 6.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(_poder(l, LANCA).dano, 0.01)
	assert_bool(Condicoes.marcado(l, l.lutadores[1], l.lutadores[0])).is_true()


func test_lobo_corre_avisa_e_morde() -> void:
	var l := _com_fera(LOBO, 10.0)
	var lobo := _fera(l, &"lobo")
	var avisou := AjudaLuta.ate(l, 240, func() -> bool: return lobo.fase == KitInvocadora.AVISO)
	assert_int(avisou).is_greater(0)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	var bateu := AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_int(bateu).is_greater_equal(lobo.golpe.filho.preparo - 1)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(lobo.golpe.filho.dano, 0.01)


func test_quem_sai_do_lugar_no_aviso_escapa_da_mordida() -> void:
	var l := _com_fera(LOBO, 10.0)
	var lobo := _fera(l, &"lobo")
	AjudaLuta.ate(l, 240, func() -> bool: return lobo.fase == KitInvocadora.BOTE)
	l.lutadores[1].posicao += lobo.direcao.cross(Vector3.UP) * 3.0
	AjudaLuta.ate(l, 60, func() -> bool: return lobo.fase == KitInvocadora.DESCANSO)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_fera_machuca_mais_o_marcado() -> void:
	var l := _com_fera(LOBO, 8.0)
	Condicoes.marcar(l.lutadores[1], l.lutadores[0], 1000)
	AjudaLuta.ate(l, 300, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(_poder(l, LOBO).filho.dano * KitInvocadora.NO_MARCADO, 0.01)


func test_fera_prefere_o_marcado_ao_mais_perto() -> void:
	var l := AjudaLuta.luta_com_todos(["invocadora"], [0, 1, 2])
	l.lutadores[0].posicao = Vector3(0, 0, 6)
	l.lutadores[1].posicao = Vector3(3, 0, 2)
	l.lutadores[2].posicao = Vector3(-6, 0, -6)
	Condicoes.marcar(l.lutadores[2], l.lutadores[0], 1000)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.PODER_2) })
	for i in 300:
		AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1) })
		if l.lutadores[2].vida < 1000.0:
			break
	assert_float(l.lutadores[2].vida).is_less(1000.0)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_urso_fica_entre_ela_e_o_inimigo_e_segura_o_tiro() -> void:
	var l := AjudaLuta.luta_com_todos(["invocadora", "elementos"], [0, 1])
	l.lutadores[0].posicao = Vector3(0, 0, 5)
	l.lutadores[1].posicao = Vector3(0, 0, -5)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, 60)
	var urso := _fera(l, &"urso")
	assert_float(urso.posicao.z).is_between(1.5, 4.5)
	var vida := urso.vida
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PODER_1))
	AjudaLuta.passar(l, 60)
	assert_float(urso.vida).is_less(vida)
	assert_float(l.lutadores[0].vida).is_equal(1000.0)


func test_patada_do_urso_deixa_lento() -> void:
	var l := _com_fera(URSO, 3.0)
	AjudaLuta.ate(l, 200, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_int(l.lutadores[1].lento).is_greater(0)
	assert_float(Condicoes.ritmo(l.lutadores[1])).is_less(1.0)


func test_fera_apanha_e_quebra_e_o_poder_volta_inteiro() -> void:
	var l := _com_fera(URSO, 9.0)
	var urso := _fera(l, &"urso")
	AjudaLuta.passar(l, 90)
	assert_int(l.lutadores[0].recargas[URSO]).is_less(_poder(l, URSO).recarga)
	urso.vida = 1.0
	l.lutadores[1].posicao = urso.posicao + Vector3(0, 0, -1.4)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PESADO))
	AjudaLuta.ate(l, 40, func() -> bool: return not urso in l.efeitos)
	assert_bool(urso in l.efeitos).is_false()
	assert_int(l.lutadores[0].recargas[URSO]).is_greater_equal(_poder(l, URSO).recarga - 40)


func test_fera_vai_embora_sozinha() -> void:
	var l := _com_fera(LOBO, 10.0)
	l.lutadores[1].vida = 100000.0
	assert_int(l.efeitos.size()).is_equal(1)
	var andou := 0
	for i in 600:
		if l.efeitos.is_empty():
			break
		andou += 1 if l.pausa == 0 else 0
		AjudaLuta.passar(l, 1)
	# O passo em que ela nasce ja conta.
	assert_int(andou).is_equal(_poder(l, LOBO).efeito_passos - 1)


func test_nao_chama_a_mesma_fera_duas_vezes() -> void:
	var l := _com_fera(URSO, 10.0)
	l.lutadores[0].recargas[URSO] = 0
	assert_bool(Poder.pode(l, l.lutadores[0], A.PODER_3)).is_false()
	l.efeitos.clear()
	assert_bool(Poder.pode(l, l.lutadores[0], A.PODER_3)).is_true()


func test_coleira_recarrega_mais_depressa_com_fera_solta() -> void:
	var com := _com_fera(URSO, 10.0)
	var sem := AjudaLuta.luta_com("invocadora", 10.0)
	for l: Luta in [com, sem]:
		l.lutadores[0].recargas[LANCA] = 200
		AjudaLuta.passar(l, 60)
	assert_int(sem.lutadores[0].recargas[LANCA]).is_equal(140)
	assert_int(com.lutadores[0].recargas[LANCA]).is_between(118, 122)


func test_parry_na_mordida_derruba_a_fera_e_nao_expoe_ela() -> void:
	var l := _com_fera(LOBO, 8.0)
	var lobo := _fera(l, &"lobo")
	AjudaLuta.ate(l, 240, func() -> bool: return lobo.fase == KitInvocadora.BOTE)
	var vida := lobo.vida
	for i in 20:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.APARAR))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_float(lobo.vida).is_less(vida)
	assert_int(l.lutadores[0].estado).is_not_equal(E.EXPOSTO)


func test_fera_unica_atravessa_tres_vezes() -> void:
	var l := AjudaLuta.luta_com("invocadora", 6.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	var passagens := 0
	var acertos := 0
	for i in 260:
		AjudaLuta.passar(l, 1)
		for e in l.eventos:
			passagens += 1 if e.tipo == Evento.Tipo.EFEITO_NASCEU and e.nome == &"fera_unica" else 0
			acertos += 1 if e.tipo == Evento.Tipo.ACERTO and e.nome == &"fera_unica" else 0
	assert_int(passagens).is_equal(3)
	assert_int(acertos).is_between(1, 3)
	assert_int(l.efeitos.size()).is_equal(0)


func test_o_especial_junta_as_feras_que_estavam_soltas() -> void:
	var l := _com_fera(URSO, 8.0)
	l.lutadores[0].especial = 100.0
	AjudaLuta.passar(l, 30)
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, l.lutadores[0].dados.especial.preparo + 12)
	assert_int(l.lutadores[0].estado).is_equal(E.EM_ESPECIAL)
	assert_object(_fera(l, &"urso")).is_null()


func test_apostador_rouba_a_fera_unica() -> void:
	var l := AjudaLuta.luta_com_todos(["apostador", "invocadora"], [0, 1])
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	var dono := -1
	for i in 200:
		AjudaLuta.passar(l, 1)
		for e in l.efeitos:
			if e.golpe.nome == &"fera_unica":
				dono = e.dono
	assert_int(dono).is_equal(0)


func test_nos_telhados_a_fera_nunca_cai_e_chega_do_outro_lado() -> void:
	for nome: String in ["telhados_cidade", "telhados_japao"]:
		for semente in 3:
			var c := ConfigLuta.new()
			c.gerais = AjudaLuta.gerais()
			c.gerais.vida = 100000.0
			c.mapa = Mapas.carregar(nome)
			c.lutadores = [load("res://dados/lutadores/invocadora.tres"), AjudaLuta.lutador()]
			var l := Luta.new(c, semente)
			l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
			AjudaLuta.passar(l, 30)
			var lobo := _fera(l, &"lobo")
			for i in 380:
				AjudaLuta.passar(l, 1)
				assert_float(lobo.posicao.y).is_greater(c.mapa.queda_altura)
				assert_bool(is_finite(lobo.posicao.y)).is_true()
			assert_float(l.lutadores[1].vida).override_failure_message("%s: o lobo nao chegou" % nome).is_less(100000.0)


func test_fim_do_round_leva_as_feras() -> void:
	var l := _com_fera(LOBO, 10.0)
	l.partida.preparar_round(l)
	assert_int(l.efeitos.size()).is_equal(0)


func _com_fera(qual: int, distancia: float) -> Luta:
	var l := AjudaLuta.luta_com("invocadora", distancia)
	l.avancar(AjudaLuta.pedir((A.PODER_1 + qual) as A), AjudaLuta.pedir())
	AjudaLuta.ate(l, 40, func() -> bool: return not l.efeitos.is_empty())
	return l


func _fera(l: Luta, nome: StringName) -> Efeito:
	for e in l.efeitos:
		if e.golpe.nome == nome:
			return e
	return null


func _poder(l: Luta, i: int) -> DadosPoder:
	return l.lutadores[0].dados.poderes[i]


func test_fera_de_combo_nao_e_fera_solta() -> void:
	var l := AjudaLuta.luta_com("invocadora", 1.5)
	for c in l.lutadores[0].dados.combos:
		Combate.golpear(l, l.lutadores[0], c.golpe)
		for i in c.golpe.duracao():
			AjudaLuta.passar(l, 1)
			assert_object(KitInvocadora.dela(l, 0)).is_null()
			assert_bool(Poder.pode(l, l.lutadores[0], A.PODER_2)).is_true()
