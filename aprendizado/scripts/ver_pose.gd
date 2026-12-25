extends SceneTree
## Chamado pelo ver_pose.sh, que explica o uso.
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var cena: LutaVisao = load("res://jogo/telas/luta.tscn").instantiate()
	LutaVisao.escolhidos = [OS.get_environment("QUEM") if OS.get_environment("QUEM") else "tinta", "elementos"] as Array[String]
	cena.manual = true
	root.add_child(cena)
	await process_frame
	cena.comecar(1)
	cena.set_process(false)
	cena.painel.visible = false
	var b := cena.bonecos[0]
	cena.bonecos[1].position = Vector3(1.6, 0, 0) if a[1].begins_with("+") else Vector3(0, -20, 0)
	var cam := Camera3D.new()
	cam.fov = 32
	root.add_child(cam)
	cam.current = true
	var g := deg_to_rad(float(a[1]))
	cam.position = Vector3(sin(g) * float(OS.get_environment("LONGE") if OS.get_environment("LONGE") else "4.6"), 1.45, cos(g) * float(OS.get_environment("LONGE") if OS.get_environment("LONGE") else "4.6"))
	cam.look_at(Vector3(0, float(OS.get_environment("ALTO") if OS.get_environment("ALTO") else "0.98"), 0))
	b.position = Vector3.ZERO
	b.rotation = Vector3.ZERO
	var fotos: Array[Image] = []
	for i in range(2, a.size()):
		var n: PackedStringArray = a[i].split(":")
		var p: Dictionary
		if n.size() == 2:
			var dele: Dictionary = Poses.DE_QUEM.get((load(LutaVisao.LUTADORES % LutaVisao.escolhidos[0]) as DadosLutador).passiva, {})
			var t: Dictionary = dele.get(StringName(n[0]), Poses.GOLPES.get(StringName(n[0])))
			p = Poses.completa(t.preparo if n[1] == "p" else t.acerto[int(n[1])])
		elif n.size() == 3:
			p = Cenas.pose(LutaVisao.escolhidos[0], StringName(n[0]), float(n[2]))
		else:
			p = Poses.completa((load("res://jogo/visao/poses.gd") as Script).get_script_constant_map()[n[0]])
		for k in 40:
			b.corpo.posar(p, false)
			b.corpo.balancar(k / 60.0, 1.0 / 60.0)
		for k in 3:
			await process_frame
		var im := root.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		var w := int(im.get_height() * 0.8)
		fotos.append(im.get_region(Rect2i((im.get_width() - w) / 2, 0, w, im.get_height())))
	var col := mini(fotos.size(), 5)
	var lin := ceili(fotos.size() / float(col))
	var f := Image.create(fotos[0].get_width() * col, fotos[0].get_height() * lin, false, Image.FORMAT_RGB8)
	for i in fotos.size():
		f.blit_rect(fotos[i], Rect2i(Vector2i.ZERO, fotos[i].get_size()), Vector2i(i % col, i / col) * fotos[i].get_size())
	f.save_png(a[0])
	quit()
