extends GdUnitTestSuite
## O Vocalista: vida devida, gutural, pedestal que vai e volta, sangria e o muro da morte (018).

const A := Comando.Acao
const E := Lutador.Estado


func test_a_ficha_e_valida() -> void:
	var d := _ficha()
	assert_array(d.validar()).is_empty()
	assert_array(d.poderes.map(func(p: DadosPoder) -> String: return p.nome)).is_equal(["gutural", "pedestal", "sangria"])
	assert_str(d.especial.nome).is_equal("muro")
	assert_int(d.combos.size()).is_equal(7)


# ---- vida devida ----

func test_todo_poder_custa_vida_que_fica_devida(i: int, test_parameters := [[0], [1], [2]]) -> void:
	var l := _luta(11.0)
	var ele := l.lutadores[0]
	var p := _ficha().poderes[i]
	l.avancar(AjudaLuta.pedir((A.PODER_1 + i) as A), AjudaLuta.pedir())
	AjudaLuta.passar(l, p.preparo - 1)
	assert_float(ele.vida).is_equal(1000.0)
	AjudaLuta.passar(l, 2)
	assert_float(p.custo).is_greater(20.0)
	assert_float(ele.vida).is_equal(1000.0 - p.custo)
	assert_float(ele.fiado).is_equal_approx(p.custo, 2.0)


func test_interrompido_no_preparo_nao_paga() -> void:
	var l := _luta(1.4)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[0].fiado).is_equal(0.0)


func test_acertar_devolve_parte_e_nunca_mais_do_que_deve() -> void:
	var l := _luta(1.4)
	var ele := l.lutadores[0]
	ele.vida = 800.0
	ele.fiado = 100.0
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_float(ele.vida).is_between(820.0, 899.0)
	var soma := ele.vida + ele.fiado
	assert_float(soma).is_between(880.0, 900.1)


func test_a_volta_para_no_que_ele_deve() -> void:
	var l := _luta(1.4)
	var ele := l.lutadores[0]
	ele.vida = 800.0
	ele.fiado = 15.0
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	assert_float(ele.vida).is_between(801.0, 815.1)
	assert_float(ele.fiado).is_equal(0.0)


func test_sem_acertar_a_divida_escorre() -> void:
	var l := _luta(11.0)
	var ele := l.lutadores[0]
	ele.fiado = 100.0
	ele.vida = 700.0
	AjudaLuta.passar(l, 60)
	assert_float(ele.fiado).is_between(40.0, 90.0)
	AjudaLuta.passar(l, 300)
	assert_float(ele.fiado).is_equal(0.0)
	assert_float(ele.vida).is_equal(700.0)


func test_quanto_mais_deve_mais_forte_bate_ate_um_limite() -> void:
	var tirou: Array[float] = []
	for deve: float in [0.0, 80.0, 160.0, 600.0]:
		var l := _luta(1.4)
		l.lutadores[0].vida = 400.0
		l.lutadores[0].fiado = deve
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
		AjudaLuta.passar(l, 14)
		tirou.append(1000.0 - l.lutadores[1].vida)
	assert_float(tirou[1]).is_greater(tirou[0])
	assert_float(tirou[2]).is_greater(tirou[1])
	assert_float(tirou[3] / tirou[0]).is_between(1.15, 1.3)
	assert_float(tirou[3] - tirou[2]).is_less(1.0)


func test_com_pouca_vida_o_poder_sai_e_nunca_o_derrota() -> void:
	for vida: float in [1.0, 25.0, 60.0]:
		var l := _luta(11.0)
		var ele := l.lutadores[0]
		ele.vida = vida
		l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
		AjudaLuta.passar(l, 30)
		assert_bool(ele.de_pe()).is_true()
		assert_float(ele.vida).is_greater_equal(minf(vida, KitVocalista.RESTA))
		assert_int(l.partida.fase).is_equal(Partida.Fase.LUTANDO)


