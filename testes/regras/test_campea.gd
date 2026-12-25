extends GdUnitTestSuite
## Kit da Campea: agarrao, investida, pisao, a plateia e o golpe final (006, US4).

const A := Comando.Acao
const E := Lutador.Estado
const DEFENDE := Vector2.ZERO


func test_agarra_segura_e_joga_para_onde_ela_aponta() -> void:
	var l := AjudaLuta.luta_com("campea", 1.5)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_ate(l, 40, func() -> bool: return l.lutadores[1].estado == E.AGARRADO)).is_greater(0)
	var segurou := 0
	while l.lutadores[1].estado == E.AGARRADO and segurou < 100:
		l.avancar(AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)), AjudaLuta.pedir(A.LEVE))
		segurou += 1
	# Menos de um segundo preso, e quem esta preso nao faz nada.
	assert_int(segurou).is_between(8, 59)
	assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)
	assert_float(l.lutadores[1].velocidade.x).is_greater(8.0)
	assert_float(absf(l.lutadores[1].velocidade.z)).is_less(1.0)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - _poder(l, 0).filho.dano, 0.01)


func test_sem_direcao_joga_para_a_frente() -> void:
	var l := AjudaLuta.luta_com("campea", 1.5)
	var frente := l.lutadores[0].direcao
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_ate(l, 60, func() -> bool: return l.lutadores[1].estado == E.ARREMESSADO)).is_greater(0)
	assert_float(l.lutadores[1].velocidade.normalized().dot(frente)).is_greater(0.7)


func test_agarrao_ignora_a_defesa_e_a_postura_do_ronin() -> void:
	var l := AjudaLuta.luta_com("campea", 1.5)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir(A.NENHUMA, DEFENDE, true))
	AjudaLuta.passar(l, _poder(l, 0).preparo + 5, null, AjudaLuta.pedir(A.NENHUMA, DEFENDE, true))
	assert_int(l.lutadores[1].estado).is_equal(E.AGARRADO)
	l = AjudaLuta.luta_com_todos(["campea", "ronin"], [0, 1])
	l.lutadores[0].posicao = Vector3(0, 0, 0.75)
	l.lutadores[1].posicao = Vector3(0, 0, -0.75)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir(A.PODER_2))
	AjudaLuta.passar(l, _poder(l, 0).preparo + 5)
	assert_int(l.lutadores[1].estado).is_equal(E.AGARRADO)


func test_quem_da_dash_ou_pula_escapa_do_agarrao(acao: Comando.Acao, test_parameters := [[A.DASH], [A.PULO]]) -> void:
	var l := AjudaLuta.luta_com("campea", 1.5)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 0).preparo - 7)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(acao, Vector2(0, -1)))
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_bater_nela_solta_quem_esta_preso() -> void:
	var l := AjudaLuta.luta_com_todos(["campea"], [0, 1, 1])
	l.lutadores[0].posicao = Vector3(0, 0, 0.75)
	l.lutadores[1].posicao = Vector3(0, 0, -0.75)
	l.lutadores[2].posicao = Vector3(0, 0, 8)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.PODER_1) })
	AjudaLuta.passar_todos(l, 20, { 0: AjudaLuta.travado(1) })
	assert_int(l.lutadores[1].estado).is_equal(E.AGARRADO)
	Combate.atingir(l, l.lutadores[2], l.lutadores[0], AjudaLuta.golpe(&"x", 1, 1, 1, 50.0, 20), Vector3.UP, Vector3.FORWARD, 50.0)
	AjudaLuta.passar_todos(l, 2, {})
	assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_investida_leva_ate_a_parede_e_esmaga() -> void:
	var l := AjudaLuta.luta_com("campea", 3.0)
	l.lutadores[0].posicao = Vector3(0, 0, -5)
	l.lutadores[1].posicao = Vector3(0, 0, -8)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	var p := _poder(l, 1)
	var eventos := []
	for i in p.duracao() + 20:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
		eventos.append_array(l.eventos.filter(func(e: Evento) -> bool: return e.nome == &"parede"))
	assert_int(eventos.size()).is_greater(0)
	assert_float(l.lutadores[1].vida).is_less_equal(1000.0 - p.dano - p.filho.dano * 0.7)


