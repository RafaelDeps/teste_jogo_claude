extends GdUnitTestSuite
## O bot joga de Apostador e sabe fugir dele (specs/003-apostador, FR-015).


func test_usa_o_kit_inteiro_contra_cada_um() -> void:
	for contra: String in ["elementos", "tinta", "arsenal"]:
		var usados := {}
		var partidas := LutasDeTeste.jogar(5, "apostador", contra, "medio", "medio")
		for p: Array in partidas:
			for e: Evento in p[1]:
				if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
					usados[e.nome] = usados.get(e.nome, 0) + 1
		usados[&"corrente"] = LutasDeTeste.contar(partidas, Evento.Tipo.CORRENTE, 0)
		print("DURACAO: apostador x %s em 5 partidas: " % contra, usados)
		var roubado := (load("res://dados/lutadores/%s.tres" % contra) as DadosLutador).especial.nome
		for nome: StringName in [&"dado", &"cartas", &"corte", &"roubo", roubado]:
			assert_int(usados.get(nome, 0)).override_failure_message("%s contra %s: %s" % [nome, contra, usados]).is_greater_equal(5)
		# Mais rapido que todos, ele precisa menos da corrente.
		assert_int(usados[&"corrente"]).override_failure_message("corrente contra %s" % contra).is_greater_equal(3)


func test_joga_dado_no_meio_dos_golpes() -> void:
	var l := _luta("apostador", "elementos", 3, 5.0)
	var bots := [_bot("medio", 3), _bot("medio", 11)]
	var juntos := 0
	for i in 60 * 120:
		l.avancar((bots[0] as Bot).decidir(l, 0), (bots[1] as Bot).decidir(l, 1))
		var golpe := l.lutadores[0].golpe_atual
		for e in l.eventos:
			if e.tipo == Evento.Tipo.PODER_SAIU and e.quem == 0 and e.nome == &"dado" and golpe and not golpe is DadosDado:
				juntos += 1
	assert_int(juntos).is_greater_equal(3)


func test_contra_outro_igual_rouba_e_caem_6_dados() -> void:
	var viu := 0
	for p: Array in LutasDeTeste.jogar(3, "apostador", "apostador", "medio", "medio"):
		assert_int((p[0] as Luta).partida.fase).is_equal(Partida.Fase.FIM_DE_PARTIDA)
		for e: Evento in p[1]:
			viu += 1 if e.tipo == Evento.Tipo.ESPECIAL_SAIU and e.nome == &"roubo" else 0
	assert_int(viu).is_greater_equal(3)


func test_nao_reage_ao_numero_antes_de_o_dado_parar() -> void:
	for quem: String in ["elementos", "apostador"]:
		for semente in 4:
			var a := _luta("apostador", quem, semente, 8.0)
			var b := _luta("apostador", quem, semente, 8.0)
			for l: Luta in [a, b]:
				for i in 3:
					var e := KitApostador.rolar(l, 0, _dado(l), Vector3(i - 1, 5, 0), Vector3.ZERO, 5 if l == a else 6)
					e.espera = 20 * i
			var bots := [_bot("dificil", semente), _bot("dificil", semente), _bot("dificil", semente + 9), _bot("dificil", semente + 9)]
			for i in 200:
				var de_a := [(bots[0] as Bot).decidir(a, 0), (bots[2] as Bot).decidir(a, 1)]
				var de_b := [(bots[1] as Bot).decidir(b, 0), (bots[3] as Bot).decidir(b, 1)]
				if a.efeitos.any(func(e: Efeito) -> bool: return e.parado):
					break
				for j in 2:
					assert_bool(de_a[j].acao == de_b[j].acao and de_a[j].mover == de_b[j].mover and de_a[j].defender == de_b[j].defender).is_true()
				a.avancar(de_a[0], de_a[1])
				b.avancar(de_b[0], de_b[1])


func test_sai_andando_da_explosao() -> void:
	assert_int(_escapadas("dificil", 5)).is_greater_equal(24)
	assert_int(_escapadas("facil", 5)).is_less(_escapadas("dificil", 5))


func test_foge_do_buraco() -> void:
	assert_int(_escapadas("dificil", 6)).is_greater_equal(24)


func test_de_perto_do_buraco_sai_com_dash() -> void:
	var dashes := 0
	for semente in 20:
		var l := _luta("apostador", "elementos", semente, 10.0)
		KitApostador.abrir_buraco(l, 0, _dado(l).buraco, l.lutadores[1].posicao + Vector3(1.8, 0, 0))
		var y := _parado("dificil", semente)
		for i in 60:
			l.avancar(Comando.new(), y.decidir(l, 1))
			dashes += 1 if AjudaLuta.teve(l, Evento.Tipo.DASH) else 0
	assert_int(dashes).is_greater_equal(14)


## De 30 lutas, em quantas quem estava parado escapou sem levar dano.
func _escapadas(nivel: String, numero: int) -> int:
	var escapou := 0
	for semente in 30:
		var l := _luta("apostador", "elementos", semente, 10.0)
		var ele := l.lutadores[1]
		var e := KitApostador.rolar(l, 0, _dado(l), ele.posicao + Vector3(1.5, 0.22, 0), Vector3.ZERO, numero)
		l.efeitos.erase(e)
		KitApostador.resolver(l, e)
		var y := _parado(nivel, semente)
		for i in 150:
			l.avancar(Comando.new(), y.decidir(l, 1))
			if l.efeitos.is_empty():
				break
			if i > 45:
				y._mudar_plano(Bot.Plano.ESPERAR, 200)
		escapou += 1 if ele.vida == ele.vida_maxima else 0
	return escapou


func _luta(a: String, b: String, semente: int, distancia: float) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres").duplicate()
	c.gerais.passos_abertura = 0
	c.gerais.distancia_inicial = distancia
	c.lutadores = [load("res://dados/lutadores/%s.tres" % a), load("res://dados/lutadores/%s.tres" % b)]
	return Luta.new(c, semente)


func _dado(l: Luta) -> DadosDado:
	return l.lutadores[0].dados.poderes[0]


func _bot(nivel: String, semente: int) -> Bot:
	return Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)


func _parado(nivel: String, semente: int) -> Bot:
	var y := _bot(nivel, semente)
	y._mudar_plano(Bot.Plano.ESPERAR, 200)
	return y
