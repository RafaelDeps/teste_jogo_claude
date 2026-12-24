class_name PartidasGravadas
extends RefCounted
## Lutas de bots gravadas em arquivo, para provar que mexer no codigo nao mudou a luta.

const PASTA := "res://testes/regras/partidas"
const DE_QUANTO_EM_QUANTO := 60


## Joga de novo e devolve o resumo de tudo a cada segundo, e o do fim.
static func jogar(lutadores: Array, formato: String, mapa: String, semente: int, passos: int) -> Array[int]:
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres")
	c.times = Formatos.times(formato)
	c.mapa = Mapas.carregar(mapa)
	for nome: String in lutadores:
		c.lutadores.append(load(LutaVisao.LUTADORES % nome))
	var luta := Luta.new(c, semente)
	var bots: Array[Bot] = []
	for i in lutadores.size():
		bots.append(Bot.new(load("res://dados/bot/%s.tres" % ("dificil" if i % 2 else "medio")), semente + i * 101))
	var resumos: Array[int] = []
	while luta.passo < passos and luta.partida.fase != Partida.Fase.FIM_DE_PARTIDA:
		var comandos: Array[Comando] = []
		for i in bots.size():
			comandos.append(bots[i].decidir(luta, i))
		luta.avancar_todos(comandos)
		if luta.passo % DE_QUANTO_EM_QUANTO == 0:
			resumos.append(luta.resumo())
	resumos.append(luta.resumo())
	return resumos
