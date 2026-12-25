extends GdUnitTestSuite
## Kit do Ronin: saque, postura, crescente, o fio e os mil cortes (006, US3).

const A := Comando.Acao
const E := Lutador.Estado


func test_saque_atravessa_corta_uma_vez_e_para_atras() -> void:
	var l := AjudaLuta.luta_com("ronin", 4.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	var z := l.lutadores[1].posicao.z
	AjudaLuta.passar(l, _poder(l, 0).preparo + 14)
	assert_float(l.lutadores[0].posicao.z).is_less(z - 1.0)
	assert_float(l.lutadores[0].posicao.z).is_greater(z - 2.2)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - _poder(l, 0).dano, 0.01)


func test_saque_de_longe_nao_chega() -> void:
	var l := AjudaLuta.luta_com("ronin", 11.0)
	var antes := l.lutadores[0].posicao
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_float(l.lutadores[0].posicao.distance_to(antes)).is_equal_approx(_poder(l, 0).distancia, 0.4)


func test_saque_aparado_deixa_ele_exposto_e_parado() -> void:
	var l := AjudaLuta.luta_com("ronin", 4.0)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 0).preparo)
	AjudaLuta.aparar(l, 10)
	assert_int(l.lutadores[0].estado).is_equal(E.EXPOSTO)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_saque_fere_todos_no_caminho() -> void:
	var l := AjudaLuta.luta_com_todos(["ronin"], [0, 1, 2])
	l.lutadores[0].posicao = Vector3(0, 0, 3)
	l.lutadores[1].posicao = Vector3(0, 0, 0.8)
	l.lutadores[2].posicao = Vector3(0.3, 0, -1.6)
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(2, A.PODER_1) })
	AjudaLuta.passar_todos(l, 30, { 0: AjudaLuta.travado(2) })
	assert_float(l.lutadores[1].vida).is_less(1000.0)
	assert_float(l.lutadores[2].vida).is_less(1000.0)


func test_postura_devolve_o_golpe_sem_perder_vida() -> void:
	var l := AjudaLuta.luta_com("ronin", 1.6)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 1).preparo + 2)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[0].vida).is_equal(1000.0)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - _poder(l, 1).filho.dano, 0.01)


func test_o_corte_que_volta_nao_pode_ser_aparado() -> void:
	var l := AjudaLuta.luta_com("ronin", 1.6)
	assert_bool(_poder(l, 1).filho.aparavel).is_false()


func test_postura_vazia_deixa_ele_aberto_no_comeco_e_no_fim() -> void:
	for quando: int in [2, _poder(AjudaLuta.luta_com("ronin"), 1).preparo + _poder(AjudaLuta.luta_com("ronin"), 1).ativo + 2]:
		var l := AjudaLuta.luta_com("ronin", 1.6)
		l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
		AjudaLuta.passar(l, quando - 1)
		Combate.atingir(l, l.lutadores[1], l.lutadores[0], AjudaLuta.golpe(&"x", 1, 1, 1, 50.0, 10), Vector3.UP, Vector3.FORWARD, 50.0)
		assert_float(l.lutadores[0].vida).is_equal(950.0)


func test_postura_alcanca_quem_atirou_de_perto_mas_nao_segura_especial() -> void:
	var l := AjudaLuta.luta_com("ronin", 4.5)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 1).preparo + 2)
	Combate.atingir(l, l.lutadores[1], l.lutadores[0], AjudaLuta.golpe(&"tiro", 1, 1, 1, 50.0, 10), Vector3.UP, Vector3.FORWARD, 50.0)
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_less(1000.0)
	l = AjudaLuta.luta_com("ronin", 3.0)
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	AjudaLuta.passar(l, _poder(l, 1).preparo + 2)
	l.lutadores[1].mudar(E.EM_ESPECIAL, 30)
	Combate.atingir(l, l.lutadores[1], l.lutadores[0], AjudaLuta.golpe(&"y", 1, 1, 1, 50.0, 10), Vector3.UP, Vector3.FORWARD, 50.0)
	assert_float(l.lutadores[0].vida).is_equal(950.0)


func test_crescente_vai_volta_a_mao_e_acerta_nas_duas_idas() -> void:
	var l := AjudaLuta.luta_com("ronin", 4.0)
	var p := _poder(l, 2)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.ate(l, 40, func() -> bool: return _onda(l) != null)
	var longe := 0.0
	var vidas := {}
	for i in 200:
		var e := _onda(l)
		if e == null:
			break
		longe = maxf(longe, e.posicao.distance_to(l.lutadores[0].posicao))
		vidas[l.lutadores[1].vida] = true
		AjudaLuta.passar(l, 1)
	assert_object(_onda(l)).is_null()
	assert_float(longe).is_greater(p.distancia - 1.5)
	assert_int(vidas.size()).is_equal(3)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - p.dano * 2.0, 0.1)