func test_investida_sem_parede_empurra_e_solta() -> void:
	var l := AjudaLuta.luta_com("campea", 3.0)
	l.lutadores[0].posicao = Vector3(0, 0, 7)
	l.lutadores[1].posicao = Vector3(0, 0, 4)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 1).duracao() + 4)
	assert_float(l.lutadores[1].posicao.z).is_less(1.5)
	assert_int(l.lutadores[1].estado).is_not_equal(E.AGARRADO)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - _poder(l, 1).dano, 0.01)


func test_investida_aguenta_um_golpe_e_para_no_segundo() -> void:
	var l := AjudaLuta.luta_com("campea", 8.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, 4)
	var g := AjudaLuta.golpe(&"x", 1, 1, 1, 50.0, 20)
	Combate.atingir(l, l.lutadores[1], l.lutadores[0], g, Vector3.UP, Vector3.FORWARD, 50.0)
	assert_int(l.lutadores[0].estado).is_equal(E.ATACANDO)
	assert_float(l.lutadores[0].vida).is_equal_approx(l.lutadores[0].vida_maxima - 50.0, 0.01)
	Combate.atingir(l, l.lutadores[1], l.lutadores[0], g, Vector3.UP, Vector3.FORWARD, 50.0)
	assert_int(l.lutadores[0].estado).is_equal(E.ATORDOADO)


func test_investida_aparada_deixa_ela_exposta() -> void:
	var l := AjudaLuta.luta_com("campea", 4.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	var parou := false
	var apertou := false
	for i in 60:
		var perto := l.lutadores[0].posicao.distance_to(l.lutadores[1].posicao) < 2.4
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.APARAR if perto and not apertou else A.NENHUMA))
		apertou = apertou or perto
		parou = parou or l.lutadores[0].estado == E.EXPOSTO
	assert_bool(parou).is_true()
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_pisao_cai_no_alvo_e_levanta_quem_esta_em_volta() -> void:
	var l := AjudaLuta.luta_com_todos(["campea"], [0, 1, 2])
	l.lutadores[0].posicao = Vector3(0, 0, 4)
	l.lutadores[1].posicao = Vector3(0, 0, -1.5)
	l.lutadores[2].posicao = Vector3(1.6, 0, -1.5)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.PODER_3) })
	var alto := 0.0
	for i in 70:
		AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1) })
		alto = maxf(alto, l.lutadores[0].posicao.y)
	assert_float(alto).is_greater(1.5)
	assert_float(Vector2(l.lutadores[0].posicao.x, l.lutadores[0].posicao.z + 1.5).length()).is_less(1.4)
	for i in [1, 2]:
		assert_float(l.lutadores[i].vida).is_less(1000.0)


func test_pisao_passa_por_baixo_de_quem_pulou() -> void:
	var l := AjudaLuta.luta_com("campea", 4.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	var ela := l.lutadores[0]
	for i in 80:
		var caindo := ela.no_ar() and ela.velocidade.y < -6.0 and not l.lutadores[1].no_ar()
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PULO if caindo else A.NENHUMA))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_plateia_o_arremessado_leva_outro_junto() -> void:
	var l := AjudaLuta.luta_com_todos(["campea"], [0, 1, 2])
	l.lutadores[0].posicao = Vector3(0, 0, 2)
	l.lutadores[1].posicao = Vector3(0, 0, 0.6)
	l.lutadores[2].posicao = Vector3(0, 0, -2.4)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.PODER_1) })
	AjudaLuta.passar_todos(l, 80, { 0: AjudaLuta.travado(1) })
	assert_float(l.lutadores[2].vida).is_less(1000.0)
	assert_float(l.lutadores[1].vida).is_less(1000.0 - _poder(l, 0).filho.dano - 10.0)


