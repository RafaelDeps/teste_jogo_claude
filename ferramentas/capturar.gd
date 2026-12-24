extends SceneTree
## Fotografa estados e casos dificeis da camera e junta tudo em folhas.
## Uso: godot --path . --disable-vsync --windowed --resolution 960x540 -s ferramentas/capturar.gd -- docs/capturas/us1 base   (ou: parry)
## Sem --disable-vsync ela trava quando a tela do computador esta apagada ou bloqueada.

const A := Comando.Acao
const E := Lutador.Estado
const COLUNAS := 3

var _cena: LutaVisao
var _fotos: Array[Image] = []


func _initialize() -> void:
	var pasta := OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "docs/capturas"
	DirAccess.make_dir_recursive_absolute("res://" + pasta)
	_cena = load("res://jogo/telas/luta.tscn").instantiate()
	_cena.manual = true
	root.add_child(_cena)
	await process_frame

	await call("_conjunto_" + (OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size() > 1 else "base"), pasta)
	print("capturas em ", pasta)
	quit()


func _conjunto_base(pasta: String) -> void:
	await _foto([], 90)
	await _foto([[A.NENHUMA, Vector2(1, -0.4)]], 24)
	await _foto([[A.DASH, Vector2(0, -1)]], 5)
	await _foto([[A.PULO, Vector2.ZERO], 14, [A.PULO, Vector2.ZERO]], 9)
	await _foto([[A.LEVE, Vector2.ZERO]], 9, 1.7)
	await _foto([[A.PESADO, Vector2.ZERO]], 10, 1.9)
	await _foto([[A.PESADO, Vector2.ZERO]], 16, 1.9)
	await _foto([[A.LEVE, Vector2.ZERO], 9, [A.LEVE, Vector2.ZERO], 9, [A.LEVE, Vector2.ZERO], 11, [A.LEVE, Vector2.ZERO]], 17, 1.7)
	await _foto([[A.PULO, Vector2.ZERO], 10, [A.LEVE, Vector2.ZERO]], 8, 1.7)
	await _folha(pasta + "/golpes.png")

	await _estado(E.DEFENDENDO, 1.7)
	await _estado(E.ATORDOADO, 1.7)
	await _estado(E.EXPOSTO, 1.7)
	await _estado(E.ARREMESSADO, 3.0, 1.6)
	await _estado(E.LEVANTANDO, 2.5)
	await _estado(E.DERROTADO, 2.5)
	await _lugares(Vector3(0, 0, 11.5), Vector3(0, 0, 10.4))
	await _lugares(Vector3(0, 0, 11.5), Vector3(0, 0, -11.5))
	await _lugares(Vector3(0, 0, 1.0), Vector3(0, 7.5, -0.5))
	await _folha(pasta + "/estados_e_camera.png")


## Em cima, defesa comum; embaixo, parry. Mesmos instantes.
func _conjunto_parry(pasta: String) -> void:
	var guarda := Comando.new()
	guarda.defender = true
	for cedo: bool in [true, false]:
		for depois: int in [1, 6, 26]:
			_recomecar(1.7)
			var pesado := Comando.new()
			pesado.apertar(A.PESADO)
			if cedo:
				await _passar(12, guarda)
			await _passar(1, guarda if cedo else null, pesado)
			# O pesado acerta no 15o passo; agora quem defende e o jogador.
			await _passar(9, guarda if cedo else null)
			var apara := Comando.new()
			apara.apertar(A.APARAR)
			await _passar(1, guarda if cedo else apara)
			await _passar(4 + depois, guarda if cedo else null)
			await _guardar()
	await _folha(pasta + "/parry_e_defesa.png")


## Roda a lista de comandos (ou esperas) e fotografa apos `depois` passos.
func _foto(lista: Array, depois: int, distancia := 6.0) -> void:
	_recomecar(distancia)
	for item: Variant in lista:
		if item is int:
			await _passar(item)
			continue
		var c := Comando.new()
		c.mover = item[1]
		c.apertar(item[0])
		await _passar(1, c)
		if item[1] != Vector2.ZERO and item[0] == A.NENHUMA:
			await _passar(depois, c)
			await _guardar()
			return
	await _passar(depois)
	await _guardar()


