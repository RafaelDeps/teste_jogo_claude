extends GdUnitTestSuite
## De dois a quatro lutadores, em qualquer divisao de times (004).

const A := Comando.Acao
const E := Lutador.Estado
const FORMATOS := [[0, 1], [0, 1, 2], [0, 1, 1], [0, 1, 2, 3], [0, 0, 1, 1], [0, 1, 1, 1]]


func test_todos_comecam_dentro_separados_e_com_aliado_do_lado() -> void:
	for times: Array in FORMATOS:
		var l := AjudaLuta.luta_de(times)
		for a in l.lutadores:
			assert_float(Vector2(a.posicao.x, a.posicao.z).length()).is_less(l.gerais.raio_arena - l.gerais.raio_corpo)
			for b in l.lutadores:
				if a != b:
					assert_float(a.posicao.distance_to(b.posicao)).is_greater(2.0)
					assert_bool(l.hostis(a, b)).is_equal(times[a.indice] != times[b.indice])
	var quatro := AjudaLuta.luta_de([0, 0, 1, 1])
	var p := quatro.lutadores.map(func(x: Lutador) -> Vector3: return x.posicao)
	assert_float((p[0] as Vector3).distance_to(p[1])).is_less((p[0] as Vector3).distance_to(p[2]) + 0.01)


func test_golpe_nao_fere_aliado_e_fere_os_dois_inimigos_juntos() -> void:
	var l := _colados([0, 0, 1, 1])
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.pedir(A.PESADO) })
	AjudaLuta.passar_todos(l, 18)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_float(l.lutadores[2].vida).is_equal(890.0)
	assert_float(l.lutadores[3].vida).is_equal(890.0)


func test_tiro_passa_pelo_aliado_e_para_no_primeiro_inimigo() -> void:
	var l := AjudaLuta.luta_com_todos(["elementos", "", "", ""], [0, 0, 1, 1])
	for i in 4:
		l.lutadores[i].posicao = Vector3(0, 0, 6.0 - i * 2.5)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(3, A.PODER_1) })
	AjudaLuta.passar_todos(l, 60, { 0: AjudaLuta.travado(3) })
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_float(l.lutadores[2].vida).is_less(1000.0)
	assert_float(l.lutadores[3].vida).is_equal(1000.0)


func test_area_acerta_cada_inimigo_uma_vez() -> void:
	for caso: Array in [["elementos", A.PODER_3], ["tinta", A.PODER_2], ["arsenal", A.PODER_1]]:
		var l := AjudaLuta.luta_com_todos([caso[0], "", "", ""], [0, 1, 1, 0])
		l.lutadores[0].posicao = Vector3(0, 0, 3)
		l.lutadores[1].posicao = Vector3(-0.55, 0, 0)
		l.lutadores[2].posicao = Vector3(0.55, 0, 0)
		l.lutadores[3].posicao = Vector3(0, 0, -1.0)
		var acertos := { 1: 0, 2: 0, 3: 0 }
		l.avancar_todos([AjudaLuta.travado(1, caso[1]), Comando.new(), Comando.new(), Comando.new()])
		for i in 130:
			AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1) })
			for e in l.eventos:
				if e.tipo == Evento.Tipo.ACERTO:
					acertos[e.em] += 1
		assert_dict(acertos).override_failure_message("%s: %s" % [caso, acertos]).is_equal({ 1: 1, 2: 1, 3: 0 })


func test_queimadura_enche_o_especial_de_quem_pos_fogo() -> void:
	var l := AjudaLuta.luta_com_todos(["", "elementos", ""], [0, 1, 2])
	l.lutadores[1].posicao = Vector3(0, 0, 0)
	l.lutadores[0].posicao = Vector3(0, 0, 4)
	l.lutadores[2].posicao = Vector3(0, 0, -9)
	AjudaLuta.passar_todos(l, 1, { 1: AjudaLuta.travado(0, A.PODER_1) })
	AjudaLuta.passar_todos(l, 200, { 1: AjudaLuta.travado(0) })
	assert_float(l.lutadores[1].especial).is_greater(0.0)
	assert_float(l.lutadores[2].especial).is_equal(0.0)


func test_tinta_do_aliado_nao_atrapalha_e_a_do_inimigo_sim() -> void:
	var l := AjudaLuta.luta_com_todos(["tinta", "", ""], [0, 0, 1])
	Efeitos.pintar(l, 0, l.lutadores[0].dados.poderes[1], Vector3.ZERO, 3.0)
	for i in 3:
		l.lutadores[i].posicao = Vector3.ZERO
	assert_float(KitTinta.ritmo(l, l.lutadores[0])).is_greater(1.0)
	assert_float(KitTinta.ritmo(l, l.lutadores[1])).is_equal(1.0)
	assert_float(KitTinta.ritmo(l, l.lutadores[2])).is_less(1.0)


