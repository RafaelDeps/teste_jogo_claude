extends GdUnitTestSuite
## O ritmo muda o golpe: seguido, com pausa, ou combo acabado (011, historia 1).

const A := Comando.Acao
const E := Lutador.Estado
const LISTA := ["L L L L", "L ... L L", "L L P", "L L ... P", "L P", "ar: L L L", "ar: L ... P"]
## Passos do primeiro leve de teste, e o primeiro passo livre depois dele.
const LEVE := 18


func test_depois_do_golpe_a_espera_diz_qual_leve_sai(espera: int, golpe: String, test_parameters := [[1, "leve_2"], [4, "leve_2"], [5, "leve_ritmo"], [13, "leve_ritmo"], [22, "leve_ritmo"], [23, "leve_1"]]) -> void:
	for distancia: float in [1.6, 6.0]:
		var l := _depois_do_leve(espera, distancia)
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
		assert_str(l.lutadores[0].golpe_atual.nome).override_failure_message("a %.1f m" % distancia).is_equal(golpe)


func test_apertar_a_qualquer_momento_do_golpe_e_seguido() -> void:
	for distancia: float in [1.6, 6.0]:
		for quando in range(1, LEVE + 1):
			var l := AjudaLuta.luta_combos(LISTA, distancia)
			l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
			AjudaLuta.passar(l, quando - 1)
			l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
			var levou := AjudaLuta.ate(l, 30, func() -> bool: return l.lutadores[0].golpe_atual != null and l.lutadores[0].golpe_atual.nome == &"leve_2")
			assert_int(levou).override_failure_message("passo %d a %.1f m" % [quando, distancia]).is_greater_equal(0)


func test_aviso_da_pausa_sai_uma_vez_quando_ela_abre() -> void:
	var l := AjudaLuta.luta_combos(LISTA, 6.0)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	var avisos: Array[int] = []
	for i in 60:
		AjudaLuta.passar(l, 1)
		if AjudaLuta.teve(l, Evento.Tipo.RITMO_ABRIU):
			avisos.append(l.lutadores[0].combo_espera)
	assert_array(avisos).is_equal([5])


func test_sem_pausa_possivel_nao_ha_aviso_e_o_combo_acaba_na_folga() -> void:
	var l := AjudaLuta.luta_combos(["L L L", "ar: L L"], 6.0)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	for i in LEVE + 4:
		AjudaLuta.passar(l, 1)
		assert_bool(AjudaLuta.teve(l, Evento.Tipo.RITMO_ABRIU)).is_false()
	assert_int(l.lutadores[0].combo_no).is_equal(0)


func test_congelar_no_impacto_nao_gasta_a_espera() -> void:
	var l := _depois_do_leve(6, 6.0)
	var antes := l.lutadores[0].combo_espera
	l.pausa = 20
	AjudaLuta.passar(l, 20)
	assert_int(l.lutadores[0].combo_espera).is_equal(antes)


func test_na_primeira_metade_o_golpe_com_pausa_pega() -> void:
	for espera in range(5, 14):
		var l := _depois_do_leve(espera)
		assert_int(l.lutadores[1].estado).is_equal(E.ATORDOADO)
		l.avancar(AjudaLuta.pedir(A.LEVE), _guarda())
		AjudaLuta.passar(l, 14, null, _guarda())
		assert_int(l.lutadores[1].acertos_recebidos).override_failure_message("espera %d" % espera).is_equal(2)


func test_na_segunda_metade_o_inimigo_ja_responde() -> void:
	for espera in range(15, 23):
		var l := _depois_do_leve(espera)
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
		assert_int(l.lutadores[1].estado).override_failure_message("espera %d" % espera).is_equal(E.LIVRE)


func test_esperar_solta_na_metade_da_pausa_e_nao_antes() -> void:
	var l := _depois_do_leve(1)
	while l.lutadores[0].combo_espera < 13:
		assert_int(l.lutadores[1].estado).is_equal(E.ATORDOADO)
		AjudaLuta.passar(l, 1)
	assert_int(AjudaLuta.ate(l, 3, func() -> bool: return l.lutadores[1].estado == E.LIVRE)).is_between(0, 2)


## Quem larga o combo solta o inimigo na hora em que ele sairia sem espera nenhuma.
func test_outra_acao_solta_no_tempo_normal(acao: Comando.Acao, test_parameters := [[A.DASH], [A.PULO], [A.APARAR]]) -> void:
	var l := _depois_do_leve(10)
	assert_int(l.lutadores[1].estado).is_equal(E.ATORDOADO)
	l.avancar(AjudaLuta.pedir(acao), AjudaLuta.pedir())
	assert_int(l.lutadores[0].combo_no).is_equal(0)
	AjudaLuta.passar(l, 2)
	assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)


