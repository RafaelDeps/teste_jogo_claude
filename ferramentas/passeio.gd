extends SceneTree
## Anda pelo jogo como um jogador, da abertura a luta, e mede cada quadro.
## Uso: godot --path . -s ferramentas/passeio.gd -- [todos] [partida=N] [frio] [quatro] [mapa=NOME] [com=A,B,C,D]
##   todos: dez partidas inteiras, com os doze lutadores e todos os mapas (quase meia hora)
##   partida=N: so uma dessas dez, de 1 a 10
##   frio: como num computador novo, com os guardados da placa numa pasta provisoria. Nao toca nos de verdade
##   quatro: luta de 4
## A janela precisa ficar na frente, com o notebook na tomada. Os momentos "carregar" sao as telas de carregamento.

const ATRASADO := 25.0
const TRAVADO := 50.0
const LUTANDO := 20.0


## Joga no lugar do teclado, para o fluxo ser o mesmo de um jogador.
class LeitorBot:
	extends Leitor
	var luta: Luta
	var bot: Bot
	var trava: Trava

	func comando(_giro: float) -> Comando:
		if trava.alvo == Comando.SOLTO:
			trava.alvo = Alvo.mais_perto(luta, luta.lutadores[0])
		return bot.decidir(luta, 0)


var _momento := "carregar_abrir"
var _quadros: Array = []
var _antes := Time.get_ticks_usec()
var _comeco := _antes
var _com: Array[String] = ["capoeirista", "sucateiro", "campea", "dj"]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if "frio" in args:
		_a_frio(args)
		return
	LutaVisao.formato = "todos" if "quatro" in args else Formatos.DUELO
	var mapa := "parque"
	var quais := range(10) if "todos" in args else []
	for a in args:
		if a.begins_with("partida="):
			quais = [a.trim_prefix("partida=").to_int() - 1]
		if a.begins_with("mapa="):
			mapa = a.trim_prefix("mapa=")
		if a.begins_with("com="):
			_com.assign(a.trim_prefix("com=").split(","))
	process_frame.connect(_quadro)
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await _chegar("inicio.tscn")
	print("%s | janela %s | tela %.0f Hz | abriu em %.1f s" % [RenderingServer.get_video_adapter_name(), root.size, DisplayServer.screen_get_refresh_rate(), (Time.get_ticks_usec() - _comeco) / 1e6])
	_momento = "inicio"
	await _espere(4.0)
	if not quais.is_empty():
		var n := Escolha.LUTADORES.size()
		for i: int in quais:
			var nomes: Array[String] = []
			for k in 4:
				nomes.append(Escolha.LUTADORES[(i * 2 + k + (1 if i >= 6 else 0) * (k * 4 + 1)) % n])
			LutaVisao.formato = "todos" if i == 9 else Formatos.DUELO
			await _partida(nomes, Mapas.ORDEM[i % Mapas.ORDEM.size()], true)
	else:
		await _partida(_com, mapa, false)
	process_frame.disconnect(_quadro)
	_contar()
	quit()


func _partida(nomes: Array[String], mapa: String, inteira: bool) -> void:
	if not current_scene is Escolha:
		_momento = "escolha_entra"
		_jogar()
		await _chegar("escolha.tscn")
	await _espere(1.0)
	var e: Escolha = current_scene
	for nome in Escolha.LUTADORES:
		_momento = "passar_" + nome
		e.olhar(nome)
		await _espere(0.35)
	_momento = "confirmar"
	for nome in nomes:
		if not e.no_mapa:
			e.confirmar(nome)
			await _espere(0.3)
	for m in Mapas.ORDEM:
		_momento = "olhar_mapa"
		e.olhar_mapa(m)
		await _espere(0.25)
	_momento = "festa"
	e.confirmar_mapa(mapa)
	while current_scene == e:
		await process_frame
	_momento = "carregar_luta"
	var de := Time.get_ticks_usec()
	await _chegar("luta.tscn")
	var l: LutaVisao = current_scene
	print("%s em %s: entrou em %.1f s" % [" x ".join(LutaVisao.escolhidos), Mapas.rotulo(mapa), (Time.get_ticks_usec() - de) / 1e6])
	var leitor := LeitorBot.new()
	leitor.luta = l.luta
	leitor.trava = l.trava
	leitor.bot = Bot.new(load("res://dados/bot/medio.tres"), 77)
	l.leitor = leitor
	l.painel.leitor = leitor
	_momento = "abertura"
	while l.abertura.ativa:
		await process_frame
	_momento = "luta_comeco"
	await _espere(5.0)
	_momento = "luta"
	if not inteira:
		await _espere(LUTANDO)
		# De volta pelos menus: da luta para a escolha, dela para a tela inicial e de novo.
		for ida: Array in [["volta_escolha", "escolha.tscn", l.menu.escolheu.emit.bind(&"trocar")], ["volta_inicio", "inicio.tscn", _apertar_esc], ["escolha_de_novo", "escolha.tscn", _jogar]]:
			_momento = ida[0]
			(ida[2] as Callable).call()
			await _chegar(ida[1])
			await _espere(1.5)
		return
	while not l.menu.visible:
		await process_frame
	_momento = "fim"
	await _espere(1.0)
	_momento = "escolha_entra"
	l.menu.escolheu.emit(&"trocar")
	await _chegar("escolha.tscn")