func _estado(estado: Lutador.Estado, distancia: float, altura := 0.0) -> void:
	_recomecar(distancia)
	var ele := _cena.luta.lutadores[1]
	ele.mudar(estado, 60)
	ele.posicao.y = altura
	var c := Comando.new()
	c.defender = true
	await _passar(5, Comando.new(), c if estado == E.DEFENDENDO else null)
	await _guardar()


func _lugares(jogador: Vector3, inimigo: Vector3) -> void:
	_recomecar(6.0)
	_cena.luta.lutadores[0].posicao = jogador
	_cena.luta.lutadores[1].posicao = inimigo
	_cena.camera.encaixar(jogador, inimigo)
	await _passar(3)
	await _guardar()


func _recomecar(distancia: float) -> void:
	_cena.comecar(1)
	var l := _cena.luta
	for i in l.gerais.passos_abertura + 1:
		l.avancar(Comando.new(), Comando.new())
	l.partida.passos_na_fase = 60
	l.lutadores[0].posicao = Vector3(0, 0, distancia / 2)
	l.lutadores[1].posicao = Vector3(0, 0, -distancia / 2)
	_cena.camera.encaixar(l.lutadores[0].posicao, l.lutadores[1].posicao)


func _passar(n: int, a: Comando = null, b: Comando = null) -> void:
	for i in n:
		_cena.passo(a if a else Comando.new(), b if b else Comando.new())
		await process_frame


func _guardar() -> void:
	await RenderingServer.frame_post_draw
	_fotos.append(root.get_texture().get_image())


func _folha(caminho: String) -> void:
	await process_frame
	await process_frame
	var t := _fotos[0].get_size() * 640 / _fotos[0].get_width()
	var linhas := ceili(float(_fotos.size()) / COLUNAS)
	var folha := Image.create(t.x * COLUNAS, t.y * linhas, false, Image.FORMAT_RGB8)
	for i in _fotos.size():
		var f := _fotos[i]
		f.convert(Image.FORMAT_RGB8)
		f.resize(t.x, t.y, Image.INTERPOLATE_LANCZOS)
		folha.blit_rect(f, Rect2i(Vector2i.ZERO, t), Vector2i((i % COLUNAS) * t.x, (i / COLUNAS) * t.y))
	folha.save_png("res://" + caminho)
	_fotos.clear()


func _conjunto_us2(pasta: String) -> void:
	await _modelo(pasta + "/elementos_modelo.png")
	await _poder(A.PODER_1, 5.0, [10, 9, 14])
	await _poder(A.PODER_2, 7.0, [12, 5, 8])
	await _poder(A.PODER_3, 5.0, [12, 9, 8])
	await _folha(pasta + "/elementos_poderes.png")
	await _poder(A.ESPECIAL, 4.0, [16, 14, 26, 26, 26, 22])
	await _folha(pasta + "/elementos_especial.png")


func _conjunto_us3(pasta: String) -> void:
	LutaVisao.escolhidos = ["tinta", "elementos"]
	await _modelo(pasta + "/tinta_modelo.png")
	await _poder(A.PODER_1, 5.0, [14, 12, 26])
	await _poder(A.PODER_2, 5.0, [20, 24, 10])
	await _folha(pasta + "/tinta_poderes.png")
	await _poder(A.PODER_3, 9.0, [7, 5, 14, 5, 4, 20], [Vector3(0.5, 0, 3.5), Vector3(-0.6, 0, -3.4)])
	await _folha(pasta + "/tinta_mergulho.png")
	await _poder(A.ESPECIAL, 5.0, [14, 12, 3, 10, 14, 20], [Vector3(0, 0, -2.6), Vector3(3, 0, 0), Vector3(-3, 0, 1), Vector3(-2, 0, -4)])
	await _folha(pasta + "/tinta_especial.png")


