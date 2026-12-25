extends GdUnitTestSuite
## Os bots usam os combos com os mesmos botoes do jogador, cada nivel com o seu repertorio (011, historia 4).

const A := Comando.Acao
const E := Lutador.Estado
const QUEM := Escolha.LUTADORES
const PARTIDAS := 5


func test_cada_nivel_usa_o_repertorio_dele() -> void:
	var pedidos := []
	for nome: String in QUEM:
		for nivel: String in ["facil", "medio", "dificil"]:
			pedidos.append([nome, nivel])
	var contas := EmPartes.rodar("res://testes/bot/test_bot_combos.gd", pedidos)
	assert_array(contas).not_contains([null])
	if null in contas:
		return
	print("DURACAO: comandos completos, pausas e parte do dano fora do combo so de leve: %s" % [contas])
	for i in contas.size():
		var nivel: String = pedidos[i][1]
		var titulos: Dictionary = contas[i][0]
		var parte_fora: float = contas[i][2]
		match nivel:
			"facil":
				# So os comandos feitos de leve em seguida, para quem tem algum.
				assert_array(titulos.keys().filter(func(t: String) -> bool: return not t in _titulos(pedidos[i][0], func(c: String) -> bool: return not "P" in c and not "..." in c))).override_failure_message("%s: %s" % [pedidos[i], titulos]).is_empty()
				assert_int(int(contas[i][1])).is_equal(0)
			"medio":
				assert_int(titulos.size()).override_failure_message("%s: %s" % [pedidos[i], titulos]).is_greater_equal(mini(3, _titulos(pedidos[i][0], func(c: String) -> bool: return not "..." in c).size()))
				assert_int(int(contas[i][1])).override_failure_message("o medio usou a pausa").is_equal(0)
			"dificil":
				assert_int(titulos.size()).override_failure_message("%s: %s" % [pedidos[i], titulos]).is_equal(7)
				assert_float(parte_fora).override_failure_message("%s: %.2f" % [pedidos[i], parte_fora]).is_greater_equal(0.4)


func _titulos(quem: String, serve: Callable) -> Array:
	var dados: DadosLutador = load(LutaVisao.LUTADORES % quem)
	return dados.combos.filter(func(c: DadosCombo) -> bool: return serve.call(c.comando)).map(func(c: DadosCombo) -> String: return c.titulo)


## Devolve quantas vezes cada comando foi ate o fim, quantas pausas, e a parte do dano comum fora do combo so de leve.
static func parte(args: PackedStringArray) -> Array:
	var dados: DadosLutador = load(LutaVisao.LUTADORES % args[0])
	var nivel: DadosBot = load("res://dados/bot/%s.tres" % args[1])
	var arvore := dados.arvore()
	var so_leve := [0]
	var no := ArvoreCombos.CHAO
	while arvore.depois(no, A.LEVE, false) >= 0:
		no = arvore.depois(no, A.LEVE, false)
		so_leve.append(no)
	var titulos := {}
	var pausas := 0
	var dano := [0.0, 0.0]
	for semente in PARTIDAS:
		var c := ConfigLuta.new()
		c.gerais = load("res://dados/geral.tres")
		c.lutadores = [dados, load(LutaVisao.LUTADORES % "boneco")]
		var l := Luta.new(c, semente + 1)
		var x := Bot.new(nivel, semente)
		var y := Bot.new(load("res://dados/bot/medio.tres"), semente + 300)
		var corrida := 0.0
		var ultimo := 0
		var acao := -1
		while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 30000:
			var eu := l.lutadores[0]
			var esperou := eu.combo_no > 0 and eu.combo_espera > l.gerais.ritmo_folga
			l.avancar(x.decidir(l, 0), y.decidir(l, 1))
			# A outra forma tem a propria lista: aqui so conta a da ficha escolhida.
			if eu.fera():
				acao = eu.acao
				continue
			if eu.combo_no > 0 and eu.acao != acao:
				if arvore.nos[eu.combo_no].toques == 1:
					dano[0 if ultimo in so_leve else 1] += corrida
					corrida = 0.0
				elif esperou:
					pausas += 1
				acao = eu.acao
				ultimo = eu.combo_no
				if arvore.nos[ultimo].fim:
					var titulo := arvore.nos[ultimo].titulo
					titulos[titulo] = titulos.get(titulo, 0) + 1
			for e in l.eventos:
				if e.tipo == Evento.Tipo.ACERTO and e.quem == 0 and ultimo > 0 and e.nome == arvore.nos[ultimo].golpe.nome:
					corrida += e.forca
		dano[0 if ultimo in so_leve else 1] += corrida
	return [titulos, pausas, dano[1] / maxf(1.0, dano[0] + dano[1])]