func _jogar() -> void:
	current_scene.call("_jogar")


func _apertar_esc() -> void:
	var e := InputEventAction.new()
	e.action = &"ui_cancel"
	e.pressed = true
	Input.parse_input_event(e)


func _chegar(cena: String) -> void:
	while current_scene == null or not current_scene.scene_file_path.ends_with(cena):
		await process_frame
	await process_frame


func _espere(s: float) -> void:
	await create_timer(s, true, false, true).timeout


func _quadro() -> void:
	var agora := Time.get_ticks_usec()
	var ms := (agora - _antes) / 1000.0
	_quadros.append([_momento, ms, (agora - _comeco) / 1e6])
	if ms > ATRASADO and not _momento.begins_with("carregar"):
		var l := current_scene as LutaVisao
		print("  %.1f ms em %s, aos %.1f s %s" % [ms, _momento, (agora - _comeco) / 1e6, l.luta.eventos.map(func(e: Evento) -> String: return "%s %s" % [Evento.Tipo.keys()[e.tipo], e.nome]) if l else ""])
	_antes = agora


func _contar() -> void:
	var por := {}
	for q: Array in _quadros:
		por.get_or_add(q[0], []).append(q[1])
	for k: String in por:
		var v: Array = por[k]
		v.sort()
		var soma: float = v.reduce(func(a: float, b: float) -> float: return a + b, 0.0)
		print("%-20s %6d quadros  %5.1f por s  mediana %5.1f  99%% %6.1f  pior %7.1f  >25: %d  >50: %d" % [k, v.size(), v.size() / soma * 1000.0, v[v.size() / 2], v[int(v.size() * 0.99)], v[-1],
			v.filter(func(t: float) -> bool: return t > ATRASADO).size(), v.filter(func(t: float) -> bool: return t > TRAVADO).size()])
	var fora := _quadros.filter(func(q: Array) -> bool: return not q[0].begins_with("carregar"))
	var minutos: float = fora.reduce(func(a: float, q: Array) -> float: return a + q[1], 0.0) / 60000.0
	var atrasados := fora.filter(func(q: Array) -> bool: return q[1] > ATRASADO).size()
	print("TOTAL fora do carregamento: %.1f min, %d atrasados (%.2f por minuto), %d travados, no maximo %d quadros num segundo" % [minutos, atrasados, atrasados / minutos,
		fora.filter(func(q: Array) -> bool: return q[1] > TRAVADO).size(), _mais_num_segundo()])
	print("Memoria de video: %.0f MB" % (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1e6))


func _mais_num_segundo() -> int:
	var maior := 0
	var i := 0
	for j in _quadros.size():
		while _quadros[j][2] - _quadros[i][2] > 1.0:
			i += 1
		maior = maxi(maior, j - i)
	return maior


## Roda de novo a si mesma com as pastas guardadas em outro lugar, vazio.
func _a_frio(args: PackedStringArray) -> void:
	var pasta := OS.get_temp_dir().path_join("passeio_frio_%d" % OS.get_process_id())
	for nome: String in ["dados", "guardado", "placa"]:
		DirAccess.make_dir_recursive_absolute(pasta.path_join(nome))
	OS.set_environment("XDG_DATA_HOME", pasta.path_join("dados"))
	OS.set_environment("XDG_CACHE_HOME", pasta.path_join("guardado"))
	OS.set_environment("__GL_SHADER_DISK_CACHE_PATH", pasta.path_join("placa"))
	var resto := Array(args)
	resto.erase("frio")
	var saida: Array = []
	OS.execute(OS.get_executable_path(), ["--path", ProjectSettings.globalize_path("res://"), "-s", "ferramentas/passeio.gd", "--"] + resto, saida, true)
	print(saida[0])
	OS.execute("rm", ["-r", pasta])
	quit()
