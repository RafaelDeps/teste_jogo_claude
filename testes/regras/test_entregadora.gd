extends GdUnitTestSuite
## Kit da Entregadora: rastro, encomenda, atalho, o embalo e a entrega expressa (006, US5).

const A := Comando.Acao
const E := Lutador.Estado
const FRENTE := Vector2(0, -1)


func test_rastro_so_nasce_por_onde_ela_anda() -> void:
	var l := AjudaLuta.luta_com("entregadora", 10.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 0).duracao() + 2)
	assert_int(_quantos(l, Efeito.Tipo.TRILHA)).is_less_equal(1)
	AjudaLuta.passar(l, 40, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_int(_quantos(l, Efeito.Tipo.TRILHA)).is_greater_equal(4)


func test_rastro_acaba_e_some() -> void:
	var l := AjudaLuta.luta_com("entregadora", 10.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	var p := _poder(l, 0)
	for i in p.duracao() + p.estopim + 5:
		l.avancar(AjudaLuta.pedir(A.NENHUMA, Vector2.RIGHT.rotated(i * 0.05)), AjudaLuta.pedir())
	assert_int(l.lutadores[0].trilha).is_equal(0)
	AjudaLuta.passar(l, p.efeito_passos + 2)
	assert_int(_quantos(l, Efeito.Tipo.TRILHA)).is_equal(0)


func test_quem_pisa_no_rastro_queima_sem_ficar_preso_e_quem_pula_nao() -> void:
	for alto: float in [0.0, 1.5]:
		var l := AjudaLuta.luta_com("entregadora", 10.0)
		_trilha(l, l.lutadores[1].posicao)
		l.lutadores[1].posicao.y = alto
		AjudaLuta.passar(l, 3)
		assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)
		assert_bool(l.lutadores[1].queima_vezes > 0).is_equal(alto == 0.0)
	# Quem fica em cima continua queimando.
	var l := AjudaLuta.luta_com("entregadora", 10.0)
	_trilha(l, l.lutadores[1].posicao)
	AjudaLuta.passar(l, 100)
	assert_float(1000.0 - l.lutadores[1].vida).is_greater(_poder(l, 0).queima_dano * 4.0)


func test_rastro_nao_queima_ela_nem_o_time() -> void:
	var l := AjudaLuta.luta_com_todos(["entregadora"], [0, 0, 1])
	_trilha(l, l.lutadores[0].posicao)
	_trilha(l, l.lutadores[1].posicao)
	AjudaLuta.passar_todos(l, 60)
	assert_float(l.lutadores[0].vida).is_equal(1000.0)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_encomenda_gruda_e_explode_depois() -> void:
	var l := AjudaLuta.luta_com("entregadora", 5.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	var grudou := AjudaLuta.ate(l, 60, func() -> bool: return _pacote(l) != null and _pacote(l).fase == KitEntregadora.Pacote.GRUDADO)
	assert_int(grudou).is_greater(0)
	var antes := l.lutadores[1].vida
	assert_float(antes).is_greater(900.0)
	var levou := AjudaLuta.ate(l, 120, func() -> bool: return l.lutadores[1].vida < antes)
	assert_int(levou).is_between(_poder(l, 1).estopim - 2, _poder(l, 1).estopim + 2 + _poder(l, 1).pausa_impacto)
	assert_float(antes - l.lutadores[1].vida).is_greater(_poder(l, 1).filho.dano * 0.7)
	assert_object(_pacote(l)).is_null()


func test_encomenda_grudada_vai_junto_com_quem_a_leva_e_pega_quem_estiver_perto() -> void:
	var l := AjudaLuta.luta_com_todos(["entregadora"], [0, 1, 1])
	var e := _grudar(l, 1)
	l.lutadores[1].posicao = Vector3(3, 0, 0)
	l.lutadores[2].posicao = Vector3(4.2, 0, 0)
	l.lutadores[0].posicao = Vector3(-6, 0, 0)
	AjudaLuta.passar_todos(l, 1)
	assert_float(e.posicao.distance_to(l.lutadores[1].posicao)).is_less(1.6)
	AjudaLuta.passar_todos(l, _poder(l, 1).estopim)
	assert_float(l.lutadores[1].vida).is_less(1000.0)
	assert_float(l.lutadores[2].vida).is_less(1000.0)


func test_defender_a_encomenda_a_derruba_no_chao_e_da_para_sair_de_perto() -> void:
	var l := AjudaLuta.luta_com("entregadora", 5.0)
	var defende := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	AjudaLuta.passar(l, 20, null, defende)
	l.avancar(AjudaLuta.pedir(A.PODER_2), defende)
	assert_int(AjudaLuta.ate(l, 60, func() -> bool: return _pacote(l) != null and _pacote(l).fase == KitEntregadora.Pacote.NO_CHAO, null, defende)).is_greater(0)
	assert_float(_pacote(l).posicao.y).is_equal_approx(0.0, 0.01)
	var antes := l.lutadores[1].vida
	AjudaLuta.passar(l, _poder(l, 1).estopim + 4, null, AjudaLuta.pedir(A.NENHUMA, Vector2(0, -1)))
	assert_float(l.lutadores[1].vida).is_equal(antes)


func test_encomenda_aparada_volta_e_gruda_nela() -> void:
	var l := AjudaLuta.luta_com("entregadora", 5.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.ate(l, 60, func() -> bool: return _pacote(l) != null and _pacote(l).posicao.distance_to(l.lutadores[1].posicao + Vector3.UP) < 2.0)
	AjudaLuta.aparar(l, 6)
	assert_int(_pacote(l).dono).is_equal(1)
	AjudaLuta.passar(l, 110)
	assert_float(l.lutadores[0].vida).is_less(1000.0)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_dash_na_hora_certa_escapa_da_explosao() -> void:
	var l := AjudaLuta.luta_com("entregadora", 8.0)
	_grudar(l, 1)
	AjudaLuta.passar(l, _poder(l, 1).estopim - 3)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.DASH, Vector2(1, 0)))
	AjudaLuta.passar(l, 6)
	assert_object(_pacote(l)).is_null()
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_encomenda_que_nao_acha_ninguem_cai_no_fim_do_alcance() -> void:
	var l := AjudaLuta.luta_com("entregadora", 6.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.ate(l, 30, func() -> bool: return _pacote(l) != null)
	l.lutadores[1].posicao = Vector3(8, 0, 0)
	AjudaLuta.ate(l, 60, func() -> bool: return _pacote(l) != null and _pacote(l).fase == KitEntregadora.Pacote.NO_CHAO)
	assert_object(_pacote(l)).is_not_null()
	assert_float(_pacote(l).posicao.y).is_equal_approx(0.0, 0.01)


func test_atalho_marca_e_volta_na_hora_cortando_o_caminho() -> void:
	var l := AjudaLuta.luta_com("entregadora", 10.0)
	var eu := l.lutadores[0]
	eu.posicao = Vector3(0, 0, 5)
	l.lutadores[1].posicao = Vector3(0, 0, 0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 2).duracao() + KitEntregadora.ENTRE)
	var marca := KitEntregadora.marca_de(l, 0)
	assert_object(marca).is_not_null()
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	eu.posicao = Vector3(0, 0, -5)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 2).filho.preparo + 2)
	assert_float(eu.posicao.distance_to(marca.posicao)).is_less(0.6)
	assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(_poder(l, 2).filho.dano, 0.01)
	assert_object(KitEntregadora.marca_de(l, 0)).is_null()
	assert_int(eu.recargas[2]).is_greater(200)


