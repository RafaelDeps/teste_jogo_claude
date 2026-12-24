class_name LancaVisao
extends EfeitoVisao
## Lanca de osso no ar: vai reta, com um fio claro atras, e se crava em quem acerta.

const MALHAS := "res://arte/modelos/lutadores/invocadora_armas.glb"
const OSSO := Color(0.98, 0.93, 0.8)
const VENTO := Color(0.62, 0.85, 1.0)

static var _malha: Mesh

var _lanca: MeshInstance3D


static func nova() -> MeshInstance3D:
	if _malha == null:
		var cena: Node = (load(MALHAS) as PackedScene).instantiate()
		_malha = (cena.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		cena.free()
	var m := MeshInstance3D.new()
	m.mesh = _malha
	var material := Objetos.novo_material("heroi")
	material.set_shader_parameter("cor", load(CorpoOssos.COR % "invocadora"))
	material.set_shader_parameter("relevo", load(CorpoOssos.RELEVO % "invocadora"))
	material.set_shader_parameter("ganho", CorpoOssos.GANHO.get("invocadora", 1.5))
	(material.next_pass as ShaderMaterial).set_shader_parameter("espessura", CorpoOssos.CONTORNO)
	m.material_override = material
	return m


func montar() -> void:
	_lanca = nova()
	# A ponta do modelo olha para +Z; no ar ela vai na frente.
	_lanca.rotation.y = PI
	add_child(_lanca)


func nascer(e: Efeito, _cor: Color) -> void:
	position = e.posicao
	casa.baforadas.estourar(8, e.posicao, e.velocidade.normalized() * 0.6, 0.5, 6.0, OSSO, VENTO, 0.24, 0.3)


func viver(e: Efeito, onde: Vector3, _delta: float) -> void:
	position = onde
	if e.velocidade.length() > 0.1:
		look_at(onde + e.velocidade)
	for i in 2:
		casa.baforadas.soltar(onde - e.velocidade.normalized() * randf_range(0.2, 1.0), Vector3.ZERO, OSSO, VENTO, 0.10, 0.01, 0.25)


func sair(_delta: float) -> bool:
	casa.baforadas.estourar(12, position, Vector3.UP * 0.4, 1.0, 6.0, OSSO, VENTO, 0.2, 0.35, 6.0)
	return false
