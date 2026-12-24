extends SceneTree
## Mede quanto do processador cada parte do quadro gasta numa luta de 4, sempre a mesma luta.
## Uso: godot [--headless] --path . -s ferramentas/medir_partes.gd -- [LUTADOR...] [mapa=NOME] [quadros=N]
##   Sem janela, conta so o nosso codigo. Com janela, entra tambem o que a Godot faz com cada pedido.
## As linhas com * repetem uma parte de dentro de outra: nao somam no total.

const AQUECER := 120

var _soma := {}


class PainelMedido extends Painel:
	var gasto := 0

	func _novo_pedaco(nome: String, desenha: Callable) -> void:
		super(nome, func() -> void:
			var de := Time.get_ticks_usec()
			desenha.call()
			gasto += Time.get_ticks_usec() - de)


func _initialize() -> void:
	var nomes: Array[String] = []
	var quadros := 1800
	LutaVisao.mapa = "parque"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("mapa="):
			LutaVisao.mapa = a.trim_prefix("mapa=")
		elif a.begins_with("quadros="):
			quadros = int(a.trim_prefix("quadros="))
		else:
			nomes.append(a)
	if nomes.is_empty():
		nomes = ["elementos", "medica", "tinta", "apostador"]
	LutaVisao.escolhidos = nomes
	LutaVisao.formato = "todos" if nomes.size() > 2 else Formatos.DUELO
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var cena: LutaVisao = load("res://jogo/telas/luta.tscn").instantiate()
	cena.manual = true
	cena.get_node("Tela/Painel").set_script(PainelMedido)
	root.add_child(cena)
	await process_frame
	cena.comecar(7)
	var bot := Bot.new(load("res://dados/bot/medio.tres"), 77)
	var soltos: Array[Node] = [cena.painel, cena.letreiros, cena.efeitos, cena.poderes]
	for n in cena.arena.find_children("*", "", true, false) + [cena.arena]:
		if n.get_script() != null and n.has_method("_process"):
			soltos.append(n)
	cena.set_process(false)
	for n in soltos:
		n.set_process(false)
	const D := 1.0 / 60.0
	for q in AQUECER + quadros:
		if q == AQUECER:
			_soma.clear()
			(cena.painel as PainelMedido).gasto = 0
		if cena.luta.partida.fase == Partida.Fase.FIM_DE_PARTIDA:
			cena.comecar(q)
		var luta := cena.luta
		var comandos: Array[Comando] = []
		_medir("bots", func() -> void:
			comandos.append(bot.decidir(luta, 0))
			for i in range(1, luta.lutadores.size()):
				comandos.append(cena.bots[i - 1].decidir(luta, i)))
		_medir("regras e reacoes", func() -> void: cena.passo_todos(comandos))
		_medir("quadro da luta", func() -> void: cena._process(D))
		for n in soltos:
			_medir("_process de " + n.get_script().resource_path.get_file() if n != cena.painel else "_process de painel.gd", func() -> void: n._process(D))
		for b in cena.bonecos:
			_medir("* corpo: posar", func() -> void: b.corpo.posar(b._pose, false))
			_medir("* corpo: panos", func() -> void: b.corpo.balancar(b._tempo, D))
			_medir("* corpo: tudo", func() -> void: b.mostrar(luta.lutadores[cena.bonecos.find(b)], b.position, false, D))
		_medir("* poderes", func() -> void: cena.poderes.acompanhar(luta, 1.0, 0.0))
		for kit: StringName in cena.poderes._kits:
			for l in luta.lutadores:
				_medir("* kit " + kit, func() -> void: cena.poderes._kits[kit].acompanhar(l, luta, 1.0, 0.0))
		_medir("* camera", func() -> void: cena.camera.seguir(cena.bonecos[0].position, cena.bonecos[1].position, 0.0))
		await process_frame
	_soma["desenho do painel"] = (cena.painel as PainelMedido).gasto
	var nomes_das_partes := _soma.keys()
	nomes_das_partes.sort_custom(func(a: String, b: String) -> bool: return _soma[a] > _soma[b])
	var total := 0.0
	print("%s, %s, %d quadros, %s" % [" x ".join(nomes), LutaVisao.mapa, quadros, DisplayServer.get_name()])
	for n: String in nomes_das_partes:
		var ms: float = _soma[n] / 1000.0 / quadros
		if not n.begins_with("*"):
			total += ms
		if ms >= 0.005:
			print("  %-34s %.3f ms" % [n, ms])
	print("  %-34s %.3f ms" % ["TOTAL", total])
	quit()


func _medir(nome: String, o_que: Callable) -> void:
	var de := Time.get_ticks_usec()
	o_que.call()
	_soma[nome] = _soma.get(nome, 0) + Time.get_ticks_usec() - de
