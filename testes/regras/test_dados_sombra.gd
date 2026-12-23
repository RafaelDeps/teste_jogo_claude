extends GdUnitTestSuite
## Dados do Apostador (specs/003-apostador, historia 3: FR-007 a FR-009 e FR-018 a FR-020).

const A := Comando.Acao
const E := Lutador.Estado
const LONGE := Vector3(0, 0, -9)


func test_comeca_com_3_e_cada_aperto_joga_um() -> void:
	var l := _luta()
	assert_int(l.lutadores[0].guardados[0]).is_equal(3)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 20)
	assert_int(_dados(l).size()).is_equal(1)
	assert_int(l.lutadores[0].guardados[0]).is_equal(2)


func test_tres_apertos_rapidos_jogam_os_tres_e_o_quarto_e_negado() -> void:
	for ritmo: int in [6, 8, 12]:
		var l := _luta()
		var negou := false
		for i in 60:
			var aperta := i % ritmo == 0 and i / ritmo < 3
			l.avancar(AjudaLuta.pedir(A.PODER_1 if aperta else A.NENHUMA), AjudaLuta.pedir())
			negou = negou or AjudaLuta.teve(l, Evento.Tipo.PODER_NEGADO)
		assert_int(_dados(l).size()).override_failure_message("ritmo %d" % ritmo).is_equal(3)
		assert_int(l.lutadores[0].guardados[0]).is_equal(0)
		assert_bool(negou).is_false()
		l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
		for i in 10:
			AjudaLuta.passar(l, 1)
			negou = negou or AjudaLuta.teve(l, Evento.Tipo.PODER_NEGADO)
		assert_bool(negou).is_true()


func test_dados_voltam_um_de_cada_vez() -> void:
	var l := _luta()
	var eu := l.lutadores[0]
	var tempo := _p(l).recarga
	eu.guardados[0] = 1
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(eu.guardados[0]).is_equal(0)
	AjudaLuta.passar(l, tempo - 1)
	assert_int(eu.guardados[0]).is_equal(0)
	AjudaLuta.passar(l, 1)
	assert_int(eu.guardados[0]).is_equal(1)
	AjudaLuta.passar(l, tempo)
	assert_int(eu.guardados[0]).is_equal(2)
	AjudaLuta.passar(l, tempo * 2)
	assert_int(eu.guardados[0]).is_equal(3)
	assert_int(eu.recargas[0]).is_equal(0)


func test_jogar_outro_nao_atrasa_o_que_ja_estava_voltando() -> void:
	var l := _luta()
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 100)
	var falta := l.lutadores[0].recargas[0]
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(l.lutadores[0].recargas[0]).is_equal(falta - 1)


func test_dado_voa_quica_e_para_dentro_da_arena() -> void:
	for lugar: Vector3 in [Vector3(0, 0, 3), Vector3(0, 0, 11), Vector3(8, 4, 7)]:
		for rumo: Vector3 in [Vector3(0, 3, -13), Vector3(13, 3, 0), Vector3(-9, 3, 9)]:
			var l := _luta()
			var e := KitApostador.rolar(l, 0, _p(l), lugar + Vector3.UP * 1.3, rumo, 3)
			var parou := AjudaLuta.ate(l, 140, func() -> bool: return e.parado)
			assert_int(parou).is_between(10, 140)
			assert_float(Vector2(e.posicao.x, e.posicao.z).length()).is_less_equal(l.gerais.raio_arena - e.raio + 0.001)
			assert_float(e.posicao.y).is_equal_approx(e.raio, 0.001)
			assert_vector(e.velocidade).is_equal(Vector3.ZERO)


func test_dado_nao_empurra_nem_barra_ninguem() -> void:
	var l := _luta()
	var e := KitApostador.rolar(l, 0, _p(l), Vector3(0, 0.22, 2.2), Vector3.ZERO, 2)
	AjudaLuta.passar(l, 20, AjudaLuta.pedir(A.NENHUMA, Vector2(0, -1)))
	assert_float(l.lutadores[0].posicao.z).is_less(1.6)
	assert_float(e.posicao.z).is_equal_approx(2.2, 0.01)