func test_o_que_ele_gasta_nao_enche_a_barra_de_ninguem() -> void:
	var l := _luta(11.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, 30)
	assert_float(l.lutadores[0].especial).is_equal(0.0)
	assert_float(l.lutadores[1].especial).is_equal(0.0)


func test_round_novo_nao_deve_nada() -> void:
	var l := _luta(6.0)
	l.lutadores[0].fiado = 90.0
	l.partida.preparar_round(l)
	assert_float(l.lutadores[0].fiado).is_equal(0.0)


# ---- gutural ----

func test_o_grito_acerta_varias_vezes_e_joga_no_fim() -> void:
	var l := _luta(3.5)
	var p := _ficha().poderes[0]
	assert_int(p.preparo).is_greater_equal(14)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	var acertos := 0
	for i in p.duracao():
		AjudaLuta.passar(l, 1)
		acertos += l.eventos.filter(func(e: Evento) -> bool: return e.tipo == Evento.Tipo.ACERTO).size()
	assert_int(acertos).is_equal(p.batidas)
	assert_int(l.lutadores[1].estado).is_in([E.ARREMESSADO, E.LEVANTANDO])
	assert_float(1000.0 - l.lutadores[1].vida).is_between(p.dano, p.dano * 1.25)


func test_o_grito_so_pega_dentro_do_cone(onde: Vector3, pega: bool, test_parameters := [[Vector3(0, 0, -4), true], [Vector3(1.2, 0, -4), true], [Vector3(4, 0, -2), false], [Vector3(0, 0, 4), false], [Vector3(0, 0, -9), false]]) -> void:
	var l := _luta(4.0)
	var ele := l.lutadores[0]
	ele.posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3(0, 0, -4)
	l.avancar(_solto(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 5, _solto())
	ele.direcao = Vector3.FORWARD
	l.lutadores[1].posicao = onde
	AjudaLuta.passar(l, 40, _solto())
	assert_bool(l.lutadores[1].vida < 1000.0).is_equal(pega)


func test_ele_vira_o_grito_devagar() -> void:
	var l := _luta(6.0)
	var ele := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, _ficha().poderes[0].preparo + 1)
	var antes := ele.direcao
	var lado := antes.cross(Vector3.UP)
	AjudaLuta.passar(l, 20, AjudaLuta.pedir(A.NENHUMA, Vector2(lado.x, lado.z)))
	assert_float(rad_to_deg(antes.angle_to(ele.direcao))).is_between(20.0, 45.0)


func test_parede_segura_o_grito_e_o_pedestal(poder: int, test_parameters := [[A.PODER_1], [A.PODER_2]]) -> void:
	var l := _luta(5.0)
	l.config.mapa = _parede()
	l.lutadores[0].posicao = Vector3(-2.5, 0, 0)
	l.lutadores[1].posicao = Vector3(2.5, 0, 0)
	l.avancar(AjudaLuta.pedir(poder as A), AjudaLuta.pedir())
	AjudaLuta.passar(l, 60)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_aparado_o_grito_para_e_ele_fica_aberto() -> void:
	var l := _luta(3.0)
	var p := _ficha().poderes[0]
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, p.preparo - 4)
	AjudaLuta.aparar(l, 8)
	assert_int(l.lutadores[0].estado).is_equal(E.EXPOSTO)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_a_defesa_segura_o_grito() -> void:
	var l := _luta(3.0)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	l.avancar(AjudaLuta.pedir(A.PODER_1), guarda)
	AjudaLuta.passar(l, 70, null, guarda)
	assert_int(l.lutadores[1].estado).is_equal(E.DEFENDENDO)
	assert_float(1000.0 - l.lutadores[1].vida).is_less(_ficha().poderes[0].dano * 0.4)


# ---- pedestal ----

