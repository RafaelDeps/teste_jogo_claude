extends GdUnitTestSuite
## O que deixa o jogo leve e nao pode voltar atras sem ninguem ver (009).

const CENARIOS := ["res://jogo/visao/arena.tscn", "res://jogo/visao/mapas/telhados_cidade.tscn", "res://jogo/visao/mapas/telhados_japao.tscn",
	"res://jogo/visao/mapas/parque.tscn", "res://jogo/visao/mapas/drive_in.tscn", "res://jogo/visao/mapas/porto.tscn", "res://jogo/visao/mapas/barracao.tscn", "res://jogo/visao/mapas/navio.tscn", "res://jogo/visao/mapas/laje.tscn", "res://jogo/visao/mapas/estufa.tscn"]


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


## Limites de specs/009-otimizacao/data-model.md. Quem passar deles pesa em toda sombra e em todo contorno.
func test_nenhum_lutador_passa_do_limite_de_triangulos(nome: String, test_parameters := [["apostador"], ["tinta"], ["elementos"], ["arsenal"], ["invocadora"], ["dj"], ["ronin"], ["campea"], ["entregadora"], ["medica"], ["sucateiro"], ["capoeirista"], ["maldita"], ["maldita_fera"], ["motoqueira"], ["vocalista"]]) -> void:
	var caminho := "res://arte/modelos/lutadores/%s" % nome
	var armas := _triangulos(caminho + "_armas.glb") if ResourceLoader.exists(caminho + "_armas.glb") else 0
	assert_int(_triangulos(caminho + ".glb") + armas).is_between(20000, 32000)
	# A moto da Motoqueira e um veiculo inteiro; o corpo dela paga a diferenca (016).
	assert_int(armas).is_less_equal(7000 if nome == "motoqueira" else 4000)


func test_feras_efeitos_e_mapas_cabem_no_limite(nome: String, limite: int, test_parameters := [["efeitos/feras", 40000], ["efeitos/efeitos", 14000], ["mapas/parque", 25000], ["mapas/drive_in", 25000], ["mapas/porto", 25000], ["mapas/barracao", 25000], ["mapas/navio", 25000], ["mapas/laje", 25000], ["mapas/estufa", 25000], ["mapas/telhados_japao", 25000], ["mapas/telhados_cidade", 17000]]) -> void:
	assert_int(_triangulos("res://arte/modelos/%s.glb" % nome)).is_between(5000, limite)


## Ponto perdido fora do modelo estraga a caixa que a camera e a sombra usam, e a origem das armas.
func test_nenhuma_arma_tem_ponto_perdido() -> void:
	for nome: String in ["arsenal", "campea", "capoeirista", "dj", "entregadora", "invocadora", "medica", "motoqueira", "ronin", "sucateiro", "vocalista"]:
		for malha: MeshInstance3D in _malhas("res://arte/modelos/lutadores/%s_armas.glb" % nome):
			assert_float(malha.mesh.get_aabb().size.length()).override_failure_message("%s %s" % [nome, malha.name]).is_less(3.2 if nome == "motoqueira" else 2.5)


func _malhas(caminho: String) -> Array[Node]:
	return (auto_free((load(caminho) as PackedScene).instantiate()) as Node).find_children("*", "MeshInstance3D", true, false)


func _triangulos(caminho: String) -> int:
	var n := 0
	for malha: MeshInstance3D in _malhas(caminho):
		for i in malha.mesh.get_surface_count():
			n += (malha.mesh.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return n