func test_a_pausa_do_bot_cai_dentro_do_tempo() -> void:
	var l := AjudaLuta.luta_combos(["L ... L"], 1.5)
	var pausas := 0
	for semente in 12:
		l = AjudaLuta.luta_combos(["L ... L"], 1.5, semente)
		var bot := Bot.new(_nivel("dificil", 0.0), semente)
		l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
		for i in 45:
			l.avancar(bot.decidir(l, 0), AjudaLuta.pedir())
			if l.lutadores[0].golpe_atual and l.lutadores[0].golpe_atual.nome == &"teste_0":
				pausas += 1
				break
	assert_int(pausas).is_greater_equal(9)


func test_o_dificil_le_a_segunda_metade_da_pausa_e_o_medio_nao() -> void:
	var respostas := {}
	for nome: String in ["medio", "dificil"]:
		respostas[nome] = 0
		for semente in 30:
			var l := AjudaLuta.luta_combos(["L ... P"], 1.5, semente)
			var bot := Bot.new(load("res://dados/bot/%s.tres" % nome), semente)
			l.avancar(AjudaLuta.pedir(A.LEVE), AjudaLuta.pedir())
			for i in 60:
				var c := bot.decidir(l, 1)
				# O primeiro golpe sempre pega: aqui so interessa a pausa.
				if i < 6:
					c = AjudaLuta.pedir()
				var esperando := Combos.esperando(l.lutadores[0])
				l.avancar(AjudaLuta.pedir(), c)
				if esperando and l.lutadores[1].estado in [E.APARANDO, E.DEFENDENDO]:
					respostas[nome] += 1
					break
				if l.lutadores[0].combo_no == 0:
					break
	print("DURACAO: respostas a pausa em 30: %s" % respostas)
	assert_int(respostas.dificil).is_greater_equal(12)
	assert_int(respostas.dificil).is_greater(respostas.medio * 2)


func test_depois_de_erguer_ele_pula_atras() -> void:
	var pulou := 0
	for semente in 12:
		var l := AjudaLuta.luta_combos(["L P", "ar: L L"], 1.5, semente)
		var sobe: DadosCombo = l.lutadores[0].dados.combos[0]
		sobe.papel = DadosCombo.Papel.SOBE
		sobe.golpe.arremesso = Vector2(0.5, 11)
		var bot := Bot.new(_nivel("dificil", 0.0), semente)
		AjudaLuta.fazer(l, "L P")
		for i in 60:
			l.avancar(bot.decidir(l, 0), AjudaLuta.pedir())
			if l.lutadores[0].golpe_atual and l.lutadores[0].golpe_atual.nome in [&"aereo", &"teste_1"]:
				pulou += 1
				break
	assert_int(pulou).is_greater_equal(6)


func test_mesma_semente_mesma_luta() -> void:
	var fins := []
	for vez in 2:
		var c := ConfigLuta.new()
		c.gerais = load("res://dados/geral.tres")
		c.lutadores = [load(LutaVisao.LUTADORES % "apostador"), load(LutaVisao.LUTADORES % "arsenal")]
		var l := Luta.new(c, 9)
		var x := Bot.new(load("res://dados/bot/dificil.tres"), 1)
		var y := Bot.new(load("res://dados/bot/dificil.tres"), 2)
		for i in 1500:
			l.avancar(x.decidir(l, 0), y.decidir(l, 1))
		fins.append([l.lutadores[0].resumo(), l.lutadores[1].resumo()])
	assert_str(str(fins[0])).is_equal(str(fins[1]))


func _nivel(nome: String, erro: float) -> DadosBot:
	var d: DadosBot = load("res://dados/bot/%s.tres" % nome).duplicate()
	d.erro = erro
	d.poder = 0.0
	return d
