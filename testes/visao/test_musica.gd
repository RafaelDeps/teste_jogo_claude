extends GdUnitTestSuite
## Trilha em duas camadas: a de aperto entra com alguem por um fio (US5, cenario 3).

var _musica: Musica


func before_test() -> void:
	Musica.escolhida = "nenhuma"
	_musica = auto_free(Musica.new())
	add_child(_musica)


func after_test() -> void:
	Musica.escolhida = "nenhuma"


func test_sem_escolha_fica_em_silencio() -> void:
	_musica.tocar()
	assert_bool(_musica.playing).is_false()


func test_toda_opcao_tem_duas_camadas_do_mesmo_tamanho_em_volta() -> void:
	for nome in Musica.OPCOES:
		if nome == "nenhuma":
			continue
		var camadas := Musica.camadas(nome)
		assert_int(camadas.size()).is_equal(2)
		assert_float(camadas[0].get_length()).is_equal_approx(camadas[1].get_length(), 0.001)
		assert_float(camadas[0].get_length()).is_greater(10.0)
		for c in camadas:
			assert_int(c.loop_mode).is_equal(AudioStreamWAV.LOOP_FORWARD)
			assert_int(c.loop_end).is_equal(roundi(c.get_length() * c.mix_rate))


func test_aperto_sobe_e_desce_aos_poucos() -> void:
	Musica.escolhida = "soda"
	_musica.tocar()
	assert_bool(_musica.playing).is_true()
	assert_float(_musica.aperto).is_equal(0.0)
	_musica.seguir(1.0, 0.1)
	assert_float(_musica.aperto).is_between(0.01, 0.99)
	for i in 30:
		_musica.seguir(1.0, 0.1)
	assert_float(_musica.aperto).is_equal(1.0)
	for i in 30:
		_musica.seguir(0.0, 0.1)
	assert_float(_musica.aperto).is_equal(0.0)


func test_trocar_passa_por_todas_e_volta() -> void:
	var vistas := []
	for i in Musica.OPCOES.size():
		vistas.append(Musica.escolhida)
		Musica.proxima()
	assert_array(vistas).contains_exactly_in_any_order(Musica.OPCOES)
	assert_str(Musica.escolhida).is_equal("nenhuma")
