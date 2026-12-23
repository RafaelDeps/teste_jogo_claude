class_name LutasDeTeste
extends RefCounted
## Partidas inteiras entre bots. Para ir mais rapido, separe em arquivos: cada um roda num processo.
## Threads nao ajudam aqui (medido: 6 partidas em 2,0 s uma a uma e 2,4 s em threads).

const PASSOS_MAXIMOS := 60000


## Joga `quantas` partidas e devolve [Luta, eventos] de cada uma, na ordem das sementes.
static func jogar(quantas: int, a: String, b: String, bot_a: String, bot_b: String, primeira := 1) -> Array:
	var gerais: DadosGerais = load("res://dados/geral.tres")
	var kits: Array[DadosLutador] = [load(_kit(a)), load(_kit(b))]
	var niveis: Array[DadosBot] = [load(_nivel(bot_a)), load(_nivel(bot_b))]
	var saida := []
	for i in quantas:
		saida.append(_uma(gerais, kits, niveis, primeira + i))
	return saida


static func _uma(gerais: DadosGerais, kits: Array[DadosLutador], niveis: Array[DadosBot], semente: int) -> Array:
	var c := ConfigLuta.new()
	c.gerais = gerais
	c.lutadores = kits
	var l := Luta.new(c, semente)
	var x := Bot.new(niveis[0], semente)
	var y := Bot.new(niveis[1], semente + 300)
	var eventos: Array[Evento] = []
	while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < PASSOS_MAXIMOS:
		l.avancar(x.decidir(l, 0), y.decidir(l, 1))
		eventos.append_array(l.eventos)
	return [l, eventos]


static func contar(partidas: Array, tipo: Evento.Tipo, quem := -2) -> int:
	var n := 0
	for p: Array in partidas:
		for e: Evento in p[1]:
			if e.tipo == tipo and (quem == -2 or e.quem == quem):
				n += 1
	return n


static func _kit(nome: String) -> String:
	return "res://dados/lutadores/%s.tres" % nome


static func _nivel(nome: String) -> String:
	return "res://dados/bot/%s.tres" % nome
