extends GdUnitTestSuite
## Corrente do Apostador: terceiro pulo que puxa para cima ou para onde foi o dash (FR-001 a FR-004).

const A := Comando.Acao
const E := Lutador.Estado
const OITO := 8


func test_terceiro_pulo_puxa_para_cima() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	var antes := eu.posicao
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(E.PUXADO)
	assert_str(String(_evento(l).nome)).is_equal("cima")
	AjudaLuta.passar(l, eu.dados.corrente.passos_cima - 1)
	assert_float(eu.posicao.y - antes.y).is_greater(2.5)
	assert_float(Vector2(eu.posicao.x - antes.x, eu.posicao.z - antes.z).length()).is_less(0.01)


func test_durante_o_dash_vai_para_o_lado_do_dash_nas_8_direcoes() -> void:
	for i in OITO:
		var rumo := Vector2.from_angle(TAU * i / OITO)
		var l := _no_ar()
		var eu := l.lutadores[0]
		l.avancar(AjudaLuta.pedir(A.DASH, rumo), AjudaLuta.pedir())
		AjudaLuta.passar(l, 4)
		l.avancar(AjudaLuta.pedir(A.PULO, -rumo), AjudaLuta.pedir())
		assert_int(eu.estado).is_equal(E.PUXADO)
		assert_str(String(_evento(l).nome)).is_equal("lado")
		assert_float(Vector2(eu.velocidade.x, eu.velocidade.z).normalized().distance_to(rumo)).is_less(0.001)
		assert_float(eu.velocidade.y).is_equal(0.0)


func test_dash_sem_direcao_vale_o_rumo_que_ele_tomou() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.DASH), AjudaLuta.pedir())
	var rumo := eu.velocidade.normalized()
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_float(eu.velocidade.normalized().distance_to(rumo)).is_less(0.001)


func test_janela_vale_15_passos_depois_do_dash() -> void:
	assert_str(_corrente_apos_o_dash(15)).is_equal("lado")
	assert_str(_corrente_apos_o_dash(16)).is_equal("cima")


func test_dash_logo_depois_vira_a_corrente_para_o_lado() -> void:
	for atraso: int in [1, 3, 6]:
		var l := _no_ar()
		var eu := l.lutadores[0]
		l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
		AjudaLuta.passar(l, atraso - 1)
		l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
		assert_int(eu.estado).is_equal(E.PUXADO)
		assert_str(String(_evento(l).nome)).is_equal("lado")
		assert_vector(eu.velocidade).is_equal_approx(Vector3(eu.dados.corrente.velocidade_lado, 0, 0), Vector3.ONE * 0.001)
		assert_int(eu.cargas_dash).is_equal(1)
		# Uma vez so: outro dash nao vira de novo.
		l.avancar(AjudaLuta.pedir(A.DASH, Vector2(-1, 0)), AjudaLuta.pedir())
		assert_float(eu.velocidade.x).is_greater(0.0)


func test_dash_tarde_ou_sem_carga_deixa_a_corrente_subir() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 6)
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(E.PUXADO)
	assert_float(eu.velocidade.y).is_greater(0.0)
	var m := _no_ar()
	eu = m.lutadores[0]
	eu.cargas_dash = 0
	eu.recarga_dash = 40
	m.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	m.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	assert_float(eu.velocidade.y).is_greater(0.0)
	assert_int(eu.cargas_dash).is_equal(0)


func test_dash_cortado_por_golpe_conta_a_janela_do_corte() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	AjudaLuta.passar(l, 7)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(E.ATACANDO)
	eu.posicao.y = 5.0
	AjudaLuta.passar(l, 13)
	eu.mudar(E.LIVRE)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_str(String(_evento(l).nome)).is_equal("lado")


func test_dash_antes_do_segundo_pulo_nao_conta() -> void:
	var l := _luta()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 5)
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	AjudaLuta.passar(l, 14)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_int(eu.pulos_restantes).is_equal(0)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_str(String(_evento(l).nome)).is_equal("cima")


func test_sem_carga_de_dash_ainda_sobe_e_nao_gasta_dash() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	eu.cargas_dash = 0
	eu.recarga_dash = 40
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(E.PUXADO)
	var m := _no_ar()
	m.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_int(m.lutadores[0].cargas_dash).is_equal(2)


func test_uma_vez_por_tempo_no_ar_e_volta_ao_pousar() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, eu.dados.corrente.passos_cima)
	assert_int(eu.estado).is_equal(E.LIVRE)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 9)
	assert_int(eu.estado).is_equal(E.LIVRE)
	assert_int(AjudaLuta.ate(l, 200, func() -> bool: return not eu.no_ar())).is_greater(0)
	assert_bool(eu.corrente_usada).is_false()
	_gastar_pulos(l)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(E.PUXADO)


func test_volta_no_comeco_do_round() -> void:
	var l := _no_ar()
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_bool(l.lutadores[0].corrente_usada).is_true()
	l.partida.preparar_round(l)
	assert_bool(l.lutadores[0].corrente_usada).is_false()
	assert_int(l.lutadores[0].janela_corrente).is_equal(0)


