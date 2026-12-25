extends GdUnitTestSuite
## Os combos de verdade, de quem ja tem lista: todo comando sai, conecta e paga o risco (011, historia 3).

const A := Comando.Acao
const E := Lutador.Estado
const NO_ALTO := 2.6


## SC-001: na ponta de cada tempo, com o golpe acertando e no vazio.
func test_todo_comando_sai_na_ponta_de_cada_tempo() -> void:
	for nome in _com_lista():
		for c in _dados(nome).combos:
			for longe: float in [1.6, 9.0]:
				for espera: Array in [[1, 5], [4, 13], [4, 22]]:
					var l := _luta(nome, longe, DadosCombo.no_ar(c.comando))
					if longe > 2.0 and DadosCombo.no_ar(c.comando):
						# Alto o bastante para o chao nao chegar antes do ultimo toque: aqui so o tempo e conferido.
						l.gerais.altura_maxima = 40.0
						l.lutadores[0].posicao.y = 30.0
					_fazer(l, c, espera[0], espera[1], longe > 2.0)
					var saiu := l.lutadores[0].golpe_atual
					assert_str(String(saiu.nome) if saiu else "nada").override_failure_message("%s %s, espera %s, a %.1f m" % [nome, c.comando, espera, longe]).is_equal(c.golpe.nome)


## Seguido, ou na primeira metade da pausa, quem levou o primeiro golpe leva todos.
func test_todo_combo_conecta_inteiro() -> void:
	for nome in _com_lista():
		for c in _dados(nome).combos:
			for espera: int in [5, 13]:
				var l := _luta(nome, 1.5, DadosCombo.no_ar(c.comando))
				_fazer(l, c, 1, espera)
				var acertos := _ate_o_fim(l)
				assert_int(acertos).override_failure_message("%s %s com espera %d" % [nome, c.comando, espera]).is_equal(c.toques().size())


func test_dois_lutadores_tem_no_maximo_tres_comandos_iguais() -> void:
	var nomes := _com_lista()
	for i in nomes.size():
		for j in range(i + 1, nomes.size()):
			var iguais := 0
			for a in _dados(nomes[i]).combos:
				for b in _dados(nomes[j]).combos:
					iguais += 1 if a.comando == b.comando else 0
			assert_int(iguais).override_failure_message("%s e %s" % [nomes[i], nomes[j]]).is_less_equal(3)


func test_cada_golpe_proprio_e_de_um_so_e_nao_repete_um_poder() -> void:
	var vistos := {}
	for nome in _com_lista():
		var d := _dados(nome)
		for c in d.combos:
			assert_bool(vistos.has(c.golpe.nome)).override_failure_message(c.golpe.nome).is_false()
			vistos[c.golpe.nome] = true
			assert_str(c.golpe.nome).starts_with(nome + "_")
			for p in d.poderes:
				assert_str(c.golpe.nome).is_not_equal(p.nome)


## FR-008 e SC-006.
func test_o_combo_mais_forte_do_chao_tem_pausa_e_vale_o_risco() -> void:
	var menor := INF
	for nome: String in Escolha.LUTADORES:
		menor = minf(menor, (load("res://dados/geral.tres") as DadosGerais).vida * _dados(nome).fator_vida)
	for nome in _com_lista():
		var so_leve := 0.0
		var com_pausa := 0.0
		var sem_pausa := 0.0
		for c in _dados(nome).combos:
			var l := _luta(nome, 1.5, DadosCombo.no_ar(c.comando))
			# Longe do muro: a batida nele paga a parte dela, igual para qualquer golpe.
			l.gerais.muro_dano = 0.0
			var antes := l.lutadores[1].vida
			_fazer(l, c, 1, 5)
			_ate_o_fim(l)
			var tirou := antes - l.lutadores[1].vida
			assert_float(tirou).override_failure_message("%s %s tira %.0f" % [nome, c.comando, tirou]).is_less(menor * 0.35 - 40.0)
			if DadosCombo.no_ar(c.comando):
				continue
			if DadosCombo.PAUSA in c.comando:
				com_pausa = maxf(com_pausa, tirou)
			else:
				sem_pausa = maxf(sem_pausa, tirou)
				if not "P" in c.comando:
					so_leve = maxf(so_leve, tirou)
		assert_float(com_pausa).override_failure_message("%s: %.0f com pausa, %.0f sem" % [nome, com_pausa, sem_pausa]).is_greater(sem_pausa)
		assert_float(com_pausa / so_leve).override_failure_message("%s: %.0f sobre %.0f" % [nome, com_pausa, so_leve]).is_between(1.15, 1.4)


