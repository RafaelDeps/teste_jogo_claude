extends GdUnitTestSuite
## Cartas e corte de sombra (specs/003-apostador, historia 2: FR-005 e FR-006).

const A := Comando.Acao
const E := Lutador.Estado


func test_cartas_saem_3_em_leque_miradas_na_altura_do_inimigo() -> void:
	var l := AjudaLuta.luta_com("apostador", 6.0)
	l.lutadores[1].posicao.y = 3.0
	_usar(l, &"cartas")
	assert_int(l.efeitos.size()).is_equal(3)
	var rumos := l.efeitos.map(func(e: Efeito) -> Vector3: return e.velocidade.normalized())
	for r: Vector3 in rumos:
		assert_float(r.y).is_greater(0.2)
	var meio: Vector3 = rumos[1]
	assert_float(meio.x).is_equal_approx(0.0, 0.001)
	assert_float(rumos[0].x).is_equal_approx(-rumos[2].x, 0.001)
	assert_float(absf(rumos[0].x)).is_greater(0.08)


func test_as_3_cartas_ferem_e_contam_um_acerto_so() -> void:
	var l := AjudaLuta.luta_com("apostador", 4.0)
	_usar(l, &"cartas")
	AjudaLuta.passar(l, 30)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - _p(l, &"cartas").dano, 0.01)
	assert_int(l.lutadores[1].acertos_recebidos).is_less_equal(1)
	assert_int(l.efeitos.size()).is_equal(0)


func test_de_longe_so_a_carta_do_meio_acerta() -> void:
	var l := AjudaLuta.luta_com("apostador", 8.0)
	_usar(l, &"cartas")
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - _p(l, &"cartas").dano / 3.0, 0.01)


func test_um_parry_devolve_as_3_cartas_com_o_mesmo_dano() -> void:
	var l := AjudaLuta.luta_com("apostador", 4.0)
	_aparar(l, &"cartas")
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.efeitos.size()).is_equal(3)
	for e in l.efeitos:
		assert_int(e.dono).is_equal(1)
		assert_bool(e.devolvido).is_true()
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_float(l.lutadores[0].vida).is_equal_approx(1000.0 - _p(l, &"cartas").dano, 0.01)


func test_parry_num_toque_rapido_vale_para_o_leque_inteiro() -> void:
	for distancia: float in [3.0, 4.0, 5.0]:
		var l := AjudaLuta.luta_com("apostador", distancia)
		var ensaio := Luta.new(l.config, 1)
		_usar(ensaio, &"cartas")
		var quando := AjudaLuta.ate(ensaio, 80, func() -> bool: return ensaio.lutadores[1].vida < 1000.0)
		_usar(l, &"cartas")
		AjudaLuta.passar(l, quando - 2)
		var parries := 0
		for i in 40:
			l.avancar(Comando.new(), AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, i < 2))
			for e in l.eventos:
				parries += 1 if e.tipo == Evento.Tipo.DEFESA_PERFEITA else 0
		assert_int(parries).is_equal(1)
		assert_float(l.lutadores[1].vida).is_equal(1000.0)
		assert_float(l.lutadores[1].especial).is_less(20.0 + l.gerais.parry_especial)


func test_cartas_defendidas_nao_ferem_cheio_nem_prendem() -> void:
	var l := AjudaLuta.luta_com("apostador", 4.0)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	AjudaLuta.passar(l, 20, null, guarda)
	l.avancar(AjudaLuta.pedir(_acao(l, &"cartas")), guarda)
	AjudaLuta.passar(l, 40, null, guarda)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - _p(l, &"cartas").dano * 0.2, 0.01)
	assert_int(l.lutadores[1].estado).is_equal(E.DEFENDENDO)


func test_corte_mira_no_inimigo_e_e_mais_rapido_que_as_cartas() -> void:
	var l := AjudaLuta.luta_com("apostador", 6.0)
	l.lutadores[1].posicao.y = 3.0
	_usar(l, &"corte")
	assert_int(l.efeitos.size()).is_equal(1)
	var e := l.efeitos[0]
	assert_float(e.velocidade.normalized().y).is_greater(0.2)
	assert_float(e.velocidade.length()).is_greater(_p(l, &"cartas").velocidade_tiro + 5.0)


func test_corte_pega_largo_para_os_lados_e_so_para_os_lados() -> void:
	# O corpo tem 0,5 de raio: 1,2 + 0,35 + 0,5 = 2,05 de cada lado.
	assert_bool(_corte_acerta(Vector3(1.9, 0, 0))).is_true()
	assert_bool(_corte_acerta(Vector3(-1.9, 0, 0))).is_true()
	assert_bool(_corte_acerta(Vector3(2.2, 0, 0))).is_false()
	assert_bool(_corte_acerta(Vector3(0, 1.8, 0))).is_false()
	# Para a frente ele e fino: a 1 m da lamina ainda nao tocou.
	var l := AjudaLuta.luta_com("apostador", 6.0)
	_usar(l, &"corte")
	while l.efeitos[0].posicao.distance_to(l.lutadores[1].posicao + Vector3.UP * 1.1) > 1.5:
		AjudaLuta.passar(l, 1)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_corte_acerta_uma_vez_por_uso() -> void:
	var l := AjudaLuta.luta_com("apostador", 6.0)
	_usar(l, &"corte")
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - _p(l, &"corte").dano, 0.01)
	assert_int(l.efeitos.size()).is_equal(0)


