extends SceneTree
## Aperta tudo ao acaso e confere o que nunca pode acontecer nas regras.
## Uso: godot --headless --path . -s ferramentas/bagunca.gd -- primeira quantas [mapa, ou - para o coliseu]
const E := Lutador.Estado
var visto := {}
func _initialize() -> void:
	var arg := OS.get_cmdline_user_args()
	for s in range(int(arg[0]), int(arg[0]) + int(arg[1])):
		_jogar(s, arg[2] if arg.size() > 2 else "?")
	print("FIM ", visto)
	quit()

func _erro(s: int, l: Luta, texto: String) -> void:
	var chave := texto.get_slice(":", 0)
	visto[chave] = visto.get(chave, 0) + 1
	if visto[chave] <= 3:
		print("ERRO s=%d passo=%d fase=%d %s | %s" % [s, l.passo, l.partida.fase, texto, l.lutadores.map(func(x: Lutador) -> String: return "%s/%s/%d" % [x.dados.nome, E.keys()[x.estado], x.passos_no_estado])])

func _jogar(s: int, mapa: String) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = s * 7919 + 13
	var mapas: Array = Mapas.ORDEM
	var formatos := [[0, 1], [0, 1, 2], [0, 0, 1, 1], [0, 1, 2, 3], [0, 0, 0, 1]]
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres").duplicate()
	c.gerais.passos_round = 1200
	c.times = PackedInt32Array(formatos[r.randi() % formatos.size()])
	var qual: String = mapas[r.randi() % mapas.size()] if mapa == "?" else mapa
	c.mapa = null if qual == "-" else Mapas.carregar(qual)
	for i in c.times.size():
		c.lutadores.append(load("res://dados/lutadores/%s.tres" % Escolha.LUTADORES[r.randi() % Escolha.LUTADORES.size()]))
	var l := Luta.new(c, s)
	var n := c.times.size()
	var bots: Array = []
	for i in n:
		bots.append(Bot.new(load("res://dados/bot/dificil.tres"), s + i * 100) if r.randf() < 0.4 else null)
	var rumo: Array = []; rumo.resize(n); rumo.fill(Vector2.ZERO)
	var defende: Array = []; defende.resize(n); defende.fill(false)
	var espera: Array = []; espera.resize(n); espera.fill(0)
	var solto: Array = []; solto.resize(n); solto.fill(-1)
	var preso: Array = []; preso.resize(n); preso.fill(0)
	while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 16000:
		if r.randf() < 0.02:
			for x in l.lutadores:
				x.especial = 100.0
		var cs: Array[Comando] = []
		for i in n:
			if bots[i]:
				cs.append(bots[i].decidir(l, i)); continue
			var k := Comando.new()
			if r.randf() < 0.06: rumo[i] = Vector2.from_angle(r.randf() * TAU) if r.randf() < 0.8 else Vector2.ZERO
			if r.randf() < 0.04: defende[i] = r.randf() < 0.3
			if r.randf() < 0.01: solto[i] = Comando.SOLTO if r.randf() < 0.5 else r.randi() % n
			k.mover = rumo[i]
			k.defender = defende[i]
			k.alvo = solto[i]
			k.olhar = Vector3(r.randfn(), r.randfn() * 0.4, r.randfn())
			if r.randf() < 0.18: k.acao = (1 + r.randi() % (Comando.Acao.size() - 1)) as Comando.Acao
			# Rajadas de leve e pesado, seguidas ou com pausa, para os combos sairem de verdade.
			espera[i] -= 1
			if s % 2 and espera[i] <= 0:
				k.acao = Comando.Acao.LEVE if r.randf() < 0.65 else Comando.Acao.PESADO
				espera[i] = [10, 10, 16, 26, 60][r.randi() % 5]
			cs.append(k)
		var vidas := l.lutadores.map(func(x: Lutador) -> float: return x.vida)
		var fase := l.partida.fase
		l.avancar_todos(cs)
		for x in l.lutadores:
			if not (x.posicao.is_finite() and x.velocidade.is_finite() and x.direcao.is_finite()): _erro(s, l, "naofinito: " + x.dados.nome); return
			if absf(x.direcao.length() - 1.0) > 0.02 or absf(x.direcao.y) > 0.01: _erro(s, l, "direcao: %s %s" % [x.dados.nome, x.direcao])
			if x.vida > x.vida_maxima + 0.01 or x.vida < 0.0: _erro(s, l, "vida: %s %f/%f" % [x.dados.nome, x.vida, x.vida_maxima])
			if x.especial < 0.0 or x.especial > 100.0: _erro(s, l, "especial: %f" % x.especial)
			if x.estado == E.AGARRADO and l.lutadores[x.preso_a].segurando != x.indice and l.lutadores[x.preso_a].passos_no_estado > 1 and l.pausa == 0 and l.partida.fase == Partida.Fase.LUTANDO and x.passos_no_estado > 2: _erro(s, l, "agarrado solto: " + x.dados.nome)
			if x.passos_no_estado > 200 and not x.estado in [E.LIVRE, E.DEFENDENDO, E.DERROTADO, E.EM_ESPECIAL]: _erro(s, l, "estado longo: %s %s" % [x.dados.nome, E.keys()[x.estado]])
			if x.vida <= 0.0 and x.estado != E.DERROTADO and l.pausa == 0: _erro(s, l, "zerado de pe: " + x.dados.nome)
			if x.vida > 0.0 and x.estado == E.DERROTADO: _erro(s, l, "derrotado vivo: " + x.dados.nome)
			if x.estado in [E.ATACANDO, E.EM_ESPECIAL] and x.golpe_atual == null: _erro(s, l, "sem golpe: " + x.dados.nome)
			for k in x.recargas.size():
				if x.recargas[k] < 0 or x.guardados[k] < 0: _erro(s, l, "recarga: %s %s %s" % [x.dados.nome, x.recargas, x.guardados])
			if fase == Partida.Fase.LUTANDO and l.partida.fase == fase and x.estado == E.DERROTADO and vidas[x.indice] < x.vida: _erro(s, l, "curou morto: " + x.dados.nome)
			var m := l.config.mapa
			if m:
				if absf(x.posicao.x) > m.limite.x + 0.05 or absf(x.posicao.z) > m.limite.y + 0.05 or x.posicao.y > m.altura_maxima + 0.05 or x.posicao.y < m.queda_altura - 1.5: _erro(s, l, "fora: %s %s %s %s" % [qual, x.dados.nome, E.keys()[x.estado], x.posicao])
				if x.estado == E.LIVRE and x.passos_no_estado > 5 and l.pausa == 0:
					var emp: Array = Mapa.empurrar(l, x.posicao, l.gerais.raio_corpo * 0.6, l.gerais.altura_corpo)
					# Quem pousa encostado em algo so e empurrado no passo seguinte: um passo dentro nao se ve.
					preso[x.indice] = preso[x.indice] + 1 if emp[1] != Vector3.ZERO else 0
					if preso[x.indice] > 1: _erro(s, l, "dentro da parede: %s %s %s" % [qual, x.dados.nome, x.posicao])
			elif Vector2(x.posicao.x, x.posicao.z).length() > l.gerais.raio_arena or x.posicao.y < -0.001: _erro(s, l, "fora: coliseu %s %s" % [x.dados.nome, x.posicao])
		if l.efeitos.size() > 260: _erro(s, l, "muitos efeitos: %d" % l.efeitos.size())
		for e in l.efeitos:
			if not e.posicao.is_finite(): _erro(s, l, "efeito nao finito: " + e.golpe.nome); return
			if e.idade > 3000: _erro(s, l, "efeito eterno: " + e.golpe.nome)