## Quem leva o ultimo golpe sempre consegue sair antes de outro combo comecar.
func test_golpe_final_nao_emenda_em_outro_combo_sozinho() -> void:
	for nome in _com_lista():
		for c in _dados(nome).combos:
			if not c.golpe.arremessa():
				assert_int(c.golpe.atordoamento).override_failure_message(c.golpe.nome).is_less_equal(c.golpe.ativo + c.golpe.recuperacao + 4)


func test_quem_sobe_pode_ser_seguido_e_quem_desce_cai() -> void:
	for nome in _com_lista():
		for c in _dados(nome).combos:
			if c.papel == DadosCombo.Papel.NENHUM:
				continue
			var l := _luta(nome, 1.5, DadosCombo.no_ar(c.comando))
			_fazer(l, c, 1, 5)
			assert_int(AjudaLuta.ate(l, 25, func() -> bool: return l.lutadores[0].conectou)).is_greater_equal(0)
			if c.papel == DadosCombo.Papel.DESCE:
				assert_int(AjudaLuta.ate(l, 25, func() -> bool: return not l.lutadores[1].no_ar() and not l.lutadores[0].no_ar())).override_failure_message(nome).is_greater_equal(0)
				continue
			l.avancar(AjudaLuta.pedir(A.PULO), AjudaLuta.pedir())
			while l.pausa > 0:
				AjudaLuta.passar(l, 1)
			AjudaLuta.passar(l, 9)
			assert_float(l.lutadores[1].posicao.y).is_greater(1.0)
			var antes := l.lutadores[1].acertos_recebidos
			AjudaLuta.fazer(l, "ar: L")
			AjudaLuta.passar(l, 14)
			assert_int(l.lutadores[1].acertos_recebidos).override_failure_message(nome).is_equal(antes + 1)


## FR-011: a defesa segura o combo inteiro; golpe comum nao tira nada, o proprio tira 30%.
func test_a_defesa_segura_o_combo_inteiro() -> void:
	for nome in _com_lista():
		for c in _dados(nome).combos:
			if DadosCombo.no_ar(c.comando):
				continue
			var l := _luta(nome, 1.5, false)
			var guarda := AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true)
			AjudaLuta.passar(l, 4, null, guarda)
			var antes := l.lutadores[1].vida
			_fazer(l, c, 1, 5, true, guarda)
			assert_str(l.lutadores[0].golpe_atual.nome).is_equal(c.golpe.nome)
			# O DJ no tempo da batida bate mais, e o golpe proprio no meio de outro comando tambem passa.
			var vale := _dados(nome).fator_dano * 0.3 * (KitDj.NO_RITMO if nome == "dj" else 1.0)
			var no_meio := _proprios_no_meio(nome, c.comando) * vale
			assert_float(antes - l.lutadores[1].vida).override_failure_message("%s %s: comum tirou vida na defesa" % [nome, c.comando]).is_equal_approx(no_meio, 0.1)
			for i in 45:
				AjudaLuta.passar(l, 1, null, guarda)
				assert_int(l.lutadores[1].estado).override_failure_message("%s %s abriu a defesa" % [nome, c.comando]).is_equal(E.DEFENDENDO)
			var deve := (c.golpe as DadosAssinatura).total() * vale + no_meio
			var tirou := antes - l.lutadores[1].vida
			# O empurrao na defesa pode deixar a ultima batida curta, nunca passar da conta.
			assert_float(tirou).override_failure_message("%s %s tirou %.0f de %.0f" % [nome, c.comando, tirou, deve]).is_less_equal(deve + 0.1)


