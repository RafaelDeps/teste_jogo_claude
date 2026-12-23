class_name ArenaVisao
extends Node3D
## Cenario da luta: modelo do Blender com visual cartoon, sol de fim de tarde e contorno.

const CARTOON := preload("res://jogo/visao/shaders/cartoon.gdshader")
const CHAO := preload("res://jogo/visao/shaders/chao.gdshader")
const PEDRAS := ["pedra", "degrau"]
const ARTES := ["punho", "fera", "onda", "olho", "caveira", "coroa"]
## O muro tem 24 paineis; estes, sem portao, levam uma arte em vez do estouro.
const PAINEIS := 24
const PASSO_DAS_ARTES := 3
const RAIO_DO_MURO := 11.93
const PEITO := Vector3.UP * 0.6

## Quem nunca pode ser tampado pelo cenario.
var alvos: Array[Vector3] = []
var _materiais: Array[ShaderMaterial] = []

@onready var modelo: Node3D = $Modelo


func _ready() -> void:
	for malha: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		var original := malha.mesh.surface_get_material(0) as BaseMaterial3D
		var nome := original.resource_name
		var m := ShaderMaterial.new()
		m.shader = CHAO if nome == "chao" else CARTOON
		if nome != "chao":
			m.set_shader_parameter("cor", original.albedo_color)
			m.set_shader_parameter("pedras", 1.0 if nome in PEDRAS else 0.0)
			m.set_shader_parameter("brilho", 1.2 if nome == "lampada" else 0.0)
			if nome == "fundo":
				m.set_shader_parameter("buraco", 0.0)
			_materiais.append(m)
		malha.material_override = m
	_pintar_muro()


func _pintar_muro() -> void:
	var quadro := QuadMesh.new()
	quadro.size = Vector2(1.85, 1.85)
	for i in range(0, PAINEIS, PASSO_DAS_ARTES):
		var m := ShaderMaterial.new()
		m.shader = CARTOON
		m.set_shader_parameter("arte", load("res://arte/texturas/arena/%s.png" % ARTES[i / PASSO_DAS_ARTES % ARTES.size()]))
		m.set_shader_parameter("com_arte", 1.0)
		_materiais.append(m)
		var q := MeshInstance3D.new()
		q.mesh = quadro
		q.material_override = m
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var a := (i + 0.5) * TAU / PAINEIS
		var onde := Vector3(cos(a), 0, -sin(a)) * RAIO_DO_MURO + Vector3.UP * 0.97
		add_child(q)
		q.look_at_from_position(onde, onde + Vector3(cos(a), 0, -sin(a)))


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or alvos.size() < 2:
		return
	for m in _materiais:
		m.set_shader_parameter("camera_em", camera.global_position)
		m.set_shader_parameter("alvo_a", alvos[0] + PEITO)
		m.set_shader_parameter("alvo_b", alvos[1] + PEITO)
