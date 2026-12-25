class_name Objetos
extends RefCounted
## Malhas dos poderes e o material de desenho que os lutadores tambem usam.

static var _malhas := {}
static var _comum: ShaderMaterial
static var _pecas := {}


static func malha(nome: String) -> Mesh:
	if _malhas.is_empty():
		for arquivo: String in ["efeitos", "combos", "plateia"]:
			var cena: Node = (load("res://arte/modelos/efeitos/%s.glb" % arquivo) as PackedScene).instantiate()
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


## Peca solta de um lutador, com a textura dele ou com uma so sua. Nome vazio pega a primeira do arquivo.
static func peca(kit: String, nome := "", pintura := kit) -> MeshInstance3D:
	var chave := kit + "/" + nome
	if not _pecas.has(chave):
		var cena: Node = (load("res://arte/modelos/lutadores/%s_armas.glb" % kit) as PackedScene).instantiate()
		for no: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
			if nome in ["", String(no.name)] and not _pecas.has(chave):
				_pecas[chave] = no.mesh
		cena.free()
	var m := MeshInstance3D.new()
	m.mesh = _pecas[chave]
	var tinta := novo_material(CorpoOssos.desenho(kit))
	tinta.set_shader_parameter("cor", load(CorpoOssos.COR % pintura))
	if pintura == kit:
		tinta.set_shader_parameter("relevo", load(CorpoOssos.RELEVO % kit))
	tinta.set_shader_parameter("ganho", CorpoOssos.GANHO.get(kit, 1.0))
	(tinta.next_pass as ShaderMaterial).set_shader_parameter("espessura", CorpoOssos.contorno(kit))
	m.material_override = tinta
	return m


static func material() -> ShaderMaterial:
	if _comum == null:
		_comum = novo_material()
	return _comum
