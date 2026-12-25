extends GdUnitTestSuite
## Kit do DJ: grave, scratch, caixa de som, no ritmo e o drop (006, US2).

const A := Comando.Acao
const E := Lutador.Estado


func test_grave_cresce_pelo_chao_e_empurra_uma_vez() -> void:
	var l := AjudaLuta.luta_com("dj", 5.0)
	var p := _poder(l, 0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	var levou := AjudaLuta.ate(l, 90, func() -> bool: return l.lutadores[1].vida < 1000.0)
	assert_int(levou).is_greater(p.preparo + int((5.0 - 1.5) / p.velocidade_tiro * 60.0) - 3)
	var vida := l.lutadores[1].vida
	var onde := l.lutadores[1].posicao.z
	AjudaLuta.passar(l, 60)
	assert_float(l.lutadores[1].posicao.z).is_less(onde - 1.0)
	assert_float(l.lutadores[1].vida).is_equal(vida)


func test_quem_pula_o_grave_nao_leva() -> void:
	var l := AjudaLuta.luta_com("dj", 5.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.ate(l, 90, func() -> bool: return _anel(l) != null and _anel(l).raio > 3.0)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PULO))
	AjudaLuta.passar(l, 60)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_scratch_mostra_o_lugar_e_puxa_para_onde_estava_dois_segundos_antes() -> void:
	var l := AjudaLuta.luta_com("dj", 6.0)
	var antes := l.lutadores[1].posicao
	var anda := AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0))
	AjudaLuta.passar(l, 50, null, anda)
	AjudaLuta.passar(l, 30)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return _eco(l) != null)
	var eco := _eco(l)
	assert_float(eco.posicao.distance_to(antes)).is_less(1.0)
	assert_float(l.lutadores[1].posicao.distance_to(antes)).is_greater(5.0)
	AjudaLuta.passar(l, eco.golpe.estopim + Movimento.PASSOS_RECUO + eco.golpe.pausa_impacto + 4)
	assert_float(l.lutadores[1].posicao.distance_to(eco.posicao)).is_less(0.8)
	assert_float(l.lutadores[1].vida).is_less(1000.0)


func test_dash_ou_defesa_na_hora_escapa_do_scratch() -> void:
	for defende: bool in [true, false]:
		var l := AjudaLuta.luta_com("dj", 6.0)
		AjudaLuta.passar(l, 50, null, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
		l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
		AjudaLuta.ate(l, 60, func() -> bool: return _eco(l) != null)
		var eco := _eco(l)
		AjudaLuta.passar(l, eco.golpe.estopim - 3)
		var onde := l.lutadores[1].posicao
		if defende:
			AjudaLuta.passar(l, 12, null, AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true))
		else:
			l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.DASH, Vector2(1, 0)))
			AjudaLuta.passar(l, 12)
		assert_float(l.lutadores[1].posicao.distance_to(eco.posicao)).is_greater(onde.distance_to(eco.posicao) - 0.6)


func test_rastro_so_existe_se_alguem_tem_scratch() -> void:
	var l := AjudaLuta.luta_com("tinta", 6.0)
	AjudaLuta.passar(l, 10)
	assert_array(l.rastro).is_empty()


func test_caixa_bate_no_ritmo_com_aviso_e_quebra() -> void:
	var l := AjudaLuta.luta_com("dj", 9.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return _caixa(l) != null)
	var caixa := _caixa(l)
	l.lutadores[1].posicao = caixa.posicao + Vector3(0, 0, -1.6)
	var batidas := 0
	for i in 400:
		AjudaLuta.passar(l, 1)
		l.lutadores[1].posicao = caixa.posicao + Vector3(0, 0, -1.6)
		for e in l.eventos:
			if e.tipo == Evento.Tipo.EFEITO_NASCEU and e.nome == caixa.golpe.filho.nome:
				batidas += 1
				assert_bool(KitDj.no_tempo(l.passo)).is_true()
				# Nao bate assim que cai.
				assert_int(caixa.idade).is_greater_equal(30)
	assert_int(batidas).is_between(3, 6)
	assert_float(l.lutadores[1].vida).is_less(1000.0)
	caixa.vida = 1.0
	Efeitos.ferir_quebraveis(l, l.lutadores[1], caixa.posicao, 1.0, 5.0)
	AjudaLuta.passar(l, 1)
	assert_object(_caixa(l)).is_null()