func test_no_chao_ou_com_pulo_sobrando_e_pulo_comum() -> void:
	var l := _luta()
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.PULO)).is_true()
	AjudaLuta.passar(l, 8)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.PULO)).is_true()
	assert_bool(l.lutadores[0].corrente_usada).is_false()


func test_para_o_lado_vai_mais_longe_que_o_dash() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	eu.posicao = Vector3(-10, 4, 0)
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	var antes := eu.posicao
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, eu.dados.corrente.passos_lado - 1)
	assert_int(eu.estado).is_equal(E.PUXADO)
	assert_float(eu.posicao.distance_to(antes)).is_greater(l.gerais.dash_velocidade * l.gerais.dash_passos / 60.0 + 1.0)
	AjudaLuta.passar(l, 1)
	assert_int(eu.estado).is_equal(E.LIVRE)
	assert_float(Vector2(eu.velocidade.x, eu.velocidade.z).length()).is_less_equal(l.gerais.velocidade + 0.01)


func test_nao_fere_nem_empurra_quem_esta_no_caminho() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	var ele := l.lutadores[1]
	eu.posicao = Vector3(-3, 1.0, 0)
	ele.posicao = Vector3.ZERO
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	for i in eu.dados.corrente.passos_lado - 1:
		AjudaLuta.passar(l, 1)
		assert_int(eu.estado).is_equal(E.PUXADO)
		assert_vector(ele.posicao).is_equal(Vector3.ZERO)
	assert_float(eu.posicao.x).is_greater(1.0)
	assert_float(ele.vida).is_equal(1000.0)


func test_apanha_durante_a_puxada_e_ela_acaba() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	assert_bool(eu.vulneravel(l.gerais)).is_true()
	Combate.atingir(l, l.lutadores[1], eu, l.lutadores[1].dados.leves[0], eu.posicao, Vector3.RIGHT, 30.0)
	assert_int(eu.estado).is_equal(E.ATORDOADO)
	assert_float(eu.vida).is_less(1000.0)


func test_golpe_apertado_na_puxada_sai_assim_que_ela_acaba() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, eu.dados.corrente.passos_cima - 3)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(E.PUXADO)
	AjudaLuta.passar(l, 2)
	assert_int(eu.estado).is_equal(E.ATACANDO)
	assert_object(eu.golpe_atual).is_same(eu.dados.aereo)


func test_teto_encerra_e_muro_segura() -> void:
	var l := _no_ar()
	var eu := l.lutadores[0]
	eu.posicao.y = 7.5
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	AjudaLuta.passar(l, 4)
	assert_int(eu.estado).is_equal(E.LIVRE)
	assert_float(eu.posicao.y).is_less_equal(l.gerais.altura_maxima)
	var m := _no_ar()
	eu = m.lutadores[0]
	eu.posicao = Vector3(10, 4, 0)
	m.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	m.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	for i in 20:
		AjudaLuta.passar(m, 1)
		assert_float(Vector2(eu.posicao.x, eu.posicao.z).length()).is_less_equal(m.gerais.raio_arena - m.gerais.raio_corpo + 0.001)
	assert_float(eu.vida).is_equal(1000.0)


func test_quem_nao_tem_corrente_nunca_e_puxado() -> void:
	for nome: String in ["elementos", "tinta", "arsenal"]:
		var l := AjudaLuta.luta_com(nome)
		var eu := l.lutadores[0]
		eu.posicao.y = 4.0
		eu.pulos_restantes = 0
		l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
		l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
		for i in 30:
			AjudaLuta.passar(l, 1)
			assert_int(eu.estado).is_not_equal(E.PUXADO)


func test_mesma_semente_e_comandos_dao_o_mesmo_resumo() -> void:
	var x := _no_ar()
	var y := _no_ar()
	for l: Luta in [x, y]:
		l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
		l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	for i in 60:
		assert_int(x.resumo()).is_equal(y.resumo())
		AjudaLuta.passar(x, 1)
		AjudaLuta.passar(y, 1)
	y.lutadores[0].corrente_usada = not y.lutadores[0].corrente_usada
	assert_int(x.resumo()).is_not_equal(y.resumo())


func _luta() -> Luta:
	return AjudaLuta.luta_com("apostador")


## Os dois pulos gastos, alto o bastante para nada pousar no meio do teste.
func _no_ar() -> Luta:
	var l := _luta()
	_gastar_pulos(l)
	l.lutadores[0].posicao.y = 4.0
	l.lutadores[0].velocidade = Vector3.ZERO
	return l


func _gastar_pulos(l: Luta) -> void:
	for i in 2:
		l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
		AjudaLuta.passar(l, 3)
	assert_int(l.lutadores[0].pulos_restantes).is_equal(0)


## Aperta o pulo no passo `n` depois do fim do dash e diz para onde a corrente foi.
func _corrente_apos_o_dash(n: int) -> String:
	var l := _no_ar()
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0)), AjudaLuta.pedir())
	AjudaLuta.passar(l, l.gerais.dash_passos - 1)
	assert_int(l.lutadores[0].estado).is_equal(E.DASH)
	AjudaLuta.passar(l, n - 1)
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	return String(_evento(l).nome)


func _evento(l: Luta) -> Evento:
	for e in l.eventos:
		if e.tipo == Evento.Tipo.CORRENTE:
			return e
	return Evento.new(Evento.Tipo.PULO, -1)