func test_crescente_volta_para_onde_ele_estiver() -> void:
	var l := AjudaLuta.luta_com("ronin", 10.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	var ultima := Vector3.ZERO
	for i in 260:
		AjudaLuta.passar(l, 1, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
		if _onda(l):
			ultima = _onda(l).posicao
	assert_object(_onda(l)).is_null()
	assert_float(ultima.distance_to(l.lutadores[0].posicao)).is_less(9.0)
	assert_float(ultima.x).is_greater(2.0)


func test_parry_quebra_a_onda() -> void:
	var l := AjudaLuta.luta_com("ronin", 6.0)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	var e: Efeito = null
	for i in 90:
		e = _onda(l)
		if e and e.posicao.distance_to(l.lutadores[1].posicao) < 2.2:
			break
		AjudaLuta.passar(l, 1)
	AjudaLuta.aparar(l, 8)
	assert_object(_onda(l)).is_null()
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_parry_acende_o_fio_e_o_proximo_acerto_bate_mais() -> void:
	var l := AjudaLuta.luta_com("ronin", 1.6)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 2)
	AjudaLuta.aparar(l, 6, 0)
	assert_int(l.lutadores[0].fio).is_greater(0)
	var g := AjudaLuta.golpe(&"x", 1, 1, 1, 100.0, 10)
	l.lutadores[1].vida = 1000.0
	l.lutadores[1].mudar(E.LIVRE)
	Combate.atingir(l, l.lutadores[0], l.lutadores[1], g, Vector3.UP, Vector3.FORWARD, 100.0)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - 100.0 * KitRonin.FIO, 0.01)
	l.lutadores[1].mudar(E.LIVRE)
	Combate.atingir(l, l.lutadores[0], l.lutadores[1], g, Vector3.UP, Vector3.FORWARD, 100.0)
	assert_float(l.lutadores[1].vida).is_equal_approx(900.0 - 100.0 * KitRonin.FIO, 0.01)


func test_fio_apaga_sozinho_e_so_ele_tem() -> void:
	var l := AjudaLuta.luta_com("ronin", 6.0)
	l.lutadores[0].fio = 10
	AjudaLuta.passar(l, 11)
	assert_int(l.lutadores[0].fio).is_equal(0)
	l = AjudaLuta.luta_com("tinta", 1.6)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.LEVE))
	AjudaLuta.passar(l, 2)
	AjudaLuta.aparar(l, 6, 0)
	assert_int(l.lutadores[0].fio).is_equal(0)


func test_mil_cortes_para_todos_na_linha_e_o_dano_so_vem_no_fim() -> void:
	var l := AjudaLuta.luta_com_todos(["ronin"], [0, 1, 2])
	l.lutadores[0].posicao = Vector3(0, 0, 5)
	l.lutadores[1].posicao = Vector3(0, 0, 1)
	l.lutadores[2].posicao = Vector3(0.4, 0, -2)
	l.lutadores[0].especial = 100.0
	var p := l.lutadores[0].dados.especial
	AjudaLuta.passar_todos(l, 1, { 0: AjudaLuta.travado(1, A.ESPECIAL) })
	AjudaLuta.passar_todos(l, p.preparo + 12, { 0: AjudaLuta.travado(1) })
	for i: int in [1, 2]:
		assert_int(l.lutadores[i].estado).is_equal(E.ATORDOADO)
		assert_float(l.lutadores[i].vida).is_equal(1000.0)
	assert_float(l.lutadores[0].posicao.z).is_less(-2.5)
	AjudaLuta.passar_todos(l, p.intervalo + 20, { 0: AjudaLuta.travado(1) })
	for i: int in [1, 2]:
		assert_float(l.lutadores[i].vida).is_equal_approx(1000.0 - p.dano, 0.1)


func test_quem_sai_da_linha_escapa_dos_mil_cortes() -> void:
	var l := AjudaLuta.luta_com("ronin", 5.0)
	l.lutadores[0].especial = 100.0
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	AjudaLuta.passar(l, l.lutadores[0].dados.especial.preparo - 18)
	AjudaLuta.passar(l, 90, null, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


## O corte atravessa o vao, mas o corpo dele para na ultima beirada.
func test_corte_que_cruza_um_vao_nao_deixa_ele_parado_no_ar() -> void:
	var m := DadosMapa.new()
	m.tem_chao = false
	m.queda_altura = -8.0
	m.limite = Vector2(30, 30)
	m.lugares = PackedVector3Array([Vector3(0, 0, 3), Vector3(0, 0, 0.6)])
	var b := BlocoMapa.new()
	b.centro = Vector3(0, -10, 3)
	b.tamanho = Vector3(12, 10, 10)
	m.blocos.append(b)
	var antes := AjudaLuta.luta_com("ronin", 5.0)
	antes.config.mapa = m
	var l := Luta.new(antes.config, 1)
	l.partida.fase = Partida.Fase.LUTANDO
	l.lutadores[0].especial = 100.0
	var p := l.lutadores[0].dados.especial
	assert_float(p.distancia).is_greater(6.0)
	l.avancar(AjudaLuta.pedir(A.ESPECIAL), AjudaLuta.pedir())
	for i in p.duracao() + 40:
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir())
		assert_bool(l.eventos.any(func(e: Evento) -> bool: return e.tipo == Evento.Tipo.CAIU and e.quem == 0)).is_false()
	assert_float(l.lutadores[0].posicao.z).is_between(-2.6, 0.0)


func _poder(l: Luta, i: int) -> DadosPoder:
	return l.lutadores[0].dados.poderes[i]


func _onda(l: Luta) -> Efeito:
	for e in l.efeitos:
		if e.tipo == Efeito.Tipo.ONDA:
			return e
	return null


func test_o_fio_vai_para_o_proximo_acerto_seja_comum_ou_de_combo() -> void:
	var proprio := _de_combo("L P")
	for golpe: DadosGolpe in [proprio, AjudaLuta.luta_com("ronin").lutadores[0].dados.leves[0]]:
		var l := AjudaLuta.luta_com("ronin", 1.5)
		l.gerais.muro_dano = 0.0
		KitRonin.acender(l.lutadores[0])
		Combate.golpear(l, l.lutadores[0], golpe)
		AjudaLuta.passar(l, golpe.preparo + 1)
		assert_float(1000.0 - l.lutadores[1].vida).is_equal_approx(golpe.dano * KitRonin.FIO, 0.01)
		assert_int(l.lutadores[0].fio).is_equal(0)


func _de_combo(comando: String) -> DadosAssinatura:
	for c in AjudaLuta.de_verdade("ronin").combos:
		if c.comando == comando:
			return c.golpe
	return null
