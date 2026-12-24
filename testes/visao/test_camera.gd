extends GdUnitTestSuite

const DT := 1.0 / 60.0
const ASPECTO := 16.0 / 9.0


func test_fica_atras_do_jogador_olhando_para_o_inimigo() -> void:
	var c := _assentada(Vector3(0, 0, 3), Vector3(0, 0, -3))
	assert_float(c.posicao.z).is_greater(5.0)
	assert_float(c.posicao.y).is_greater(1.5)


func test_os_dois_aparecem_em_qualquer_lugar_da_arena() -> void:
	var fora: Array[String] = []
	var lugares: Array[Vector3] = [Vector3(0, 0, 0), Vector3(11.5, 0, 0), Vector3(-11.5, 0, 0), Vector3(0, 0, 11.5), Vector3(5, 0, -6), Vector3(4, 2, 4), Vector3(-3, 8, 2)]
	for jogador in lugares:
		for inimigo in lugares:
			var plano := Vector2(jogador.x - inimigo.x, jogador.z - inimigo.z).length()
			if plano < 1.0:
				continue
			var c := _assentada(jogador, inimigo)
			for corpo: Vector3 in [jogador, inimigo]:
				if not _na_tela(c, corpo + Vector3.UP * 0.9):
					fora.append("%s olhando %s: %s fora" % [jogador, inimigo, corpo])
	assert_array(fora).is_empty()


func test_colados_no_muro_os_dois_aparecem() -> void:
	for giro in 8:
		var fora := Vector3.FORWARD.rotated(Vector3.UP, giro * TAU / 8)
		var jogador := fora * 11.5
		var inimigo := fora * 10.4
		var c := _assentada(jogador, inimigo)
		assert_bool(_na_tela(c, jogador + Vector3.UP * 0.9)).is_true()
		assert_bool(_na_tela(c, inimigo + Vector3.UP * 0.9)).is_true()


func test_de_perto_o_jogador_nao_tampa_o_inimigo() -> void:
	for distancia: float in [1.2, 1.7, 2.5, 4.0]:
		var c := _assentada(Vector3(0, 0, distancia / 2), Vector3(0, 0, -distancia / 2))
		var a := _na_lente(c, Vector3(0, 0.9, distancia / 2))
		var b := _na_lente(c, Vector3(0, 0.9, -distancia / 2))
		# Largura aparente de meio corpo do jogador, na mesma medida.
		var meio_corpo := 0.27 / c.posicao.distance_to(Vector3(0, 0.9, distancia / 2))
		assert_float(absf(a.x - b.x)).is_greater(meio_corpo * 1.4)


func test_frente_dos_controles_continua_apontando_para_o_inimigo() -> void:
	var c := _assentada(Vector3(0, 0, 0.8), Vector3(0, 0, -0.8))
	assert_vector(Leitor.para_arena(Vector2(0, -1), c.giro)).is_equal_approx(Vector2(0, -1), Vector2.ONE * 0.01)


func test_inimigo_no_alto_nao_some_atras_do_painel() -> void:
	var c := _assentada(Vector3(0, 0, 1), Vector3(0, 7.5, -0.5))
	var topo := tan(deg_to_rad(CameraContas.CAMPO) / 2.0)
	assert_float(_na_lente(c, Vector3(0, 7.5 + 1.75, -0.5)).y / topo).is_less(0.8)


func test_camera_nunca_entra_no_muro_nem_na_arquibancada() -> void:
	for i in 72:
		var jogador := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 72) * 11.5
		var c := _assentada(jogador, Vector3.ZERO)
		var r := Vector2(c.posicao.x, c.posicao.z).length()
		if r > 11.7:
			assert_float(c.posicao.y).is_greater(CameraContas.altura_do_cenario(r) + 0.3)


func test_inimigo_passando_por_cima_gira_no_maximo_270_graus_por_segundo() -> void:
	var c := _assentada(Vector3(0, 0, 1), Vector3(0, 0, -1))
	var maior := 0.0
	for i in 60:
		var antes := c.giro
		c.atualizar(Vector3(0, 0, 1), Vector3(0, 2.2, -1.0 + i * 0.1), DT, ASPECTO)
		maior = maxf(maior, absf(angle_difference(antes, c.giro)) / DT)
	assert_float(rad_to_deg(maior)).is_between(100.0, 270.5)


