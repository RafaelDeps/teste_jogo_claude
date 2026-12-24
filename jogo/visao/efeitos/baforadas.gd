class_name Baforadas
extends MultiMeshInstance3D
## Bolotas de desenho animado, todas num desenho so. A placa de video move cada uma; aqui so nascem.

const QUANTAS := 700

var _proxima := 0
var _agora := 0.0
var _mat := ShaderMaterial.new()


func _ready() -> void:
	var quadro := QuadMesh.new()
	quadro.size = Vector2.ONE * 2.0
	_mat.shader = load("res://jogo/visao/shaders/baforada.gdshader")
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = quadro
	multimesh.instance_count = QUANTAS
	material_override = _mat
	custom_aabb = AABB(Vector3(-60, -15, -60), Vector3(120, 60, 120))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	limpar()


func limpar() -> void:
	for i in QUANTAS:
		multimesh.set_instance_transform(i, Transform3D(Vector3.ZERO, Vector3(-99, 0.01, 0), Vector3.ZERO, Vector3.ZERO))


func passar(delta: float) -> void:
	_agora += delta
	_mat.set_shader_parameter("agora", _agora)


## `peso` positivo cai, negativo sobe.
func soltar(onde: Vector3, velocidade: Vector3, de: Color, para: Color, tamanho: float, fim: float, dura: float, peso := 0.0) -> void:
	var t := Transform3D(velocidade, Vector3(_agora, dura, peso), Vector3(tamanho, fim, randf()), onde)
	multimesh.set_instance_transform(_proxima, t)
	multimesh.set_instance_color(_proxima, de.srgb_to_linear())
	multimesh.set_instance_custom_data(_proxima, para.srgb_to_linear())
	_proxima = (_proxima + 1) % QUANTAS


## Varias de uma vez, abertas em volta de um rumo.
func estourar(quantas: int, onde: Vector3, rumo: Vector3, abre: float, forca: float, de: Color, para: Color, tamanho: float,
		dura: float, peso := 0.0) -> void:
	for i in quantas:
		var v := (rumo + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * abre) * forca * randf_range(0.4, 1.0)
		soltar(onde + v * 0.02, v, de, para, tamanho * randf_range(0.6, 1.2), tamanho * 0.3, dura * randf_range(0.6, 1.1), peso)
