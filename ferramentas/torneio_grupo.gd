extends SceneTree
## Partidas entre bots em qualquer formato e mapa, com lutadores sorteados. Procura erro, gente presa e gente fora do lugar.
## Uso: godot --headless --path . -s ferramentas/torneio_grupo.gd -- formato mapa|- primeira quantas
## Quem junta tudo e ferramentas/torneio_grupo.sh.

const PASSOS_MAXIMOS := 90000
## Sem dano nenhum por tanto tempo, alguem esta preso.
const PARADO := 1800


func _initialize() -> void:
	var arg := OS.get_cmdline_user_args()
	var times := Formatos.times(arg[0])
	for semente in range(int(arg[2]), int(arg[2]) + int(arg[3])):
		var sorteio := RandomNumberGenerator.new()
		sorteio.seed = semente * 7919
		var c := ConfigLuta.new()
		c.gerais = load("res://dados/geral.tres")
		c.times = times
		c.mapa = Mapas.carregar("" if arg[1] == "-" else arg[1])
		var nomes: Array[String] = []
		for i in times.size():
			nomes.append(Escolha.LUTADORES[sorteio.randi() % Escolha.LUTADORES.size()])
			c.lutadores.append(load("res://dados/lutadores/%s.tres" % nomes[i]))
		_jogar(Luta.new(c, semente), semente, nomes, arg)
	quit()


func _jogar(l: Luta, semente: int, nomes: Array[String], arg: PackedStringArray) -> void:
	var bots: Array[Bot] = []
	for i in nomes.size():
		bots.append(Bot.new(load("res://dados/bot/medio.tres"), semente + i * 1000))
	var quedas := 0
	## Quem caiu andando, sem ter sido arremessado desde a ultima vez no chao.
	var tropecos := 0
	var jogado := []
	jogado.resize(nomes.size())
	jogado.fill(false)
	var calmo := 0
	var parados := 0
	var fora := 0
	var rounds := 0
	while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < PASSOS_MAXIMOS:
		var cs: Array[Comando] = []
		for i in nomes.size():
			cs.append(bots[i].decidir(l, i))
		l.avancar_todos(cs)
		calmo += 1
		for e in l.eventos:
			if e.tipo in [Evento.Tipo.ACERTO, Evento.Tipo.DANO_CONTINUO, Evento.Tipo.DEFENDIDO] or l.partida.fase != Partida.Fase.LUTANDO:
				calmo = 0
			if e.tipo == Evento.Tipo.CAIU:
				quedas += 1
				tropecos += 0 if jogado[e.quem] else 1
			elif e.tipo == Evento.Tipo.ROUND_ACABOU:
				rounds += 1
		if calmo == PARADO:
			parados += 1
			print("PARADO %s %s %d passo %d: %s" % [arg[0], arg[1], semente, l.passo, l.lutadores.map(func(x: Lutador) -> String: return "%s %s %s" % [x.dados.nome, Lutador.Estado.keys()[x.estado], x.posicao])])
		for x in l.lutadores:
			if x.estado in [Lutador.Estado.ARREMESSADO, Lutador.Estado.PUXADO]:
				jogado[x.indice] = true
			elif not x.no_ar():
				jogado[x.indice] = false
			if not x.posicao.is_finite() or _fora(l, x):
				fora += 1
	print("GRUPO %s %s vencedor=%d rounds=%d quedas=%d tropecos=%d parados=%d fora=%d segundos=%d preso=%d" % [arg[0], arg[1], l.partida.vencedor, rounds, quedas, tropecos, parados, fora, l.passo / 60, 1 if l.partida.vencedor < 0 else 0])


func _fora(l: Luta, x: Lutador) -> bool:
	var m := l.config.mapa
	if m:
		return absf(x.posicao.x) > m.limite.x + 0.01 or absf(x.posicao.z) > m.limite.y + 0.01 or x.posicao.y > m.altura_maxima + 0.01 or x.posicao.y < m.queda_altura - 1.0
	return Vector2(x.posicao.x, x.posicao.z).length() > l.gerais.raio_arena or x.posicao.y < 0.0
