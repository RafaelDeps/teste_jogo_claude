extends GdUnitTestSuite
## Especial do Apostador: rouba o do oponente (specs/003-apostador, FR-011 a FR-013 e FR-023).

const A := Comando.Acao
const E := Lutador.Estado


func test_especial_roubado_de_cada_lutador_e_igual_ao_original() -> void:
	var vistos := 0
	for nome: String in Escolha.LUTADORES:
		var p := _dados(nome).especial
		if p.nome == &"roubo":
			continue
		vistos += 1
		for perto: float in [2.0, p.distancia - 0.3, p.distancia + 0.6]:
			var original := _medir(nome, "apostador", perto)
			var roubado := _medir("apostador", nome, perto)
			assert_array(roubado).override_failure_message("%s a %.1f m: %s x %s" % [nome, perto, original, roubado]).is_equal(original)
		assert_float(_medir("apostador", nome, 2.0)[0]).is_greater(0.0)
	assert_int(vistos).is_greater_equal(3)


func test_gasta_a_barra_e_o_oponente_perde_metade_uma_vez_no_fim_do_gesto() -> void:
	for carga: float in [0.0, 50.0, 100.0]:
		var l := _luta("apostador", "elementos", 11.0)
		l.lutadores[1].especial = carga
		l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
		assert_float(l.lutadores[0].especial).is_equal(0.0)
		AjudaLuta.passar(l, _roubo(l).preparo - 1)
		assert_float(l.lutadores[1].especial).is_equal(carga)
		assert_str(l.lutadores[0].golpe_atual.nome).is_equal("roubo")
		AjudaLuta.passar(l, 1)
		assert_float(l.lutadores[1].especial).is_equal(carga / 2.0)
		assert_str(l.lutadores[0].golpe_atual.nome).is_equal("quatro_elementos")
		AjudaLuta.passar(l, 140)
		assert_float(l.lutadores[1].especial).is_equal(carga / 2.0)
		assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)


func test_avisa_o_roubo_e_depois_o_especial_roubado() -> void:
	var l := _luta("apostador", "arsenal", 5.0)
	var nomes := []
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	for i in 60:
		for e in l.eventos:
			if e.tipo == Evento.Tipo.ESPECIAL_SAIU:
				nomes.append(String(e.nome))
		AjudaLuta.passar(l, 1)
	assert_array(nomes).is_equal(["roubo", "todas_as_armas"])


func test_imune_do_comeco_do_gesto_ao_fim_do_roubado() -> void:
	var l := _luta("apostador", "elementos", 4.0)
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	for i in 100:
		assert_bool(l.lutadores[0].vulneravel(l.gerais)).is_false()
		AjudaLuta.passar(l, 1)


func test_round_que_acaba_no_gesto_nao_tira_carga() -> void:
	var l := _luta("apostador", "elementos", 4.0)
	l.lutadores[1].especial = 80.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 10)
	l.partida.relogio = 1
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].especial).is_equal(80.0)


func test_os_dois_no_mesmo_passo_so_um_sai() -> void:
	for semente in 8:
		var l := _luta("apostador", "elementos", 4.0, semente)
		l.lutadores[1].especial = 100.0
		l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir(A.ESPECIAL))
		var em := l.lutadores.filter(func(x: Lutador) -> bool: return x.estado == E.EM_ESPECIAL)
		assert_int(em.size()).is_equal(1)
		var outro := l.lutadores[1 - (em[0] as Lutador).indice]
		assert_float(outro.especial).is_equal(100.0)


func test_sem_especial_para_roubar_e_negado_sem_gastar() -> void:
	var l := AjudaLuta.luta_com("apostador")
	l.lutadores[0].especial = 100.0
	var negou := false
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	for i in 12:
		negou = negou or AjudaLuta.teve(l, Evento.Tipo.PODER_NEGADO)
		AjudaLuta.passar(l, 1)
	assert_bool(negou).is_true()
	assert_float(l.lutadores[0].especial).is_equal(100.0)


func test_tinta_roubada_usa_a_tinta_de_qualquer_um() -> void:
	for dono: int in [0, 1]:
		var l := _luta("apostador", "tinta", 9.0)
		_poca(l, dono, l.lutadores[1].posicao)
		_usar_ate_o_fim(l)
		assert_float(l.lutadores[1].vida).is_less(1000.0 - 300.0)
		assert_int(_pocas(l)).is_equal(0)


