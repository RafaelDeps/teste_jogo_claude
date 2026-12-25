extends SceneTree
## Fotografa um mapa vazio: de cima, de longe e dos quatro lugares de comeco. Com `foto`, grava a imagem do cartao de escolha.
## Uso: godot --path . --disable-vsync --windowed --resolution 960x540 -s ferramentas/ver_mapa.gd -- mapa pasta [x,y,z x,y,z]
##   mapa vazio e "-", o coliseu; dois pontos no fim gravam arte/texturas/mapas/foto_<mapa>.png dali, olhando para la.


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var nome := "" if a[0] == "-" else a[0]
	var m := Mapas.carregar(nome)
	var cena: Node3D = (load(m.cena if m else LutaVisao.COLISEU) as PackedScene).instantiate()
	if m:
		(cena as MapaVisao).dados = m
	root.add_child(cena)
	if m:
		# As pecas que se mexem so sao achadas quando a cena fica pronta.
		await process_frame
		(cena as MapaVisao).acompanhar(100.0)
	var camera := Camera3D.new()
	camera.fov = 60.0
	camera.far = 600.0
	root.add_child(camera)
	camera.make_current()
	if a.size() > 3:
		camera.look_at_from_position(_ponto(a[2]), _ponto(a[3]))
		(await _foto()).save_png("res://arte/texturas/mapas/foto_%s.png" % ("coliseu" if nome.is_empty() else nome))
		quit()
		return
	var vistas := [[Vector3(0.1, 48, 26), Vector3(0, 0, 1)], [Vector3(-30, 14, 26), Vector3.ZERO]]
	for i in 4:
		var p := m.lugares[(i if i < 2 else i * 2 - 2)] if m.lugares.size() >= 6 else m.lugares[i]
		var para := m.lugares[1] if i == 0 else m.lugares[0]
		var rumo := (para - p).normalized()
		vistas.append([p - rumo * 4.0 + Vector3.UP * 2.6, p + rumo * 6.0 + Vector3.UP * 1.2])
	var largura := 0
	var altura := 0
	var folha: Image = null
	for i in vistas.size():
		camera.look_at_from_position(vistas[i][0], vistas[i][1])
		var f := await _foto()
		if folha == null:
			largura = f.get_width()
			altura = f.get_height()
			folha = Image.create(largura * 2, altura * 3, false, Image.FORMAT_RGB8)
		folha.blit_rect(f, Rect2i(0, 0, largura, altura), Vector2i(i % 2 * largura, i / 2 * altura))
	DirAccess.make_dir_recursive_absolute("res://" + a[1])
	folha.save_png("res://%s/mapa_%s.png" % [a[1], nome])
	quit()


func _ponto(t: String) -> Vector3:
	var p := t.split_floats(",")
	return Vector3(p[0], p[1], p[2])


func _foto() -> Image:
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	var i := root.get_texture().get_image()
	i.convert(Image.FORMAT_RGB8)
	return i
