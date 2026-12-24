extends GdUnitTestSuite
## So duas telas de carregamento: ao abrir o jogo e antes da luta (FR-013 da 009).

const PROVISORIO := "user://teste_carregando.cfg"

var _tela: Carregando
## As cenas entram ao lado da cortina, e nao no meio dos testes.
var _casa: Node


func before_test() -> void:
	Preparo.arquivo = PROVISORIO
	Preparo.anotar()
	LutaVisao.escolhidos = ["elementos", "tinta"]
	LutaVisao.mapa = Mapas.COLISEU


func after_test() -> void:
	Carregando.destino = Carregando.INICIO
	DirAccess.remove_absolute(PROVISORIO)
	Preparo.arquivo = Preparo.ARQUIVO


func test_o_jogo_abre_no_carregamento_e_dali_vai_para_a_tela_inicial() -> void:
	assert_str(ProjectSettings.get_setting("application/run/main_scene")).is_equal(Carregando.CENA)
	assert_str(Carregando.destino).is_equal(Carregando.INICIO)
	_abrir(Carregando.INICIO)
	assert_str(_tela.aviso.text).is_empty()
	var cena: Node = await _tela.chegou
	assert_str(cena.scene_file_path).is_equal(Carregando.INICIO)
	assert_float(Estoque.pronto).is_equal(1.0)
	cena.free()


func test_a_luta_chega_pronta_para_comecar() -> void:
	_abrir(Carregando.LUTA)
	# O que for apertado no carregamento nao vale para a luta.
	await get_tree().process_frame
	_apertar(&"leve")
	var cena: LutaVisao = await _tela.chegou
	assert_bool(cena.coberta).is_false()
	assert_int(cena.luta.passo).is_equal(0)
	assert_int(cena.leitor._pendente.acao).is_equal(Comando.Acao.NENHUMA)
	for l in cena.luta.lutadores:
		assert_float(l.vida).is_equal(l.vida_maxima)
		assert_float(l.especial).is_equal(0.0)
	assert_float(Engine.time_scale).is_equal(1.0)
	assert_bool(AudioServer.is_bus_mute(0)).is_false()
	cena.free()


func test_quando_demora_mais_a_tela_diz_por_que() -> void:
	DirAccess.remove_absolute(PROVISORIO)
	_abrir(Carregando.INICIO)
	await get_tree().process_frame
	assert_str(_tela.aviso.text).contains("PRIMEIRA VEZ")
	# Fechar no meio nao conta como feito.
	_casa.queue_free()
	for i in 3:
		await get_tree().process_frame
	assert_bool(Preparo.precisa()).is_true()


func test_a_tela_se_mexe_enquanto_carrega() -> void:
	_abrir(Carregando.INICIO)
	var antes := _tela.tempo
	await get_tree().process_frame
	await get_tree().process_frame
	assert_float(_tela.tempo).is_greater(antes)


func test_so_a_escolha_leva_ao_carregamento() -> void:
	for caminho: String in ["res://jogo/telas/inicio.gd", "res://jogo/visao/luta_visao.gd", "res://jogo/telas/menu_luta.gd"]:
		assert_str(FileAccess.get_file_as_string(caminho).to_lower()).not_contains("carregando")
	assert_str(FileAccess.get_file_as_string("res://jogo/telas/escolha.gd")).contains("Carregando.ir(")


func _abrir(destino: String) -> void:
	Carregando.destino = destino
	_casa = auto_free(Node.new())
	add_child(_casa)
	_tela = (load(Carregando.CENA) as PackedScene).instantiate()
	_tela.manual = true
	_casa.add_child(_tela)


func _apertar(acao: StringName) -> void:
	var e: InputEvent = InputMap.action_get_events(acao)[0].duplicate()
	e.set("pressed", true)
	Input.parse_input_event(e)
	Input.flush_buffered_events()
