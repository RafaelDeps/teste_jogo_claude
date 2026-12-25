extends SceneTree
## Joga o fluxo inteiro so com teclas e mouse de mentira, da tela inicial a revanche, e confere cada passo do quickstart.
## Uso: godot --path . --disable-vsync --windowed --resolution 960x540 -s ferramentas/percorrer.gd
## Para nao levar minutos, deixa o inimigo com 1 de vida antes do golpe que fecha cada round.

var _erros := 0


func _initialize() -> void:
	change_scene_to_file("res://jogo/telas/inicio.tscn")
	await _espere(0.8)
	_diz("abre na tela inicial", current_scene.name == "Inicio" or current_scene.scene_file_path.ends_with("inicio.tscn"))
	await _tecla(KEY_DOWN)
	await _tecla(KEY_ENTER)
	_diz("seta e Enter trocam o formato", LutaVisao.formato != Formatos.DUELO)
	LutaVisao.formato = Formatos.DUELO
	await _tecla(KEY_DOWN)
	await _tecla(KEY_ENTER)
	_diz("seta e Enter trocam a dificuldade", LutaVisao.dificuldade != "medio")
	await _tecla(KEY_DOWN)
	await _tecla(KEY_ENTER)
	_diz("a musica liga pelo botao", Musica.escolhida != Musica.NENHUMA and _acha("Musica").playing)
	for i in 3:
		await _tecla(KEY_UP)
	await _tecla(KEY_ENTER)
	await _espere(0.6)
	_diz("JOGAR leva a escolha", current_scene is Escolha)
	for i in 3:
		await _tecla(KEY_RIGHT)
	await _tecla(KEY_ENTER)
	await _espere(0.3)
	await _tecla(KEY_ENTER)
	await _espere(0.3)
	_diz("depois dos lutadores vem o mapa", (current_scene as Escolha).no_mapa)
	await _tecla(KEY_ENTER)
	await _ate(func() -> bool: return current_scene is LutaVisao, 20.0)
	# A cortina ainda come as teclas enquanto sai.
	await _espere(0.6)
	_diz("escolher os dois e o mapa leva a luta", current_scene is LutaVisao)
	if not current_scene is LutaVisao:
		_fim()
		return
	var cena: LutaVisao = current_scene
	print("  lutadores: %s, bot %s, musica %s" % [LutaVisao.escolhidos, LutaVisao.dificuldade, Musica.escolhida])
	_diz("comeca pela abertura, com musica", cena.abertura.ativa and cena.musica.playing)
	await _tecla(KEY_SPACE)
	_diz("uma tecla pula a abertura", not cena.abertura.ativa)
	await _ate(func() -> bool: return cena.luta.partida.fase == Partida.Fase.LUTANDO, 4.0)
	var eu := cena.luta.lutadores[0]
	_diz("comeca com a mira solta", cena.trava.alvo == Comando.SOLTO and cena.camera.contas.solta)
	var giro := cena.camera.contas.giro
	await _mexe_o_mouse(Vector2(300, 0))
	_diz("o mouse gira a camera", absf(angle_difference(giro, cena.camera.contas.giro)) > 0.2)
	await _tecla(KEY_TAB)
	await _espere(0.5)
	_diz("Tab trava no inimigo", cena.trava.alvo == 1 and not cena.camera.contas.solta)
	await _tecla(KEY_TAB)
	_diz("Tab de novo solta", cena.trava.alvo == Comando.SOLTO)
	await _tecla(KEY_TAB)
	# O bot bate de verdade: tenta de novo se ele pegar o jogador bem na hora.
	for i in 5:
		await _ate(func() -> bool: return eu.estado == Lutador.Estado.LIVRE, 3.0)
		await _tecla(KEY_SPACE)
		if eu.posicao.y > 0.05:
			break
	_diz("Espaco pula", eu.posicao.y > 0.05)
	await _espere(1.0)
	# O bot pode acertar bem nessa hora, e preso ninguem da dash: so conta apertar livre.
	for i in 5:
		await _ate(func() -> bool: return eu.estado == Lutador.Estado.LIVRE, 3.0)
		await _tecla(KEY_SHIFT)
		if eu.cargas_dash < cena.luta.gerais.dash_cargas:
			break
	_diz("Shift da dash e gasta uma carga", eu.cargas_dash < cena.luta.gerais.dash_cargas)
	await _espere(0.6)
	for i in 5:
		await _ate(func() -> bool: return eu.estado == Lutador.Estado.LIVRE, 3.0)
		await _tecla(KEY_G)
		if eu.estado == Lutador.Estado.APARANDO:
			break
	_diz("G abre o parry, com o azul no corpo", eu.estado == Lutador.Estado.APARANDO and cena.bonecos[0].com_energia() == eu.aparando())
	for i in 5:
		await _ate(func() -> bool: return eu.estado == Lutador.Estado.LIVRE, 3.0)
		eu.especial = 100.0
		await _tecla(KEY_F)
		if eu.especial < 100.0:
			break
	_diz("F solta o especial", eu.especial < 100.0)
	await _ate(func() -> bool: return eu.estado == Lutador.Estado.LIVRE, 5.0)
	await _tecla(KEY_ESCAPE)
	_diz("Esc pausa", cena.pausada and cena.menu.visible)
	var passo := cena.luta.passo
	await _espere(0.3)
	_diz("pausado, a luta nao anda", cena.luta.passo == passo)
	await _tecla(KEY_DOWN)
	await _tecla(KEY_ENTER)
	_diz("COMBOS abre a lista do lutador", cena.menu.lista.visible and cena.menu.lista.linhas().size() == maxi(3, eu.dados.combos.size()))
	await _tecla(KEY_ESCAPE)
	_diz("Esc fecha a lista e continua na pausa", cena.pausada and cena.menu.visible and not cena.menu.lista.visible)
	await _tecla(KEY_ESCAPE)
	await _espere(0.2)
	_diz("Esc de novo volta", not cena.pausada and cena.luta.passo > passo)
	await _combo_com_pausa(cena)
	for round_atual in 2:
		await _vencer_round(cena)
	_diz("dois rounds fecham a partida", cena.luta.partida.fase == Partida.Fase.FIM_DE_PARTIDA and cena.luta.partida.vencedor == 0)
	_diz("camera lenta no golpe final", Engine.time_scale < 0.5)
	await _ate(func() -> bool: return cena.menu.visible, 8.0)
	_diz("o menu do fim aparece, com o tempo normal de volta", cena.menu.visible and is_equal_approx(Engine.time_scale, 1.0))
	var inicio := Time.get_ticks_msec()
	await _tecla(KEY_ENTER)
	await _ate(func() -> bool: return cena.luta.partida.fase == Partida.Fase.LUTANDO and not cena.menu.visible, 6.0)
	_diz("Enter pede revanche e a luta volta em ate 5 s (%.1f s)" % ((Time.get_ticks_msec() - inicio) / 1000.0),
		cena.luta.partida.fase == Partida.Fase.LUTANDO and Time.get_ticks_msec() - inicio < 5000)
	_fim()


