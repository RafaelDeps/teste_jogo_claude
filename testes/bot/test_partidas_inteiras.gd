extends GdUnitTestSuite
## Partidas completas entre bots, com os valores de verdade.

const PARTIDAS := 50
const PROCESSOS := 4
const NIVEIS := ["facil", "medio", "dificil"]


func test_50_partidas_terminam_com_estado_sempre_valido() -> void:
	var problemas := []
	var terminadas := 0
	var pedacos := range(PROCESSOS).map(func(i: int) -> Array: return [i])
	for conta: Variant in EmPartes.rodar("res://testes/bot/test_partidas_inteiras.gd", pedacos):
		assert_bool(conta != null).is_true()
		if conta != null:
			problemas.append_array(conta.problemas)
			terminadas += int(conta.terminadas)
	assert_array(problemas).is_empty()
	assert_int(terminadas).is_equal(PARTIDAS)


## Uma a cada PROCESSOS partidas, a partir do numero recebido.
static func parte(args: PackedStringArray) -> Dictionary:
	var problemas: Array[String] = []
	var terminadas := 0
	for semente in range(int(args[0]), PARTIDAS, PROCESSOS):
		var l := _luta(semente)
		var x := _bot(NIVEIS[semente % 3], semente)
		var y := _bot(NIVEIS[(semente / 3) % 3], semente + 900)
		while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 60000:
			l.avancar(x.decidir(l, 0), y.decidir(l, 1))
			for q in l.lutadores:
				if not _valido(q, l) and problemas.size() < 5:
					problemas.append("partida %d passo %d: vida %s posicao %s" % [semente, l.passo, q.vida, q.posicao])
		if l.partida.fase == Partida.Fase.FIM_DE_PARTIDA:
			terminadas += 1
	return {"problemas": problemas, "terminadas": terminadas}


static func _valido(q: Lutador, l: Luta) -> bool:
	return q.posicao.is_finite() and q.velocidade.is_finite() and q.vida >= 0.0 and q.vida <= l.gerais.vida \
		and Vector2(q.posicao.x, q.posicao.z).length() <= 12.0 and q.posicao.y >= -0.001 \
		and q.cargas_dash >= 0 and q.cargas_dash <= l.gerais.dash_cargas


static func _luta(semente: int) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres")
	c.lutadores = [load("res://dados/lutadores/boneco.tres"), load("res://dados/lutadores/boneco.tres")]
	return Luta.new(c, semente)


static func _bot(nivel: String, semente: int) -> Bot:
	return Bot.new(load("res://dados/bot/%s.tres" % nivel), semente)
