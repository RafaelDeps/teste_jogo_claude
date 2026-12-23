extends GdUnitTestSuite
## Tudo que e lancado vai para onde o inimigo esta quando sai, de qualquer lado e altura (003, T073).

const A := Comando.Acao
const LANCADOS := { "elementos": [&"fogo", &"agua"], "tinta": [&"rajada"], "arsenal": [&"escopeta"], "apostador": [&"cartas", &"corte"] }
## Dos lados, atras, em cima e na diagonal.
const RUMOS := [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0.6, 0.6, 0.5), Vector3(-0.7, 0.5, -0.4), Vector3(0.1, 1, 0)]


func test_acerta_quem_mudou_de_lugar_durante_o_preparo() -> void:
	for kit: String in LANCADOS:
		for nome: StringName in LANCADOS[kit]:
			for rumo: Vector3 in RUMOS:
				var l := AjudaLuta.luta_com(kit, 5.0)
				var p := _p(l, nome)
				var onde := l.lutadores[0].posicao + rumo.normalized() * p.distancia * 0.6
				l.avancar(AjudaLuta.pedir(_acao(l, nome)), AjudaLuta.pedir())
				_segurar(l, onde, 45)
				assert_float(l.lutadores[1].vida).override_failure_message("%s errou quem estava em %s" % [nome, rumo]).is_less(1000.0)


func test_tambem_mira_de_cima_para_baixo() -> void:
	for kit: String in LANCADOS:
		for nome: StringName in LANCADOS[kit]:
			var l := AjudaLuta.luta_com(kit, 2.5)
			l.lutadores[0].posicao.y = 2.2
			l.avancar(AjudaLuta.pedir(_acao(l, nome)), AjudaLuta.pedir())
			AjudaLuta.passar(l, 45)
			assert_float(l.lutadores[1].vida).override_failure_message("%s errou quem estava embaixo" % nome).is_less(1000.0)


func test_corte_nao_persegue_quem_pula_depois_que_ele_saiu() -> void:
	var l := AjudaLuta.luta_com("apostador", 9.0)
	var eu := l.lutadores[0]
	l.avancar(AjudaLuta.pedir(_acao(l, &"corte")), AjudaLuta.pedir())
	AjudaLuta.ate(l, 30, func() -> bool: return not l.efeitos.is_empty())
	var rumo := l.efeitos[0].velocidade
	l.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.PULO))
	assert_vector(l.efeitos[0].velocidade).is_equal(rumo)
	AjudaLuta.passar(l, 40)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_int(eu.indice).is_equal(0)


func test_agua_trava_a_mira_antes_de_sair_e_um_dash_escapa() -> void:
	var l := AjudaLuta.luta_com("elementos", 7.0)
	var p := _p(l, &"agua")
	l.avancar(AjudaLuta.pedir(_acao(l, &"agua")), AjudaLuta.pedir())
	AjudaLuta.passar(l, p.preparo - KitElementos.TRAVA_DA_AGUA)
	AjudaLuta.passar(l, 30, null, AjudaLuta.pedir(A.DASH, Vector2(1, 0)))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_ninguem_acerta_alem_do_alcance_nem_na_diagonal() -> void:
	for kit: String in LANCADOS:
		for nome: StringName in LANCADOS[kit]:
			var l := AjudaLuta.luta_com(kit, 5.0)
			l.gerais.raio_arena = 40.0
			l.gerais.altura_maxima = 40.0
			var p := _p(l, nome)
			var onde := l.lutadores[0].posicao + Vector3(0.6, 0.6, 0.5).normalized() * (p.distancia + p.alcance + p.raio + 2.5)
			l.avancar(AjudaLuta.pedir(_acao(l, nome)), AjudaLuta.pedir())
			_segurar(l, onde, 60)
			assert_float(l.lutadores[1].vida).override_failure_message("%s passou do alcance" % nome).is_equal(1000.0)


## O inimigo fica parado naquele ponto, mesmo no ar.
func _segurar(l: Luta, onde: Vector3, passos: int) -> void:
	for i in passos:
		l.lutadores[1].posicao = onde
		l.lutadores[1].velocidade = Vector3.ZERO
		AjudaLuta.passar(l, 1)


func _p(l: Luta, nome: StringName) -> DadosPoder:
	return l.lutadores[0].dados.poderes.filter(func(x: DadosPoder) -> bool: return x.nome == nome)[0]


func _acao(l: Luta, nome: StringName) -> Comando.Acao:
	return (A.PODER_1 + l.lutadores[0].dados.poderes.find(_p(l, nome))) as Comando.Acao
