extends GdUnitTestSuite
## A defesa segura golpe comum inteiro e deixa passar parte das habilidades (010, historias 1 e 3).

const A := Comando.Acao
const E := Lutador.Estado
const COMUNS := ["leve_1", "leve_2", "leve_3", "leve_4", "leve_5", "leve_ritmo", "pesado", "pesado_abre", "pesado_meio", "aereo", "aereo_2", "aereo_3"]


func test_golpe_comum_defendido_nao_tira_vida_e_nao_atordoa() -> void:
	var l := AjudaLuta.luta(1.6)
	var antes := l.lutadores[1].posicao
	_leve_na_defesa(l)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.lutadores[1].estado).is_equal(E.DEFENDENDO)
	assert_bool(l.lutadores[0].conectou).is_false()
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.DEFENDIDO)).is_true()
	l.lutadores[1].recuo = Vector3(0, 0, -0.5)
	AjudaLuta.passar(l, 4, null, _guarda())
	assert_float(l.lutadores[1].posicao.distance_to(antes)).is_greater(0.1)


func test_habilidade_defendida_tira_30_por_cento() -> void:
	var l := _defendendo()
	assert_int(_acertar(l, _poder(100.0), 100.0)).is_equal(Combate.Resultado.DEFENDIDO)
	assert_float(l.lutadores[1].vida).is_equal_approx(970.0, 0.01)
	assert_int(l.lutadores[1].estado).is_equal(E.DEFENDENDO)
	assert_int(l.lutadores[1].acertos_recebidos).is_equal(0)
	assert_float(l.eventos[-1].forca).is_equal_approx(30.0, 0.01)


func test_varios_acertos_somam_30_por_cento_do_total() -> void:
	var l := _defendendo()
	for i in 5:
		_acertar(l, _poder(100.0), 20.0)
	assert_float(l.lutadores[1].vida).is_equal_approx(970.0, 0.01)


func test_dano_na_defesa_pode_acabar_o_round() -> void:
	var l := _defendendo()
	l.lutadores[1].vida = 20.0
	_acertar(l, _poder(100.0), 100.0)
	assert_float(l.lutadores[1].vida).is_equal(0.0)
	AjudaLuta.passar(l, 1)
	assert_int(l.partida.fase).is_not_equal(Partida.Fase.LUTANDO)


func test_so_os_golpes_de_todos_sao_comuns() -> void:
	for nome in DirAccess.get_files_at("res://dados/golpes"):
		var golpe: DadosGolpe = load("res://dados/golpes/" + nome)
		assert_bool(golpe is DadosPoder).override_failure_message(nome).is_equal(not nome.get_basename() in COMUNS)


## Um golpe a cada 20 passos, com a defesa apertada de novo em momentos diferentes.
func test_mil_golpes_na_defesa_e_nenhum_parry() -> void:
	var l := AjudaLuta.luta(1.6)
	var golpes := 0
	var passo := 0
	while golpes < 1000:
		passo += 1
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, passo % 23 > 1))
		if passo % 20 != 0:
			continue
		golpes += 1
		l.lutadores[1].vida = 1000.0
		l.partida.relogio = 5000
		if l.lutadores[1].estado == E.DEFENDENDO:
			assert_int(_acertar(l, _poder(30.0) if golpes % 2 else l.lutadores[0].dados.leves[0], 30.0)).is_equal(Combate.Resultado.DEFENDIDO)


func test_apos_defender_fica_preso_8_passos() -> void:
	var l := AjudaLuta.luta(1.6)
	_leve_na_defesa(l)
	AjudaLuta.passar(l, 7)
	assert_int(l.lutadores[1].estado).is_equal(E.DEFENDENDO)
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)


func test_no_ar_nao_existe_defesa() -> void:
	var l := AjudaLuta.luta()
	l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
	for i in 14:
		AjudaLuta.passar(l, 1, _guarda())
		assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)


func test_da_para_sair_da_defesa_com_dash() -> void:
	var l := AjudaLuta.luta()
	AjudaLuta.passar(l, 10, _guarda())
	l.avancar(AjudaLuta.pedir(A.DASH, Vector2(1, 0), true), AjudaLuta.pedir())
	assert_int(l.lutadores[0].estado).is_equal(E.DASH)


func _guarda() -> Comando:
	return AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)


func _leve_na_defesa(l: Luta) -> void:
	AjudaLuta.passar(l, 1, null, _guarda())
	l.avancar(AjudaLuta.pedir(A.LEVE), _guarda())
	AjudaLuta.passar(l, 5, null, _guarda())


func _defendendo() -> Luta:
	var l := AjudaLuta.luta(1.6)
	AjudaLuta.passar(l, 2, null, _guarda())
	return l


func _acertar(l: Luta, golpe: DadosGolpe, dano: float) -> Combate.Resultado:
	return Combate.atingir(l, l.lutadores[0], l.lutadores[1], golpe, Vector3.ZERO, Vector3.FORWARD, dano)


func _poder(dano: float) -> DadosPoder:
	var p := DadosPoder.new()
	p.nome = &"poder"
	p.dano = dano
	return p
