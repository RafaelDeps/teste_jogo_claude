extends SceneTree
## Mede o tempo de quadro de uma luta entre bots, ou o tempo entre apertar e o lutador reagir.
## Uso: godot --path . --disable-vsync --fullscreen --resolution 1920x1080 -s ferramentas/medir_quadros.gd -- MODO [LUTADOR_A LUTADOR_B [LUTADOR_C LUTADOR_D]] [mapa=NOME]
##   luta: partida normal, sem sincronia vertical
##   estresse: o mesmo, com impactos fortes, muro e defesas perfeitas sem parar, e os dois lutadores
##     sempre com o especial cheio e sem recarga; com Tinta na luta, o chao fica com 40 pocas;
##     com o Apostador caem seis dados de cada vez, uma vez so com 4 e outra so com 6
##   partida: uma partida inteira, com abertura e golpe final
##   resposta: aperta golpe, pulo, dash e parry em momentos quaisquer e conta ate a pose nova ser desenhada

const AQUECER := 2.0
const DURAR := 15.0
const REPETICOES := 32
## Numeros que mais enchem a tela: 12 cartas cada, ou um buraco cada.
const PIORES := [4, 6]

var _cena: LutaVisao
var _rodada := 0


func _initialize() -> void:
	var argumentos := OS.get_cmdline_user_args()
	var modo := argumentos[0] if not argumentos.is_empty() else "luta"
	var nomes: Array[String] = []
	for a in argumentos.slice(1):
		if a.begins_with("mapa="):
			LutaVisao.mapa = a.trim_prefix("mapa=")
		else:
			nomes.append(a)
	if nomes.size() > 1:
		LutaVisao.escolhidos = nomes
	LutaVisao.formato = "todos" if nomes.size() > 2 else Formatos.DUELO
	_cena = load("res://jogo/telas/luta.tscn").instantiate()
	_cena.roteiro = func(_l: Luta) -> Comando: return Comando.new()
	root.add_child(_cena)
	await process_frame
	print("%s, %s | %s | janela %s | tela %.0f Hz" % [modo, " x ".join(LutaVisao.escolhidos), RenderingServer.get_video_adapter_name(), root.size, DisplayServer.screen_get_refresh_rate()])
	if modo == "resposta":
		await _resposta()
	elif modo == "partida":
		await _partida()
	else:
		await _quadros(modo == "estresse")
	quit()


func _quadros(estresse: bool) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var parceiro := Bot.new(load("res://dados/bot/medio.tres"), 77)
	_cena.roteiro = func(l: Luta) -> Comando: return parceiro.decidir(l, 0)
	var tempos: Array[float] = []
	var inicio := Time.get_ticks_usec()
	var antes := inicio
	var n := 0
	while antes - inicio < (AQUECER + DURAR) * 1e6:
		await process_frame
		var agora := Time.get_ticks_usec()
		if agora - inicio > AQUECER * 1e6:
			tempos.append((agora - antes) / 1000.0)
		antes = agora
		n += 1
		if _cena.luta.partida.fase == Partida.Fase.FIM_DE_PARTIDA:
			_cena.comecar(n)
		if estresse and n % 12 == 0:
			_forcar_efeitos()
	_resumir("quadro", tempos)
	var acima := tempos.filter(func(t: float) -> bool: return t > 16.7).size()
	print("  acima de 16,7 ms: %d de %d quadros" % [acima, tempos.size()])


func _partida() -> void:
	var parceiro := Bot.new(load("res://dados/bot/medio.tres"), 77)
	_cena.roteiro = func(l: Luta) -> Comando: return parceiro.decidir(l, 0)
	_cena.abertura.comecar()
	var tempos: Array[float] = []
	var antes := Time.get_ticks_usec()
	var comeco := antes
	var fim := 0
	while fim == 0 or antes < fim:
		await process_frame
		var agora := Time.get_ticks_usec()
		tempos.append((agora - antes) / 1000.0)
		if tempos[-1] > 16.7:
			print("  %.1f ms no quadro %d, aos %.1f s, fase %d, evento %s" % [tempos[-1], tempos.size(), (agora - comeco) / 1e6, _cena.luta.partida.fase,
				_cena.luta.eventos.map(func(e: Evento) -> String: return "%s %s" % [Evento.Tipo.keys()[e.tipo], e.nome])])
		antes = agora
		if fim == 0 and _cena.luta.partida.fase == Partida.Fase.FIM_DE_PARTIDA:
			_cena.golpe_final.comecar(_cena.luta.partida.vencedor, 1 - _cena.luta.partida.vencedor)
			fim = agora + 3000000
	_resumir("quadro", tempos)
	print("  acima de 16,7 ms: %d de %d quadros" % [tempos.filter(func(t: float) -> bool: return t > 16.7).size(), tempos.size()])