func test_corte_aparado_volta_para_quem_cortou() -> void:
	var l := AjudaLuta.luta_com("apostador", 6.0)
	_aparar(l, &"corte")
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.efeitos.size()).is_equal(1)
	assert_int(l.efeitos[0].dono).is_equal(1)
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[0].vida).is_equal_approx(1000.0 - _p(l, &"corte").dano, 0.01)


func test_os_dois_encadeiam_de_um_golpe_comum() -> void:
	for nome: StringName in [&"cartas", &"corte"]:
		var l := AjudaLuta.luta_com("apostador", 1.6)
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
		AjudaLuta.ate(l, 20, func() -> bool: return l.lutadores[0].conectou)
		l.avancar(AjudaLuta.pedir(_acao(l, nome)), AjudaLuta.pedir())
		AjudaLuta.ate(l, 6, func() -> bool: return l.lutadores[0].golpe_atual == _p(l, nome))
		assert_that(l.lutadores[0].golpe_atual).is_equal(_p(l, nome))
		var preso := [true]
		var acertou := func() -> bool:
			preso[0] = preso[0] and l.lutadores[1].estado == E.ATORDOADO
			return l.lutadores[1].acertos_recebidos >= 2
		assert_int(AjudaLuta.ate(l, 30, acertou)).is_greater(0)
		assert_bool(preso[0]).override_failure_message("%s deixou escapar" % nome).is_true()


func test_os_dois_entram_em_recarga() -> void:
	for nome: StringName in [&"cartas", &"corte"]:
		var l := AjudaLuta.luta_com("apostador", 9.0)
		var i := _acao(l, nome) - A.PODER_1
		l.avancar(AjudaLuta.pedir(_acao(l, nome)), AjudaLuta.pedir())
		assert_int(l.lutadores[0].recargas[i]).is_equal(_p(l, nome).recarga)
		assert_int(l.lutadores[0].recargas[3 - i]).is_equal(0)


func test_corte_largo_tambem_quebra_torreta() -> void:
	var l := AjudaLuta.luta_com("apostador", 10.0)
	var arsenal: DadosLutador = load("res://dados/lutadores/arsenal.tres")
	var p: DadosPoder = arsenal.poderes.filter(func(x: DadosPoder) -> bool: return x.nome == &"torreta")[0]
	var t := Efeito.new(Efeito.Tipo.TORRETA, 1, p, Vector3(1.4, 0, 1.0), p.efeito_raio, 600)
	t.vida = 500.0
	l.efeitos.append(t)
	l.avancar(AjudaLuta.pedir(_acao(l, &"corte")), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	assert_float(t.vida).is_equal_approx(500.0 - _p(l, &"corte").dano, 0.01)


## O inimigo fica a 4 m, deslocado do caminho do corte.
func _corte_acerta(desvio: Vector3) -> bool:
	var l := AjudaLuta.luta_com("apostador", 6.0)
	_usar(l, &"corte")
	var ele := l.lutadores[1]
	for i in 40:
		ele.posicao = Vector3(0, 0, -3.0) + desvio
		ele.velocidade = Vector3.ZERO
		AjudaLuta.passar(l, 1)
		if ele.vida < 1000.0:
			return true
	return false


## Aperta o poder e para no passo em que ele sai da mao.
func _usar(l: Luta, nome: StringName) -> void:
	l.avancar(AjudaLuta.pedir(_acao(l, nome)), AjudaLuta.pedir())
	assert_int(AjudaLuta.ate(l, 30, func() -> bool: return not l.efeitos.is_empty())).is_greater(0)


## Aperta a defesa 3 passos antes do acerto, medido numa luta igual.
func _aparar(l: Luta, nome: StringName) -> void:
	var ensaio := Luta.new(l.config, 1)
	_usar(ensaio, nome)
	var quando := AjudaLuta.ate(ensaio, 80, func() -> bool: return ensaio.lutadores[1].vida < 1000.0)
	assert_int(quando).is_greater(3)
	_usar(l, nome)
	AjudaLuta.passar(l, quando - 3)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	AjudaLuta.ate(l, 12, func() -> bool: return l.efeitos.all(func(e: Efeito) -> bool: return e.devolvido), null, guarda)


func _p(l: Luta, nome: StringName) -> DadosPoder:
	return l.lutadores[0].dados.poderes[_acao(l, nome) - A.PODER_1]


func _acao(l: Luta, nome: StringName) -> Comando.Acao:
	var poderes := l.lutadores[0].dados.poderes
	for i in poderes.size():
		if poderes[i].nome == nome:
			return (A.PODER_1 + i) as Comando.Acao
	return A.NENHUMA