## Leve, espera o brilho, e o golpe que vier tem que ser o da pausa. So vale para quem tem lista.
func _combo_com_pausa(cena: LutaVisao) -> void:
	var eu := cena.luta.lutadores[0]
	var arvore := eu.dados.arvore()
	var primeiro := arvore.depois(ArvoreCombos.CHAO, Comando.Acao.LEVE, false)
	var certo := arvore.depois(primeiro, Comando.Acao.LEVE, true)
	if certo < 0:
		print("  sem combo de pausa no leve: %s" % eu.dados.nome)
		return
	var saiu := [false]
	for i in 12:
		await _ate(func() -> bool: return eu.estado == Lutador.Estado.LIVRE and eu.combo_no == 0, 4.0)
		eu.vida = eu.vida_maxima
		cena.luta.lutadores[1].vida = cena.luta.lutadores[1].vida_maxima
		cena.luta.lutadores[1].posicao = eu.posicao + eu.direcao * 1.6
		_clique()
		await _ate(func() -> bool: return eu.combo_no == primeiro and eu.combo_espera > cena.luta.gerais.ritmo_folga, 1.0)
		_clique()
		await _ate(func() -> bool:
			saiu[0] = saiu[0] or eu.combo_no == certo
			return saiu[0], 0.4)
		if saiu[0]:
			break
	_diz("leve, brilho, leve solta o golpe da pausa", saiu[0])


func _vencer_round(cena: LutaVisao) -> void:
	await _ate(func() -> bool: return cena.luta.partida.fase == Partida.Fase.LUTANDO, 8.0)
	var venci := func() -> bool: return cena.luta.partida.fase != Partida.Fase.LUTANDO
	_segura(KEY_W, true)
	for i in 60:
		if venci.call():
			break
		await _ate(func() -> bool: return cena.luta.lutadores[0].estado == Lutador.Estado.LIVRE or venci.call(), 2.0)
		cena.luta.lutadores[0].vida = cena.luta.lutadores[0].vida_maxima
		cena.luta.lutadores[1].vida = minf(cena.luta.lutadores[1].vida, 1.0)
		await _clique()
	_segura(KEY_W, false)
	_diz("golpes do mouse fecham o round", venci.call())


func _acha(nome: String) -> Node:
	return current_scene.find_child(nome, true, false)


func _diz(o_que: String, certo: bool) -> void:
	print("PASSO %s %s" % ["ok   " if certo else "FALHOU", o_que])
	_erros += 0 if certo else 1


func _espere(segundos: float) -> void:
	await create_timer(segundos, true, false, true).timeout


func _ate(pronto: Callable, limite: float) -> void:
	var fim := Time.get_ticks_msec() + int(limite * 1000)
	while not pronto.call() and Time.get_ticks_msec() < fim:
		await process_frame


func _segura(tecla: Key, sim: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = tecla
	e.physical_keycode = tecla
	e.pressed = sim
	Input.parse_input_event(e)


func _tecla(tecla: Key) -> void:
	_segura(tecla, true)
	await _espere(0.09)
	_segura(tecla, false)
	await _espere(0.09)


func _mexe_o_mouse(quanto: Vector2) -> void:
	for i in 6:
		var e := InputEventMouseMotion.new()
		e.relative = quanto / 6.0
		Input.parse_input_event(e)
		await _espere(0.02)


func _clique() -> void:
	for sim: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = sim
		e.position = Vector2(480, 200)
		Input.parse_input_event(e)
		await _espere(0.09)


func _fim() -> void:
	print("FLUXO %s" % ("INTEIRO CERTO" if _erros == 0 else "COM %d FALHAS" % _erros))
	quit(_erros)
