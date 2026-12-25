extends GdUnitTestSuite
## Kit da Medica: seringa, frasco, adrenalina, o diagnostico e a overdose (006, US6).

const A := Comando.Acao
const E := Lutador.Estado


func test_seringa_envenena_quem_ela_acerta() -> void:
	var l := AjudaLuta.luta_com("medica", 6.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1].veneno_vezes > 0)).is_greater(0)
	var antes := l.lutadores[1].vida
	assert_float(antes).is_less(1000.0)
	var p := _poder(l, 0)
	AjudaLuta.passar(l, p.veneno_intervalo * p.veneno_vezes + 20)
	assert_float(antes - l.lutadores[1].vida).is_equal_approx(p.veneno_dano * p.veneno_vezes, 0.5)


func test_seringa_defendida_nao_envenena_e_aparada_volta() -> void:
	var l := AjudaLuta.luta_com("medica", 6.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true))
	AjudaLuta.passar(l, 60, null, AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true))
	assert_int(l.lutadores[1].veneno_vezes).is_equal(0)
	assert_float(l.lutadores[1].vida).is_less(1000.0)
	l = AjudaLuta.luta_com("medica", 6.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return not l.efeitos.is_empty() and l.efeitos[0].posicao.distance_to(l.lutadores[1].posicao + Vector3.UP) < 1.8)
	AjudaLuta.aparar(l, 20)
	assert_int(l.lutadores[1].veneno_vezes).is_equal(0)
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[0].veneno_vezes > 0)).is_greater_equal(0)


func test_seringa_cura_o_aliado_e_para_nele() -> void:
	var l := AjudaLuta.luta_com_todos(["medica"], [0, 0, 1])
	_por(l, [Vector3.ZERO, Vector3(4, 0, 0), Vector3(8, 0, 0)])
	l.lutadores[1].vida = 500.0
	_soltar(l, A.PODER_1, Vector3.RIGHT)
	assert_float(l.lutadores[1].vida).is_equal(500.0 + _poder(l, 0).cura)
	assert_float(l.lutadores[2].vida).is_equal(1000.0)


func test_seringa_passa_pelo_aliado_inteiro() -> void:
	var l := AjudaLuta.luta_com_todos(["medica"], [0, 0, 1])
	_por(l, [Vector3.ZERO, Vector3(4, 0, 0), Vector3(8, 0, 0)])
	_soltar(l, A.PODER_1, Vector3.RIGHT)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_float(l.lutadores[2].vida).is_less(1000.0)


func test_cura_nao_passa_da_vida_do_round_nem_levanta_caido() -> void:
	var l := AjudaLuta.luta_com_todos(["medica"], [0, 0, 1])
	l.lutadores[1].vida = 990.0
	assert_float(Condicoes.curar(l, l.lutadores[0], l.lutadores[1], 90.0, &"seringa")).is_equal(10.0)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.CUROU)).is_true()
	l.lutadores[1].vida = 0.0
	l.lutadores[1].mudar(E.DERROTADO)
	assert_float(Condicoes.curar(l, l.lutadores[0], l.lutadores[1], 90.0, &"seringa")).is_equal(0.0)


func test_frasco_quebra_no_chao_e_vira_fumaca() -> void:
	var l := AjudaLuta.luta_com("medica", 7.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 80, func() -> bool: return _nuvem(l) != null)).is_greater(20)
	assert_float(_nuvem(l).posicao.distance_to(l.lutadores[1].posicao)).is_less(1.0)
	AjudaLuta.passar(l, 40)
	assert_int(l.lutadores[1].veneno_vezes).is_greater(0)
	assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)
	AjudaLuta.passar(l, _poder(l, 1).filho.efeito_passos)
	assert_object(_nuvem(l)).is_null()