func test_atalho_nao_corta_quem_esta_longe_do_caminho() -> void:
	var l := AjudaLuta.luta_com("entregadora", 10.0)
	l.lutadores[0].posicao = Vector3(0, 0, 5)
	l.lutadores[1].posicao = Vector3(4, 0, 0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 2).duracao() + KitEntregadora.ENTRE)
	l.lutadores[0].posicao = Vector3(0, 0, -5)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, 30)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_marca_esquecida_some_e_gasta_o_poder() -> void:
	var l := AjudaLuta.luta_com("entregadora", 10.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 2).efeito_passos + _poder(l, 2).duracao() + 2)
	assert_object(KitEntregadora.marca_de(l, 0)).is_null()
	assert_int(l.lutadores[0].recargas[2]).is_greater(200)


func test_atalho_aparado_deixa_ela_exposta() -> void:
	var l := AjudaLuta.luta_com("entregadora", 10.0)
	l.lutadores[0].posicao = Vector3(0, 0, 5)
	l.lutadores[1].posicao = Vector3(0, 0, 0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 2).duracao() + KitEntregadora.ENTRE)
	l.lutadores[0].posicao = Vector3(0, 0, -5)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 2).filho.preparo - 2)
	AjudaLuta.aparar(l, 5)
	assert_int(l.lutadores[0].estado).is_equal(E.EXPOSTO)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_embalo_cresce_correndo_e_some_parada() -> void:
	var l := AjudaLuta.luta_com("entregadora", 10.0)
	var eu := l.lutadores[0]
	for i in KitEntregadora.EMBALO + 10:
		l.avancar(AjudaLuta.pedir(A.NENHUMA, Vector2.RIGHT.rotated(i * 0.06)), AjudaLuta.pedir())
	assert_int(eu.embalo).is_equal(KitEntregadora.EMBALO)
	assert_float(Vector2(eu.velocidade.x, eu.velocidade.z).length()).is_greater(l.gerais.velocidade * 1.1)
	AjudaLuta.passar(l, KitEntregadora.EMBALO)
	assert_int(eu.embalo).is_equal(0)


