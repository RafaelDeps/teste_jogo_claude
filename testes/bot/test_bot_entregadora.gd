extends GdUnitTestSuite
## O bot joga de Entregadora e sabe sair da frente dela (006, US5).

const A := Comando.Acao


func test_usa_o_kit_inteiro() -> void:
	var usados := {}
	var grudou := 0
	for p: Array in LutasDeTeste.jogar(8, "entregadora", "elementos", "medio", "medio"):
		for e: Evento in p[1]:
			if e.quem == 0 and e.tipo in [Evento.Tipo.PODER_SAIU, Evento.Tipo.ESPECIAL_SAIU]:
				usados[e.nome] = usados.get(e.nome, 0) + 1
			if e.quem == 0 and e.nome == &"grudou":
				grudou += 1
	print("DURACAO: entregadora em 8 partidas: ", usados, " grudou ", grudou)
	for nome: StringName in [&"rastro", &"encomenda", &"atalho", &"retorno", &"expressa"]:
		assert_int(usados.get(nome, 0)).is_greater_equal(8)
	assert_int(grudou).is_greater_equal(8)


func test_dificil_escapa_mais_que_o_facil(acao: Comando.Acao, distancia: float, test_parameters := [[A.PODER_2, 7.0], [A.ESPECIAL, 5.0]]) -> void:
	assert_float(_levou("dificil", acao, distancia)).is_less(_levou("facil", acao, distancia) * 0.8)


func _levou(nivel: String, acao: Comando.Acao, distancia: float) -> float:
	var perdeu := 0.0
	for semente in 30:
		var l := AjudaLuta.luta_com("entregadora", distancia, semente)
		l.lutadores[0].especial = 100.0
		var y := Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)
		y._mudar_plano(Bot.Plano.ESPERAR, 300)
		for i in 30:
			l.avancar(Comando.new(), y.decidir(l, 1))
		y._mudar_plano(Bot.Plano.ESPERAR, 300)
		l.lutadores[1].vida = 1000.0
		l.avancar(AjudaLuta.pedir(acao), y.decidir(l, 1))
		for i in 150:
			l.avancar(Comando.new(), y.decidir(l, 1))
			if l.lutadores[1].vida < 940.0:
				break
		perdeu += 1.0 if l.lutadores[1].vida < 940.0 else 0.0
	return perdeu


## Rastro cruzado no caminho: o bom pula mais do que o ruim.
func test_dificil_pula_o_rastro_mais_que_o_facil() -> void:
	assert_int(_queimou("dificil")).is_less(roundi(_queimou("facil") * 0.7))


func _queimou(nivel: String) -> int:
	var vezes := 0
	for semente in 40:
		var l := AjudaLuta.luta_com("entregadora", 11.0, semente)
		for x in range(-9, 10):
			KitEntregadora.riscar(l, l.lutadores[0], l.lutadores[0].dados.poderes[0], Vector3(x, 0, 0))
		var y := Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)
		for i in 90:
			y._mudar_plano(Bot.Plano.APROXIMAR, 300)
			l.avancar(Comando.new(), y.decidir(l, 1))
			if l.lutadores[1].queima_vezes > 0:
				vezes += 1
				break
	return vezes


func test_volta_pelo_atalho_quando_o_inimigo_esta_no_caminho() -> void:
	var l := AjudaLuta.luta_com("entregadora", 10.0)
	l.lutadores[0].posicao = Vector3(0, 0, 5)
	l.avancar(AjudaLuta.pedir(A.PODER_3), AjudaLuta.pedir())
	AjudaLuta.passar(l, 40)
	l.lutadores[0].posicao = Vector3(0, 0, -4)
	l.lutadores[1].posicao = Vector3(6, 0, 0)
	assert_bool(BotPoderes.vale_voltar(l, l.lutadores[0])).is_false()
	l.lutadores[1].posicao = Vector3(0.4, 0, 0)
	assert_bool(BotPoderes.vale_voltar(l, l.lutadores[0])).is_true()
