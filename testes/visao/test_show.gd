extends GdUnitTestSuite
## Abertura, golpe final e poses de cena (US5).

const PAR: Array[String] = ["elementos", "arsenal"]

var _cena: LutaVisao


func before_test() -> void:
	LutaVisao.escolhidos = PAR.duplicate()
	_cena = auto_free((load("res://jogo/telas/luta.tscn") as PackedScene).instantiate())
	_cena.manual = true
	add_child(_cena)


func after_test() -> void:
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = 60


func test_abertura_dura_no_maximo_4_segundos_e_segura_a_luta() -> void:
	assert_float(Abertura.DURACAO).is_less_equal(4.0)
	_cena.abertura.comecar()
	_cena.manual = false
	var passo := _cena.luta.passo
	_cena._physics_process(0.016)
	assert_int(_cena.luta.passo).is_equal(passo)
	var t := 0.0
	while _cena.abertura.ativa and t < 5.0:
		_cena._process(0.05)
		t += 0.05
	assert_float(t).is_less_equal(4.0)
	_cena._physics_process(0.016)
	assert_int(_cena.luta.passo).is_equal(passo + 1)


func test_qualquer_botao_pula_a_abertura() -> void:
	_cena.abertura.comecar()
	assert_bool(_cena.painel.visible).is_false()
	var tecla := InputEventKey.new()
	tecla.pressed = true
	tecla.physical_keycode = KEY_SPACE
	_cena._input(tecla)
	assert_bool(_cena.abertura.ativa).is_false()
	assert_bool(_cena.painel.visible).is_true()
	assert_object(_cena.get_viewport().get_camera_3d()).is_same(_cena.camera)
	for b in _cena.bonecos:
		assert_bool(b.visible).is_true()
		assert_str(String(b.cena)).is_empty()


func test_controle_cai_na_abertura_e_o_menu_continua_respondendo() -> void:
	_cena.abertura.comecar()
	_cena.leitor.controle_perdido.emit()
	assert_bool(_cena.menu.visible).is_true()
	var tempo := _cena.abertura.tempo
	_cena._process(0.2)
	assert_float(_cena.abertura.tempo).is_equal(tempo)
	var tecla := InputEventKey.new()
	tecla.pressed = true
	tecla.physical_keycode = KEY_ENTER
	_cena._input(tecla)
	assert_bool(_cena.abertura.ativa).is_true()
	_cena.menu.escolheu.emit(&"continuar")
	_cena._process(0.2)
	assert_float(_cena.abertura.tempo).is_greater(tempo)


func test_revanche_nao_repete_a_abertura() -> void:
	_cena.manual = false
	_cena.comecar(4)
	assert_bool(_cena.abertura.ativa).is_false()


func test_cada_lutador_tem_cenas_proprias_que_acabam_no_chao() -> void:
	for cena: StringName in [&"entrada", &"provocacao", &"vitoria"]:
		var vistas := []
		for kit in Escolha.LUTADORES:
			var pose := Cenas.pose(kit, cena, 0.7)
			assert_bool(pose.has_all(Poses.DESCANSO.keys())).is_true()
			assert_bool(pose in vistas).is_false()
			vistas.append(pose)
			assert_float(Cenas.altura(kit, cena, Abertura.CADA)).is_equal(0.0)
			assert_bool(Cenas.aparece(kit, cena, Abertura.CADA)).is_true()


func test_golpe_final_deixa_lento_e_sempre_volta_ao_normal() -> void:
	_cena._reagir(Evento.new(Evento.Tipo.PARTIDA_ACABOU, 0))
	assert_float(Engine.time_scale).is_less(0.5)
	# A simulacao anda um passo por passo fisico: ele precisa ficar lento junto.
	assert_int(Engine.physics_ticks_per_second).is_equal(int(60 * Engine.time_scale))
	# O tempo do golpe final e o de verdade, nao o da camera lenta.
	for i in 40:
		_cena.golpe_final.passar(0.05 * Engine.time_scale)
	assert_float(Engine.time_scale).is_equal(1.0)
	assert_int(Engine.physics_ticks_per_second).is_equal(60)
	assert_bool(_cena.golpe_final.ativo).is_true()
	_cena._reagir(Evento.new(Evento.Tipo.PARTIDA_ACABOU, 0))
	_cena.comecar(9)
	assert_float(Engine.time_scale).is_equal(1.0)
	assert_bool(_cena.golpe_final.ativo).is_false()


