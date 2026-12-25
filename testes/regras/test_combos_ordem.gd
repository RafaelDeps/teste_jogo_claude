extends GdUnitTestSuite
## A ordem dos botoes muda o golpe, e nenhum aperto se perde (011, historia 2).

const A := Comando.Acao
const E := Lutador.Estado
const PESADOS := ["L L L", "L P P", "L L P", "P ... P", "P L", "ar: L L L", "ar: L P"]


func test_cada_ordem_da_o_seu_golpe(comando: String, golpe: String, test_parameters := [["P", "pesado_abre"], ["L P", "pesado_meio"], ["L P P", "teste_1"], ["L L P", "teste_2"], ["P ... P", "teste_3"], ["P L", "teste_4"], ["L L L", "teste_0"], ["ar: L L L", "teste_5"], ["ar: L P", "teste_6"]]) -> void:
	for distancia: float in [1.6, 6.0]:
		var l := AjudaLuta.luta_combos(PESADOS, distancia)
		if DadosCombo.no_ar(comando):
			AjudaLuta.erguer(l, 6.5)
		AjudaLuta.fazer(l, comando)
		assert_str(l.lutadores[0].golpe_atual.nome).override_failure_message("%s a %.1f m" % [comando, distancia]).is_equal(golpe)


func test_o_pesado_que_abre_nao_arremessa_e_o_sozinho_continua_arremessando() -> void:
	var l := AjudaLuta.luta_combos(PESADOS)
	AjudaLuta.fazer(l, "P")
	AjudaLuta.passar(l, 16)
	assert_int(l.lutadores[1].estado).is_equal(E.ATORDOADO)
	l = AjudaLuta.luta_combos(["L L L", "L P", "ar: L L"])
	AjudaLuta.fazer(l, "P")
	AjudaLuta.passar(l, 16)
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("pesado")
	assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)


## Seis toques quaisquer, cada um seguido ou com pausa: com o lutador livre, o golpe sai no mesmo passo.
func test_todo_aperto_da_um_golpe() -> void:
	for distancia: float in [1.6, 7.0]:
		var l := AjudaLuta.luta_combos(PESADOS, distancia)
		var ele := l.lutadores[0]
		for caso in range(0, 4096, 5):
			ele.mudar(E.LIVRE)
			Combos.largar(ele)
			ele.comando_guardado = A.NENHUMA
			l.partida.relogio = 5000
			_recolocar(l, distancia)
			for i in 6:
				var qual := caso >> (i * 2) & 3
				while ele.estado != E.LIVRE:
					AjudaLuta.passar(l, 1)
				if qual & 1:
					AjudaLuta.passar(l, 5)
				l.avancar(AjudaLuta.pedir(A.PESADO if qual & 2 else A.LEVE), AjudaLuta.pedir())
				if ele.estado != E.ATACANDO:
					fail("caso %d, toque %d" % [caso, i])
					return
				_recolocar(l, distancia)


func test_fora_da_lista_recomeca_com_o_botao_apertado() -> void:
	var l := AjudaLuta.luta_combos(PESADOS, 6.0)
	AjudaLuta.fazer(l, "L P L")
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("leve_1")
	l = AjudaLuta.luta_combos(PESADOS, 6.0)
	AjudaLuta.fazer(l, "L L L L")
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("leve_1")
	l = AjudaLuta.luta_combos(["L L L", "ar: L L"], 6.0)
	AjudaLuta.fazer(l, "L P")
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("pesado")


## Leve e pesado em todo passo, com tudo acertando: um golpe so entra em outro ate o fim da arvore.
func test_cancelar_sempre_tem_fim() -> void:
	for ordem: Array in [[A.LEVE, A.LEVE], [A.PESADO, A.PESADO], [A.LEVE, A.PESADO], [A.PESADO, A.LEVE]]:
		var l := AjudaLuta.luta_combos(PESADOS)
		l.gerais.combo_max_acertos = 1000
		l.gerais.combo_max_passos = 100000
		var seguidos := 0
		var ultima := -1
		for i in 400:
			_recolocar(l, 1.4)
			l.avancar(AjudaLuta.pedir(ordem[i % 2]), AjudaLuta.pedir())
			var ele := l.lutadores[0]
			if ele.estado != E.ATACANDO:
				seguidos = 0
			elif ele.acao != ultima:
				seguidos = seguidos + 1 if ele.combo_no == 0 or ele.dados.arvore().nos[ele.combo_no].toques > 1 else 1
				ultima = ele.acao
			assert_int(seguidos).is_less_equal(4)


func test_o_golpe_final_so_cancela_no_que_ja_cancelava() -> void:
	for acao: Comando.Acao in [A.DASH, A.PULO]:
		var l := AjudaLuta.luta_combos(PESADOS)
		AjudaLuta.fazer(l, "L L P")
		AjudaLuta.passar(l, 11)
		assert_bool(l.lutadores[0].conectou).is_true()
		l.avancar(AjudaLuta.pedir(acao), AjudaLuta.pedir())
		assert_int(l.lutadores[0].estado).is_equal(E.DASH if acao == A.DASH else E.LIVRE)
	var l := AjudaLuta.luta_combos(PESADOS)
	AjudaLuta.fazer(l, "L L P")
	AjudaLuta.passar(l, 11)
	l.avancar(AjudaLuta.pedir(A.PESADO), AjudaLuta.pedir())
	assert_str(l.lutadores[0].golpe_atual.nome).is_equal("teste_2")


func test_poder_e_especial_tambem_cancelam_um_golpe_que_acertou() -> void:
	for acao: Comando.Acao in [A.PODER_1, A.ESPECIAL]:
		var l := AjudaLuta.luta_combos(PESADOS)
		var d := l.lutadores[0].dados
		var p := DadosPoder.new()
		p.nome = &"qualquer"
		p.preparo = 10
		p.corpo_a_corpo = true
		d.poderes = [p]
		d.especial = p
		l.lutadores[0].recargas.resize(1)
		l.lutadores[0].guardados.resize(1)
		l.lutadores[0].especial = 100.0
		d.leves[0].cancela_em = 495
		AjudaLuta.fazer(l, "L")
		AjudaLuta.passar(l, 7)
		l.avancar(AjudaLuta.pedir(acao), AjudaLuta.pedir())
		assert_str(l.lutadores[0].golpe_atual.nome).is_equal("qualquer")
		assert_int(l.lutadores[0].combo_no).is_equal(0)


func _recolocar(l: Luta, distancia: float) -> void:
	l.lutadores[0].posicao = Vector3(0, l.lutadores[0].posicao.y, 0)
	l.lutadores[1].posicao = Vector3(0, 0, -distancia)
	l.lutadores[1].vida = 1000.0