func test_inimigo_exatamente_em_cima_nao_quebra() -> void:
	var c := _assentada(Vector3(0, 0, 1), Vector3(0, 0, -1))
	c.atualizar(Vector3(0, 0, 1), Vector3(0, 3, 1), DT, ASPECTO)
	assert_bool(c.posicao.is_finite() and c.alvo.is_finite()).is_true()


func _assentada(jogador: Vector3, inimigo: Vector3) -> CameraContas:
	var c := CameraContas.new()
	c.encaixar(jogador, inimigo, ASPECTO)
	for i in 180:
		c.atualizar(jogador, inimigo, DT, ASPECTO)
	return c


func _na_lente(c: CameraContas, ponto: Vector3) -> Vector2:
	var p := Transform3D.IDENTITY.translated(c.posicao).looking_at(c.alvo).affine_inverse() * ponto
	return Vector2(p.x / -p.z, p.y / -p.z)


func _na_tela(c: CameraContas, ponto: Vector3) -> bool:
	var t := Transform3D.IDENTITY.translated(c.posicao).looking_at(c.alvo)
	var p := t.affine_inverse() * ponto
	if p.z >= -0.1:
		return false
	var meia := tan(deg_to_rad(CameraContas.CAMPO) / 2.0)
	return absf(p.y / p.z) <= meia * 0.97 and absf(p.x / p.z) <= meia * ASPECTO * 0.97



func test_quem_sobe_na_corrente_nao_sai_por_cima_da_tela() -> void:
	var corrente: DadosCorrente = (load("res://dados/lutadores/apostador.tres") as DadosLutador).corrente
	var pior := {}
	for distancia: float in [3.0, 8.0, 16.0]:
		var inimigo := Vector3(0, 0, -distancia / 2.0)
		var eu := Vector3(0, 0, distancia / 2.0)
		var c := _assentada(eu, inimigo)
		var subida := 11.5
		var topo := tan(deg_to_rad(CameraContas.CAMPO) / 2.0)
		pior[distancia] = 0.0
		for passo in 90:
			if passo == 20:
				subida = 11.5
			elif passo >= 40 and passo < 40 + corrente.passos_cima:
				subida = corrente.velocidade_cima
			elif passo == 40 + corrente.passos_cima:
				subida = corrente.saida_cima
			else:
				subida -= 32.0 * DT
			eu.y = clampf(eu.y + subida * DT, 0.0, 8.0)
			c.atualizar(eu, inimigo, DT, ASPECTO)
			pior[distancia] = maxf(pior[distancia], _na_lente(c, eu + Vector3.UP * 1.8).y / topo)
	for distancia: float in pior:
		assert_float(pior[distancia]).override_failure_message("cabeca em %s da tela" % pior).is_less(0.95)


func test_camera_abre_sem_tranco_quando_alguem_sobe() -> void:
	var eu := Vector3(0, 0, 1)
	var c := _assentada(eu, Vector3(0, 0, -1))
	var antes := c._afastamento
	var ritmo := 0.0
	var tranco := 0.0
	for i in 80:
		c.atualizar(eu, Vector3(0, minf(8.0, i * 0.1), -1), DT, ASPECTO)
		var agora := c._afastamento - antes
		tranco = maxf(tranco, absf(agora - ritmo))
		ritmo = agora
		antes = c._afastamento
	assert_float(antes).is_greater(CameraContas.AFASTAMENTO + 2.0)
	# De um quadro para o outro a velocidade dela muda no maximo 2,4 m/s.
	assert_float(tranco * 60.0).is_less(2.4)


func test_solta_a_camera_nao_segue_o_inimigo() -> void:
	var c := _assentada(Vector3(0, 0, 3), Vector3(0, 0, -3))
	var antes := c.giro
	for i in 60:
		c.atualizar_solta(Vector3(0, 0, 3), DT, ASPECTO)
	assert_float(c.giro).is_equal_approx(antes, 0.001)


