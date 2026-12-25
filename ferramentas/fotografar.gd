extends SceneTree
## Fotos sempre iguais dos lutadores (rosto, corpo e distancia de luta) e dos mapas, para comparar antes e depois.
## Uso: godot --path . -s ferramentas/fotografar.gd -- PASTA [lutadores] [poses] [feras] [mapas] [volta] [parry] [combos] [so=NOME]
##   parry: cada um na defesa, no parry e no parry errado, para ver se da para diferenciar
##   combos: cada golpe proprio em tres momentos, e os poderes do mesmo lutador, contra outro lutador
##   jogo: com combos, pela camera do jogo, travada no inimigo, como o jogador ve
##   volta: cada mapa parado, sem chuva nem lutadores, visto de 40 lugares da arena
##   poses: tambem as costas e o corpo em golpes, no pulo e com os bracos no alto, onde a malha mais dobra

const TAMANHO := Vector2i(1280, 960)
## De onde se ve cada um: nome, distancia, altura do alvo e abertura da lente.
const POSES := ["GUARDA", "DASH", "SUBINDO", "VITORIA", "VOANDO"]
const VISTAS := [["rosto", 1.5, 1.5, 24.0], ["corpo", 3.6, 0.95, 38.0], ["luta", 7.5, 1.0, 50.0]]

var _pasta := ""
var _camera := Camera3D.new()


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	_pasta = args[0]
	DirAccess.make_dir_recursive_absolute(_pasta)
	root.mode = Window.MODE_WINDOWED
	root.size = TAMANHO
	await process_frame
	var so := ""
	for a in args:
		if a.begins_with("so="):
			so = a.trim_prefix("so=")
	if "lutadores" in args:
		await _lutadores(so)
	if "parry" in args:
		await _parry(so)
	if "combos" in args:
		await _combos(so)
	if "feras" in args:
		await _feras()
	if "mapas" in args:
		await _mapas(so)
	if "volta" in args:
		await _volta(so)
	_camera.free()
	quit()


func _lutadores(so: String) -> void:
	var arena: ArenaVisao = load("res://jogo/visao/arena.tscn").instantiate()
	root.add_child(arena)
	arena.alvos = [Vector3.ZERO, Vector3.RIGHT]
	root.add_child(_camera)
	_camera.make_current()
	for nome in Escolha.LUTADORES:
		if so and nome != so:
			continue
		var l := Lutador.new()
		l.dados = load(LutaVisao.LUTADORES % nome)
		l.direcao = Vector3(0.35, 0, 1).normalized()
		var b := LutadorVisao.new()
		root.add_child(b)
		b.montar(nome, l.dados.cor)
		for i in 40:
			b.mostrar(l, Vector3.ZERO, false, 1.0 / 60.0)
		for v: Array in VISTAS:
			var alvo := Vector3(0, v[2], 0)
			if v[0] == "rosto" and b.corpo:
				alvo = b.corpo.junta_no_mundo("cabeca").origin + Vector3.UP * 0.1
			_camera.fov = v[3]
			_camera.look_at_from_position(alvo + Vector3(0, 0.1, v[1]), alvo)
			await _foto("%s_%s" % [nome, v[0]])
		if "poses" in OS.get_cmdline_user_args():
			await _poses(b, nome)
		b.free()
	arena.free()
	root.remove_child(_camera)


func _poses(b: LutadorVisao, nome: String) -> void:
	_camera.fov = 38.0
	_camera.look_at_from_position(Vector3(0, 1.05, 3.6), Vector3(0, 0.95, 0))
	b.rotation.y += PI
	await _foto(nome + "_costas")
	b.rotation.y -= PI
	var todas: Dictionary = (load("res://jogo/visao/poses.gd") as Script).get_script_constant_map()
	for qual: String in POSES:
		b.rotation.y = 0.7 if qual == "GUARDA" else (PI + 0.5)
		for i in 40:
			b.corpo.posar(Poses.completa(todas[qual]), false)
			b.corpo.balancar(i / 60.0, 1.0 / 60.0)
		await _foto("%s_pose_%s" % [nome, qual.to_lower()])


