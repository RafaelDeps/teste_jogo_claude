extends GdUnitTestSuite
## O bot canta de meia distancia, chama o pedestal quando alguem esta no caminho e sai do muro da morte (018).

const A := Comando.Acao


func test_usa_tudo_o_que_ele_tem() -> void:
	var usados := {}
	var gastou := 0.0
	var trouxe := 0.0
	for quem: Array in [["elementos", "medio"], ["ronin", "dificil"]]:
		for p: Array in LutasDeTeste.jogar(8, "vocalista", quem[0], quem[1], quem[1]):
			for e: Evento in p[1]:
				if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU, Evento.Tipo.EFEITO_NASCEU]:
					usados[e.nome] = usados.get(e.nome, 0) + 1
					if e.nome == &"sangrou":
						gastou += e.forca
			trouxe += p[0].lutadores[0].curado
	print("DURACAO: vocalista em 16 partidas: ", usados, " gastou ", int(gastou), " trouxe ", int(trouxe))
	for nome: StringName in [&"gutural", &"pedestal", &"volta_pedestal", &"sangria", &"muro", &"muro_bateu"]:
		assert_int(usados.get(nome, 0)).override_failure_message(nome).is_greater_equal(10)
	assert_float(trouxe / gastou).is_greater(0.33)


func test_quase_sem_vida_nao_sangra() -> void:
	var l := AjudaLuta.luta_com("vocalista", 1.8)
	l.lutadores[0].vida = 130.0
	var rng := RandomNumberGenerator.new()
	l.lutadores[0].recargas[0] = 99
	l.lutadores[0].recargas[1] = 99
	assert_int(BotPoderes.servir(l, l.lutadores[0], 1.8, false, rng)).is_equal(A.NENHUMA)
	l.lutadores[0].vida = 900.0
	assert_int(BotPoderes.servir(l, l.lutadores[0], 1.8, false, rng)).is_equal(A.PODER_3)


func test_chama_o_pedestal_com_alguem_no_caminho() -> void:
	var l := AjudaLuta.luta_com("vocalista", 11.0)
	var ele := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(A.PODER_2), AjudaLuta.pedir())
	l.lutadores[1].posicao += Vector3(6, 0, 0)
	AjudaLuta.passar(l, 70)
	var m := KitVocalista.mastro_de(l, 0)
	assert_bool(BotPoderes.vale_chamar(l, ele)).is_false()
	l.lutadores[1].posicao = ele.posicao.lerp(m.posicao, 0.5)
	assert_bool(BotPoderes.vale_chamar(l, ele)).is_true()


func test_sai_do_risco_do_muro() -> void:
	for caso: Array in [["facil", 0.0, 0.85], ["medio", 0.3, 0.98], ["dificil", 0.5, 1.0]]:
		var livres := 0
		for semente in 30:
			var l := AjudaLuta.luta_com("vocalista", 6.0, semente)
			l.lutadores[0].especial = 100.0
			var y := Bot.new(load("res://dados/bot/%s.tres" % caso[0]), semente)
			y._mudar_plano(Bot.Plano.ESPERAR, 300)
			l.avancar(AjudaLuta.pedir(A.ESPECIAL), y.decidir(l, 1))
			for i in 130:
				l.avancar(Comando.new(), y.decidir(l, 1))
			livres += 1 if l.lutadores[1].vida == 1000.0 else 0
		print("DURACAO: ", caso[0], " saiu do muro ", livres, " de 30")
		assert_float(livres / 30.0).is_between(caso[1], caso[2])
