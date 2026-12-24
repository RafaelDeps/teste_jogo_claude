extends GdUnitTestSuite
## specs/010-parry-rework, historia 4: o bot usa o parry de verdade, foge do que nao da para aparar e pune quem erra.

const A := Comando.Acao
const E := Lutador.Estado
const PARTIDAS := 20


func test_quanto_mais_dificil_mais_parry() -> void:
	var contas := EmPartes.rodar("res://testes/bot/test_bot_parry.gd", [["facil"], ["medio"], ["dificil"]])
	assert_array(contas).not_contains([null])
	if null in contas:
		return
	print("DURACAO: parry por round de quem defende e dos dois: facil %s, medio %s, dificil %s" % contas)
	assert_float(contas[0][0]).is_equal(0.0)
	assert_float(contas[0][2]).is_equal(0.0)
	assert_float(contas[2][0]).is_greater_equal(contas[1][0] * 2.0)
	assert_float(contas[1][1]).is_between(0.5, 3.0)


## Quem ataca e sempre o bot medio. Devolve os parries dele por round, os dos dois, e quantas vezes tentou.
static func parte(args: PackedStringArray) -> Array:
	var jogadas := LutasDeTeste.jogar(PARTIDAS, "boneco", "boneco", "medio", args[0])
	var rounds := float(LutasDeTeste.contar(jogadas, Evento.Tipo.ROUND_ACABOU))
	var um := LutasDeTeste.contar(jogadas, Evento.Tipo.DEFESA_PERFEITA, 1)
	return [snappedf(um / rounds, 0.01), snappedf(LutasDeTeste.contar(jogadas, Evento.Tipo.DEFESA_PERFEITA) / rounds, 0.01),
			snappedf(LutasDeTeste.contar(jogadas, Evento.Tipo.PARRY_ABRIU, 1) / rounds, 0.01)]


func test_apara_golpe_e_tiro_que_viu_a_tempo() -> void:
	for caso: Array in [["", A.PESADO, 1.8], ["elementos", A.PODER_1, 8.0]]:
		var l := AjudaLuta.luta_com(caso[0], caso[2]) if caso[0] else AjudaLuta.luta(caso[2])
		var bot := Bot.new(_certeiro(), 3)
		l.avancar(AjudaLuta.pedir(caso[1]), _so_responde(bot, l))
		var aparou := false
		for i in 60:
			l.avancar(AjudaLuta.pedir(), _so_responde(bot, l))
			aparou = aparou or AjudaLuta.teve(l, Evento.Tipo.DEFESA_PERFEITA)
		assert_bool(aparou).override_failure_message("nao aparou %s" % [caso]).is_true()
		assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_nunca_tenta_aparar_o_que_nao_da() -> void:
	for semente in 12:
		var l := AjudaLuta.luta(1.8, semente)
		l.lutadores[0].dados.pesado.aparavel = false
		var bot := Bot.new(_certeiro(), semente)
		l.avancar(AjudaLuta.pedir(A.PESADO), _so_responde(bot, l))
		for i in 14:
			var c := _so_responde(bot, l)
			assert_int(c.acao).is_not_equal(A.APARAR)
			l.avancar(AjudaLuta.pedir(), c)


## O que nao da para aparar machuca na defesa: ele foge mais do que defende.
func test_prefere_sair_da_frente_do_que_nao_da_para_aparar() -> void:
	var fugas := {}
	for aparavel: bool in [true, false]:
		fugas[aparavel] = 0
		for semente in 80:
			var l := AjudaLuta.luta(1.8, semente)
			l.lutadores[0].dados.pesado.aparavel = aparavel
			var d := _certeiro()
			d.parry = 0.0
			var bot := Bot.new(d, semente)
			l.avancar(AjudaLuta.pedir(A.PESADO), _so_responde(bot, l))
			for i in 10:
				var c := _so_responde(bot, l)
				fugas[aparavel] += 1 if c.acao == A.DASH else 0
				l.avancar(AjudaLuta.pedir(), c)
	assert_int(fugas[false]).is_greater(int(fugas[true] * 1.3))


func test_medio_e_dificil_punem_quem_erra_o_parry_e_o_facil_nao_chega() -> void:
	for caso: Array in [["facil", false], ["medio", true], ["dificil", true]]:
		var puniu := 0
		for semente in 30:
			var l := AjudaLuta.luta(1.8, semente)
			var d: DadosBot = (load("res://dados/bot/%s.tres" % caso[0]) as DadosBot).duplicate()
			d.erro = 0.0
			var bot := Bot.new(d, semente)
			bot._mudar_plano(Bot.Plano.ESPERAR, 200)
			for i in 30:
				var c := bot.decidir(l, 1)
				l.avancar(AjudaLuta.pedir(A.APARAR if i == 0 else A.NENHUMA), c)
			puniu += 1 if l.lutadores[0].vida < 1000.0 else 0
			assert_int(l.lutadores[1].estado).is_not_equal(E.EXPOSTO)
		if caso[1]:
			assert_int(puniu).override_failure_message("%s puniu %d de 30" % [caso[0], puniu]).is_greater(20)
		else:
			assert_int(puniu).is_equal(0)


## Um bot que ve na hora, nao erra e sempre tenta aparar.
func _certeiro() -> DadosBot:
	var d := DadosBot.new()
	d.atraso = 2
	d.parry = 1.0
	d.combo = 1
	return d


## Sem plano proprio: so o que ele faz para se proteger.
func _so_responde(bot: Bot, l: Luta) -> Comando:
	bot._mudar_plano(Bot.Plano.ESPERAR, 200)
	return bot.decidir(l, 1)