func _parry(so: String) -> void:
	var arena: ArenaVisao = load("res://jogo/visao/arena.tscn").instantiate()
	root.add_child(arena)
	arena.alvos = [Vector3.ZERO, Vector3.RIGHT]
	root.add_child(_camera)
	_camera.make_current()
	_camera.fov = 38.0
	_camera.look_at_from_position(Vector3(0, 1.05, 4.2), Vector3(0, 0.95, 0))
	for nome in Escolha.LUTADORES:
		if so and nome != so:
			continue
		var l := Lutador.new()
		l.dados = load(LutaVisao.LUTADORES % nome)
		l.direcao = Vector3(0.5, 0, 1).normalized()
		var b := LutadorVisao.new()
		root.add_child(b)
		b.montar(nome, l.dados.cor)
		for caso: Array in [["defesa", Lutador.Estado.DEFENDENDO, 0], ["parry", Lutador.Estado.APARANDO, 9], ["errou", Lutador.Estado.APARANDO, 0]]:
			l.estado = caso[1]
			l.janela_parry = caso[2]
			for i in 30:
				b.mostrar(l, Vector3.ZERO, false, 1.0 / 60.0)
			await _foto("%s_%s" % [nome, caso[0]])
		b.free()
	arena.free()
	root.remove_child(_camera)


func _combos(so: String) -> void:
	for nome in Escolha.LUTADORES:
		var dados: DadosLutador = load(LutaVisao.LUTADORES % nome)
		if (so and nome != so) or dados.combos.is_empty():
			continue
		LutaVisao.escolhidos.assign([nome, "elementos" if nome != "elementos" else "ronin"])
		var cena: LutaVisao = load("res://jogo/telas/luta.tscn").instantiate()
		cena.manual = true
		root.add_child(cena)
		cena.abertura.pular()
		for no in cena.find_children("*", "CanvasLayer", true, false):
			(no as CanvasLayer).hide()
		root.add_child(_camera)
		_camera.fov = 42.0
		var todos: Array[DadosGolpe] = []
		for c in dados.combos:
			todos.append(c.golpe)
		for p in dados.poderes:
			todos.append(p)
		for g in todos:
			await _golpe_em_luta(cena, nome, g)
		if dados.outra:
			var ela := cena.luta.lutadores[0]
			ela.furia = KitMaldita.CHEIA
			if not ela.fera():
				KitMaldita._trocar(cena.luta, ela)
			for i in 90:
				cena._process(1.0 / 60.0)
			for g: DadosGolpe in dados.outra.combos.map(func(c: DadosCombo) -> DadosGolpe: return c.golpe) + dados.outra.poderes:
				await _golpe_em_luta(cena, nome, g)
		root.remove_child(_camera)
		cena.free()