func test_embalo_deixa_o_proximo_acerto_mais_forte_e_mais_rapido_e_gasta() -> void:
	var dano := []
	var passos := []
	for cheio: int in [0, KitEntregadora.EMBALO]:
		var l := AjudaLuta.luta_com("entregadora", 1.4)
		l.lutadores[0].embalo = cheio
		l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
		passos.append(AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[1].vida < 1000.0))
		dano.append(1000.0 - l.lutadores[1].vida)
		assert_int(l.lutadores[0].embalo).is_equal(0)
	assert_float(dano[1]).is_equal_approx(dano[0] * (1.0 + KitEntregadora.MAIS_FORTE), 0.01)
	assert_int(passos[1]).is_less(passos[0])


func test_embalo_nunca_deixa_o_aviso_de_um_poder_menor_que_8() -> void:
	var l := AjudaLuta.luta_com("entregadora", 4.0)
	for p: DadosPoder in l.lutadores[0].dados.poderes + [l.lutadores[0].dados.especial]:
		assert_int(p.preparo - KitEntregadora.adianta(p, KitEntregadora.EMBALO)).is_greater_equal(8)


func test_apanhar_derruba_o_embalo() -> void:
	var l := AjudaLuta.luta_com("entregadora", 1.4)
	l.lutadores[0].embalo = KitEntregadora.EMBALO
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 8)
	assert_int(l.lutadores[0].estado).is_equal(E.ATORDOADO)
	assert_int(l.lutadores[0].embalo).is_equal(0)


func test_expressa_atravessa_e_da_o_dano_inteiro() -> void:
	var l := AjudaLuta.luta_com("entregadora", 5.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	var lados := {}
	for i in _esp(l).duracao():
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
		lados[signf(l.lutadores[0].posicao.z - l.lutadores[1].posicao.z)] = true
	assert_int(lados.size()).is_greater_equal(2)
	assert_float(1000.0 - l.lutadores[1].vida).is_between(_esp(l).dano * 0.75, _esp(l).dano + 41.0)


func test_expressa_passa_por_todos() -> void:
	var l := AjudaLuta.luta_com_todos(["entregadora"], [0, 1, 1, 1])
	for i in 4:
		l.lutadores[i].posicao = [Vector3.ZERO, Vector3(3, 0, 0), Vector3(-2, 0, -3), Vector3(0, 0, 4)][i]
	l.lutadores[0].especial = 100.0
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.ESPECIAL) })
	AjudaLuta.passar_todos(l, _esp(l).duracao())
	for i in [1, 2, 3]:
		assert_float(1000.0 - l.lutadores[i].vida).is_greater(_esp(l).dano * 0.7)


