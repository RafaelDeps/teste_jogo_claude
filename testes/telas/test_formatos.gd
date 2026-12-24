extends GdUnitTestSuite
## Escolher o formato e ate quatro lutadores, e a cena da luta com todos eles (004).


func after_test() -> void:
	LutaVisao.formato = Formatos.DUELO
	LutaVisao.escolhidos = ["elementos", "tinta"]


func test_o_formato_da_a_volta_e_todos_tem_nome_e_times() -> void:
	var f := Formatos.DUELO
	for i in Formatos.ORDEM.size():
		assert_bool(Formatos.ROTULOS.has(f)).is_true()
		assert_int(Formatos.times(f)[0]).is_equal(0)
		f = Formatos.proximo(f)
	assert_str(f).is_equal(Formatos.DUELO)


func test_a_escolha_pede_um_lutador_por_vaga() -> void:
	for f in Formatos.ORDEM:
		LutaVisao.formato = f
		LutaVisao.escolhidos = ["elementos", "tinta"]
		var tela: Escolha = auto_free((load("res://jogo/telas/escolha.tscn") as PackedScene).instantiate())
		tela.manual = true
		add_child(tela)
		var n := Formatos.times(f).size()
		for i in n:
			assert_bool(tela.pronta).is_false()
			assert_int(tela.vez).is_equal(i)
			tela.confirmar(Escolha.LUTADORES[i % 4])
		tela.confirmar_mapa(Mapas.COLISEU)
		assert_bool(tela.pronta).is_true()
		assert_int(LutaVisao.escolhidos.size()).is_equal(n)


func test_voltar_desfaz_uma_vaga_por_vez() -> void:
	LutaVisao.formato = "todos"
	var tela: Escolha = auto_free((load("res://jogo/telas/escolha.tscn") as PackedScene).instantiate())
	tela.manual = true
	add_child(tela)
	tela.confirmar("tinta")
	tela.confirmar("arsenal")
	tela.confirmar("apostador")
	tela.voltar()
	assert_int(tela.vez).is_equal(2)
	tela.voltar()
	assert_int(tela.vez).is_equal(1)


func test_o_titulo_diz_se_e_aliado_ou_inimigo() -> void:
	LutaVisao.formato = "2x2"
	var tela: Escolha = auto_free((load("res://jogo/telas/escolha.tscn") as PackedScene).instantiate())
	tela.manual = true
	add_child(tela)
	tela.confirmar("tinta")
	assert_str(tela._titulo.text).contains("PARCEIRO")
	tela.confirmar("tinta")
	assert_str(tela._titulo.text).contains("CONTRA")


func test_a_cena_tem_um_corpo_e_um_bot_para_cada_um_e_luta_ate_o_fim_do_round() -> void:
	for f in Formatos.ORDEM:
		LutaVisao.formato = f
		LutaVisao.escolhidos = ["elementos", "tinta", "arsenal", "apostador"]
		var cena: LutaVisao = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
		cena.manual = true
		add_child(cena)
		var n := Formatos.times(f).size()
		assert_int(cena.bonecos.size()).is_equal(n)
		assert_int(cena.bots.size()).is_equal(n - 1)
		for passo in 200:
			var c: Array[Comando] = [Comando.new()]
			for i in range(1, n):
				c.append(cena.bots[i - 1].decidir(cena.luta, i))
			cena.passo_todos(c)
			if passo % 10 == 0:
				cena._process(1.0 / 60.0)
		for i in range(1, n):
			if Formatos.times(f)[i] != 0:
				cena.luta.lutadores[i].vida = 0.0
		for passo in 20:
			# A pausa de impacto pode segurar o round por uns passos.
			if cena.luta.partida.fase == Partida.Fase.LUTANDO:
				cena.passo_todos(_nada(n))
		assert_int(cena.luta.partida.fase).is_equal(Partida.Fase.FIM_DE_ROUND)
		assert_int(cena.luta.partida.levou_o_round).is_equal(0)


func test_caindo_a_camera_passa_para_o_aliado_de_pe() -> void:
	LutaVisao.formato = "2x2"
	LutaVisao.escolhidos = ["elementos", "tinta", "arsenal", "apostador"]
	var cena: LutaVisao = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	cena.manual = true
	add_child(cena)
	while cena.luta.partida.fase != Partida.Fase.LUTANDO:
		cena.passo_todos(_nada(4))
	cena.luta.lutadores[0].vida = 0.0
	cena.passo_todos(_nada(4))
	cena._process(1.0 / 60.0)
	assert_int(cena._seguido).is_equal(1)


func test_iguais_ficam_com_cores_diferentes() -> void:
	LutaVisao.formato = "todos"
	LutaVisao.escolhidos = ["tinta", "tinta", "tinta", "tinta"]
	var cena: LutaVisao = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	cena.manual = true
	add_child(cena)
	for i in 4:
		for j in i:
			assert_bool(cena.painel.cores[i].is_equal_approx(cena.painel.cores[j])).is_false()


func _nada(n: int) -> Array[Comando]:
	var c: Array[Comando] = []
	for i in n:
		c.append(Comando.new())
	return c
