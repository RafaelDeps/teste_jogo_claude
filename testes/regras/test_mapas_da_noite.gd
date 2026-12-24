extends GdUnitTestSuite
## Parque, drive-in e porto (005, US3): o que cada um tem de proprio.

const E := Lutador.Estado


func test_os_seis_lugares_estao_na_tela() -> void:
	assert_array(Mapas.ORDEM).contains(["parque", "drive_in", "porto"])


func test_o_carrossel_leva_quem_esta_nele() -> void:
	var l := _luta("parque")
	var b := _que_mexe(l, func(x: BlocoMapa) -> bool: return x.gira != 0.0)
	var eu := l.lutadores[0]
	# Entre os cavalos e a borda.
	eu.posicao = b.centro + Vector3(0, b.tamanho.y, b.tamanho.z / 2.0 - 0.4)
	eu.chao = eu.posicao.y
	var antes := eu.posicao
	AjudaLuta.passar(l, 90)
	assert_bool(eu.no_ar()).is_false()
	assert_float(eu.posicao.distance_to(antes)).is_greater(1.0)


func test_a_carga_do_porto_derruba_quem_esta_no_caminho() -> void:
	var l := _luta("porto")
	var b := _que_mexe(l, func(x: BlocoMapa) -> bool: return x.balanca != Vector3.ZERO)
	var eu := l.lutadores[0]
	eu.posicao = Vector3(b.centro.x, 0, b.centro.z)
	eu.posicao.y = Mapa.chao(l, eu.posicao, 0.5)
	eu.chao = eu.posicao.y
	eu.posicao.x += b.tamanho.x / 2.0 + 1.0
	assert_int(AjudaLuta.ate(l, 700, func() -> bool: return eu.estado == E.ARREMESSADO)).is_greater(0)


func test_quem_cai_na_agua_do_porto_volta_para_o_cais() -> void:
	var l := _luta("porto")
	var eu := l.lutadores[0]
	var firme := eu.posicao
	AjudaLuta.passar(l, 2)
	eu.posicao = _agua(l)
	eu.velocidade = Vector3.ZERO
	eu.chao = Mapa.VAZIO
	assert_int(AjudaLuta.ate(l, 200, func() -> bool: return AjudaLuta.teve(l, Evento.Tipo.CAIU))).is_greater(0)
	AjudaLuta.passar(l, 60)
	assert_float(eu.posicao.distance_to(firme)).is_less(4.0)


func test_o_drive_in_nao_tem_onde_cair() -> void:
	var l := _luta("drive_in")
	var m := l.config.mapa
	for x in range(-int(m.limite.x), int(m.limite.x) + 1, 2):
		for z in range(-int(m.limite.y), int(m.limite.y) + 1, 2):
			assert_float(Mapa.chao(l, Vector3(x, 0, z), 10.0)).is_greater(-0.01)


## Bots de verdade: ninguem fica preso nem sai do lugar.
func test_dois_bots_acabam_a_luta_em_cada_um(nome: String, test_parameters := [["parque"], ["drive_in"], ["porto"]]) -> void:
	var l := _luta(nome, load("res://dados/geral.tres"))
	var a := Bot.new(load("res://dados/bot/medio.tres"), 3)
	var b := Bot.new(load("res://dados/bot/medio.tres"), 4)
	while l.partida.fase != Partida.Fase.FIM_DE_PARTIDA and l.passo < 40000:
		l.avancar(a.decidir(l, 0), b.decidir(l, 1))
	assert_int(l.partida.fase).is_equal(Partida.Fase.FIM_DE_PARTIDA)


func _luta(nome: String, gerais: DadosGerais = AjudaLuta.gerais()) -> Luta:
	var c := ConfigLuta.new()
	c.gerais = gerais
	c.lutadores = [load("res://dados/lutadores/tinta.tres"), load("res://dados/lutadores/ronin.tres")]
	c.mapa = Mapas.carregar(nome)
	return Luta.new(c, 1)


func _agua(l: Luta) -> Vector3:
	var m := l.config.mapa
	for x in range(-int(m.limite.x) + 1, int(m.limite.x)):
		for z in range(-int(m.limite.y) + 1, int(m.limite.y)):
			var onde := Vector3(x, 0, z)
			if Mapa.chao(l, onde, 10.0) == Mapa.VAZIO and Mapa.empurrar(l, onde, 0.6, 1.8)[1] == Vector3.ZERO:
				return onde
	return Vector3.ZERO


func _que_mexe(l: Luta, serve: Callable) -> BlocoMapa:
	for b in l.config.mapa.blocos:
		if serve.call(b):
			return b
	return null