func _conjunto_us4(pasta: String) -> void:
	LutaVisao.escolhidos = ["arsenal", "tinta"]
	await _modelo(pasta + "/arsenal_modelo.png")
	await _poder(A.PODER_1, 2.4, [9, 4, 14])
	await _poder(A.PODER_2, 6.0, [14, 8, 14])
	await _poder(A.PODER_3, 6.0, [12, 8, 55])
	await _folha(pasta + "/arsenal_poderes.png")
	await _poder(A.ESPECIAL, 5.0, [12, 14, 10, 20, 30, 40])
	await _folha(pasta + "/arsenal_especial.png")


## Qualquer lutador, pelo nome no terceiro argumento: poderes, especial, golpes de corpo e cenas.
func _conjunto_lutador(pasta: String) -> void:
	var nome: String = OS.get_cmdline_user_args()[2]
	LutaVisao.escolhidos.assign([nome, "arsenal" if nome != "arsenal" else "elementos"])
	await _modelo(pasta + "/%s_modelo.png" % nome)
	var dados: DadosLutador = load(LutaVisao.LUTADORES % nome)
	for i in 3:
		var p: DadosPoder = dados.poderes[i]
		await _poder([A.PODER_1, A.PODER_2, A.PODER_3][i], 5.0, [maxi(3, p.preparo - 4), 10, 34])
	await _folha(pasta + "/%s_poderes.png" % nome)
	await _poder(A.ESPECIAL, 6.0, [dados.especial.preparo - 4, 12, 14, 20, 20, 30])
	await _folha(pasta + "/%s_especial.png" % nome)
	await _poder(A.LEVE, 1.7, [9])
	await _poder(A.PESADO, 1.9, [10, 6])
	_recomecar(5.0)
	var c := Comando.new()
	c.mover = Vector2(1, -0.3)
	await _passar(26, c)
	await _guardar()
	_recomecar(5.0)
	var t := Comando.new()
	t.apertar(A.PROVOCAR)
	await _passar(1, t)
	for n: int in [14, 26]:
		await _passar(n)
		await _guardar()
	await _folha(pasta + "/%s_corpo.png" % nome)


## Cartas em cima, corte embaixo: aviso, voo e contato. Depois os dois aparados.
func _conjunto_cartas(pasta: String) -> void:
	LutaVisao.escolhidos = ["apostador", "elementos"]
	await _poder(A.PODER_2, 6.0, [9, 6, 7])
	await _poder(A.PODER_3, 9.0, [13, 6, 9])
	await _folha(pasta + "/cartas_e_corte.png")
	for acao: Comando.Acao in [A.PODER_2, A.PODER_3]:
		_recomecar(6.0)
		var c := Comando.new()
		c.apertar(acao)
		var guarda := Comando.new()
		guarda.defender = true
		await _passar(1, c)
		var l := _cena.luta
		while l.efeitos.is_empty() or l.efeitos[0].posicao.z > -1.2:
			await _passar(1)
		for n: int in [4, 5, 9]:
			await _passar(n, null, guarda)
			await _guardar()
	await _folha(pasta + "/cartas_e_corte_parry.png")


## Corte, agua e escopeta contra quem esta no ar, e um dado saindo no meio do pesado.
func _conjunto_mira(pasta: String) -> void:
	for caso: Array in [["apostador", A.PODER_3, 6.0, [18, 5]], ["elementos", A.PODER_2, 5.0, [15, 3]], ["arsenal", A.PODER_1, 2.4, [12, 3]], ["apostador", A.PESADO, 3.0, [8, 8]]]:
		LutaVisao.escolhidos = [caso[0], "tinta"]
		_recomecar(caso[2])
		var c := Comando.new()
		c.apertar(caso[1])
		_no_alto(caso[1] != A.PESADO)
		await _passar(1, c)
		for i in caso[3].size():
			if caso[1] == A.PESADO and i == 0:
				await _passar(3)
				var d := Comando.new()
				d.apertar(A.PODER_1)
				await _passar(1, d)
			for n in caso[3][i]:
				_no_alto(caso[1] != A.PESADO)
				await _passar(1)
			await _guardar()
	await _folha(pasta + "/mira.png")


