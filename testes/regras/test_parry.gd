extends GdUnitTestSuite
## specs/010-parry-rework, historia 1. Nos testes a janela e a abertura do erro tem 15 passos cada, como no jogo.

const A := Comando.Acao
const E := Lutador.Estado
## O pesado de teste acerta neste passo.
const ACERTA := 15


func test_qualquer_aperto_dentro_da_janela_apara() -> void:
	for antes in 15:
		var l := _pesado_com_parry(antes)
		assert_float(l.lutadores[1].vida).override_failure_message("apertou %d passos antes" % antes).is_equal(1000.0)
		assert_int(l.lutadores[0].estado).is_equal(E.EXPOSTO)
		assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)


func test_cedo_demais_leva_o_golpe_inteiro() -> void:
	var l := AjudaLuta.luta(1.6)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.APARAR))
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	AjudaLuta.passar(l, ACERTA - 1)
	assert_float(l.lutadores[1].vida).is_equal(890.0)
	assert_int(l.lutadores[0].estado).is_not_equal(E.EXPOSTO)


func test_errar_deixa_aberto_por_um_quarto_de_segundo() -> void:
	var l := AjudaLuta.luta()
	l.avancar(AjudaLuta.pedir(A.APARAR), AjudaLuta.pedir())
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.PARRY_ABRIU)).is_true()
	AjudaLuta.passar(l, 14)
	assert_bool(l.lutadores[0].aparando()).is_true()
	AjudaLuta.passar(l, 1)
	assert_bool(l.lutadores[0].aparando()).is_false()
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.PARRY_ERROU)).is_true()
	# Nada sai no meio da abertura: nem golpe, nem dash, nem pulo, nem defesa.
	for acao: Comando.Acao in [A.LEVE, A.DASH, A.PULO, A.APARAR]:
		l.avancar(AjudaLuta.pedir(acao, Vector2.ZERO, true), AjudaLuta.pedir())
		assert_int(l.lutadores[0].estado).is_equal(E.APARANDO)
	l.lutadores[0].comando_guardado = A.NENHUMA
	AjudaLuta.passar(l, 10)
	assert_int(l.lutadores[0].estado).is_equal(E.APARANDO)
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)


func test_acertar_nao_avisa_erro() -> void:
	var l := _pesado_com_parry(3)
	for i in 40:
		AjudaLuta.passar(l, 1)
		assert_bool(AjudaLuta.teve(l, Evento.Tipo.PARRY_ERROU)).is_false()


func test_quem_errou_com_a_defesa_segurada_volta_a_defender() -> void:
	var l := AjudaLuta.luta()
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	AjudaLuta.passar(l, 5, guarda)
	l.avancar(AjudaLuta.pedir(A.APARAR, Vector2.ZERO, true), AjudaLuta.pedir())
	assert_int(l.lutadores[0].estado).is_equal(E.APARANDO)
	AjudaLuta.passar(l, 29, guarda)
	assert_int(l.lutadores[0].estado).is_equal(E.APARANDO)
	AjudaLuta.passar(l, 1, guarda)
	assert_int(l.lutadores[0].estado).is_equal(E.DEFENDENDO)


func test_da_para_aparar_entre_dois_golpes_defendidos() -> void:
	var l := AjudaLuta.luta(1.6)
	var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
	AjudaLuta.passar(l, 3, null, guarda)
	l.lutadores[1].preso_na_defesa = 8
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.APARAR, Vector2.ZERO, true))
	assert_int(l.lutadores[1].estado).is_equal(E.APARANDO)


func test_nao_cancela_o_proprio_golpe_nem_o_atordoamento() -> void:
	var l := AjudaLuta.luta()
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	l.lutadores[0].conectou = true
	AjudaLuta.passar(l, 3)
	l.avancar(AjudaLuta.pedir(A.APARAR), AjudaLuta.pedir())
	assert_int(l.lutadores[0].estado).is_equal(E.ATACANDO)
	l.lutadores[1].mudar(E.ATORDOADO, 20)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.APARAR))
	assert_int(l.lutadores[1].estado).is_equal(E.ATORDOADO)


func test_aperto_um_pouco_cedo_fica_guardado() -> void:
	var l := AjudaLuta.luta()
	l.lutadores[0].mudar(E.ATORDOADO, 6)
	l.avancar(AjudaLuta.pedir(A.APARAR), AjudaLuta.pedir())
	AjudaLuta.passar(l, 6)
	assert_int(l.lutadores[0].estado).is_equal(E.APARANDO)


func test_parry_da_especial_e_carga_de_dash() -> void:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[1].cargas_dash = 0
	l.lutadores[1].recarga_dash = 40
	_leve_aparado(l)
	assert_int(l.lutadores[1].cargas_dash).is_equal(1)
	assert_float(l.lutadores[1].especial).is_equal(10.0)


func test_ganhos_do_parry_respeitam_os_limites() -> void:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[1].especial = 95.0
	_leve_aparado(l)
	assert_int(l.lutadores[1].cargas_dash).is_equal(2)
	assert_float(l.lutadores[1].especial).is_equal(100.0)


func test_quem_atacou_fica_exposto_por_30_passos() -> void:
	var l := AjudaLuta.luta(1.6)
	_leve_aparado(l)
	assert_bool(AjudaLuta.teve(l, Evento.Tipo.DEFESA_PERFEITA)).is_true()
	AjudaLuta.passar(l, 29)
	assert_int(l.lutadores[0].estado).is_equal(E.EXPOSTO)
	AjudaLuta.passar(l, 1)
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)