func test_numero_fica_a_vista_antes_de_agir() -> void:
	var l := _luta()
	KitApostador.rolar(l, 0, _p(l), Vector3(0, 1, 0), Vector3.ZERO, 3)
	assert_int(AjudaLuta.ate(l, 140, func() -> bool: return AjudaLuta.teve(l, Evento.Tipo.DADO_PAROU))).is_greater(0)
	var viu := l.eventos.filter(func(x: Evento) -> bool: return x.tipo == Evento.Tipo.DADO_PAROU)[0] as Evento
	assert_float(viu.forca).is_equal(3.0)
	var passos := AjudaLuta.ate(l, 140, func() -> bool: return AjudaLuta.teve(l, Evento.Tipo.DADO_RESOLVEU))
	assert_int(passos).is_greater_equal(24)
	assert_int(_dados(l).size()).is_equal(0)


func test_apanhar_depois_de_jogar_nao_apaga_o_dado() -> void:
	var l := _luta()
	KitApostador.rolar(l, 0, _p(l), Vector3(0, 1, 0), Vector3.ZERO, 3)
	Combate.atingir(l, l.lutadores[1], l.lutadores[0], l.lutadores[1].dados.pesado, Vector3.ZERO, Vector3.BACK, 50.0)
	assert_int(AjudaLuta.ate(l, 200, func() -> bool: return AjudaLuta.teve(l, Evento.Tipo.DADO_RESOLVEU))).is_greater(0)


func test_6000_rolagens_sao_justas() -> void:
	var l := _luta()
	var vezes := PackedInt32Array([0, 0, 0, 0, 0, 0, 0])
	for i in 6000:
		vezes[KitApostador.rolar(l, 0, _p(l), Vector3.UP, Vector3.ZERO).numero] += 1
		l.efeitos.clear()
		l.eventos.clear()
	assert_int(vezes[0]).is_equal(0)
	for n in range(1, 7):
		assert_int(vezes[n]).is_between(900, 1110)


func test_mesma_semente_da_os_mesmos_numeros() -> void:
	var saidas := []
	for semente: int in [5, 5, 6]:
		var l := AjudaLuta.luta_com("apostador", 6.0, semente)
		var numeros := []
		for i in 700:
			l.avancar(AjudaLuta.pedir(A.PODER_1 if i % 20 == 0 else A.NENHUMA), AjudaLuta.pedir())
			for e in l.eventos:
				if e.tipo == Evento.Tipo.DADO_PAROU:
					numeros.append(int(e.forca))
		assert_int(numeros.size()).is_greater_equal(3)
		saidas.append([numeros, l.resumo()])
	assert_array(saidas[0]).is_equal(saidas[1])
	assert_int(saidas[0][1]).is_not_equal(saidas[2][1])


func test_fim_do_round_apaga_tudo_sem_efeito_e_devolve_os_3() -> void:
	var l := _luta()
	l.lutadores[0].guardados[0] = 0
	for n in range(1, 7):
		KitApostador.rolar(l, 0, _p(l), Vector3(n - 3, 0.3, 0), Vector3.ZERO, n)
	_resolver(l, 5)
	_resolver(l, 6)
	l.lutadores[1].vida = 0.0
	AjudaLuta.passar(l, 1)
	assert_int(l.partida.fase).is_equal(Partida.Fase.FIM_DE_ROUND)
	assert_int(l.efeitos.size()).is_equal(0)
	AjudaLuta.passar(l, 14)
	assert_int(l.lutadores[0].guardados[0]).is_equal(3)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_1_joga_ele_para_longe_do_inimigo_e_deixa_aberto_sem_dano() -> void:
	var l := _luta()
	var eu := l.lutadores[0]
	var antes := eu.posicao
	_resolver(l, 1)
	assert_int(eu.estado).is_equal(E.EXPOSTO)
	assert_bool(eu.vulneravel(l.gerais)).is_true()
	AjudaLuta.passar(l, 12)
	assert_float(eu.posicao.z - antes.z).is_greater(3.0)
	assert_float(eu.vida).is_equal(1000.0)
	AjudaLuta.passar(l, _p(l).azar_passos - 13)
	assert_int(eu.estado).is_equal(E.EXPOSTO)
	AjudaLuta.passar(l, 2)
	assert_int(eu.estado).is_equal(E.LIVRE)