func test_sair_no_meio_do_golpe_final_nao_deixa_o_jogo_lento() -> void:
	_cena._reagir(Evento.new(Evento.Tipo.PARTIDA_ACABOU, 1))
	remove_child(_cena)
	assert_float(Engine.time_scale).is_equal(1.0)
	add_child(_cena)


func test_nocaute_e_so_para_quem_zerou_a_vida() -> void:
	_cena.luta.lutadores[1].vida = 0.0
	_cena._reagir(Evento.new(Evento.Tipo.PARTIDA_ACABOU, 0))
	assert_str(_cena.letreiros.final).is_equal("K.O.!")
	_cena.comecar(5)
	_cena.luta.lutadores[1].vida = 300.0
	_cena._reagir(Evento.new(Evento.Tipo.PARTIDA_ACABOU, 0))
	assert_str(_cena.letreiros.final).is_equal("TEMPO!")


## O ultimo golpe pegou em quem ganhou, e o veneno derrubou o outro depois.
func test_quem_cai_pelo_veneno_tambem_e_nocaute() -> void:
	_cena._reagir(Evento.new(Evento.Tipo.ACERTO, 1, Vector3.ZERO, 50.0, &"pesado", 0))
	_cena.luta.lutadores[1].vida = 0.0
	_cena._reagir(Evento.new(Evento.Tipo.PARTIDA_ACABOU, 0))
	assert_str(_cena.letreiros.final).is_equal("K.O.!")
	assert_int(_cena.golpe_final._caido).is_equal(1)


## O fogo pode derrubar alguem no mesmo passo em que o especial dele sai.
func test_especial_de_quem_caiu_no_mesmo_passo_nao_quebra_a_tela() -> void:
	_cena.luta.lutadores[1].mudar(Lutador.Estado.DERROTADO)
	_cena._reagir(Evento.new(Evento.Tipo.ESPECIAL_SAIU, 1, Vector3.ZERO, 0.0, _cena.luta.lutadores[1].dados.especial.nome))
	assert_float(_cena.painel._especial_idade).is_greater(1.0)


## O golpe acertou e, antes de a tela ler, o veneno derrubou quem bateu.
@warning_ignore("unused_parameter")
func test_efeito_do_golpe_de_quem_caiu_nao_quebra_a_tela(tipo: Evento.Tipo, golpe: StringName, test_parameters := [[Evento.Tipo.ACERTO, &"quatro_elementos"], [Evento.Tipo.EFEITO_NASCEU, &"mil_cortes"], [Evento.Tipo.EFEITO_NASCEU, &"pisao"], [Evento.Tipo.ACERTO, &"pesado"]]) -> void:
	_cena.luta.lutadores[0].mudar(Lutador.Estado.DERROTADO)
	await assert_error(func() -> void: _cena.poderes.reagir(Evento.new(tipo, 0, Vector3.UP, 3.0, golpe, 1), _cena.luta)).is_success()


func test_recomecar_guarda_as_armas_que_estavam_na_mao() -> void:
	var c := Comando.new()
	c.apertar(Comando.Acao.PODER_2)
	_cena.luta.partida.fase = Partida.Fase.LUTANDO
	for i in 2:
		_cena.luta.lutadores[i].dados = load(LutaVisao.LUTADORES % "arsenal")
	_cena.passo(c, Comando.new())
	for i in 10:
		_cena._process(0.016)
	assert_int(_armas_na_tela()).is_greater(0)
	LutaVisao.escolhidos = ["elementos", "tinta"]
	_cena.comecar(2)
	assert_int(_armas_na_tela()).is_equal(0)


func _armas_na_tela() -> int:
	return _cena.poderes.get_children().filter(func(n: Node) -> bool: return n is MeshInstance3D and n.top_level and n.visible).size()
