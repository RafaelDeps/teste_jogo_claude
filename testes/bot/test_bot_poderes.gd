extends GdUnitTestSuite
## Bot com kit completo (T064).


func test_bot_usa_os_tres_poderes_e_o_especial() -> void:
	var usados := {}
	for p: Array in LutasDeTeste.jogar(12, "elementos", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
	print("DURACAO: usos em 12 partidas: ", usados)
	for nome: StringName in [&"fogo", &"agua", &"terra", &"quatro_elementos"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(12)


func test_bot_quase_nunca_pede_poder_em_recarga() -> void:
	var jogadas := LutasDeTeste.jogar(12, "elementos", "elementos", "dificil", "dificil")
	var negados := LutasDeTeste.contar(jogadas, Evento.Tipo.PODER_NEGADO)
	assert_int(negados).is_less(LutasDeTeste.contar(jogadas, Evento.Tipo.PODER_SAIU) / 5)


## Bot parado de proposito: so sai do lugar se reagir ao aviso.
func test_quanto_mais_dificil_mais_sai_do_aviso_da_terra() -> void:
	var dificil := _escapadas("dificil")
	assert_int(dificil).is_greater_equal(24)
	assert_int(_escapadas("facil")).is_less(dificil / 2)


func _escapadas(nivel: String) -> int:
	var escapou := 0
	for semente in 30:
		var l := _luta("elementos", "boneco", semente)
		l.gerais.passos_abertura = 0
		l.partida.preparar_round(l)
		var y := _bot(nivel, semente)
		y._mudar_plano(Bot.Plano.ESPERAR, 200)
		var c := Comando.new()
		c.apertar(Comando.Acao.PODER_3)
		l.avancar(c, y.decidir(l, 1))
		assert_int(l.efeitos.size()).is_equal(1)
		for i in 40:
			l.avancar(Comando.new(), y.decidir(l, 1))
		escapou += 1 if l.lutadores[1].vida == l.lutadores[1].vida_maxima else 0
	return escapou


func _luta(a: String, b: String, semente: int) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres").duplicate()
	c.lutadores = [load("res://dados/lutadores/%s.tres" % a), load("res://dados/lutadores/%s.tres" % b)]
	return Luta.new(c, semente)


func _bot(nivel: String, semente: int) -> Bot:
	return Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)