func test_plateia_o_muro_machuca_mais_quem_ela_jogou() -> void:
	var l := AjudaLuta.luta_com("campea", 1.5)
	l.lutadores[0].posicao = Vector3(0, 0, -7)
	l.lutadores[1].posicao = Vector3(0, 0, -8.5)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_ate(l, 90, func() -> bool: return l.lutadores[1].bateu_no_muro)).is_greater(0)
	var esperado := 1000.0 - _poder(l, 0).filho.dano - l.gerais.muro_dano * KitCampea.MURO
	assert_float(l.lutadores[1].vida).is_equal_approx(esperado, 0.5)


func test_golpe_final_leva_ao_ar_crava_e_a_onda_pega_quem_esta_perto() -> void:
	var l := AjudaLuta.luta_com_todos(["campea"], [0, 1, 2])
	l.lutadores[0].posicao = Vector3(0, 0, 1)
	l.lutadores[1].posicao = Vector3(0, 0, -1)
	l.lutadores[2].posicao = Vector3(2.0, 0, 0)
	l.lutadores[0].especial = 100.0
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.ESPECIAL) })
	var alto := 0.0
	for i in 110:
		AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1) })
		alto = maxf(alto, l.lutadores[1].posicao.y)
	var p := l.lutadores[0].dados.especial
	assert_float(alto).is_greater(3.0)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - p.dano, 1.0)
	assert_float(l.lutadores[2].vida).is_equal_approx(1000.0 - p.dano_minimo, 1.0)


func test_golpe_final_erra_quem_saiu_a_tempo() -> void:
	var l := AjudaLuta.luta_com("campea", 2.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, l.lutadores[0].dados.especial.preparo - 16)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.DASH, Vector2(0, -1)))
	AjudaLuta.passar(l, 100)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)


func test_no_golpe_final_os_dois_giram_e_quem_esta_preso_olha_para_ela() -> void:
	var l := AjudaLuta.luta_com("campea", 1.5)
	l.lutadores[0].especial = 100.0
	var frente := l.lutadores[0].direcao
	var menor := 1.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	for i in 110:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
		if l.lutadores[1].estado == E.AGARRADO:
			menor = minf(menor, l.lutadores[0].direcao.dot(frente))
			assert_float(l.lutadores[1].direcao.dot(l.lutadores[0].direcao)).is_equal_approx(-1.0, 0.01)
		if l.lutadores[1].estado == E.ARREMESSADO:
			break
	# Voltas inteiras: ela crava olhando para onde olhava.
	assert_float(menor).is_less(-0.9)
	assert_float(l.lutadores[0].direcao.dot(frente)).is_greater(0.95)


func test_ninguem_fica_preso_quando_o_round_acaba() -> void:
	var l := AjudaLuta.luta_com("campea", 1.5)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_ate(l, 40, func() -> bool: return l.lutadores[1].estado == E.AGARRADO)).is_greater(0)
	l.partida.preparar_round(l)
	assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)
	assert_int(l.lutadores[0].segurando).is_equal(-1)


func _poder(l: Luta, i: int) -> DadosPoder:
	return l.lutadores[0].dados.poderes[i]


func _ate(l: Luta, passos: int, foi: Callable) -> int:
	for i in passos:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
		if foi.call():
			return i + 1
	return -1


func test_tapao_duplo_segura_e_por_cima_do_ombro_joga_para_tras_dela() -> void:
	var l := AjudaLuta.luta_com("campea", 1.5)
	AjudaLuta.fazer(l, "P P")
	assert_int(AjudaLuta.ate(l, 30, func() -> bool: return l.lutadores[0].conectou)).is_greater_equal(0)
	assert_int(l.lutadores[1].estado).is_equal(E.ATORDOADO)
	l = AjudaLuta.luta_com("campea", 1.5)
	AjudaLuta.fazer(l, "P P ... P")
	assert_int(AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[1].estado == E.ARREMESSADO)).is_greater_equal(0)
	assert_int(l.lutadores[1].jogado_por).override_failure_message("jogar por cima do ombro conta para a plateia").is_equal(0)
	AjudaLuta.passar(l, 20)
	assert_float((l.lutadores[1].posicao - l.lutadores[0].posicao).dot(l.lutadores[0].direcao)).is_less(-1.5)