func test_round_so_acaba_com_um_time_de_pe() -> void:
	var l := AjudaLuta.luta_de([0, 0, 1, 1])
	l.lutadores[2].vida = 0.0
	AjudaLuta.passar_todos(l, 3)
	assert_int(l.partida.fase).is_equal(Partida.Fase.LUTANDO)
	assert_int(l.lutadores[2].estado).is_equal(E.DERROTADO)
	l.lutadores[3].vida = 0.0
	AjudaLuta.passar_todos(l, 1)
	assert_int(l.partida.fase).is_equal(Partida.Fase.FIM_DE_ROUND)
	assert_int(l.partida.vitorias[1]).is_equal(0)
	assert_int(l.partida.vitorias[0]).is_equal(1)
	AjudaLuta.passar_todos(l, 12)
	for x in l.lutadores:
		assert_float(x.vida).is_equal(1000.0)


func test_todos_caem_juntos_e_empate() -> void:
	var l := AjudaLuta.luta_de([0, 1, 2])
	for x in l.lutadores:
		x.vida = 0.0
	AjudaLuta.passar_todos(l, 1)
	assert_int(l.partida.empates_seguidos).is_equal(1)


func test_no_tempo_ganha_quem_guardou_a_maior_parte_da_vida() -> void:
	var l := AjudaLuta.luta_de([0, 1, 1])
	l.lutadores[0].vida = 700.0
	l.lutadores[1].vida = 1000.0
	l.lutadores[2].vida = 0.0
	l.partida.relogio = 1
	AjudaLuta.passar_todos(l, 1)
	assert_int(l.partida.vitorias[0]).is_equal(1)


func test_quem_cai_leva_embora_o_que_deixou() -> void:
	var l := AjudaLuta.luta_com_todos(["arsenal", "", ""], [0, 1, 2])
	var p := l.lutadores[0].dados.poderes[2]
	var e := Efeito.new(Efeito.Tipo.TORRETA, 0, p, Vector3.ZERO, 0.5, 900)
	e.vida = 200.0
	Efeitos.criar(l, e)
	l.lutadores[0].vida = 0.0
	AjudaLuta.passar_todos(l, 2)
	assert_array(l.efeitos).is_empty()


func test_caido_nao_apanha_nem_empurra() -> void:
	var l := _colados([0, 1, 2])
	l.lutadores[1].vida = 0.0
	AjudaLuta.passar_todos(l, 2)
	var onde := l.lutadores[1].posicao
	l.lutadores[0].posicao = onde
	AjudaLuta.passar_todos(l, 3)
	assert_vector(l.lutadores[0].posicao).is_equal(onde)


func test_quatro_no_mesmo_lugar_se_separam() -> void:
	var l := AjudaLuta.luta_de([0, 1, 2, 3])
	for i in 4:
		l.lutadores[i].posicao = Vector3(0.01 * i, 0, 0)
	AjudaLuta.passar_todos(l, 30)
	for a in l.lutadores:
		for b in l.lutadores:
			if a != b:
				assert_float(a.posicao.distance_to(b.posicao)).is_greater(0.9)


func test_mesma_semente_mesmo_resumo_em_todo_formato() -> void:
	for times: Array in FORMATOS:
		var resumos := []
		for vez in 2:
			var l := AjudaLuta.luta_com_todos(["elementos", "tinta", "arsenal", "apostador"].slice(0, times.size()), times)
			var bots: Array[Bot] = []
			for i in times.size():
				bots.append(Bot.new(load("res://dados/bot/medio.tres"), 10 + i))
			for passo in 900:
				var c: Array[Comando] = []
				for i in times.size():
					c.append(bots[i].decidir(l, i))
				l.avancar_todos(c)
			resumos.append(l.resumo())
		assert_int(resumos[0]).is_equal(resumos[1])


## O primeiro no meio, com os outros grudados na frente dele.
func _colados(times: Array) -> Luta:
	var l := AjudaLuta.luta_de(times)
	l.lutadores[0].posicao = Vector3(0, 0, 1.4)
	for i in range(1, times.size()):
		l.lutadores[i].posicao = Vector3(-0.6 + 0.6 * (i - 1) * (2.0 if times.size() == 3 else 1.0), 0, 0)
	return l