func test_tinta_contra_tinta_continua_so_com_a_propria() -> void:
	var l := _luta("tinta", "tinta", 9.0)
	_poca(l, 1, l.lutadores[1].posicao)
	_usar_ate_o_fim(l)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(_pocas(l)).is_equal(1)


func test_apostador_contra_apostador_joga_6_dados_espalhados() -> void:
	var l := _luta("apostador", "apostador", 11.0)
	l.lutadores[1].especial = 60.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, _roubo(l).preparo)
	assert_float(l.lutadores[1].especial).is_equal(30.0)
	var dados := l.efeitos.duplicate()
	assert_int(dados.size()).is_equal(6)
	assert_int(l.lutadores[0].guardados[0]).is_equal(3)
	var quando := []
	for i in 200:
		AjudaLuta.passar(l, 1)
		for e in l.eventos:
			if e.tipo == Evento.Tipo.DADO_RESOLVEU:
				quando.append(l.passo)
	assert_int(quando.size()).is_equal(6)
	for i in 5:
		assert_int(quando[i + 1] - quando[i]).is_greater_equal(6)
	for i in 6:
		for j in i:
			assert_float((dados[i] as Efeito).posicao.distance_to((dados[j] as Efeito).posicao)).is_greater(3.0)


func test_os_6_dados_tem_numeros_independentes() -> void:
	var iguais := 0
	var vistos := {}
	for semente in 40:
		var l := _luta("apostador", "apostador", 11.0, semente)
		l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
		AjudaLuta.passar(l, _roubo(l).preparo)
		var numeros := l.efeitos.map(func(e: Efeito) -> int: return e.numero)
		for n: int in numeros:
			vistos[n] = true
		iguais += 1 if numeros.all(func(n: int) -> bool: return n == numeros[0]) else 0
	assert_int(vistos.size()).is_equal(6)
	assert_int(iguais).is_less(3)


## [dano, passos de aviso, passos ate ficar livre] de um especial, contados a partir dele e nao do roubo.
func _medir(quem: String, contra: String, distancia: float) -> Array:
	var l := _luta(quem, contra, distancia)
	var nome := _dados(contra if quem == "apostador" else quem).especial.nome
	_poca(l, 0, l.lutadores[1].posicao)
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	var saiu := -1
	var feriu := -1
	for i in 260:
		for e in l.eventos:
			if e.tipo == Evento.Tipo.ESPECIAL_SAIU and e.nome == nome:
				saiu = l.passo
		if feriu < 0 and l.lutadores[1].vida < 1000.0:
			feriu = l.passo - saiu
		# O carro do Sucateiro e a boca da Maldita ainda vem quando o gesto acaba.
		if saiu > 0 and l.lutadores[0].estado == E.LIVRE and not l.efeitos.any(func(e: Efeito) -> bool: return e.tipo in [Efeito.Tipo.PRENSA, Efeito.Tipo.BOCA]):
			break
		AjudaLuta.passar(l, 1)
	return [snappedf(1000.0 - l.lutadores[1].vida, 0.01), feriu, l.passo - saiu]


func _usar_ate_o_fim(l: Luta) -> void:
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, 100)


func _luta(a: String, b: String, distancia: float, semente := 1) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	c.gerais.distancia_inicial = distancia
	c.lutadores = [_dados(a), _dados(b)]
	var l := Luta.new(c, semente)
	l.lutadores[0].especial = 100.0
	return l


func _dados(nome: String) -> DadosLutador:
	return AjudaLuta.de_verdade(nome)


func _roubo(l: Luta) -> DadosPoder:
	return l.lutadores[0].dados.especial


func _poca(l: Luta, dono: int, onde: Vector3) -> void:
	var p: DadosPoder = load("res://dados/golpes/lata.tres")
	l.efeitos.append(Efeito.new(Efeito.Tipo.POCA, dono, p, Vector3(onde.x, 0, onde.z), 2.0, 600))


func _pocas(l: Luta) -> int:
	return l.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.POCA).size()
