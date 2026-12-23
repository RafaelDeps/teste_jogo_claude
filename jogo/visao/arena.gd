class_name ArenaVisao
extends Node3D
## Cenario da luta: modelo do Blender com visual cartoon, sol de fim de tarde e contorno.

const CARTOON := preload("res://jogo/visao/shaders/cartoon.gdshader")
const CHAO := preload("res://jogo/visao/shaders/chao.gdshader")
const PEDRAS := ["pedra", "degrau"]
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


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null or alvos.size() < 2:
		return
	for m in _materiais:
		m.set_shader_parameter("camera_em", camera.global_position)
		m.set_shader_parameter("alvo_a", alvos[0] + PEITO)
		m.set_shader_parameter("alvo_b", alvos[1] + PEITO)
