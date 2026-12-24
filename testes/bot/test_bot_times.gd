extends GdUnitTestSuite
## Bots com mais de um inimigo (004).


func test_nao_vao_todos_no_mesmo() -> void:
	var l := AjudaLuta.luta_de([0, 1, 2, 3])
	var bots := _bots(4)
	var juntos := 0
	var passos := 0
	for passo in 1500:
		_passo(l, bots)
		var alvos := {}
		for x in l.lutadores:
			alvos[x.alvo] = alvos.get(x.alvo, 0) + 1
		passos += 1
		juntos += 1 if alvos.values().max() >= 3 else 0
	assert_float(float(juntos) / passos).is_less(0.3)


func test_nunca_mira_aliado_nem_caido() -> void:
	var l := AjudaLuta.luta_de([0, 0, 1, 1])
	var bots := _bots(4)
	for passo in 1500:
		_passo(l, bots)
		if l.partida.fase != Partida.Fase.LUTANDO:
			break
		for x in l.lutadores:
			if x.de_pe():
				assert_bool(l.hostis(x, l.lutadores[x.alvo])).is_true()


func test_com_um_inimigo_so_o_bot_nao_sorteia_alvo() -> void:
	var l := AjudaLuta.luta()
	var bot := Bot.new(load("res://dados/bot/medio.tres"), 3)
	for passo in 200:
		assert_int(bot.decidir(l, 0).alvo).is_equal(Comando.SOZINHO)


func test_todos_contra_todos_acaba() -> void:
	var l := AjudaLuta.luta_com_todos(["elementos", "tinta", "arsenal", "apostador"], [0, 1, 2, 3])
	var bots := _bots(4)
	var rounds := 0
	for passo in 20000:
		_passo(l, bots)
		rounds += l.eventos.filter(func(e: Evento) -> bool: return e.tipo == Evento.Tipo.ROUND_ACABOU).size()
		if l.partida.fase == Partida.Fase.FIM_DE_PARTIDA:
			break
	assert_int(rounds).is_greater(1)


func _bots(n: int) -> Array[Bot]:
	var b: Array[Bot] = []
	for i in n:
		b.append(Bot.new(load("res://dados/bot/medio.tres"), 40 + i))
	return b


func _passo(l: Luta, bots: Array[Bot]) -> void:
	var c: Array[Comando] = []
	for i in bots.size():
		c.append(bots[i].decidir(l, i))
	l.avancar_todos(c)