func test_solta_o_mouse_gira_e_inclina_com_limite() -> void:
	var c := _assentada(Vector3(0, 0, 3), Vector3(0, 0, -3))
	c.atualizar_solta(Vector3(0, 0, 3), DT, ASPECTO)
	var antes := c.giro
	c.girar(Vector2(0.5, 0.0))
	assert_float(angle_difference(antes, c.giro)).is_equal_approx(-0.5, 0.001)
	for sinal: float in [-1.0, 1.0]:
		c.girar(Vector2(0, sinal * 9.0))
		for i in 60:
			c.atualizar_solta(Vector3(0, 0, 3), DT, ASPECTO)
		assert_float(c.posicao.y).is_greater(0.2)
		assert_float(absf(c.frente().y)).is_less(0.95)


func test_soltar_e_travar_nao_dao_pulo_na_camera() -> void:
	var eu := Vector3(0, 0, 3)
	var ele := Vector3(4, 0, -3)
	var c := _assentada(eu, ele)
	var maior := 0.0
	for i in 120:
		var antes := c.posicao
		if i >= 60:
			c.atualizar(eu, ele, DT, ASPECTO)
		else:
			if i == 30:
				c.girar(Vector2(0.4, 0.1))
				continue
			c.atualizar_solta(eu, DT, ASPECTO)
		if i != 31:
			maior = maxf(maior, c.posicao.distance_to(antes))
	assert_float(maior).is_less(0.45)


func test_solta_perto_do_muro_ela_chega_mais_perto_em_vez_de_sair() -> void:
	for i in 24:
		var eu := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 24) * 11.3
		var c := _assentada(eu, Vector3.ZERO)
		for q in 60:
			c.atualizar_solta(eu, DT, ASPECTO)
		assert_float(Vector2(c.posicao.x, c.posicao.z).length()).is_less(11.8)


func test_o_olhar_solto_passa_pelo_centro_da_tela() -> void:
	var eu := Vector3(0, 0, 3)
	var c := _assentada(eu, Vector3(0, 0, -3))
	for i in 60:
		c.atualizar_solta(eu, DT, ASPECTO)
	var ponto := c.mirado(eu, [])
	assert_float(_na_lente(c, ponto).length()).is_less(0.01)
	# Com alguem debaixo da mira, o golpe converge nele.
	var ele := c.posicao + c.frente() * 9.0 - Vector3.UP
	assert_float(c.mirado(eu, [ele] as Array[Vector3]).distance_to(ele + Vector3.UP)).is_less(1.0)


func test_num_mapa_a_camera_nao_conhece_o_muro_do_coliseu() -> void:
	var c := CameraContas.new()
	c.tapa = func(_p: Vector3) -> bool: return false
	c.encaixar(Vector3(0, 0, 17), Vector3(0, 0, 11), ASPECTO)
	for i in 120:
		c.atualizar(Vector3(0, 0, 17), Vector3(0, 0, 11), DT, ASPECTO)
	assert_float(c.posicao.y).is_less(3.6)
	assert_float(c.posicao.z).is_greater(20.0)


func test_no_alto_de_um_telhado_a_camera_fica_acima_do_jogador() -> void:
	var altura := Vector3.UP * 6.0
	var baixo := _no_telhado(Vector3.ZERO)
	var alto := _no_telhado(altura)
	assert_vector(alto.posicao - altura).is_equal_approx(baixo.posicao, Vector3.ONE * 0.02)


func test_parede_atras_do_jogador_traz_a_camera_para_perto() -> void:
	for solta: bool in [true, false]:
		var c := CameraContas.new()
		c.tapa = func(p: Vector3) -> bool: return p.z > 2.0
		c.encaixar(Vector3.ZERO, Vector3(0, 0, -5), ASPECTO)
		for i in 60:
			if solta:
				c.atualizar_solta(Vector3.ZERO, DT, ASPECTO)
			else:
				c.atualizar(Vector3.ZERO, Vector3(0, 0, -5), DT, ASPECTO)
		assert_float(c.posicao.z).is_less_equal(2.0)
		assert_bool(_na_tela(c, Vector3(0, 1, -5))).is_true()


func _no_telhado(altura: Vector3) -> CameraContas:
	var c := CameraContas.new()
	c.tapa = func(_p: Vector3) -> bool: return false
	c.piso = altura.y
	c.encaixar(altura, altura + Vector3(0, 0, -5), ASPECTO)
	for i in 180:
		c.atualizar(altura, altura + Vector3(0, 0, -5), DT, ASPECTO)
	return c
