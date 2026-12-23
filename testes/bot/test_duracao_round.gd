extends GdUnitTestSuite
## Duracao de um round entre bots medios, com os valores de verdade (SC-005).

const PARTIDAS := 20
const PROCESSOS := 4


func test_duracao_do_round_entre_bots_medios() -> void:
	var duracoes := []
	var no_tempo := 0
	var pedacos := range(PROCESSOS).map(func(i: int) -> Array: return [i])
	for conta: Variant in EmPartes.rodar("res://testes/bot/test_duracao_round.gd", pedacos):
		assert_bool(conta != null).is_true()
		if conta != null:
			duracoes.append_array(conta.duracoes)
			no_tempo += int(conta.no_tempo)
	if duracoes.is_empty():
		return
	duracoes.sort()
	var soma := 0.0
	for d in duracoes:
		soma += d
	var media := soma / duracoes.size()
	print("DURACAO: %d rounds, media %.1f s, mediana %.1f s, de %.1f a %.1f s, %d no tempo" % [duracoes.size(), media, duracoes[duracoes.size() / 2], duracoes[0], duracoes[-1], no_tempo])
	assert_float(media).is_between(30.0, 75.0)


## Uma a cada PROCESSOS partidas, a partir do numero recebido.
static func parte(args: PackedStringArray) -> Dictionary:
	var duracoes: Array[float] = []
	var no_tempo := 0
	for semente in range(int(args[0]), PARTIDAS, PROCESSOS):
		var l := _luta(semente)
		var x := _bot("medio", semente)
		var y := _bot("medio", semente + 900)
		while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 60000:
			l.avancar(x.decidir(l, 0), y.decidir(l, 1))
			for e in l.eventos:
				if e.tipo == Evento.Tipo.ROUND_ACABOU:
					duracoes.append(l.gerais.passos_round / 60.0 - l.partida.relogio / 60.0)
					no_tempo += 1 if l.partida.relogio <= 0 else 0
	return {"duracoes": duracoes, "no_tempo": no_tempo}


static func _luta(semente: int) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres")
	c.lutadores = [load("res://dados/lutadores/boneco.tres"), load("res://dados/lutadores/boneco.tres")]
	return Luta.new(c, semente)


static func _bot(nivel: String, semente: int) -> Bot:
	return Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)
