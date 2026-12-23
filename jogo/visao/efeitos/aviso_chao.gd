class_name AvisoChao
extends MeshInstance3D
## Circulo no chao que enche ate a hora do golpe. A cor diz de quem e.

var _mat := ShaderMaterial.new()


func _init() -> void:
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * 2.0
	mesh = plano
	_mat.shader = load("res://jogo/visao/shaders/aviso.gdshader")
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	position.y = 0.04


func marcar(raio: float, cor: Color) -> void:
	scale = Vector3(raio, 1, raio)
	_mat.set_shader_parameter("cor", cor)
	_mat.set_shader_parameter("sorteio", randf() * 6.0)
	encher(0.0)
	show()


func encher(quanto: float) -> void:
	_mat.set_shader_parameter("cheio", clampf(quanto, 0.0, 1.0))