func test_o_pedestal_acerta_finca_e_espera() -> void:
	var l := _luta(6.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(12)
	AjudaLuta.passar(l, 10)
	var m := KitVocalista.mastro_de(l, 0)
	assert_object(m).is_not_null()
	assert_int(m.fase).is_equal(KitVocalista.Mastro.FINCADO)
	assert_float(m.posicao.y).is_equal_approx(0.0, 0.01)


func test_chamado_ele_volta_e_traz_quem_esta_no_caminho() -> void:
	var l := _luta(11.0)
	var ele := l.lutadores[0]
	var outro := l.lutadores[1]
	outro.posicao += Vector3(5, 0, 0)
	l.avancar(_solto(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 70, _solto())
	assert_float(outro.vida).is_equal(1000.0)
	var m := KitVocalista.mastro_de(l, 0)
	outro.posicao = ele.posicao.lerp(m.posicao, 0.6)
	var longe := outro.posicao.distance_to(ele.posicao)
	l.avancar(_solto(A.PODER_2), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return KitVocalista.mastro_de(l, 0) == null)).is_greater(5)
	AjudaLuta.passar(l, 8)
	assert_float(outro.vida).is_less(1000.0)
	assert_float(outro.posicao.distance_to(ele.posicao)).is_less(longe - 1.5)
	assert_int(ele.recargas[1]).is_greater(150)


func test_esquecido_ele_volta_sozinho_sem_ferir() -> void:
	var l := _luta(11.0)
	l.lutadores[1].posicao += Vector3(5, 0, 0)
	l.avancar(_solto(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 70, _solto())
	var m := KitVocalista.mastro_de(l, 0)
	l.lutadores[1].posicao = l.lutadores[0].posicao.lerp(m.posicao, 0.5)
	assert_int(AjudaLuta.ate(l, 400, func() -> bool: return KitVocalista.mastro_de(l, 0) == null)).is_greater(100)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.lutadores[0].recargas[1]).is_greater(100)


func test_golpe_com_o_pedestal_o_traz_para_a_mao() -> void:
	var l := _luta(11.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 70)
	assert_object(KitVocalista.mastro_de(l, 0)).is_not_null()
	for c in _ficha().combos:
		if (c.golpe as DadosAssinatura).arma == &"pedestal":
			Combate.golpear(l, l.lutadores[0], c.golpe)
			break
	AjudaLuta.passar(l, 2)
	assert_object(KitVocalista.mastro_de(l, 0)).is_null()
	assert_int(l.lutadores[0].recargas[1]).is_greater(150)


func test_derrotado_o_pedestal_some() -> void:
	var l := _luta(11.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	l.pausa = 0
	l.lutadores[0].mudar(E.DERROTADO)
	AjudaLuta.passar(l, 2)
	assert_object(KitVocalista.mastro_de(l, 0)).is_null()


func test_em_cima_do_vao_ele_volta_na_hora() -> void:
	var l := _luta(6.0)
	l.config.mapa = _ilha()
	l.lutadores[0].posicao = Vector3(0, 0, 0)
	l.lutadores[1].posicao = Vector3(0, 0, 2.4)
	l.avancar(_solto(A.PODER_2), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 90, func() -> bool: return l.passo > 30 and KitVocalista.mastro_de(l, 0) == null, _solto())).is_greater(0)
	assert_int(l.lutadores[0].recargas[1]).is_greater(100)


# ---- sangria ----

func test_a_sangria_empurra_quem_esta_em_volta() -> void:
	var l := AjudaLuta.luta_com_todos(["vocalista"], [0, 1, 1])
	l.lutadores[0].posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3(0, 0, 1.8)
	l.lutadores[2].posicao = Vector3(0, 0, -1.8)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.PODER_3) })
	AjudaLuta.passar_todos(l, 40)
	for i in [1, 2]:
		assert_float(l.lutadores[i].vida).is_less(1000.0)
		assert_float(l.lutadores[i].posicao.length()).is_greater(2.8)
	# Quem deve ja acertou com ela: volta parte, ou tudo se pegou dois.
	assert_float(l.lutadores[0].vida).is_between(1000.0 - _ficha().poderes[2].custo + 10.0, 1000.0)


# ---- muro da morte ----

