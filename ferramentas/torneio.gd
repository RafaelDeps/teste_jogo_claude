extends SceneTree
## Joga um pedaco do torneio entre bots. Quem junta tudo e ferramentas/torneio.sh.
## Uso: godot --headless --path . -s ferramentas/torneio.gd -- lutador_a lutador_b nivel primeira quantas
## Nas sementes impares os lados trocam. Imprime uma linha por partida.

const PASSOS_MAXIMOS := 60000


func _initialize() -> void:
	var arg := OS.get_cmdline_user_args()
	var nomes := [arg[0], arg[1]]
	var nivel: DadosBot = load("res://dados/bot/%s.tres" % arg[2])
	var gerais: DadosGerais = load("res://dados/geral.tres")
	var kits: Array[DadosLutador] = [load("res://dados/lutadores/%s.tres" % arg[0]), load("res://dados/lutadores/%s.tres" % arg[1])]
	for semente in range(int(arg[3]), int(arg[3]) + int(arg[4])):
		var troca := semente % 2
		var c := ConfigLuta.new()
		c.gerais = gerais
		c.lutadores = [kits[troca], kits[1 - troca]]
		_jogar(Luta.new(c, semente), nivel, semente, [nomes[troca], nomes[1 - troca]])
	quit()


func _jogar(l: Luta, nivel: DadosBot, semente: int, nomes: Array) -> void:
	var x := Bot.new(nivel, semente)
	var y := Bot.new(nivel, semente + 100000)
	var rounds: Array[String] = []
	var dano := {}
	while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < PASSOS_MAXIMOS:
		l.avancar(x.decidir(l, 0), y.decidir(l, 1))
		for e in l.eventos:
			if e.tipo == Evento.Tipo.ROUND_ACABOU:
				rounds.append("%.1f" % ((l.gerais.passos_round - l.partida.relogio) / 60.0))
			elif e.tipo in [Evento.Tipo.ACERTO, Evento.Tipo.DANO_CONTINUO] and e.nome != &"na_torreta":
				# DANO_CONTINUO guarda quem sofreu; ACERTO, quem bateu.
				var quem: String = nomes[e.quem if e.tipo == Evento.Tipo.ACERTO else 1 - e.quem]
				var chave := quem + ":" + String(e.nome)
				dano[chave] = dano.get(chave, 0.0) + e.forca
	var partes: Array[String] = []
	for chave: String in dano:
		partes.append("%s=%d" % [chave, dano[chave]])
	print("PARTIDA %s %s %s" % [nomes[l.partida.vencedor] if l.partida.vencedor >= 0 else "ninguem", ",".join(rounds), ",".join(partes)])
