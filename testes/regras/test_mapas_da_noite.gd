extends GdUnitTestSuite
## Parque, drive-in e porto (005, US3): o que cada um tem de proprio.

const E := Lutador.Estado
const PASSO_DA_BUSCA := 0.4


func test_os_seis_lugares_estao_na_tela() -> void:
	assert_array(Mapas.ORDEM).contains(["parque", "drive_in", "porto"])


## Fresta mais estreita que um corpo, entre duas coisas ou entre uma coisa e a borda, enfia quem entra na parede.
@warning_ignore("unused_parameter")
func test_nenhuma_fresta_prende_alguem_dentro_da_parede(nome: String, test_parameters := [["telhados_cidade"], ["telhados_japao"], ["parque"], ["drive_in"], ["porto"], ["barracao"], ["navio"], ["laje"], ["estufa"]]) -> void:
	var l := _luta(nome)
	var g := l.gerais
	var ate := l.config.mapa.limite
	var ruins := {}
	for alto: float in [0.0, 1.6]:
		for i in int(ate.x * 2.0 / PASSO_DA_BUSCA) + 1:
			for j in int(ate.y * 2.0 / PASSO_DA_BUSCA) + 1:
				var de := Vector3(i * PASSO_DA_BUSCA - ate.x, alto, j * PASSO_DA_BUSCA - ate.y)
				de.y = Mapa.chao(l, de, alto)
				if de.y == Mapa.VAZIO or l.config.mapa.perto(de).is_empty() or Mapa.empurrar(l, de, g.raio_corpo, g.altura_corpo)[1] != Vector3.ZERO:
					continue
				# Longe de tudo nao ha o que conferir.
				if Mapa.empurrar(l, de, g.raio_corpo + PASSO_DA_BUSCA, g.altura_corpo)[1] == Vector3.ZERO:
					continue
				for rumo: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
					var onde := de
					# Insiste para o mesmo lado, como quem corre contra a parede.
					for k in 6:
						onde = Mapa.empurrar(l, onde + rumo * 0.2, g.raio_corpo, g.altura_corpo)[0]
					if Mapa.empurrar(l, onde, g.raio_corpo * 0.7, g.altura_corpo)[1] != Vector3.ZERO:
						ruins[onde.snappedf(0.5)] = true
	assert_array(ruins.keys()).is_empty()


## Fundo acima do peito conta como teto. Mais baixo que a cabeca, ele empurrava quem passa para dentro do chao.
@warning_ignore("unused_parameter")
func test_teto_baixo_nao_enfia_ninguem_no_chao(nome: String, test_parameters := [["parque"], ["barracao"], ["estufa"]]) -> void:
	var l := _luta(nome)
	var eu := l.lutadores[0]
	var vistos := 0
	for b in l.config.mapa.blocos:
		if b.mexe():
			continue
		for q in 9:
			var onde := b.centro + Vector3(b.tamanho.x * (q % 3 - 1), 0, b.tamanho.z * (floori(q / 3.0) - 1)).rotated(Vector3.UP, b.giro) * 0.45
			onde.y = Mapa.chao(l, onde, onde.y - 0.5)
			if onde.y == Mapa.VAZIO or Mapa.empurrar(l, onde, l.gerais.raio_corpo, l.gerais.altura_corpo)[1] != Vector3.ZERO:
				continue
			if Mapa.teto(l, onde, l.gerais.altura_corpo) - onde.y >= l.gerais.altura_corpo:
				continue
			vistos += 1
			eu.posicao = onde
			eu.chao = onde.y
			AjudaLuta.passar(l, 1)
			assert_float(eu.posicao.y).override_failure_message("afundou em %s" % onde).is_greater_equal(onde.y - 0.05)
	assert_int(vistos).is_greater(0 if nome != "estufa" else -1)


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
func test_dois_bots_acabam_a_luta_em_cada_um(nome: String, test_parameters := [["parque"], ["drive_in"], ["porto"], ["barracao"], ["navio"], ["laje"], ["estufa"]]) -> void:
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
