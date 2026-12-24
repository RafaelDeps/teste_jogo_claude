extends SceneTree
## Fotografa a mira nova e os formatos com mais de dois.
## Uso: godot --path . --disable-vsync --windowed --resolution 1280x720 -s ferramentas/capturar_grupo.gd -- pasta formato [mapa]

var _fotos: Array[Image] = []


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute("res://" + args[0])
	LutaVisao.formato = args[1]
	if args.size() > 2:
		LutaVisao.mapa = args[2]
	LutaVisao.escolhidos = ["elementos", "tinta", "arsenal", "invocadora"]
	var tela: Escolha = load("res://jogo/telas/escolha.tscn").instantiate()
	tela.manual = true
	root.add_child(tela)
	for i in 20:
		await process_frame
	await _foto()
	tela.confirmar("elementos")
	tela.confirmar("tinta")
	for i in 20:
		await process_frame
	await _foto()
	tela.free()
	var cena: LutaVisao = load("res://jogo/telas/luta.tscn").instantiate()
	cena.manual = true
	root.add_child(cena)
	await process_frame
	cena.abertura.pular()
	cena.manual = false
	cena.set_physics_process(false)
	for solta: bool in [true, false]:
		if not solta:
			cena.trava.alvo = cena.luta.lutadores.size() - 1
		for vez in 2:
			for passo in 110:
				var c: Array[Comando] = [cena._comando_do_jogador()]
				if passo % 40 == 0:
					c[0].apertar(Comando.Acao.PODER_1)
				c[0].mover = Vector2(0.3, 0) if passo % 30 < 15 else Vector2(-0.3, 0)
				for i in range(1, cena.luta.lutadores.size()):
					c.append(cena.bots[i - 1].decidir(cena.luta, i))
				cena.passo_todos(c)
				await process_frame
			await _foto()
	var largura := _fotos[0].get_width()
	var altura := _fotos[0].get_height()
	var folha := Image.create(largura * 2, altura * 3, false, Image.FORMAT_RGB8)
	for i in _fotos.size():
		_fotos[i].convert(Image.FORMAT_RGB8)
		folha.blit_rect(_fotos[i], Rect2i(0, 0, largura, altura), Vector2i(i % 2 * largura, i / 2 * altura))
	folha.save_png("res://%s/%s.png" % [args[0], args[1]])
	quit()


func _foto() -> void:
	await RenderingServer.frame_post_draw
	_fotos.append(root.get_texture().get_image())