## FR-010.
func test_o_parry_vale_contra_todo_golpe_proprio_que_nao_vem_do_chao() -> void:
	for nome in _com_lista():
		for c in _dados(nome).combos:
			var p := c.golpe as DadosAssinatura
			var l := _luta(nome, 1.5, false)
			assert_bool(p.aparavel).override_failure_message(p.nome).is_equal(p.lugar != DadosAssinatura.Lugar.NO_CHAO)
			assert_int(p.preparo).is_greater_equal(8)
			Combate.golpear(l, l.lutadores[0], p)
			AjudaLuta.passar(l, p.preparo - 5)
			l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.APARAR))
			var aparou := AjudaLuta.ate(l, 14, func() -> bool: return AjudaLuta.teve(l, Evento.Tipo.DEFESA_PERFEITA)) >= 0
			assert_bool(aparou).override_failure_message("%s e o parry" % p.nome).is_equal(p.aparavel)


## Dano dos golpes proprios que ja sairam antes do fim deste comando.
func _proprios_no_meio(nome: String, comando: String) -> float:
	var soma := 0.0
	for outro in _dados(nome).combos:
		if outro.comando != comando and comando.begins_with(outro.comando + " "):
			soma += (outro.golpe as DadosAssinatura).total()
	return soma


func _com_lista() -> Array[String]:
	var nomes: Array[String] = []
	for nome: String in Escolha.LUTADORES:
		if not _dados(nome).combos.is_empty():
			nomes.append(nome)
	assert_int(nomes.size()).is_equal(Escolha.LUTADORES.size())
	# A segunda forma de quem muda de corpo tem a propria lista.
	nomes.append("maldita_fera")
	return nomes


func _dados(nome: String) -> DadosLutador:
	return load(LutaVisao.LUTADORES % nome)


func _luta(nome: String, distancia: float, no_ar: bool) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = (load("res://dados/geral.tres") as DadosGerais).duplicate()
	c.gerais.distancia_inicial = distancia
	c.gerais.passos_abertura = 0
	c.lutadores = [_dados(nome), AjudaLuta.lutador()]
	var l := Luta.new(c, 1)
	l.partida.fase = Partida.Fase.LUTANDO
	if no_ar:
		AjudaLuta.erguer(l, NO_ALTO)
	return l


## Cada toque sai no passo pedido depois do fim do golpe anterior. No vazio o golpe nao cancela, e a conta e sempre essa.
func _fazer(l: Luta, c: DadosCombo, sem_pausa: int, com_pausa: int, no_vazio := false, dele: Comando = null) -> void:
	var ele := l.lutadores[0]
	var primeiro := true
	for t: Array in c.toques():
		if not primeiro and (t[1] or no_vazio):
			var quando := (com_pausa if t[1] else sem_pausa) - 1
			for i in 120:
				if l.pausa == 0 and ele.combo_espera >= quando and (quando > 0 or ele.passos_no_estado >= ele.duracao):
					break
				AjudaLuta.passar(l, 1, null, dele)
		primeiro = false
		var antes := ele.acao
		l.avancar(AjudaLuta.pedir(t[0]), dele if dele else AjudaLuta.pedir())
		for i in 90:
			if ele.acao != antes and ele.estado == E.ATACANDO:
				break
			AjudaLuta.passar(l, 1, null, dele)


## Quantos acertos o inimigo tinha quando se soltou, ou no fim do golpe.
func _ate_o_fim(l: Luta) -> int:
	var mais := 0
	for i in 70:
		mais = maxi(mais, l.lutadores[1].acertos_recebidos)
		AjudaLuta.passar(l, 1)
	return mais