func test_o_risco_avisa_antes_de_o_muro_correr() -> void:
	var l := _luta(6.0)
	assert_int(_ficha().especial.estopim).is_greater_equal(40)
	_especial(l)
	assert_int(AjudaLuta.ate(l, 200, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(60)


func test_quem_fica_e_esmagado_no_meio() -> void:
	var l := _luta(6.0)
	_especial(l)
	AjudaLuta.passar(l, 130)
	var p := _ficha().especial
	assert_float(1000.0 - l.lutadores[1].vida).is_greater(p.dano * 0.95)


func test_a_parede_de_gente_leva_quem_encontra_ate_o_meio() -> void:
	var l := _luta(6.0)
	var outro := l.lutadores[1]
	_especial(l)
	AjudaLuta.ate(l, 60, func() -> bool: return _muro(l) != null)
	var m := _muro(l)
	var eixo := m.direcao.cross(Vector3.UP)
	outro.posicao = m.posicao + eixo * 4.5
	var levado := false
	for i in 90:
		AjudaLuta.passar(l, 1)
		levado = levado or l.eventos.any(func(e: Evento) -> bool: return e.nome == &"muro_bateu") and absf((outro.posicao - m.posicao).dot(eixo)) < 2.3
	assert_bool(levado).is_true()
	assert_float(1000.0 - outro.vida).is_greater(_ficha().especial.dano)


func test_sai_pelas_pontas_ou_pelo_alto(onde: Vector2, alto: float, test_parameters := [[Vector2(4.8, 0), 0.0], [Vector2(-4.8, 3), 0.0], [Vector2(0, 0), 3.0]]) -> void:
	var l := _luta(6.0)
	var outro := l.lutadores[1]
	_especial(l)
	AjudaLuta.ate(l, 60, func() -> bool: return _muro(l) != null)
	var m := _muro(l)
	for i in 100:
		outro.posicao = m.posicao + m.direcao * onde.x + m.direcao.cross(Vector3.UP) * onde.y + Vector3.UP * alto
		outro.velocidade = Vector3.ZERO
		AjudaLuta.passar(l, 1)
	assert_float(outro.vida).is_equal(1000.0)


func test_a_defesa_diminui_o_esmago() -> void:
	var l := _luta(6.0)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	_especial(l)
	AjudaLuta.passar(l, 130, null, guarda)
	assert_float(1000.0 - l.lutadores[1].vida).is_between(50.0, _ficha().especial.dano * 0.5)


func test_o_sombra_rouba_o_muro_e_nao_deve_nada() -> void:
	var l := AjudaLuta.luta_com_todos(["apostador", "vocalista"], [0, 1])
	l.lutadores[0].posicao = Vector3(-3, 0, 0)
	l.lutadores[1].posicao = Vector3(3, 0, 0)
	l.lutadores[0].especial = 100.0
	l.lutadores[0].vida = 500.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 330)
	assert_float(1000.0 - l.lutadores[1].vida).is_greater(200.0)
	assert_float(l.lutadores[0].fiado).is_equal(0.0)
	assert_float(l.lutadores[0].vida).is_equal(500.0)


func _especial(l: Luta) -> void:
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())


func _muro(l: Luta) -> Efeito:
	for e in l.efeitos:
		if e.tipo == Efeito.Tipo.MURO:
			return e
	return null


func _solto(acao := A.NENHUMA) -> Comando:
	var c := AjudaLuta.solto(Vector3.FORWARD)
	c.apertar(acao)
	return c


func _ficha() -> DadosLutador:
	return load("res://dados/lutadores/vocalista.tres")


func _luta(distancia: float) -> Luta:
	return AjudaLuta.luta_com("vocalista", distancia)


func _parede() -> DadosMapa:
	var m := DadosMapa.new()
	var b := BlocoMapa.new()
	b.tamanho = Vector3(1, 4, 8)
	m.blocos = [b]
	m.preparar()
	return m


func _ilha() -> DadosMapa:
	var m := DadosMapa.new()
	m.tem_chao = false
	var b := BlocoMapa.new()
	b.redondo = true
	b.tamanho = Vector3(6, 1, 6)
	b.centro = Vector3(0, -1, 0)
	m.blocos = [b]
	m.preparar()
	return m
