extends SceneTree
## Fotografa as telas. Uso: godot --path . --disable-vsync --windowed --resolution 1280x720 -s ferramentas/capturar_telas.gd -- docs/capturas/us1

var _fotos: Array[Image] = []


func _initialize() -> void:
	var pasta := OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute("res://" + pasta)
	var inicio: Node = load("res://jogo/telas/inicio.tscn").instantiate()
	root.add_child(inicio)
	await create_timer(3.0).timeout
	await _foto()
	inicio.queue_free()
	await process_frame
	LutaVisao.escolhidos = ["apostador", "arsenal"]
	var luta: LutaVisao = load("res://jogo/telas/luta.tscn").instantiate()
	luta.manual = true
	root.add_child(luta)
	for i in 30:
		luta.passo(Comando.new(), Comando.new())
		await process_frame
	await _foto()
	luta.pausar(true)
	await create_timer(0.2).timeout
	await _foto()
	luta.menu.escolheu.emit(&"combos")
	await create_timer(0.2).timeout
	await _foto()
	luta.menu.fechar_lista()
	luta.pausar(false)
	luta.luta.partida.fase = Partida.Fase.FIM_DE_PARTIDA
	luta.luta.partida.vencedor = 0
	luta.luta.lutadores[1].vida = 0.0
	luta.luta.lutadores[1].mudar(Lutador.Estado.DERROTADO)
	for i in LutaVisao.ESPERA_DO_FIM + 1:
		luta.avancar_tela()
	await create_timer(0.5).timeout
	await _foto()
	luta.queue_free()
	await process_frame
	var escolha: Escolha = load("res://jogo/telas/escolha.tscn").instantiate()
	escolha.manual = true
	root.add_child(escolha)
	escolha.confirmar("apostador")
	escolha.olhar("arsenal")
	await create_timer(1.5).timeout
	await _foto()
	var t := _fotos[0].get_size()
	var folha := Image.create(t.x * 2, t.y * ceili(_fotos.size() / 2.0), false, Image.FORMAT_RGB8)
	for i in _fotos.size():
		_fotos[i].convert(Image.FORMAT_RGB8)
		folha.blit_rect(_fotos[i], Rect2i(Vector2i.ZERO, t), Vector2i(i % 2 * t.x, i / 2 * t.y))
	folha.resize(1920, 1920 * folha.get_height() / folha.get_width(), Image.INTERPOLATE_LANCZOS)
	folha.save_png("res://%s/telas.png" % pasta)
	print("telas em ", pasta)
	quit()


func _foto() -> void:
	await RenderingServer.frame_post_draw
	_fotos.append(root.get_texture().get_image())
