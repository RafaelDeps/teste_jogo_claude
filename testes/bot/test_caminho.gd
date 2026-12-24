extends GdUnitTestSuite
## Em cima do vao o bot so pensa em pousar (005, SC-002).


func test_no_vao_ele_nao_ataca_nem_defende_nem_solta_especial() -> void:
	for acao: Comando.Acao in [Comando.Acao.LEVE, Comando.Acao.PODER_1, Comando.Acao.ESPECIAL, Comando.Acao.PROVOCAR]:
		var l := _no_meio_do_vao(Vector3(3, 1, 0))
		var c := Comando.new()
		c.acao = acao
		c.defender = true
		Caminho.ajustar(l, l.lutadores[0], c, 1.0)
		assert_bool(c.acao in [Comando.Acao.NENHUMA, Comando.Acao.PULO, Comando.Acao.DASH]).is_true()
		assert_bool(c.defender).is_false()


func test_do_meio_do_vao_sempre_chega_num_telhado() -> void:
	for q in 12:
		var l := _no_meio_do_vao(Vector3(5, 0, 0).rotated(Vector3.UP, q * TAU / 12.0))
		var eu := l.lutadores[0]
		var caiu := false
		for i in 150:
			# O inimigo chama para um lado que nao tem chao.
			var c := Comando.new()
			c.mover = Vector2(0, 1)
			Caminho.ajustar(l, eu, c, 1.0)
			l.avancar(c, Comando.new())
			caiu = caiu or l.eventos.any(func(e: Evento) -> bool: return e.tipo == Evento.Tipo.CAIU and e.quem == 0)
			if not eu.no_ar():
				break
		assert_bool(caiu).override_failure_message("caiu indo para %d" % q).is_false()


## O pisao cai em cima do inimigo: com ele voando sobre o vao, nao ha onde cair.
func test_nao_pisa_em_quem_esta_em_cima_do_vao() -> void:
	for sobre_o_vao: bool in [true, false]:
		var l := _no_meio_do_vao(Vector3.ZERO)
		l.lutadores[0].dados = load("res://dados/lutadores/campea.tres")
		l.lutadores[0].posicao = Vector3(-4, 0, 0)
		l.lutadores[0].chao = 0.0
		l.lutadores[0].velocidade = Vector3.ZERO
		l.lutadores[1].posicao = Vector3(0, 1.5, 0) if sobre_o_vao else Vector3(-7, 0, 0)
		var c := AjudaLuta.pedir(_acao_de(l.lutadores[0], &"pisao"))
		Caminho.ajustar(l, l.lutadores[0], c, 1.0)
		assert_bool(c.acao == Comando.Acao.NENHUMA).is_equal(sobre_o_vao)


func _acao_de(l: Lutador, golpe: StringName) -> Comando.Acao:
	for i in l.dados.poderes.size():
		if l.dados.poderes[i].nome == golpe:
			return (Comando.Acao.PODER_1 + i) as Comando.Acao
	return Comando.Acao.NENHUMA


func _no_meio_do_vao(velocidade: Vector3) -> Luta:
	var m := DadosMapa.new()
	m.nome = "vao"
	m.tem_chao = false
	m.limite = Vector2(30, 30)
	m.lugares = PackedVector3Array([Vector3(-8, 0, 0), Vector3(8, 0, 0), Vector3(-6, 0, 0), Vector3(6, 0, 0)])
	for x: float in [-8.5, 8.5]:
		var b := BlocoMapa.new()
		b.centro = Vector3(x, -10, 0)
		b.tamanho = Vector3(11, 10, 8)
		m.blocos.append(b)
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres")
	c.lutadores = [AjudaLuta.de_verdade("arsenal"), AjudaLuta.de_verdade("tinta")]
	c.mapa = m
	var l := Luta.new(c, 1)
	while l.partida.fase != Partida.Fase.LUTANDO:
		l.avancar(Comando.new(), Comando.new())
	var eu := l.lutadores[0]
	eu.posicao = Vector3(0, 1.5, 0)
	eu.velocidade = velocidade
	eu.chao = Mapa.VAZIO
	eu.pulos_restantes = 1
	return l