func test_fumaca_fere_inimigo_e_cura_ela_e_o_aliado() -> void:
	var l := AjudaLuta.luta_com_todos(["medica"], [0, 0, 1, 1])
	_por(l, [Vector3.ZERO, Vector3(1.2, 0, 0), Vector3(-1.2, 0, 0), Vector3(9, 0, 0)])
	for x in l.lutadores:
		x.vida = 500.0
	KitMedica.quebrar(l, 0, _poder(l, 1), Vector3.ZERO)
	AjudaLuta.passar_todos(l, 100)
	assert_float(l.lutadores[0].vida).is_greater(500.0)
	assert_float(l.lutadores[1].vida).is_equal(l.lutadores[0].vida)
	assert_float(l.lutadores[2].vida).is_less(500.0)
	assert_float(l.lutadores[3].vida).is_equal(500.0)


func test_duas_fumacas_dela_nao_curam_em_dobro() -> void:
	var l := AjudaLuta.luta_com("medica", 10.0)
	l.lutadores[0].vida = 500.0
	KitMedica.quebrar(l, 0, _poder(l, 1), l.lutadores[0].posicao)
	KitMedica.quebrar(l, 0, _poder(l, 1), l.lutadores[0].posicao)
	AjudaLuta.passar(l, _poder(l, 1).filho.intervalo)
	assert_float(l.lutadores[0].vida).is_equal(500.0 + _poder(l, 1).filho.cura)


func test_adrenalina_vai_no_aliado_perto_ou_nela() -> void:
	var l := AjudaLuta.luta_com("medica", 8.0)
	_usar(l, A.PODER_3)
	assert_int(l.lutadores[0].pressa).is_greater(0)
	assert_int(l.lutadores[0].firme).is_greater(0)
	for longe: float in [3.0, 11.0]:
		l = AjudaLuta.luta_com_todos(["medica"], [0, 0, 1])
		_por(l, [Vector3.ZERO, Vector3(longe, 0, 0), Vector3(0, 0, -9)])
		_usar(l, A.PODER_3)
		assert_bool(l.lutadores[1].firme > 0).is_equal(longe < 5.0)
		assert_bool(l.lutadores[0].firme > 0).is_equal(longe > 5.0)


func test_golpe_com_adrenalina_nao_para_mas_machuca_e_so_um() -> void:
	var l := AjudaLuta.luta_com("medica", 1.6)
	l.lutadores[0].firme = 100
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir(A.LEVE))
	assert_int(l.lutadores[0].firme).is_equal(0)
	assert_int(AjudaLuta.ate(l, 20, func() -> bool: return l.lutadores[0].vida < 1000.0)).is_greater(0)
	assert_int(l.lutadores[0].estado).is_equal(E.ATACANDO)
	assert_int(AjudaLuta.ate(l, 30, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(0)
	l = AjudaLuta.luta_com("medica", 1.6)
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.ate(l, 20, func() -> bool: return l.lutadores[0].vida < 1000.0)
	assert_int(l.lutadores[0].estado).is_equal(E.ATORDOADO)


func test_adrenalina_guardada_acaba() -> void:
	var l := AjudaLuta.luta_com("medica", 10.0)
	_usar(l, A.PODER_3)
	AjudaLuta.passar(l, _poder(l, 2).efeito_passos + 2)
	assert_int(l.lutadores[0].firme).is_equal(0)
	assert_int(l.lutadores[0].pressa).is_equal(0)


func test_diagnostico_bate_mais_em_quem_esta_envenenado() -> void:
	var tirou := []
	for doente: bool in [false, true]:
		var l := AjudaLuta.luta_com("medica", 1.6)
		if doente:
			Condicoes.envenenar(l.lutadores[1], l.lutadores[0], 0.0, 9, 60)
		l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
		AjudaLuta.passar(l, 30)
		tirou.append(1000.0 - l.lutadores[1].vida)
	assert_float(tirou[1]).is_equal_approx(tirou[0] * KitMedica.NO_DOENTE, 0.5)


func test_overdose_estoura_o_veneno_e_devolve_como_vida() -> void:
	var l := _overdose(4.0, false)
	assert_float(l.lutadores[1].vida).is_less(1000.0 - l.lutadores[0].dados.especial.dano)
	assert_int(l.lutadores[1].veneno_vezes).is_equal(0)
	assert_float(l.lutadores[0].vida).is_greater(500.0)


func test_overdose_pega_o_envenenado_de_longe_mas_nao_o_limpo() -> void:
	assert_float(_overdose(11.0, false).lutadores[1].vida).is_equal(1000.0)
	assert_float(_overdose(11.0, true).lutadores[1].vida).is_less(1000.0 - 200.0)


func test_overdose_cura_o_time_e_nao_fere_ele() -> void:
	var l := AjudaLuta.luta_com_todos(["medica"], [0, 0, 1, 1])
	_por(l, [Vector3.ZERO, Vector3(10, 0, 0), Vector3(0, 0, -3), Vector3(0, 0, 3)])
	for i in 2:
		l.lutadores[i].vida = 300.0
	l.lutadores[0].especial = 100.0
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.pedir(A.ESPECIAL) })
	AjudaLuta.passar_todos(l, 120)
	assert_float(l.lutadores[1].vida).is_greater(300.0)
	assert_float(l.lutadores[0].vida).is_equal(l.lutadores[1].vida)
	assert_float(l.lutadores[2].vida).is_less(800.0)
	assert_float(l.lutadores[3].vida).is_less(800.0)


