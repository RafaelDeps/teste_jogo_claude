extends GdUnitTestSuite
## Barra e uso do especial (T060).

const A := Comando.Acao


func test_bater_e_apanhar_enchem_a_barra() -> void:
	var l := AjudaLuta.luta(1.6)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 6)
	assert_float(l.lutadores[0].especial).is_equal_approx(30.0 * 0.12, 0.001)
	assert_float(l.lutadores[1].especial).is_equal_approx(30.0 * 0.08, 0.001)


func test_barra_para_em_100_e_continua_entre_rounds() -> void:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[0].especial = 99.0
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 6)
	assert_float(l.lutadores[0].especial).is_equal(100.0)
	l.lutadores[1].vida = 0.0
	AjudaLuta.passar(l, 14)
	assert_int(l.partida.fase).is_equal(Partida.Fase.LUTANDO)
	assert_float(l.lutadores[0].especial).is_equal(100.0)


func test_sem_barra_cheia_nao_sai() -> void:
	var l := AjudaLuta.luta_com("elementos")
	l.lutadores[0].especial = 99.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 10)
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.LIVRE)
	assert_float(l.lutadores[0].especial).is_equal(99.0)


func test_especial_gasta_a_barra_no_inicio_e_deixa_imune() -> void:
	var l := _pronto()
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.ESPECIAL_SAIU)).is_true()
	assert_int(l.lutadores[0].estado).is_equal(Lutador.Estado.EM_ESPECIAL)
	assert_float(l.lutadores[0].especial).is_equal(0.0)
	assert_bool(l.lutadores[0].vulneravel(l.gerais)).is_false()


func test_batidas_contam_como_um_acerto_e_somam_o_dano() -> void:
	var l := _pronto()
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	var maior := 0
	for i in 200:
		AjudaLuta.passar(l, 1)
		maior = maxi(maior, l.lutadores[1].acertos_recebidos)
	assert_int(maior).is_equal(1)
	var perdeu := 1000.0 - l.lutadores[1].vida
	assert_float(perdeu).is_between(l.lutadores[0].dados.especial.dano, l.lutadores[0].dados.especial.dano + l.gerais.muro_dano)


func test_fugir_da_primeira_batida_escapa_de_todas() -> void:
	var l := AjudaLuta.luta_com("elementos", 9.5)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 16)
	l.lutadores[1].posicao = Vector3(0, 0, -11.0)
	AjudaLuta.passar(l, 120)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_enquanto_um_especial_roda_o_outro_e_negado_sem_gastar() -> void:
	var l := _dois()
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 5)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.ESPECIAL))
	AjudaLuta.passar(l, 9)
	assert_int(l.lutadores[1].estado).is_not_equal(Lutador.Estado.EM_ESPECIAL)
	assert_float(l.lutadores[1].especial).is_equal(100.0)


func test_dois_no_mesmo_passo_so_um_sai_e_nao_e_sempre_o_mesmo() -> void:
	var saiu := {}
	for semente in 12:
		var l := _dois(semente)
		l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir(A.ESPECIAL))
		var quantos := 0
		for q in l.lutadores:
			if q.estado == Lutador.Estado.EM_ESPECIAL:
				quantos += 1
				saiu[q.indice] = true
		assert_int(quantos).is_equal(1)
	assert_int(saiu.size()).is_equal(2)


func test_limite_do_combo_nao_corta_o_especial_no_meio() -> void:
	var l := _pronto()
	l.gerais.combo_max_passos = 40
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 200)
	assert_float(1000.0 - l.lutadores[1].vida).is_greater_equal(l.lutadores[0].dados.especial.dano)


func _pronto() -> Luta:
	var l := AjudaLuta.luta_com("elementos", 4.0)
	l.lutadores[0].especial = 100.0
	return l


func _dois(semente := 1) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	c.lutadores = [load("res://dados/lutadores/elementos.tres"), load("res://dados/lutadores/elementos.tres")]
	var l := Luta.new(c, semente)
	for q in l.lutadores:
		q.especial = 100.0
	return l