func test_1_encerra_golpe_dash_e_corrente() -> void:
	for estado: E in [E.ATACANDO, E.DASH, E.PUXADO, E.DEFENDENDO]:
		var l := _luta()
		var eu := l.lutadores[0]
		if estado == E.ATACANDO:
			Combate.golpear(l, eu, eu.dados.pesado)
		else:
			eu.mudar(estado, 30)
		_resolver(l, 1)
		assert_int(eu.estado).is_equal(E.EXPOSTO)
		assert_object(eu.golpe_atual).is_null()


func test_1_nao_faz_nada_com_quem_ja_esta_preso_ou_em_especial() -> void:
	for estado: E in [E.ATORDOADO, E.ARREMESSADO, E.LEVANTANDO, E.EXPOSTO, E.EM_ESPECIAL]:
		var l := _luta()
		var eu := l.lutadores[0]
		eu.mudar(estado, 30)
		var acao := eu.acao
		if estado == E.EM_ESPECIAL:
			eu.golpe_atual = load("res://dados/golpes/quatro_elementos.tres")
		KitApostador.resolver(l, _dado_parado(l, 1))
		assert_int(eu.estado).is_equal(estado)
		assert_int(eu.acao).is_equal(acao)


func test_2_acelera_por_um_tempo_e_repetir_so_renova() -> void:
	var l := _luta()
	var eu := l.lutadores[0]
	_resolver(l, 2)
	var lado := AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0))
	AjudaLuta.passar(l, 20, lado)
	assert_float(eu.velocidade.length()).is_equal_approx(l.gerais.velocidade * _p(l).pressa_fator, 0.01)
	_resolver(l, 2)
	assert_int(eu.pressa).is_between(_p(l).pressa_passos - 1, _p(l).pressa_passos)
	eu.posicao = Vector3(-6, 0, 3)
	AjudaLuta.passar(l, 15, lado)
	assert_float(eu.velocidade.length()).is_equal_approx(l.gerais.velocidade * _p(l).pressa_fator, 0.01)
	AjudaLuta.passar(l, _p(l).pressa_passos)
	eu.posicao = Vector3(-6, 0, 3)
	AjudaLuta.passar(l, 15, lado)
	assert_float(eu.velocidade.length()).is_equal_approx(l.gerais.velocidade, 0.01)


func test_3_cura_ate_a_vida_do_comeco_do_round_e_nao_revive() -> void:
	var l := _luta()
	var eu := l.lutadores[0]
	eu.vida = 500.0
	_resolver(l, 3)
	assert_float(eu.vida).is_equal(500.0 + _p(l).cura)
	eu.vida = 980.0
	_resolver(l, 3)
	assert_float(eu.vida).is_equal(1000.0)
	eu.vida = 0.0
	KitApostador.resolver(l, _dado_parado(l, 3))
	assert_float(eu.vida).is_equal(0.0)
	var m := _luta()
	m.partida.empates_seguidos = 2
	m.partida.preparar_round(m)
	m.lutadores[0].vida = 190.0
	_resolver(m, 3)
	assert_float(m.lutadores[0].vida).is_equal(m.gerais.vida_desempate)