func _forcar_efeitos() -> void:
	for l in _cena.luta.lutadores:
		l.especial = 100.0
		l.recargas.fill(0)
		if l.dados.passiva == &"tinta_fresca":
			# Em volta de quem pinta, para num mapa com vaos ainda achar chao.
			for i in 60:
				if _cena.luta.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.POCA).size() >= Efeitos.POCAS_MAXIMO:
					break
				Efeitos.pintar(_cena.luta, l.indice, l.dados.poderes[1], l.posicao + Vector3(randf_range(-7, 7), 0, randf_range(-7, 7)), 1.6)
	_forcar_dados()
	for tipo: Evento.Tipo in [Evento.Tipo.ACERTO, Evento.Tipo.BATEU_NO_MURO, Evento.Tipo.DEFESA_PERFEITA]:
		for i in 2:
			var e := Evento.new(tipo, i, _cena.luta.lutadores[i].posicao + Vector3.UP, 110.0)
			_cena._reagir(e)


func _forcar_dados() -> void:
	var luta := _cena.luta
	for l in luta.lutadores:
		if not l.dados.poderes[0] is DadosDado or luta.partida.fase != Partida.Fase.LUTANDO:
			continue
		l.guardados.fill(l.dados.poderes[0].cargas)
		if luta.efeitos.any(func(e: Efeito) -> bool: return e.dono == l.indice and e.tipo in [Efeito.Tipo.DADO, Efeito.Tipo.BURACO]):
			continue
		_rodada += 1
		for i in 6:
			var onde := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 6.0) * 5.5 + Vector3.UP * 6.0
			KitApostador.rolar(luta, l.indice, l.dados.poderes[0], onde, Vector3.ZERO, PIORES[_rodada % 2])


func _resposta() -> void:
	var parado := DadosBot.new()
	parado.erro = 1.0
	_cena.roteiro = Callable()
	_cena.comecar(1)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	while _cena.luta.partida.fase != Partida.Fase.LUTANDO:
		await process_frame
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 5
	var tempos := { "golpe": [] as Array[float], "pulo": [] as Array[float], "dash": [] as Array[float], "parry": [] as Array[float] }
	var nomes: Array = tempos.keys()
	var acoes := [&"leve", &"pulo", &"dash", &"aparar"]
	for i in REPETICOES:
		_cena.bot = Bot.new(parado, i)
		await create_timer(0.75 + sorteio.randf() * 0.05).timeout
		OS.delay_usec(sorteio.randi_range(0, 9000))
		var eu := _cena.luta.lutadores[0]
		if eu.estado != Lutador.Estado.LIVRE or eu.no_ar():
			continue
		var corpo := _cena.bonecos[0].corpo
		var de := corpo.junta("mao_d").origin
		var aperto := Time.get_ticks_usec()
		_apertar(acoes[i % acoes.size()], true)
		while corpo.junta("mao_d").origin.distance_to(de) < 0.06 and Time.get_ticks_usec() - aperto < 300000:
			await process_frame
			# process_frame vem antes do _process das cenas: espera o desenho deste quadro.
			await RenderingServer.frame_post_draw
		(tempos[nomes[i % nomes.size()]] as Array).append((Time.get_ticks_usec() - aperto) / 1000.0)
		_apertar(acoes[i % acoes.size()], false)
	for nome: String in tempos:
		_resumir(nome, tempos[nome])


func _apertar(acao: StringName, sim: bool) -> void:
	var e := InputMap.action_get_events(acao)[0].duplicate()
	e.pressed = sim
	Input.parse_input_event(e)


func _resumir(nome: String, tempos: Array) -> void:
	tempos.sort()
	var n := tempos.size()
	if n == 0:
		print("%s: nenhuma medida" % nome)
		return
	print("%s: mediana %.2f ms, 99%% %.2f ms, pior %.2f ms (%d medidas)" % [nome, tempos[n / 2], tempos[mini(n - 1, int(n * 0.99))], tempos[-1], n])
