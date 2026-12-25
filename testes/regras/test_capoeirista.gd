extends GdUnitTestSuite
## Kit do Capoeirista: rasteira, au, meia-lua, a ginga e a roda (008, US2).

const A := Comando.Acao
const E := Lutador.Estado


func test_rasteira_derruba_quem_esta_no_chao() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 1.8)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 30, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater_equal(8)
	assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(_poder(l, 0).dano, 0.1)


func test_rasteira_passa_por_baixo_de_quem_pulou() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 1.8)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 4)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PULO))
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_rasteira_pega_todos_em_volta() -> void:
	var l := AjudaLuta.luta_com_todos(["capoeirista"], [0, 1, 1])
	l.lutadores[0].posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3(0, 0, -1.8)
	l.lutadores[2].posicao = Vector3(0, 0, 1.8)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.pedir(A.PODER_1) })
	AjudaLuta.passar_todos(l, 30)
	assert_float(l.lutadores[1].vida).is_less(1000.0)
	assert_float(l.lutadores[2].vida).is_less(1000.0)


func test_au_vai_para_o_lado_pedido() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 8.0)
	var de := l.lutadores[0].posicao
	var lado := AjudaLuta.pedir(A.PODER_2, Vector2(1, 0))
	l.avancar(lado, AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 1).preparo + _poder(l, 1).ativo, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(l.lutadores[0].posicao.x - de.x).is_equal_approx(_poder(l, 1).impulso, 0.4)
	assert_float(absf(l.lutadores[0].posicao.z - de.z)).is_less(0.3)


func test_au_sem_direcao_vai_para_o_inimigo_e_sai_chutando() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 5.0)
	var p := _poder(l, 1)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, p.preparo + p.ativo + 1)
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("au_chute")
	AjudaLuta.passar(l, 20)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(p.filho.dano, 0.1)


func test_tiro_passa_por_ele_no_meio_do_au() -> void:
	for com_au: bool in [true, false]:
		var l := AjudaLuta.luta_com_todos(["medica", "capoeirista"], [0, 1])
		l.lutadores[0].posicao = Vector3(0, 0, 5)
		l.lutadores[1].posicao = Vector3(0, 0, -5)
		AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.pedir(A.PODER_1) })
		AjudaLuta.ate(l, 60, func() -> bool: return not l.efeitos.is_empty() and l.efeitos[0].posicao.distance_to(l.lutadores[1].posicao) < 6.5)
		AjudaLuta.passar_todos(l, 1, { 1: AjudaLuta.pedir(A.PODER_2 if com_au else A.NENHUMA, Vector2(0, 1)) })
		AjudaLuta.passar_todos(l, 40)
		assert_bool(l.lutadores[1].vida < 1000.0).is_equal(not com_au)


func test_soco_ainda_pega_no_meio_do_au() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 1.6)
	l.avancar(AjudaLuta.pedir(A.PODER_2, Vector2(0, -1)), AjudaLuta.pedir())
	AjudaLuta.passar(l, 8)
	Combate.golpear(l, l.lutadores[1], l.lutadores[1].dados.leves[0])
	AjudaLuta.ate(l, 14, func() -> bool: return l.lutadores[0].vida < 1000.0)
	assert_float(l.lutadores[0].vida).is_less(1000.0)


func test_meia_lua_quebra_a_defesa_segurada_ha_muito_tempo() -> void:
	for caso: Array in [[KitCapoeirista.SEGURADA + 10, true], [2, false]]:
		var l := AjudaLuta.luta_com("capoeirista", 1.8)
		var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
		var p := _poder(l, 2)
		if caso[1]:
			AjudaLuta.passar(l, caso[0], null, guarda)
			l.avancar(AjudaLuta.pedir(A.PODER_3), guarda)
		else:
			l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
			AjudaLuta.passar(l, p.preparo - 10)
		var avisou := false
		for i in 30:
			l.avancar(AjudaLuta.pedir(), guarda)
			avisou = avisou or l.eventos.any(func(e: Evento) -> bool: return e.nome == &"quebrou")
		var tirou := 1000.0 - l.lutadores[1].vida
		assert_bool(avisou).is_equal(caso[1])
		if caso[1]:
			assert_float(tirou).is_equal_approx(p.dano, 0.1)
		else:
			assert_float(tirou).is_equal_approx(p.dano * l.gerais.defesa_passa_poder, 0.1)


