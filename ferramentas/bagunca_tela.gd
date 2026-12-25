extends SceneTree
## Joga ao acaso na cena completa, com desenho e som, procurando SCRIPT ERROR na saida.
## Uso: godot --headless --path . -s ferramentas/bagunca_tela.gd -- primeira quantas passos
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	await process_frame
	for s in range(int(a[0]), int(a[0]) + int(a[1])):
		var r := RandomNumberGenerator.new()
		r.seed = s * 31 + 7
		LutaVisao.formato = Formatos.ORDEM[r.randi() % 5]
		LutaVisao.mapa = Mapas.ORDEM[r.randi() % Mapas.ORDEM.size()]
		var n := Formatos.times(LutaVisao.formato).size()
		LutaVisao.escolhidos = []
		for i in n: LutaVisao.escolhidos.append(Escolha.LUTADORES[r.randi() % Escolha.LUTADORES.size()])
		print("LUTA %d %s %s %s" % [s, LutaVisao.formato, LutaVisao.mapa, LutaVisao.escolhidos])
		var cena: LutaVisao = load("res://jogo/telas/luta.tscn").instantiate()
		cena.manual = true
		root.add_child(cena)
		await process_frame
		var g: DadosGerais = cena.luta.gerais.duplicate()
		g.passos_round = 900
		cena.luta.gerais = g
		var rumo := []; rumo.resize(n); rumo.fill(Vector2.ZERO)
		for q in int(a[2]):
			if q % 90 == 0:
				for x in cena.luta.lutadores: x.especial = 100.0
			if q % 400 == 399:
				var x: Lutador = cena.luta.lutadores[r.randi() % n]
				if x.vida > 1.0: x.vida = 1.0; x.queima_vezes = 5; x.queima_falta = 3; x.queima_intervalo = 5; x.queima_dano = 5
			var cs: Array[Comando] = []
			for i in n:
				if i % 2 == 1:
					cs.append(cena.bots[i - 1].decidir(cena.luta, i)); continue
				var k := Comando.new()
				if r.randf() < 0.06: rumo[i] = Vector2.from_angle(r.randf() * TAU)
				k.mover = rumo[i]
				k.defender = r.randf() < 0.1
				if r.randf() < 0.2: k.acao = (1 + r.randi() % (Comando.Acao.size() - 1)) as Comando.Acao
				if r.randf() < 0.08: k.acao = Comando.Acao.LEVE if r.randf() < 0.65 else Comando.Acao.PESADO
				cs.append(k)
			cena.passo_todos(cs)
			cena.avancar_tela()
			if q % 3 == 0: cena._process(0.05)
			if q % 60 == 0: await process_frame
			if cena.luta.partida.fase == Partida.Fase.FIM_DE_PARTIDA and cena._espera > 80: cena.comecar(s + q)
		cena.free()
		await process_frame
	print("FIM")
	quit()