func _golpe_em_luta(cena: LutaVisao, nome: String, g: DadosGolpe) -> void:
	var luta := cena.luta
	var l := luta.lutadores[0]
	var ele := luta.lutadores[1]
	cena.poderes.limpar()
	var cai: bool = g is DadosAssinatura and g.puxa
	var no_ar: bool = cai or (l.dados.combos.any(func(c: DadosCombo) -> bool: return c.golpe == g and DadosCombo.no_ar(c.comando)))
	for quem in luta.lutadores:
		quem.mudar(Lutador.Estado.LIVRE)
		quem.vida = quem.vida_cheia(luta.gerais)
		quem.velocidade = Vector3.ZERO
		quem.recuo = Vector3.ZERO
	var alto := 2.2 if no_ar else 0.0
	l.posicao = Vector3(-0.9, alto, 0)
	ele.posicao = Vector3(0.9, alto, 0)
	l.direcao = Vector3.RIGHT
	ele.direcao = Vector3.LEFT
	var do_jogo := "jogo" in OS.get_cmdline_user_args()
	if do_jogo:
		cena.trava.alvo = 1
		cena.camera.make_current()
		cena.camera.encaixar(l.posicao, ele.posicao)
	for i in 10:
		cena._process(1.0 / 60.0)
	Combate.golpear(luta, l, g)
	var p := g as DadosPoder
	var ultima := (p.batidas - 1) * p.intervalo if p and p.corpo_a_corpo else 0
	var momentos := [g.preparo - 1, g.preparo + 2, g.preparo + ultima + 6, g.preparo + maxi(g.ativo, ultima + 6) + 6]
	for passo in range(1, momentos[-1] + 1):
		luta.partida.fase = Partida.Fase.LUTANDO
		luta.pausa = 0
		cena.passo_todos([Comando.new(), Comando.new()] as Array[Comando])
		cena._process(1.0 / 60.0)
		if passo in momentos:
			if not do_jogo:
				# Quem cai leva a camera junto.
				var olha := minf(alto, l.posicao.y) if cai else alto
				_camera.look_at_from_position(Vector3(0.1, 1.3 + olha * 0.7, 5.4), Vector3(0.1, 1.0 + olha * 0.8, 0))
				_camera.make_current()
			cena.set_process(false)
			await _foto("%s_%s_%d" % [nome, g.nome, momentos.find(passo)])
			cena.set_process(true)


func _feras() -> void:
	var arena: ArenaVisao = load("res://jogo/visao/arena.tscn").instantiate()
	root.add_child(arena)
	arena.alvos = [Vector3.ZERO, Vector3.RIGHT]
	root.add_child(_camera)
	_camera.make_current()
	_camera.fov = 45.0
	for qual: String in ["lobo", "urso", "unica"]:
		var b := Bicho.new(qual)
		root.add_child(b)
		for i in 20:
			b.andar(8.0, 1.0 / 60.0)
		var longe := 6.5 if qual == "unica" else 4.0
		for lado: Array in [["frente", 0.6], ["costas", 3.7]]:
			b.rotation.y = PI + lado[1]
			_camera.look_at_from_position(Vector3(0, longe * 0.4, longe), Vector3(0, longe * 0.2, 0))
			await _foto("%s_%s" % [qual, lado[0]])
		b.free()
	arena.free()
	root.remove_child(_camera)


func _mapas(so: String) -> void:
	for nome in Mapas.ORDEM:
		if so and nome != so:
			continue
		LutaVisao.mapa = nome
		LutaVisao.escolhidos = ["elementos", "tinta"]
		var cena: LutaVisao = load("res://jogo/telas/luta.tscn").instantiate()
		cena.manual = true
		root.add_child(cena)
		cena.camera.make_current()
		await create_timer(0.5).timeout
		await _foto("mapa_" + (nome if nome else "coliseu"))
		cena.free()


func _volta(so: String) -> void:
	Engine.time_scale = 0.0
	root.add_child(_camera)
	_camera.fov = 75.0
	_camera.make_current()
	for nome in Mapas.ORDEM:
		if not nome or (so and nome != so):
			continue
		var dados: DadosMapa = load("res://dados/mapas/%s.tres" % nome)
		var cena: Node3D = (load(dados.cena) as PackedScene).instantiate()
		if cena.has_node("Clima"):
			cena.get_node("Clima").free()
		root.add_child(cena)
		for i in 40:
			# Espalha por igual em posicao, altura e rumo, sempre os mesmos.
			var onde := Vector3(fmod(i * 0.618, 1.0) * 1.8 - 0.9, 0, fmod(i * 0.383, 1.0) * 1.8 - 0.9) * Vector3(dados.limite.x, 0, dados.limite.y)
			onde.y = [1.2, 2.4, 4.5, 8.0][i % 4]
			_camera.position = onde
			_camera.rotation = Vector3([0.1, -0.1, -0.25, -0.45][i % 4], i * 2.4, 0)
			await _foto("volta_%s_%02d" % [nome, i])
		cena.free()


func _foto(nome: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_pasta.path_join(nome + ".png"))