func _no_alto(sim: bool) -> void:
	if sim:
		_cena.luta.lutadores[1].posicao.y = 2.6
		_cena.luta.lutadores[1].velocidade = Vector3.ZERO


## Corpo de perto, entrada, provocacao, vitoria e a tela de escolha com ele dos dois lados.
func _conjunto_visual(pasta: String) -> void:
	var nome: String = OS.get_cmdline_user_args()[2] if OS.get_cmdline_user_args().size() > 2 else "apostador"
	LutaVisao.escolhidos.assign([nome, "tinta" if nome != "tinta" else "apostador"])
	await _modelo(pasta + "/modelo.png")
	_cena.comecar(3)
	_cena.abertura.comecar()
	for quadros: int in [4, 11, 8, 30, 14, 20]:
		for i in quadros:
			await process_frame
		await _guardar()
	_cena.abertura.pular()
	_recomecar(5.0)
	var perto := Camera3D.new()
	_cena.add_child(perto)
	var eu := _cena.luta.lutadores[0].posicao
	perto.look_at_from_position(eu + Vector3(1.4, 1.3, -3.0), eu + Vector3.UP)
	perto.fov = 45
	perto.make_current()
	var c := Comando.new()
	c.apertar(A.PROVOCAR)
	await _passar(1, c)
	for n: int in [10, 14, 18]:
		await _passar(n)
		await _guardar()
	_recomecar(5.0)
	perto.make_current()
	_cena.luta.lutadores[1].vida = 0.0
	for n: int in [30, 30, 40]:
		await _passar(n)
		await _guardar()
	await _folha(pasta + "/cenas.png")
	_cena.free()
	var tela: Escolha = (load("res://jogo/telas/escolha.tscn") as PackedScene).instantiate()
	tela.manual = true
	root.add_child(tela)
	await _esperar_tela(20)
	tela.confirmar(nome)
	await _esperar_tela(25)
	tela.olhar(nome)
	await _esperar_tela(25)
	await _folha(pasta + "/escolha.png")


## O gesto, o especial roubado de cada um, e os seis dados contra outro igual.
func _conjunto_roubo(pasta: String) -> void:
	for nome: String in ["elementos", "tinta", "arsenal", "apostador"]:
		LutaVisao.escolhidos = ["apostador", nome]
		_recomecar(5.0)
		var l := _cena.luta
		l.lutadores[0].especial = 100.0
		l.lutadores[1].especial = 100.0
		if nome == "tinta":
			Efeitos.pintar(l, 1, l.lutadores[1].dados.poderes[1], l.lutadores[1].posicao, 2.2)
			Efeitos.pintar(l, 0, l.lutadores[1].dados.poderes[1], Vector3(3, 0, 0), 1.6)
		var c := Comando.new()
		c.apertar(A.ESPECIAL)
		await _passar(1, c)
		for espera: int in ([18, 22, 60] if nome == "apostador" else [18, 20, 18]):
			await _passar(espera)
			await _guardar()
	await _folha(pasta + "/roubo.png")


## Uma linha por numero: o dado parado com o numero, o comeco do efeito e o auge dele.
func _conjunto_dados(pasta: String) -> void:
	LutaVisao.escolhidos = ["apostador", "elementos"]
	await _poder(A.PODER_1, 6.0, [7, 14, 60])
	await _folha(pasta + "/dado_arremesso.png")
	for metade: Array in [[1, 2, 3], [4, 5, 6]]:
		for n: int in metade:
			_recomecar(6.0)
			var l := _cena.luta
			l.lutadores[0].vida *= 0.6
			var anda := Comando.new()
			anda.mover = Vector2(1, 0)
			KitApostador.rolar(l, 0, l.lutadores[0].dados.poderes[0], Vector3(1.2, 1.0, -0.6), Vector3(0, 2, -1), n)
			while not l.efeitos[0].parado:
				await _passar(1)
			await _passar(14)
			await _guardar()
			await _passar(21)
			await _guardar()
			await _passar({ 1: 8, 2: 14, 3: 12, 4: 6, 5: 37, 6: 30 }[n], anda if n == 2 else null)
			await _guardar()
		await _folha(pasta + "/dados_%d_a_%d.png" % [metade[0], metade[2]])