func test_golpes_diferentes_em_seguida_doem_cada_vez_mais() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 1.8)
	var eu := l.lutadores[0]
	var ganho: Array[float] = []
	for golpe: DadosGolpe in [_poder(l, 0), _poder(l, 2), eu.dados.pesado]:
		ganho.append(_bater(l, golpe) / golpe.dano)
	assert_float(ganho[0]).is_equal_approx(1.0, 0.001)
	assert_float(ganho[1]).is_equal_approx(1.0 + KitCapoeirista.POR_GINGA, 0.001)
	assert_float(ganho[2]).is_equal_approx(1.0 + 2 * KitCapoeirista.POR_GINGA, 0.001)
	assert_int(eu.ginga).is_equal(3)


func test_repetir_acaba_com_a_ginga() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 1.8)
	var eu := l.lutadores[0]
	_bater(l, _poder(l, 0))
	_bater(l, eu.dados.pesado)
	assert_float(_bater(l, eu.dados.pesado) / eu.dados.pesado.dano).is_equal_approx(1.0, 0.001)
	assert_int(eu.ginga).is_equal(1)
	# Os quatro leves contam como um golpe so.
	_bater(l, eu.dados.leves[0])
	_bater(l, eu.dados.leves[1])
	assert_int(eu.ginga).is_equal(1)


func test_ginga_tem_teto_e_some_se_ele_para() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 1.8)
	var eu := l.lutadores[0]
	var golpes: Array[DadosGolpe] = [eu.dados.pesado, _poder(l, 0), eu.dados.leves[0], _poder(l, 1).filho, _poder(l, 2), eu.dados.aereo]
	for golpe in golpes:
		_bater(l, golpe)
	assert_int(eu.ginga).is_equal(KitCapoeirista.TETO)
	l.lutadores[1].posicao = Vector3(0, 0, -11)
	AjudaLuta.passar(l, KitCapoeirista.DURA + 20)
	assert_int(eu.ginga).is_equal(0)


func test_varios_no_mesmo_golpe_contam_uma_vez() -> void:
	var l := AjudaLuta.luta_com_todos(["capoeirista"], [0, 1, 1])
	l.lutadores[0].posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3(0, 0, -1.8)
	l.lutadores[2].posicao = Vector3(0, 0, 1.8)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.pedir(A.PODER_1) })
	AjudaLuta.passar_todos(l, 30)
	assert_int(l.lutadores[0].ginga).is_equal(1)
	assert_float(l.lutadores[1].vida).is_equal_approx(l.lutadores[2].vida, 0.01)


func test_so_ele_ginga() -> void:
	var l := AjudaLuta.luta_com("ronin", 1.8)
	_bater(l, l.lutadores[0].dados.pesado)
	assert_int(l.lutadores[0].ginga).is_equal(0)


func test_ninguem_sai_da_roda() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 4.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return _roda(l) != null)).is_greater(8)
	var roda := _roda(l)
	var foge := AjudaLuta.pedir(A.DASH, Vector2(0, -1))
	var maior := 0.0
	while _roda(l) != null:
		l.lutadores[1].vida = 1000.0
		l.avancar(AjudaLuta.pedir(), foge if l.passo % 20 == 0 else AjudaLuta.pedir(A.NENHUMA, Vector2(0, -1)))
		if _roda(l):
			maior = maxf(maior, Alvo.plano(l.lutadores[1].posicao - roda.posicao).length())
	assert_float(maior).is_between(roda.raio - 1.0, roda.raio - l.gerais.raio_corpo + 0.01)
	# Acabou: da para sair.
	AjudaLuta.passar(l, 120, null, AjudaLuta.pedir(A.NENHUMA, Vector2(0, -1)))
	assert_float(Alvo.plano(l.lutadores[1].posicao - roda.posicao).length()).is_greater(roda.raio)


