extends GdUnitTestSuite
## Resultado 6 do dado: buraco negro (specs/003-apostador, FR-020 e FR-021).

const A := Comando.Acao
const E := Lutador.Estado


func test_abrindo_nao_puxa_nem_fere() -> void:
	var l := _luta(Vector3(0, 0, -3), Vector3(0, 0, -2.5))
	AjudaLuta.passar(l, _p(l).preparo - 1)
	assert_vector(l.lutadores[1].posicao).is_equal(Vector3(0, 0, -3))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_puxa_so_o_inimigo_e_fere_uma_vez_no_toque() -> void:
	var l := _luta(Vector3(0, 0, -3), Vector3.ZERO)
	l.lutadores[0].posicao = Vector3(0, 0, 3)
	assert_int(AjudaLuta.ate(l, 140, func() -> bool: return l.lutadores[1].vida < 1000.0)).is_greater(_p(l).preparo)
	assert_vector(l.lutadores[0].posicao).is_equal(Vector3(0, 0, 3))
	assert_int(l.efeitos.size()).is_equal(0)
	assert_int(l.lutadores[1].estado).is_equal(E.ARREMESSADO)
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - _p(l).dano, 0.01)
	# Joga para fora, e nao atraves do meio.
	assert_float(l.lutadores[1].velocidade.z).is_less(0.0)


func test_longe_do_alcance_nao_puxa_e_acaba_sozinho() -> void:
	var l := _luta(Vector3(0, 0, -6), Vector3.ZERO)
	AjudaLuta.passar(l, _p(l).preparo + _p(l).efeito_passos + 1)
	assert_vector(l.lutadores[1].posicao).is_equal(Vector3(0, 0, -6))
	assert_int(l.efeitos.size()).is_equal(0)


func test_andando_da_para_fugir_e_um_dash_sai_da_beirada() -> void:
	var l := _luta(Vector3(0, 0, -2), Vector3.ZERO)
	AjudaLuta.passar(l, _p(l).preparo + 60, null, AjudaLuta.pedir(A.NENHUMA, Vector2(0, -1)))
	assert_float(l.lutadores[1].vida).is_equal(1000.0)
	assert_float(l.lutadores[1].posicao.length()).is_greater(4.0)
	var m := _luta(Vector3(0, 0, -5.5), Vector3.ZERO)
	AjudaLuta.passar(m, _p(m).preparo + 2)
	m.lutadores[1].posicao = Vector3(0, 0, -1.5)
	m.avancar(AjudaLuta.pedir(), AjudaLuta.pedir(A.DASH, Vector2(0, -1)))
	AjudaLuta.passar(m, m.gerais.dash_passos)
	assert_float(m.lutadores[1].posicao.length()).is_greater(_p(m).distancia)
	assert_float(m.lutadores[1].vida).is_equal(1000.0)


func test_nao_pode_ser_aparado_mas_defender_segura() -> void:
	var aparando := _luta(Vector3(0, 0, -1.2), Vector3.ZERO)
	AjudaLuta.passar(aparando, _p(aparando).preparo - 2)
	for i in 6:
		aparando.avancar(Comando.new(), AjudaLuta.pedir(A.APARAR if i == 0 else A.NENHUMA))
		assert_bool(AjudaLuta.teve(aparando, Evento.Tipo.DEFESA_PERFEITA)).is_false()
	assert_float(aparando.lutadores[1].vida).is_equal_approx(1000.0 - _p(aparando).dano, 0.01)
	var l := _luta(Vector3(0, 0, -1.2), Vector3.ZERO)
	AjudaLuta.passar(l, _p(l).preparo - 2)
	for i in 6:
		l.avancar(Comando.new(), AjudaLuta.pedir(A.NENHUMA, Vector2.ZERO, true))
		assert_bool(AjudaLuta.teve(l, Evento.Tipo.DEFESA_PERFEITA)).is_false()
	assert_float(l.lutadores[1].vida).is_equal_approx(1000.0 - _p(l).dano * l.gerais.defesa_passa_poder, 0.01)
	assert_int(l.efeitos.size()).is_equal(0)


func test_dois_buracos_nao_somam_vale_o_mais_perto() -> void:
	var um := _luta(Vector3(0, 0, -3), Vector3.ZERO)
	var dois := _luta(Vector3(0, 0, -3), Vector3.ZERO)
	KitApostador.abrir_buraco(dois, 0, _p(dois), Vector3(0, 0, 0.8))
	for l: Luta in [um, dois]:
		AjudaLuta.passar(l, _p(l).preparo + 12)
	assert_vector(dois.lutadores[1].posicao).is_equal(um.lutadores[1].posicao)
	assert_float(um.lutadores[1].posicao.z).is_greater(-3.0)


func test_nao_puxa_quem_esta_em_dash_puxado_levantando_mergulhado_ou_em_especial() -> void:
	for estado: E in [E.DASH, E.PUXADO, E.LEVANTANDO, E.MERGULHADO, E.EM_ESPECIAL]:
		var l := _luta(Vector3(0, 0, -3), Vector3.ZERO)
		AjudaLuta.passar(l, _p(l).preparo + 1)
		var ele := l.lutadores[1]
		ele.posicao = Vector3(0, 0, -3)
		ele.mudar(estado, 60)
		ele.velocidade = Vector3.ZERO
		assert_vector(KitApostador.puxao(l, ele)).is_equal(Vector3.ZERO)
	var m := _luta(Vector3(0, 0, -3), Vector3.ZERO)
	AjudaLuta.passar(m, _p(m).preparo + 1)
	assert_float(KitApostador.puxao(m, m.lutadores[1]).z).is_greater(0.0)
	assert_vector(KitApostador.puxao(m, m.lutadores[0])).is_equal(Vector3.ZERO)


func test_quem_pula_por_cima_nao_encosta() -> void:
	var l := _luta(Vector3(0, 4, 0), Vector3.ZERO)
	for i in _p(l).preparo + 10:
		l.lutadores[1].posicao.y = 4.0
		AjudaLuta.passar(l, 1)
	assert_float(l.lutadores[1].vida).is_equal(1000.0)


func test_perto_do_muro_ninguem_sai_da_arena() -> void:
	var l := _luta(Vector3(0, 0, -9), Vector3(0, 0, -11.5))
	for i in 160:
		AjudaLuta.passar(l, 1)
		for x in l.lutadores:
			assert_float(Vector2(x.posicao.x, x.posicao.z).length()).is_less_equal(l.gerais.raio_arena - l.gerais.raio_corpo + 0.001)


func _luta(ele: Vector3, buraco: Vector3) -> Luta:
	var l := AjudaLuta.luta_com("apostador", 6.0)
	l.lutadores[0].posicao = Vector3(8, 0, 6)
	l.lutadores[1].posicao = ele
	KitApostador.abrir_buraco(l, 0, _p(l), buraco)
	return l


func _p(l: Luta) -> DadosPoder:
	return (l.lutadores[0].dados.poderes[0] as DadosDado).buraco
