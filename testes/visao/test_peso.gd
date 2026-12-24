extends GdUnitTestSuite
## O que deixa o jogo leve e nao pode voltar atras sem ninguem ver (009).

const CENARIOS := ["res://jogo/visao/arena.tscn", "res://jogo/visao/mapas/telhados_cidade.tscn", "res://jogo/visao/mapas/telhados_japao.tscn",
	"res://jogo/visao/mapas/parque.tscn", "res://jogo/visao/mapas/drive_in.tscn", "res://jogo/visao/mapas/porto.tscn"]


func test_o_jogo_desenha_no_maximo_60_quadros_por_segundo() -> void:
	assert_int(ProjectSettings.get_setting("application/run/max_fps")).is_equal(60)
	assert_int(ProjectSettings.get_setting("display/window/vsync/vsync_mode")).is_equal(DisplayServer.VSYNC_ENABLED)


## Nenhuma cena usa a luz do ceu, entao calcular ela de novo a cada quadro e trabalho jogado fora.
func test_o_ceu_nao_e_recalculado_inteiro_a_cada_quadro() -> void:
	for caminho: String in CENARIOS:
		var cena: Node = auto_free((load(caminho) as PackedScene).instantiate())
		var ambientes := cena.find_children("*", "WorldEnvironment", true, false)
		assert_int(ambientes.size()).is_equal(1)
		var ambiente := (ambientes[0] as WorldEnvironment).environment
		assert_int(ambiente.sky.process_mode).override_failure_message(caminho).is_equal(Sky.PROCESS_MODE_INCREMENTAL)
		assert_int(ambiente.ambient_light_source).is_equal(Environment.AMBIENT_SOURCE_COLOR)


## Pintura solta trava o jogo ao abrir; comprimida para a placa, ela so e copiada.
func test_as_pinturas_ja_vem_prontas_para_a_placa() -> void:
	for pasta: String in ["lutadores", "mapas", "arena"]:
		var caminho := "res://arte/texturas/%s/" % pasta
		for nome in DirAccess.get_files_at(caminho):
			if not nome.ends_with(".import"):
				continue
			var c := ConfigFile.new()
			c.load(caminho + nome)
			assert_int(c.get_value("params", "compress/mode")).override_failure_message(nome).is_equal(2)
			assert_bool(c.get_value("params", "compress/high_quality")).override_failure_message(nome).is_true()
			assert_bool(c.get_value("params", "mipmaps/generate")).override_failure_message(nome).is_true()
			assert_int(c.get_value("params", "compress/normal_map")).override_failure_message(nome).is_equal(1 if "_relevo" in nome else 0)
