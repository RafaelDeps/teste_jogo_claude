extends GdUnitTestSuite
## O jeito novo dos lutadores (014): luz propria, contorno so por fora e cabeca maior que a de gente de verdade.

const TODOS := ["apostador", "tinta", "elementos", "arsenal", "invocadora", "dj", "ronin", "campea", "entregadora", "medica", "sucateiro", "capoeirista", "maldita", "maldita_fera", "motoqueira", "vocalista"]
const CENARIOS := ["res://jogo/visao/arena.tscn", "res://jogo/visao/mapas/telhados_cidade.tscn", "res://jogo/visao/mapas/telhados_japao.tscn",
	"res://jogo/visao/mapas/parque.tscn", "res://jogo/visao/mapas/drive_in.tscn", "res://jogo/visao/mapas/porto.tscn", "res://jogo/visao/mapas/barracao.tscn", "res://jogo/visao/mapas/navio.tscn", "res://jogo/visao/mapas/laje.tscn", "res://jogo/visao/mapas/estufa.tscn"]


## Pintura limpa ja vem clara: clarear de novo na arena estoura pele e pano branco.
func test_ninguem_precisa_ser_clareado_pela_arena() -> void:
	for id: String in TODOS:
		if id not in CorpoOssos.DE_ANTES:
			assert_float(CorpoOssos.GANHO.get(id, 9.0)).override_failure_message(id).is_between(0.7, 1.15)


## Pedido do usuario em 25/12: estes voltaram ao modelo de antes da 014, com a luz e o contorno que tinham.
func test_quem_voltou_ao_modelo_de_antes_volta_com_a_luz_de_antes() -> void:
	assert_array(CorpoOssos.DE_ANTES).contains_exactly_in_any_order(["apostador", "elementos", "campea", "entregadora", "medica", "sucateiro", "capoeirista", "maldita_fera"])
	for id: String in CorpoOssos.DE_ANTES:
		assert_str(CorpoOssos.desenho(id)).is_equal("heroi")
		assert_bool(id in CorpoOssos.PINTADOS_A_MAO).is_false()
		assert_float(CorpoOssos.GANHO[id]).override_failure_message(id).is_greater_equal(1.5)
		assert_float(CorpoOssos.contorno(id)).is_equal(CorpoOssos.CONTORNO_DE_ANTES)
	assert_float(CorpoOssos.contorno("tinta")).is_equal(CorpoOssos.CONTORNO)


## O traco de tela risca cada dobra; ele tem que pular quem usa a luz dos lutadores.
func test_o_traco_dos_cenarios_pula_os_lutadores() -> void:
	for caminho: String in CENARIOS:
		assert_str(FileAccess.get_file_as_string(caminho)).override_failure_message(caminho).contains("shaders/traco.gdshader").not_contains("shaders/contorno.gdshader")
	assert_str(FileAccess.get_file_as_string("res://jogo/visao/shaders/pintado.gdshader")).contains("ROUGHNESS")
	assert_str(FileAccess.get_file_as_string("res://jogo/visao/shaders/traco.gdshader")).contains("normal_roughness")


## A pintura feita a mao ja tem luz dentro dela (021): luz dura por cima apagaria costura e traco.
func test_quem_tem_pintura_a_mao_usa_luz_macia_e_textura_grande() -> void:
	assert_array(CorpoOssos.PINTADOS_A_MAO).contains_exactly_in_any_order(["tinta", "arsenal", "maldita", "invocadora", "dj", "ronin"])
	assert_str(FileAccess.get_file_as_string("res://jogo/visao/shaders/pintura.gdshader")).contains("ROUGHNESS")
	for id: String in TODOS:
		var a_mao := id in CorpoOssos.PINTADOS_A_MAO
		assert_str(CorpoOssos.desenho(id)).is_equal("pintura" if a_mao else ("heroi" if id in CorpoOssos.DE_ANTES else "pintado"))
		if a_mao:
			assert_int((load(CorpoOssos.COR % id) as Texture2D).get_width()).override_failure_message(id).is_equal(4096)


## A casca preta fica atras do corpo: so aparece em volta dele.
func test_o_contorno_e_fino_e_fica_por_fora() -> void:
	assert_float(CorpoOssos.CONTORNO).is_less_equal(0.006)
	assert_float(CorpoOssos.RECUO_DO_CONTORNO).is_greater_equal(0.1)


## Heroi de desenho tem entre cinco e sete cabecas de altura; gente de verdade tem sete e meia ou mais.
func test_a_cabeca_e_de_heroi_de_desenho(id: String, test_parameters := [["tinta"], ["arsenal"], ["dj"], ["maldita"], ["motoqueira"], ["vocalista"]]) -> void:
	var cena: Node3D = auto_free((load("res://arte/modelos/lutadores/%s.glb" % id) as PackedScene).instantiate())
	var malha: MeshInstance3D = cena.find_children("*", "MeshInstance3D", true, false)[0]
	var esqueleto: Skeleton3D = cena.find_children("*", "Skeleton3D", true, false)[0]
	var cabeca := esqueleto.find_bone("cabeca")
	var arrays := malha.mesh.surface_get_arrays(0)
	var pontos: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var ossos: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var pesos: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var por := ossos.size() / pontos.size()
	var baixo := INF
	var alto := -INF
	var chao := INF
	for i in range(0, pontos.size(), 3):
		chao = minf(chao, pontos[i].y)
		if absf(pontos[i].x) > 0.07:
			continue
		for k in por:
			if ossos[i * por + k] == cabeca and pesos[i * por + k] > 0.95:
				baixo = minf(baixo, pontos[i].y)
				alto = maxf(alto, pontos[i].y)
	assert_float((alto - chao) / (alto - baixo)).override_failure_message("%s tem %.1f cabecas" % [id, (alto - chao) / (alto - baixo)]).is_between(4.0, 7.2)