func test_4_abre_cartas_em_volta_do_dado() -> void:
	var l := _luta()
	_resolver(l, 4, Vector3(1, 0.22, 1))
	var cartas := l.efeitos.filter(func(e: Efeito) -> bool: return e.golpe.nome == &"leque_dado")
	assert_int(cartas.size()).is_equal(12)
	var soma := Vector3.ZERO
	for c: Efeito in cartas:
		soma += c.velocidade
		assert_float(c.velocidade.y).is_equal(0.0)
		assert_int(c.dono).is_equal(0)
	assert_float(soma.length()).is_less(0.01)


func test_4_conta_um_acerto_e_no_maximo_3_cartas_ferem() -> void:
	for perto: float in [0.0, 1.0, 4.0]:
		var l := _luta()
		var ele := l.lutadores[1]
		var maior := 0
		_resolver(l, 4, ele.posicao + Vector3(perto, 0.22, 0))
		for i in 40:
			AjudaLuta.passar(l, 1)
			maior = maxi(maior, ele.acertos_recebidos)
		assert_int(maior).is_equal(1)
		assert_float(1000.0 - ele.vida).is_between(29.9, 90.1)


func test_4_pode_ser_aparado_num_toque() -> void:
	var l := _luta()
	var ele := l.lutadores[1]
	_resolver(l, 4, ele.posicao + Vector3(0, 0.22, 3.0))
	var parries := 0
	for i in 50:
		l.avancar(Comando.new(), AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, i >= 3 and i < 7))
		for e in l.eventos:
			parries += 1 if e.tipo == Evento.Tipo.DEFESA_PERFEITA else 0
	assert_int(parries).is_equal(1)
	assert_float(ele.vida).is_equal(1000.0)
	assert_bool(l.efeitos.any(func(e: Efeito) -> bool: return e.dono == 0 and e.devolvido)).is_false()


func test_5_explode_onde_o_inimigo_estava_e_andar_escapa() -> void:
	var l := _luta()
	var ele := l.lutadores[1]
	_resolver(l, 5)
	var aviso := l.efeitos[0]
	assert_int(aviso.tipo).is_equal(Efeito.Tipo.EXPLOSAO)
	assert_vector(aviso.posicao).is_equal_approx(ele.posicao, Vector3.ONE * 0.01)
	AjudaLuta.passar(l, _p(l).explosao.preparo - 1)
	assert_float(ele.vida).is_equal(1000.0)
	AjudaLuta.passar(l, 3)
	assert_float(ele.vida).is_equal_approx(1000.0 - _p(l).explosao.dano, 0.01)
	assert_int(ele.estado).is_equal(E.ARREMESSADO)
	var m := _luta()
	_resolver(m, 5)
	AjudaLuta.passar(m, 60, null, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(m.lutadores[1].vida).is_equal(1000.0)
	assert_int(m.efeitos.size()).is_equal(0)


func test_5_nao_pode_ser_aparado() -> void:
	var l := _luta()
	_resolver(l, 5)
	AjudaLuta.passar(l, _p(l).explosao.preparo - 3)
	for i in 6:
		l.avancar(Comando.new(), AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true))
		assert_bool(AjudaLuta.teve(l, Evento.Tipo.DEFESA_PERFEITA)).is_false()
	assert_float(l.lutadores[1].vida).is_less(1000.0)


func test_numeros_iguais_acontecem_cada_um() -> void:
	var l := _luta()
	l.lutadores[0].vida = 500.0
	for i in 2:
		KitApostador.rolar(l, 0, _p(l), Vector3(i, 0.22, 0), Vector3.ZERO, 3)
		KitApostador.rolar(l, 0, _p(l), Vector3(i, 0.22, 2), Vector3.ZERO, 5)
	AjudaLuta.passar(l, 60)
	assert_float(l.lutadores[0].vida).is_equal(500.0 + 2 * _p(l).cura)
	assert_int(l.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.EXPLOSAO).size()).is_equal(2)