func test_acertou_pode_contra_atacar_na_hora() -> void:
	var l := AjudaLuta.luta(1.6)
	_leve_aparado(l)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PESADO))
	assert_int(l.lutadores[1].estado).is_equal(E.ATACANDO)
	assert_bool(l.lutadores[1].aparando()).is_false()
	AjudaLuta.passar(l, 14)
	assert_float(l.lutadores[0].vida).is_less(1000.0)


func test_um_aperto_segura_a_rajada_inteira() -> void:
	var l := AjudaLuta.luta(1.6)
	_leve_aparado(l)
	for i in 4:
		AjudaLuta.passar(l, 12)
		assert_int(Combate.atingir(l, l.lutadores[0], l.lutadores[1], l.lutadores[0].dados.leves[0], Vector3.ZERO, Vector3.FORWARD, 30.0)).is_equal(Combate.Resultado.APARADO)
	AjudaLuta.passar(l, 15)
	assert_bool(l.lutadores[1].aparando()).is_false()
	assert_int(l.lutadores[1].estado).is_equal(E.LIVRE)


func test_agir_ou_apanhar_acaba_com_a_janela_renovada() -> void:
	for acao: Comando.Acao in [A.PULO, A.DASH, A.LEVE]:
		var l := AjudaLuta.luta(1.6)
		_leve_aparado(l)
		l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(acao))
		assert_int(l.lutadores[1].janela_parry).is_equal(0)
	var l := AjudaLuta.luta(1.6)
	_leve_aparado(l)
	var chao := AjudaLuta.golpe("chao", 5, 3, 10, 30.0, 20)
	chao.aparavel = false
	Combate.atingir(l, l.lutadores[0], l.lutadores[1], chao, Vector3.ZERO, Vector3.FORWARD, 30.0)
	assert_int(l.lutadores[1].janela_parry).is_equal(0)


func test_o_proximo_parry_nao_espera() -> void:
	var l := AjudaLuta.luta(1.6)
	_leve_aparado(l)
	AjudaLuta.passar(l, 30)
	_leve_aparado(l)
	assert_int(l.lutadores[0].estado).is_equal(E.EXPOSTO)


func test_apara_no_ar() -> void:
	var l := _no_ar()
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.APARAR))
	AjudaLuta.passar(l, 2)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(l.lutadores[0].estado).is_equal(E.EXPOSTO)
	assert_bool(l.lutadores[1].no_ar()).is_true()


func test_parry_no_ar_mantem_o_embalo_e_no_chao_freia() -> void:
	var lado := AjudaLuta.pedir(A.NENHUMA, Vector2(1, 0))
	var l := AjudaLuta.luta()
	l.avancar(AjudaLuta.pedir(A.PULO, Vector2(1, 0)), AjudaLuta.pedir())
	AjudaLuta.passar(l, 12, lado)
	var embalo := l.lutadores[0].velocidade.x
	l.avancar(AjudaLuta.pedir(A.APARAR, Vector2(1, 0)), AjudaLuta.pedir())
	assert_float(l.lutadores[0].velocidade.x).is_equal_approx(embalo, 0.01)
	var no_chao := AjudaLuta.luta()
	AjudaLuta.passar(no_chao, 12, lado)
	no_chao.avancar(AjudaLuta.pedir(A.APARAR, Vector2(1, 0)), AjudaLuta.pedir())
	assert_float(no_chao.lutadores[0].velocidade.x).is_equal(0.0)


func test_golpe_que_nao_da_para_aparar_acerta_em_cheio() -> void:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[0].dados.leves[0].aparavel = false
	_leve_aparado(l)
	assert_int(l.lutadores[0].estado).is_not_equal(E.EXPOSTO)
	assert_int(l.lutadores[1].estado).is_equal(E.ATORDOADO)
	assert_float(l.lutadores[1].vida).is_equal(970.0)


func test_parry_congela_a_luta() -> void:
	var l := AjudaLuta.luta(1.6)
	l.gerais.parry_pausa = 10
	_leve_aparado(l)
	assert_int(l.pausa).is_equal(10)


func test_round_novo_comeca_sem_parry_aberto() -> void:
	var l := AjudaLuta.luta()
	l.avancar(AjudaLuta.pedir(A.APARAR), AjudaLuta.pedir())
	l.partida.preparar_round(l)
	assert_bool(l.lutadores[0].aparando()).is_false()
	assert_int(l.lutadores[0].estado).is_equal(E.LIVRE)


## Pesado contra quem aperta o parry `antes` passos antes do acerto.
func _pesado_com_parry(antes: int) -> Luta:
	var l := AjudaLuta.luta(1.6)
	for passo in range(1, ACERTA + 1):
		l.avancar(AjudaLuta.pedir(A.PESADO if passo == 1 else A.NENHUMA), AjudaLuta.pedir(A.APARAR if ACERTA - passo == antes else A.NENHUMA))
	return l


func _leve_aparado(l: Luta) -> void:
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 2)
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.APARAR))
	AjudaLuta.passar(l, 2)


## Defensor a um palmo do chao e um leve a 3 passos de acertar.
func _no_ar() -> Luta:
	var l := AjudaLuta.luta(1.6)
	l.lutadores[1].posicao.y = 0.6
	l.lutadores[1].velocidade.y = 1.0
	l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
	AjudaLuta.passar(l, 2)
	return l