func test_quem_ficou_de_fora_nao_e_puxado() -> void:
	var l := AjudaLuta.luta_com_todos(["capoeirista"], [0, 1, 1])
	l.lutadores[0].posicao = Vector3.ZERO
	l.lutadores[1].posicao = Vector3(0, 0, -3)
	l.lutadores[2].posicao = Vector3(0, 0, 10)
	l.lutadores[0].especial = 100.0
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.ESPECIAL) })
	AjudaLuta.passar_todos(l, 100, { 0: AjudaLuta.travado(1) })
	assert_float(l.lutadores[2].posicao.z).is_equal_approx(10.0, 0.01)


func test_parado_na_roda_leva_todos_os_chutes() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 4.0)
	var p := l.lutadores[0].dados.especial
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	var chutes := 0
	for i in p.duracao() + 40:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
		for e in l.eventos:
			chutes += 1 if e.tipo == Evento.Tipo.ACERTO and e.nome == &"roda" else 0
	assert_int(chutes).is_equal(p.batidas)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(p.dano, 1.0)
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)
	assert_array(l.efeitos).is_empty()


func test_quem_anda_a_cada_aviso_escapa_dos_chutes() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 4.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	for i in l.lutadores[0].dados.especial.duracao() + 40:
		var chute: Efeito = null
		for e in l.efeitos:
			if e.tipo == Efeito.Tipo.CHUTE:
				chute = e
		var foge := Vector2.ZERO
		if chute:
			# De lado em relacao a ele, para o lado em que sobra roda.
			var ate := Alvo.plano(chute.posicao - l.lutadores[0].posicao)
			var lado := Vector2(-ate.z, ate.x).normalized() if ate.length() > 0.1 else Vector2(1, 0)
			var meio := Alvo.plano(_roda(l).posicao - chute.posicao)
			foge = lado if lado.dot(Vector2(meio.x, meio.z)) >= 0.0 else -lado
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.NENHUMA, foge))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_ele_vai_ate_o_lugar_do_chute() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 6.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.ate(l, 90, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_float(l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao)).is_less(2.0)


func test_roda_no_telhado_nao_prende_quem_caiu_no_vao() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 3.0)
	l.config.mapa = Mapas.carregar("telhados_cidade")
	l.config.mapa.preparar()
	for i in 2:
		l.lutadores[i].posicao = l.config.mapa.lugares[0] + Vector3(0, 0, -1.2 * i)
		l.lutadores[i].seguro = l.lutadores[i].posicao
	AjudaLuta.passar(l, 3)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	for i in 240:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0).rotated(i * 0.02)))
		assert_bool(l.lutadores[1].posicao.is_finite()).is_true()
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)


func test_fim_de_round_apaga_a_roda_e_a_ginga() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 4.0)
	l.lutadores[0].ginga = 3
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return _roda(l) != null)
	l.partida.preparar_round(l)
	assert_array(l.efeitos).is_empty()
	assert_int(l.lutadores[0].ginga).is_equal(0)


## Dano de um golpe dele, com o outro de pe e fora de qualquer combo.
func _bater(l: Luta, golpe: DadosGolpe) -> float:
	var de := l.lutadores[0]
	var em := l.lutadores[1]
	em.mudar(E.LIVRE)
	em.vida = 1000.0
	em.posicao.y = 0.0
	Combate.golpear(l, de, golpe)
	Combate.atingir(l, de, em, golpe, Vector3.UP, Vector3.FORWARD, golpe.dano)
	return 1000.0 - em.vida


func _roda(l: Luta) -> Efeito:
	for e in l.efeitos:
		if e.tipo == Efeito.Tipo.RODA:
			return e
	return null


func _poder(l: Luta, i: int) -> DadosPoder:
	return l.lutadores[0].dados.poderes[i]


func test_golpe_de_combo_conta_como_diferente_e_leve_depois_da_pausa_nao() -> void:
	var l := AjudaLuta.luta_com("capoeirista", 1.8)
	var d := l.lutadores[0].dados
	_bater(l, d.leves[0])
	_bater(l, d.leve_ritmo)
	assert_int(l.lutadores[0].ginga).override_failure_message("leve com pausa ainda e leve").is_equal(1)
	_bater(l, d.combos[0].golpe)
	_bater(l, d.combos[1].golpe)
	assert_int(l.lutadores[0].ginga).is_equal(3)