func test_andar_nao_acaba_o_combo() -> void:
	var l := _depois_do_leve(5)
	AjudaLuta.passar(l, 4, AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0)))
	assert_int(l.lutadores[0].combo_no).is_greater(0)


func test_defender_apanhar_e_provocar_acabam_o_combo() -> void:
	var l := _depois_do_leve(5, 6.0)
	AjudaLuta.passar(l, 1, _guarda())
	assert_int(l.lutadores[0].combo_no).is_equal(0)
	l = _depois_do_leve(5, 6.0)
	Combate.atingir(l, l.lutadores[1], l.lutadores[0], l.lutadores[1].dados.leves[0], Vector3.UP, Vector3.BACK, 10.0)
	assert_int(l.lutadores[0].combo_no).is_equal(0)
	l = _depois_do_leve(5, 6.0)
	l.avancar(AjudaLuta.pedir(A.PROVOCAR), AjudaLuta.pedir())
	assert_int(l.lutadores[0].combo_no).is_equal(0)


func test_round_novo_comeca_sem_combo() -> void:
	var l := _depois_do_leve(5)
	l.partida.preparar_round(l)
	assert_array([l.lutadores[0].combo_no, l.lutadores[0].combo_espera, l.lutadores[0].combo_em]).is_equal([0, 0, -1])


func test_o_limite_do_combo_vale_mesmo_segurando() -> void:
	var l := _depois_do_leve(5)
	l.lutadores[1].passos_preso = 149
	AjudaLuta.passar(l, 1)
	assert_bool(l.lutadores[1].imune).is_true()
	assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)


## Trocar os dois de lugar da a mesma luta: ninguem ganha por ser o primeiro da lista.
func test_dois_iguais_seguram_por_tempo_igual() -> void:
	var passos: Array[int] = []
	for quem: int in [0, 1]:
		var c := ConfigLuta.new()
		c.gerais = AjudaLuta.gerais()
		c.gerais.distancia_inicial = 1.6
		c.lutadores = [AjudaLuta.com_combos(LISTA), AjudaLuta.com_combos(LISTA)]
		var l := Luta.new(c, 1)
		var bate := AjudaLuta.pedir(A.LEVE)
		l.avancar(bate if quem == 0 else AjudaLuta.pedir(), bate if quem == 1 else AjudaLuta.pedir())
		AjudaLuta.passar(l, 8)
		assert_int(l.lutadores[1 - quem].estado).is_equal(E.ATORDOADO)
		passos.append(AjudaLuta.ate(l, 60, func() -> bool: return l.lutadores[1 - quem].estado == E.LIVRE))
	assert_int(passos[0]).is_equal(passos[1])


## So quem levou o golpe fica preso, e so por quem bateu.
func test_na_luta_de_quatro_so_segura_quem_ele_acertou() -> void:
	var l := AjudaLuta.luta_de([0, 1, 2, 3])
	var ele := l.lutadores[0]
	ele.dados = AjudaLuta.com_combos(LISTA)
	for i: int in [1, 2, 3]:
		l.lutadores[i].posicao = ele.posicao + ele.direcao * 1.2 if i == 1 else Vector3(8, 0, 2 * i)
	Combate.atingir(l, l.lutadores[3], l.lutadores[2], l.lutadores[3].dados.leves[0], Vector3.UP, Vector3.BACK, 1.0)
	AjudaLuta.passar_todos(l, 1, {0: AjudaLuta.travado(1, A.LEVE)})
	AjudaLuta.passar_todos(l, 30, {0: AjudaLuta.travado(1)})
	assert_int(l.lutadores[1].estado).is_equal(E.ATORDOADO)
	assert_int(l.lutadores[2].estado).is_equal(E.LIVRE)
	l.lutadores[1].preso_por = 3
	AjudaLuta.passar_todos(l, 2, {0: AjudaLuta.travado(1)})
	assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)


func test_lutador_sem_lista_so_ganha_a_folga() -> void:
	var l := AjudaLuta.luta(6.0)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.ate(l, 40, func() -> bool: return l.lutadores[0].combo_espera == 3)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("leve_2")
	AjudaLuta.passar(l, 19 + 5)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("leve_1")


func test_a_luta_se_repete_igual_com_os_mesmos_apertos() -> void:
	var resumos: Array[int] = []
	for vez in 2:
		var l := _depois_do_leve(7)
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
		AjudaLuta.passar(l, 20)
		resumos.append(l.resumo())
	assert_int(resumos[0]).is_equal(resumos[1])


func _guarda() -> Comando:
	return AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)


## Um leve, e parado: o proximo aperto sai no passo `espera` depois do fim do golpe.
func _depois_do_leve(espera: int, distancia := 1.6) -> Luta:
	var l := AjudaLuta.luta_combos(LISTA, distancia)
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, LEVE + espera - 1 - 1)
	return l