func test_uma_caixa_por_vez() -> void:
	var l := AjudaLuta.luta_com("dj", 9.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, 60)
	l.lutadores[0].recargas[2] = 0
	assert_bool(Poder.pode(l, l.lutadores[0], A.PODER_3)).is_false()


func test_acerto_no_tempo_machuca_mais() -> void:
	var fora := _soco_no_passo(KitDj.BATIDA / 2)
	var dentro := _soco_no_passo(KitDj.BATIDA)
	assert_float(dentro).is_equal_approx(fora * KitDj.NO_RITMO, 0.01)


func test_so_ela_tem_ritmo() -> void:
	var l := AjudaLuta.luta_com("tinta", 1.5)
	l.passo = KitDj.BATIDA
	assert_float(KitDj.ritmo(l, l.lutadores[0], l.lutadores[0].dados.pesado)).is_equal(1.0)


func test_o_drop_nao_ganha_com_o_ritmo() -> void:
	var l := AjudaLuta.luta_com("dj", 1.5)
	l.passo = KitDj.BATIDA
	assert_float(KitDj.ritmo(l, l.lutadores[0], l.lutadores[0].dados.especial)).is_equal(1.0)


func test_drop_freia_quem_esta_perto_e_depois_estoura() -> void:
	var l := AjudaLuta.luta_com("dj", 4.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	var p := l.lutadores[0].dados.especial
	AjudaLuta.passar(l, p.preparo / 2)
	assert_int(l.lutadores[1].lento).is_greater(0)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	AjudaLuta.passar(l, p.preparo + p.batidas * p.intervalo + 30)
	assert_float(1000.0 - l.lutadores[1].vida).is_greater(p.dano * 0.8)


func test_longe_do_drop_nada_acontece() -> void:
	var l := AjudaLuta.luta_com("dj", 11.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 160)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


## O que gravou num round nao pode puxar ninguem para la no seguinte.
func test_scratch_no_comeco_do_round_nao_leva_para_o_round_passado() -> void:
	var l := AjudaLuta.luta_com("dj", 6.0)
	AjudaLuta.passar(l, 200, null, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	l.lutadores[0].vida = 0.0
	AjudaLuta.passar(l, 1)
	AjudaLuta.ate(l, 300, func() -> bool: return l.partida.fase == Partida.Fase.LUTANDO)
	var comecou := l.lutadores[1].posicao
	l.lutadores[0].posicao = comecou + Vector3(0, 0, 5)
	AjudaLuta.passar(l, 5)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return _eco(l) != null)
	assert_float(_eco(l).posicao.distance_to(comecou)).is_less(0.5)


func _soco_no_passo(passo: int) -> float:
	var l := AjudaLuta.luta_com("dj", 1.5)
	l.passo = passo
	Combate.atingir(l, l.lutadores[0], l.lutadores[1], l.lutadores[0].dados.pesado, Vector3.UP, Vector3.FORWARD, 100.0)
	return 1000.0 - l.lutadores[1].vida


func _poder(l: Luta, i: int) -> DadosPoder:
	return l.lutadores[0].dados.poderes[i]


func _achar(l: Luta, tipo: Efeito.Tipo) -> Efeito:
	for e in l.efeitos:
		if e.tipo == tipo:
			return e
	return null


func _anel(l: Luta) -> Efeito:
	return _achar(l, Efeito.Tipo.ANEL)


func _eco(l: Luta) -> Efeito:
	return _achar(l, Efeito.Tipo.ECO)


func _caixa(l: Luta) -> Efeito:
	return _achar(l, Efeito.Tipo.CAIXA)


func test_golpe_de_combo_no_tempo_tambem_machuca_mais() -> void:
	var tirou: Array[float] = []
	for passo: int in [KitDj.BATIDA * 2, KitDj.BATIDA * 2 + KitDj.BATIDA / 2]:
		var l := AjudaLuta.luta_com("dj", 1.5)
		var golpe := l.lutadores[0].dados.combos[0].golpe
		l.passo = passo - golpe.preparo - 1
		Combate.golpear(l, l.lutadores[0], golpe)
		AjudaLuta.passar(l, golpe.preparo + 1)
		tirou.append(1000.0 - l.lutadores[1].vida)
	assert_float(tirou[0]).is_equal_approx(tirou[1] * KitDj.NO_RITMO, 0.01)