## A corrente para cima em cima, e para o lado do dash embaixo.
func _conjunto_corrente(pasta: String) -> void:
	LutaVisao.escolhidos = ["apostador", "elementos"]
	for de_lado: bool in [false, true]:
		_recomecar(8.0)
		await _pular_duas_vezes()
		if de_lado:
			var c := Comando.new()
			c.mover = Vector2(1, 0)
			c.apertar(A.DASH)
			await _passar(1, c)
			await _passar(5)
		var p := Comando.new()
		p.apertar(A.PULO)
		await _passar(1, p)
		for n: int in [3, 5, 9]:
			await _passar(n)
			await _guardar()
	await _folha(pasta + "/corrente.png")


func _pular_duas_vezes() -> void:
	for i in 2:
		var p := Comando.new()
		p.apertar(A.PULO)
		await _passar(1, p)
		await _passar(16)


func _modelo(arquivo: String) -> void:
	for lado: float in [-1.0, 1.0, 0.0]:
		_recomecar(3.0)
		await _passar(20)
		var perto := Camera3D.new()
		_cena.add_child(perto)
		var eu := _cena.luta.lutadores[0].posicao
		var de := Vector3(1.0, 1.4, 2.6 * lado) if lado != 0.0 else Vector3(3.0, 1.3, 0)
		perto.look_at_from_position(eu + de, eu + Vector3.UP * 0.95)
		perto.fov = 40
		perto.make_current()
		await _guardar()
		perto.free()
		_cena.camera.make_current()
	await _folha(arquivo)


## Usa um poder e fotografa depois de cada espera. `pocas` ja comecam no chao.
func _poder(acao: Comando.Acao, distancia: float, esperas: Array, pocas: Array = []) -> void:
	_recomecar(distancia)
	_cena.luta.lutadores[0].especial = 100.0
	for onde: Vector3 in pocas:
		Efeitos.pintar(_cena.luta, 0, _cena.luta.lutadores[0].dados.poderes[1], onde, 1.6)
	if not pocas.is_empty():
		await _passar(20)
	var c := Comando.new()
	c.apertar(acao)
	await _passar(1, c)
	for n: int in esperas:
		await _passar(n)
		await _guardar()


func _conjunto_telas(pasta: String) -> void:
	LutaVisao.escolhidos = ["elementos", "tinta"]
	_cena.free()
	var tela: Escolha = (load("res://jogo/telas/escolha.tscn") as PackedScene).instantiate()
	tela.manual = true
	root.add_child(tela)
	await _esperar_tela(40)
	tela.olhar("tinta")
	await _esperar_tela(14)
	tela.confirmar("tinta")
	await _esperar_tela(20)
	tela.olhar("arsenal")
	await _esperar_tela(40)
	tela.confirmar("tinta")
	await _esperar_tela(40)
	tela.confirmar("arsenal")
	tela.confirmar_mapa(Mapas.COLISEU)
	await _folha(pasta + "/escolha.png")


func _esperar_tela(quadros: int) -> void:
	for i in quadros:
		await physics_frame
	await process_frame
	await _guardar()


