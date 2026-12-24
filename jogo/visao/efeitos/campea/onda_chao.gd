class_name OndaChao
extends Node3D
## Pancada no chao: rachadura quente, um aro que corre ate onde machuca e lajes que pulam e voltam.

const LAJES := 22
const CORRE := 0.22
const DURA := 1.1
const PULA := 0.5

var _racha := MeshInstance3D.new()
var _mat := ShaderMaterial.new()
var _lajes := MultiMeshInstance3D.new()
var _raio := 1.0
var _tempo := 0.0
var _sorte := PackedFloat32Array()


func _init() -> void:
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * 2.0
	_racha.mesh = plano
	_mat.shader = load("res://jogo/visao/shaders/racha_chao.gdshader")
	_racha.material_override = _mat
	_racha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_racha)
	var laje := PrismMesh.new()
	laje.size = Vector3(0.4, 0.34, 0.16)
	var pedra := StandardMaterial3D.new()
	pedra.albedo_color = Color(0.55, 0.45, 0.4)
	pedra.roughness = 0.9
	laje.material = pedra
	_lajes.multimesh = MultiMesh.new()
	_lajes.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_lajes.multimesh.mesh = laje
	_lajes.multimesh.instance_count = LAJES
	_lajes.custom_aabb = AABB(Vector3(-5, -1, -5), Vector3(10, 3, 10))
	add_child(_lajes)
	for i in LAJES * 3:
		_sorte.append(0.5)
	top_level = true
	hide()


func bater(onde: Vector3, raio: float, cor: Color) -> void:
	global_position = onde + Vector3.UP * 0.045
	_raio = raio
	_tempo = 0.0
	_racha.scale = Vector3(raio, 1, raio)
	_mat.set_shader_parameter("cor", cor)
	_mat.set_shader_parameter("sorteio", randf() * 6.0)
	for i in _sorte.size():
		_sorte[i] = randf()
	show()
	passar(0.0)


func passar(delta: float) -> void:
	if not visible:
		return
	_tempo += delta
	_mat.set_shader_parameter("passou", clampf(_tempo / CORRE, 0.0, 1.0))
	_mat.set_shader_parameter("resta", clampf(1.0 - (_tempo - CORRE) / (DURA - CORRE), 0.0, 1.0))
	for i in LAJES:
		# Dois aros de lajes, o de fora um pouco depois.
		var fora := i % 3 != 0
		var a := TAU * (i + _sorte[i * 3] * 0.7) / LAJES
		var r := _raio * ((0.72 if fora else 0.38) + 0.16 * _sorte[i * 3 + 1])
		var t := (_tempo - (0.1 if fora else 0.03)) / PULA
		var alto := maxf(0.0, 4.0 * t * (1.0 - t)) if t > 0.0 and t < 1.0 else 0.0
		var cresce := clampf(t * 5.0, 0.0, 1.0) * clampf((1.0 - t) * 4.0, 0.0, 1.0)
		var giro := Basis(Vector3.UP, -a + PI / 2) * Basis(Vector3.RIGHT, -0.5 - 0.5 * _sorte[i * 3 + 2])
		_lajes.multimesh.set_instance_transform(i, Transform3D(giro.scaled(Vector3.ONE * maxf(0.001, cresce) * (0.7 + 0.6 * _sorte[i * 3 + 1])),
				Vector3(cos(a) * r, alto * (0.25 + 0.4 * _sorte[i * 3 + 2]) - 0.1, sin(a) * r)))
	if _tempo >= DURA:
		hide()
