extends GdUnitTestSuite
## O muro da arena leva todas as artes pintadas, sem tampar portao.

const PASTA := "res://arte/texturas/arena"
## Em arena.py os portoes ficam nos paineis em que i % 6 == 2.
const PORTAO := 2


func _artes_no_muro() -> Array[MeshInstance3D]:
	var arena: ArenaVisao = auto_free(load("res://jogo/visao/arena.tscn").instantiate())
	add_child(arena)
	var artes: Array[MeshInstance3D] = []
	for filho in arena.get_children():
		if filho is MeshInstance3D and filho.name != "Contorno":
			artes.append(filho)
	return artes


func test_toda_arte_da_pasta_aparece_no_muro() -> void:
	var usadas := {}
	for q in _artes_no_muro():
		var arte: Texture2D = (q.material_override as ShaderMaterial).get_shader_parameter("arte")
		usadas[arte.resource_path.get_file()] = true
	var na_pasta := {}
	for arquivo in DirAccess.get_files_at(PASTA):
		if arquivo.ends_with(".png"):
			na_pasta[arquivo] = true
	assert_int(na_pasta.size()).is_greater(1)
	assert_array(usadas.keys()).contains_exactly_in_any_order(na_pasta.keys())


func test_arte_nunca_tampa_portao() -> void:
	for q in _artes_no_muro():
		var angulo := fposmod(atan2(-q.position.z, q.position.x), TAU)
		var painel := int(angulo / TAU * ArenaVisao.PAINEIS)
		assert_int(painel % 6).is_not_equal(PORTAO)


func test_artes_iguais_nunca_ficam_lado_a_lado() -> void:
	var artes := _artes_no_muro()
	for i in artes.size():
		var esta: Texture2D = (artes[i].material_override as ShaderMaterial).get_shader_parameter("arte")
		var outra: Texture2D = (artes[i - 1].material_override as ShaderMaterial).get_shader_parameter("arte")
		assert_object(esta).is_not_same(outra)