func test_expressa_nao_pega_quem_saiu_de_perto_no_aviso() -> void:
	var l := AjudaLuta.luta_com("entregadora", 5.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	l.lutadores[1].posicao = l.lutadores[0].posicao + Vector3(0, 0, -_esp(l).distancia - 1.5)
	AjudaLuta.passar(l, _esp(l).duracao())
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


## O alvo esta encostado na fresta entre dois blocos: passar por ele acabaria dentro de um deles.
func test_expressa_nunca_acaba_dentro_de_uma_parede() -> void:
	var m := DadosMapa.new()
	m.limite = Vector2(30, 30)
	m.lugares = PackedVector3Array([Vector3(6, 0, 0), Vector3(1.3, 0, 0)])
	for meia: Array in [[Vector3(-3, 0, -0.3), Vector3(6, 2.5, 2.4)], [Vector3(-3, 0, 1.0), Vector3(6, 2.5, 0.7)]]:
		var b := BlocoMapa.new()
		b.centro = meia[0]
		b.tamanho = meia[1]
		m.blocos.append(b)
	var antes := AjudaLuta.luta_com("entregadora", 5.0)
	antes.config.mapa = m
	for z: float in [-0.6, 0.0, 0.5, 0.9]:
		var l := Luta.new(antes.config, 1)
		l.partida.fase = Partida.Fase.LUTANDO
		l.lutadores[0].posicao = Vector3(5, 0, z)
		l.lutadores[1].posicao = Vector3(0.55, 0, z)
		l.lutadores[0].especial = 100.0
		l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
		for i in _esp(l).duracao() + 5:
			l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
			var ela := l.lutadores[0]
			if ela.posicao.distance_to(ela.destino) < 0.01 or i >= _esp(l).duracao():
				var toque: Vector3 = Mapa.empurrar(l, ela.posicao, l.gerais.raio_corpo * 0.6, l.gerais.altura_corpo)[1]
				assert_vector(toque).override_failure_message("z %.1f passo %d: parou em %s" % [z, i, ela.posicao]).is_equal(Vector3.ZERO)
		assert_float(l.lutadores[1].vida).is_less(1000.0)


func test_expressa_roubada_e_igual() -> void:
	var l := AjudaLuta.luta_com_todos(["apostador", "entregadora"], [0, 1])
	l.lutadores[0].posicao = Vector3(0, 0, 2)
	l.lutadores[1].posicao = Vector3(0, 0, -2)
	l.lutadores[0].especial = 100.0
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.ESPECIAL) })
	AjudaLuta.passar_todos(l, 220)
	assert_float(1000.0 - l.lutadores[1].vida).is_greater((l.lutadores[1].dados.especial as DadosPoder).dano * 0.7)


func test_round_novo_comeca_sem_rastro_nem_embalo() -> void:
	var l := AjudaLuta.luta_com("entregadora", 5.0)
	l.lutadores[0].embalo = 50
	l.lutadores[0].trilha = 50
	l.partida.preparar_round(l)
	assert_int(l.lutadores[0].embalo + l.lutadores[0].trilha).is_equal(0)


func _poder(l: Luta, i: int) -> DadosPoder:
	return l.lutadores[0].dados.poderes[i]


func _esp(l: Luta) -> DadosPoder:
	return l.lutadores[0].dados.especial


func _quantos(l: Luta, tipo: Efeito.Tipo) -> int:
	return l.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == tipo).size()


func _pacote(l: Luta) -> Efeito:
	for e in l.efeitos:
		if e.tipo == Efeito.Tipo.PACOTE:
			return e
	return null


func _trilha(l: Luta, onde: Vector3) -> void:
	KitEntregadora.riscar(l, l.lutadores[0], _poder(l, 0), onde)


## Encomenda ja grudada em `em`.
func _grudar(l: Luta, em: int) -> Efeito:
	var e := Efeito.new(Efeito.Tipo.PACOTE, 0, _poder(l, 1), l.lutadores[em].posicao, 0.4, 1000)
	l.efeitos.append(e)
	KitEntregadora.grudar(l, e, em)
	return e


func test_embalo_nunca_deixa_golpe_de_combo_sem_aviso() -> void:
	for c in AjudaLuta.de_verdade("entregadora").combos:
		assert_int(c.golpe.preparo - KitEntregadora.adianta(c.golpe, KitEntregadora.EMBALO)).override_failure_message(c.golpe.nome).is_greater_equal(8)
