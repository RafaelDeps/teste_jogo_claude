extends GdUnitTestSuite
## Os mapas que o jogador pode escolher, e o passo de escolher um (005).

const COLISEU := 415.0


func after_test() -> void:
	LutaVisao.mapa = Mapas.COLISEU
	LutaVisao.formato = Formatos.DUELO


func test_todo_mapa_tem_dados_certos_e_e_grande() -> void:
	for nome in Mapas.ORDEM:
		if nome == Mapas.COLISEU:
			continue
		var m := Mapas.carregar(nome)
		assert_array(m.validar()).override_failure_message("%s: %s" % [nome, m.validar()]).is_empty()
		assert_float(4.0 * m.limite.x * m.limite.y).is_greater_equal(COLISEU * 2.5)
		assert_bool(ResourceLoader.exists(m.cena)).is_true()
		assert_bool(ResourceLoader.exists(Mapas.foto(nome))).is_true()


func test_ninguem_comeca_no_ar_na_beirada_nem_dentro_de_uma_parede() -> void:
	for nome in Mapas.ORDEM:
		if nome == Mapas.COLISEU:
			continue
		var luta := _luta(nome)
		for lugar in luta.config.mapa.lugares:
			assert_float(Mapa.chao(luta, lugar, lugar.y, 0.0)).override_failure_message("%s %s" % [nome, lugar]).is_equal_approx(lugar.y, 0.02)
			assert_bool(Mapa.firme(luta, lugar)).override_failure_message("%s %s" % [nome, lugar]).is_true()
			assert_vector(Mapa.empurrar(luta, lugar, luta.gerais.raio_corpo, luta.gerais.altura_corpo)[1]).is_equal(Vector3.ZERO)


func test_o_duelo_comeca_com_os_dois_frente_a_frente_e_perto() -> void:
	for nome in Mapas.ORDEM:
		var luta := _luta(nome)
		assert_float(luta.lutadores[0].posicao.distance_to(luta.lutadores[1].posicao)).is_between(5.0, 12.0)


func test_depois_dos_lutadores_vem_o_mapa() -> void:
	LutaVisao.escolhidos = ["elementos", "tinta"]
	var tela := _tela()
	tela.confirmar("tinta")
	tela.confirmar("arsenal")
	assert_bool(tela.no_mapa).is_true()
	assert_bool(tela.pronta).is_false()
	tela.confirmar_mapa(Mapas.ORDEM[-1])
	assert_bool(tela.pronta).is_true()
	assert_str(LutaVisao.mapa).is_equal(Mapas.ORDEM[-1])


## Cada mapa novo entra na fileira: nenhum cartao pode sair da tela.
func test_todos_os_cartoes_de_mapa_cabem_na_tela() -> void:
	var tela := _tela()
	tela.confirmar("tinta")
	tela.confirmar("arsenal")
	await await_idle_frame()
	await await_idle_frame()
	var largo := tela.get_viewport().get_visible_rect().size
	for nome: String in tela._botoes_de_mapa:
		var r := (tela._botoes_de_mapa[nome] as Button).get_global_rect()
		assert_float(r.position.x).override_failure_message(nome).is_greater_equal(0.0)
		assert_float(r.end.x).override_failure_message(nome).is_less_equal(largo.x)
		assert_float(r.end.y).override_failure_message(nome).is_less_equal(largo.y)


func test_voltar_do_mapa_devolve_o_ultimo_lutador() -> void:
	var tela := _tela()
	tela.confirmar("tinta")
	tela.confirmar("arsenal")
	tela.voltar()
	assert_bool(tela.no_mapa).is_false()
	assert_int(tela.vez).is_equal(1)


func test_mapa_surpresa_e_um_mapa_de_verdade() -> void:
	var tela := _tela()
	tela.confirmar("tinta")
	tela.confirmar("arsenal")
	tela.confirmar_mapa(Mapas.SURPRESA)
	assert_bool(LutaVisao.mapa in Mapas.ORDEM).is_true()


func test_a_luta_abre_no_mapa_escolhido_e_a_revanche_fica_nele() -> void:
	LutaVisao.mapa = Mapas.ORDEM[-1]
	LutaVisao.escolhidos = ["elementos", "tinta"]
	var cena: LutaVisao = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	cena.manual = true
	add_child(cena)
	for vez in 2:
		assert_object(cena.luta.config.mapa).is_same(Mapas.carregar(Mapas.ORDEM[-1]))
		assert_bool(cena.arena is MapaVisao).is_true()
		assert_int(cena.find_children("*", "WorldEnvironment", true, false).filter(func(n: Node) -> bool: return not n.is_queued_for_deletion()).size()).is_equal(1)
		cena.comecar(vez)
	LutaVisao.mapa = Mapas.COLISEU
	cena.comecar(4)
	assert_bool(cena.arena is ArenaVisao).is_true()


func _tela() -> Escolha:
	var tela: Escolha = auto_free((load("res://jogo/telas/escolha.tscn") as PackedScene).instantiate())
	tela.manual = true
	add_child(tela)
	return tela


func _luta(nome: String) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres")
	c.lutadores = [load(LutaVisao.LUTADORES % "tinta"), load(LutaVisao.LUTADORES % "arsenal")]
	c.mapa = Mapas.carregar(nome)
	return Luta.new(c, 1)
