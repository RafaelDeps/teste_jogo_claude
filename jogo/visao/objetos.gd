class_name Objetos
extends RefCounted
## Malhas dos poderes e o material de desenho que os lutadores tambem usam.

static var _malhas := {}
static var _comum: ShaderMaterial


static func malha(nome: String) -> Mesh:
	if _malhas.is_empty():
		var cena: Node = (load("res://arte/modelos/efeitos/efeitos.glb") as PackedScene).instantiate()
		for no in cena.get_children():
			if no is MeshInstance3D:
				_malhas[String(no.name)] = (no as MeshInstance3D).mesh
		cena.free()
	return _malhas[nome]


static func novo_material(desenho := "lutador") -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://jogo/visao/shaders/%s.gdshader" % desenho)
	var casca := ShaderMaterial.new()
	casca.shader = load("res://jogo/visao/shaders/casca.gdshader")
	m.next_pass = casca
	return m


static func material() -> ShaderMaterial:
	if _comum == null:
		_comum = novo_material()
	return _comum