func test_overdose_roubada_e_igual() -> void:
	var l := AjudaLuta.luta_com_todos(["apostador", "medica"], [0, 1])
	_por(l, [Vector3(0, 0, 2), Vector3(0, 0, -2)])
	l.lutadores[0].vida = 500.0
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 220)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(1000.0 - _overdose(4.0, false).lutadores[1].vida, 1.0)
	assert_float(l.lutadores[0].vida).is_greater(500.0)


func test_round_novo_comeca_limpo() -> void:
	var l := AjudaLuta.luta_com("medica", 6.0)
	l.lutadores[0].firme = 50
	KitMedica.quebrar(l, 0, _poder(l, 1), Vector3.ZERO)
	l.partida.preparar_round(l)
	assert_int(l.lutadores[0].firme).is_equal(0)
	assert_object(_nuvem(l)).is_null()


func _overdose(longe: float, doente: bool) -> Luta:
	var l := AjudaLuta.luta_com("medica", longe)
	if doente:
		Condicoes.envenenar(l.lutadores[1], l.lutadores[0], 1.0, 9, 60)
	l.lutadores[0].vida = 500.0
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 120)
	return l


func _usar(l: Luta, acao: Comando.Acao) -> void:
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.pedir(acao) })
	AjudaLuta.passar_todos(l, 30)


## Mira solta, para o lado de um aliado.
func _soltar(l: Luta, acao: Comando.Acao, para: Vector3) -> void:
	var c := AjudaLuta.solto(para)
	c.apertar(acao)
	AjudaLuta.passar_todos(l, 1, { 0: c })
	AjudaLuta.passar_todos(l, 60, { 0: AjudaLuta.solto(para) })


func _por(l: Luta, onde: Array) -> void:
	for i in onde.size():
		l.lutadores[i].posicao = onde[i]


func _nuvem(l: Luta) -> Efeito:
	for e in l.efeitos:
		if e.tipo == Efeito.Tipo.NUVEM:
			return e
	return null


func _poder(l: Luta, i: int) -> DadosPoder:
	return l.lutadores[0].dados.poderes[i]


func test_injecao_do_combo_envenena_dentro_do_limite_da_seringa() -> void:
	var l := AjudaLuta.luta_com("medica", 1.5)
	var seringa := _poder(l, 0)
	var injecao: DadosAssinatura = l.lutadores[0].dados.combos[1].golpe
	assert_float(injecao.veneno_dano * injecao.veneno_vezes).is_between(1.0, seringa.veneno_dano * seringa.veneno_vezes)
	AjudaLuta.fazer(l, "L L ... L")
	assert_int(AjudaLuta.ate(l, 30, func() -> bool: return l.lutadores[0].conectou)).is_greater_equal(0)
	assert_int(l.lutadores[1].veneno_vezes).is_equal(injecao.veneno_vezes)