func _conjunto_us5(pasta: String) -> void:
	for par: Array in [["elementos", "tinta"], ["arsenal", "tinta"]]:
		LutaVisao.escolhidos.assign(par)
		_cena.comecar(3)
		_cena.abertura.comecar()
		for i in 12:
			await _tempo_real(0.27)
			if i in [0, 1, 3, 5, 8, 10]:
				await _guardar()
		await _folha(pasta + "/entrada_%s.png" % par[0])
	for kit: String in Escolha.LUTADORES:
		LutaVisao.escolhidos.assign([kit, "tinta"])
		_recomecar(5.0)
		var perto := Camera3D.new()
		_cena.add_child(perto)
		var eu := _cena.luta.lutadores[0].posicao
		perto.look_at_from_position(eu + Vector3(1.4, 1.3, -3.0), eu + Vector3.UP)
		perto.fov = 45
		perto.make_current()
		var c := Comando.new()
		c.apertar(A.PROVOCAR)
		await _passar(1, c)
		for n: int in [16, 18, 16]:
			await _passar(n)
			await _guardar()
		perto.free()
	await _folha(pasta + "/provocacoes.png")
	for kit: String in Escolha.LUTADORES:
		LutaVisao.escolhidos.assign([kit, "arsenal" if kit != "arsenal" else "elementos"])
		_recomecar(1.6)
		_cena.luta.partida.vitorias[0] = 1
		_cena.luta.lutadores[1].vida = 20.0
		var c := Comando.new()
		c.apertar(A.PESADO)
		await _passar_ate_o_fim(c)
		_cena.manual = false
		await _tempo_real(0.5)
		await _guardar()
		await _tempo_real(0.8)
		await _guardar()
		await _tempo_real(1.9)
		await _guardar()
		_cena.manual = true
		_cena.menu.hide()
	await _folha(pasta + "/golpe_final.png")


func _passar_ate_o_fim(c: Comando) -> void:
	_cena.passo(c, Comando.new())
	for i in 60:
		if _cena.luta.partida.fase == Partida.Fase.FIM_DE_PARTIDA:
			return
		_cena.passo(Comando.new(), Comando.new())
		await process_frame
	push_error("a partida nao acabou")


func _tempo_real(segundos: float) -> void:
	var fim := Time.get_ticks_msec() + segundos * 1000.0
	while Time.get_ticks_msec() < fim:
		await process_frame


func _conjunto_inicio(pasta: String) -> void:
	_cena.free()
	var tela: Control = load("res://jogo/telas/inicio.tscn").instantiate()
	root.add_child(tela)
	for i in 3:
		await _tempo_real(1.6)
		await _guardar()
	await _folha(pasta + "/inicio.png")


## Corpos todos pretos no branco, para ver se da para reconhecer cada um so pelo contorno (SC-007).
func _conjunto_silhuetas(pasta: String) -> void:
	_cena.free()
	var preto := StandardMaterial3D.new()
	preto.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	preto.albedo_color = Color.BLACK
	var mundo := WorldEnvironment.new()
	mundo.environment = Environment.new()
	mundo.environment.background_mode = Environment.BG_COLOR
	mundo.environment.background_color = Color.WHITE
	root.add_child(mundo)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.look_at_from_position(Vector3(0, 1.0, 5.4), Vector3(0, 1.0, 0))
	camera.fov = 32
	camera.make_current()
	for cena: Array in [[&"", 0.0], [Cenas.ENTRADA, 1.5], [Cenas.PROVOCACAO, 0.7]]:
		for kit: String in Escolha.LUTADORES:
			var b := LutadorVisao.new()
			root.add_child(b)
			b.montar(kit, Color.WHITE)
			for m: MeshInstance3D in b.find_children("*", "MeshInstance3D", true, false):
				m.material_override = preto
			b._aro.hide()
			var l := Lutador.new()
			l.dados = load(LutaVisao.LUTADORES % kit)
			l.direcao = Vector3(0.5, 0, 1).normalized()
			b.encenar(cena[0], cena[1])
			for i in 40:
				b.mostrar(l, Vector3.ZERO, false, 0.05)
			await process_frame
			await _guardar()
			b.free()
	await _folha(pasta + "/silhuetas.png")


func _conjunto_arena(pasta: String) -> void:
	var volta := Camera3D.new()
	_cena.add_child(volta)
	volta.fov = 70
	volta.make_current()
	_cena.painel.hide()
	for i in 6:
		var a := TAU * i / 6.0
		volta.look_at_from_position(Vector3(0, 2.0, 0), Vector3(cos(a) * 12, 2.2, sin(a) * 12))
		await _tempo_real(0.1)
		await _guardar()
	await _folha(pasta + "/muro.png")