## Pedido do usuario depois de jogar (T074): o dado sai no meio de qualquer coisa que ele esteja fazendo.
func test_joga_no_meio_de_qualquer_golpe_sem_parar_o_golpe() -> void:
	for acao: Comando.Acao in [A.LEVE, A.PESADO, A.PODER_2, A.PODER_3]:
		for quando: int in [1, 5, 12]:
			var l := _luta()
			var igual := _luta()
			for x: Luta in [l, igual]:
				x.avancar(AjudaLuta.pedir(acao), AjudaLuta.pedir())
				AjudaLuta.passar(x, quando)
			var eu := l.lutadores[0]
			var golpe := eu.golpe_atual
			l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
			igual.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
			assert_int(_dados(l).size()).override_failure_message("acao %d no passo %d" % [acao, quando]).is_equal(1)
			assert_int(eu.guardados[0]).is_equal(2)
			assert_int(eu.recargas[0]).is_equal(_p(l).recarga)
			assert_that(eu.golpe_atual).is_equal(golpe)
			assert_int(eu.passos_no_estado).is_equal(igual.lutadores[0].passos_no_estado)
			assert_int(eu.duracao).is_equal(igual.lutadores[0].duracao)


func test_joga_os_tres_no_mesmo_golpe_e_o_quarto_e_negado() -> void:
	var l := _luta()
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	for i in 3:
		l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_dados(l).size()).is_equal(3)
	var negou := false
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	for i in 10:
		AjudaLuta.passar(l, 1)
		negou = negou or AjudaLuta.teve(l, Evento.Tipo.PODER_NEGADO)
	assert_bool(negou).is_true()
	assert_int(_dados(l).size()).is_equal(3)


func test_dado_no_golpe_nao_apaga_o_comando_que_ja_estava_guardado() -> void:
	var l := AjudaLuta.luta_com("apostador", 1.6)
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.ate(l, 20, func() -> bool: return eu.golpe_atual.preparo - eu.passos_no_estado <= 2)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_dados(l).size()).is_equal(1)
	assert_int(AjudaLuta.ate(l, 25, func() -> bool: return eu.golpe_atual == eu.dados.leves[1])).is_greater(0)


func test_joga_tambem_na_ult_roubada() -> void:
	var c := ConfigLuta.new()
	c.gerais = AjudaLuta.gerais()
	c.lutadores = [load("res://dados/lutadores/apostador.tres"), load("res://dados/lutadores/elementos.tres")]
	var l := Luta.new(c, 1)
	var eu := l.lutadores[0]
	eu.especial = Especial.CHEIO
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	assert_int(eu.estado).is_equal(E.EM_ESPECIAL)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_dados(l).size()).is_equal(1)
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return eu.golpe_atual and eu.golpe_atual.nome == &"quatro_elementos")).is_greater(0)
	AjudaLuta.passar(l, 1)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	assert_int(_dados(l).size()).is_equal(2)
	assert_int(eu.estado).is_equal(E.EM_ESPECIAL)


func test_preso_num_golpe_do_outro_nao_joga() -> void:
	var l := _luta()
	l.lutadores[0].mudar(E.ATORDOADO, 40)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 20)
	assert_int(_dados(l).size()).is_equal(0)
	assert_int(l.lutadores[0].guardados[0]).is_equal(3)


func _luta() -> Luta:
	return AjudaLuta.luta_com("apostador", 6.0)


func _p(l: Luta) -> DadosDado:
	return l.lutadores[0].dados.poderes[0]


func _dados(l: Luta) -> Array:
	return l.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.DADO)


func _dado_parado(l: Luta, numero: int, onde := Vector3(0, 0.22, 0)) -> Efeito:
	var e := KitApostador.rolar(l, 0, _p(l), onde, Vector3.ZERO, numero)
	l.efeitos.erase(e)
	e.parado = true
	return e


## Resolve um numero na hora, sem esperar o dado rolar.
func _resolver(l: Luta, numero: int, onde := Vector3(0, 0.22, 0)) -> void:
	KitApostador.resolver(l, _dado_parado(l, numero, onde))
