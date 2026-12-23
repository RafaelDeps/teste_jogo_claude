extends SceneTree
## Joga partidas seguidas na cena completa, sem janela, e mostra se sobra no ou objeto de uma para outra.
## Uso: godot --headless --path . --fixed-fps 60 -s ferramentas/maratona.gd -- lutador_a lutador_b [segundos]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	LutaVisao.escolhidos.assign([args[0], args[1]])
	Engine.max_physics_steps_per_frame = 8
	var cena: LutaVisao = load("res://jogo/telas/luta.tscn").instantiate()
	var parceiro := Bot.new(load("res://dados/bot/medio.tres"), 5)
	cena.roteiro = func(l: Luta) -> Comando: return parceiro.decidir(l, 0)
	await process_frame
	root.add_child(cena)
	var ate := Time.get_ticks_msec() + (int(args[2]) if args.size() > 2 else 40) * 1000
	var contas: Array[Vector2i] = []
	while Time.get_ticks_msec() < ate:
		while cena.luta.partida.fase != Partida.Fase.FIM_DE_PARTIDA and Time.get_ticks_msec() < ate:
			await process_frame
		if cena.luta.partida.fase != Partida.Fase.FIM_DE_PARTIDA:
			break
		cena.comecar(contas.size() + 1)
		for i in 10:
			await process_frame
		contas.append(Vector2i(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_COUNT))))
	print("MARATONA %s x %s: %d partidas | nos, objetos: %s | orfaos %d" % [args[0], args[1], contas.size(), contas, int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))])
	quit()
