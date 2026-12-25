extends GdUnitTestSuite
## O bot dirige a moto, freia do lado do inimigo, segura tiro na roda e sai de dentro do globo (016).

const A := Comando.Acao


func test_usa_tudo_o_que_ela_tem() -> void:
	var usados := {}
	for quem: Array in [["elementos", "medio"], ["ronin", "dificil"]]:
		for p: Array in LutasDeTeste.jogar(8, "motoqueira", quem[0], quem[1], quem[1]):
			for e: Evento in p[1]:
				if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU, Evento.Tipo.EFEITO_NASCEU]:
					usados[e.nome] = usados.get(e.nome, 0) + 1
	print("DURACAO: motoqueira em 16 partidas: ", usados)
	for nome: StringName in [&"arrancada", &"cavalo_de_pau", &"laco", &"empinada", &"globo", &"globo_fechou"]:
		assert_int(usados.get(nome, 0)).override_failure_message(nome).is_greater_equal(10)


func test_dirige_atras_de_quem_sai_da_frente() -> void:
	var l := AjudaLuta.luta_com("motoqueira", 9.0)
	var ela := l.lutadores[0]
	var x := Bot.new(_nivel(), 3)
	l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
	AjudaLuta.passar(l, 16)
	l.lutadores[1].posicao += Vector3(0, 0, 4)
	for i in 40:
		l.avancar(x.decidir(l, 0), AjudaLuta.pedir())
	assert_float(l.lutadores[1].vida).is_less(1000.0)
	assert_float(ela.posicao.y).is_equal(0.0)


func test_freia_do_lado_de_quem_escapou() -> void:
	var freou := 0
	for semente in 10:
		var l := AjudaLuta.luta_com("motoqueira", 9.0, semente)
		var ela := l.lutadores[0]
		var x := Bot.new(_nivel(), semente)
		l.avancar(AjudaLuta.pedir(A.PODER_1), AjudaLuta.pedir())
		for i in 90:
			# Sempre um passo ao lado: a moto nao alcanca de frente.
			if KitMotoqueira.correndo(ela) and ela.posicao.distance_to(l.lutadores[1].posicao) < 2.6:
				l.lutadores[1].posicao = ela.posicao + ela.direcao.cross(Vector3.UP) * 1.9
			l.avancar(x.decidir(l, 0), AjudaLuta.pedir())
			if ela.golpe_atual and ela.golpe_atual.nome == &"cavalo_de_pau":
				freou += 1
				break
	assert_int(freou).is_greater_equal(8)


func test_segura_o_tiro_na_roda() -> void:
	var segurou := 0
	for semente in 10:
		var l := AjudaLuta.luta_com("motoqueira", 8.0, semente)
		l.lutadores[0].recargas[0] = 9999
		l.lutadores[0].recargas[1] = 9999
		var nivel := _nivel()
		nivel.parry = 0.0
		nivel.poder = 1.0
		var x := Bot.new(nivel, semente)
		x._mudar_plano(Bot.Plano.ESPERAR, 300)
		var tiro: DadosPoder = load("res://dados/golpes/rasgo.tres").duplicate()
		tiro.velocidade_tiro = 14.0
		tiro.distancia = 20.0
		Efeitos.disparar(l, 1, tiro, Efeito.Tipo.RAJADA, l.lutadores[1].posicao + Vector3.UP, (l.lutadores[0].posicao - l.lutadores[1].posicao).normalized())
		for i in 60:
			l.avancar(x.decidir(l, 0), AjudaLuta.pedir())
			segurou += 1 if l.eventos.any(func(e: Evento) -> bool: return e.nome == &"roda_segurou") else 0
	assert_int(segurou).is_greater_equal(6)


func test_sai_da_marca_do_globo() -> void:
	for caso: Array in [["facil", 0.0, 0.85], ["medio", 0.3, 0.98], ["dificil", 0.5, 1.0]]:
		var livres := 0
		for semente in 30:
			var l := AjudaLuta.luta_com("motoqueira", 5.0, semente)
			l.lutadores[0].especial = 100.0
			var y := Bot.new(load("res://dados/bot/%s.tres" % caso[0]), semente)
			y._mudar_plano(Bot.Plano.ESPERAR, 300)
			l.avancar(AjudaLuta.pedir(A.ESPECIAL), y.decidir(l, 1))
			var pegou := false
			for i in 120:
				l.avancar(Comando.new(), y.decidir(l, 1))
				pegou = pegou or l.eventos.any(func(e: Evento) -> bool: return e.nome == &"globo_fechou")
			livres += 0 if pegou else 1
		print("DURACAO: ", caso[0], " saiu do globo ", livres, " de 30")
		assert_float(livres / 30.0).is_between(caso[1], caso[2])


func _nivel() -> DadosBot:
	var d: DadosBot = load("res://dados/bot/dificil.tres").duplicate()
	d.erro = 0.0
	return d
