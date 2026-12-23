extends EfeitoVisao
## Jato de spray: gota grande com respingos na cor de quem atirou.

var _gota := MeshInstance3D.new()
var _mat := ShaderMaterial.new()
var _cor := Color.WHITE


func montar() -> void:
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 16
	esfera.rings = 10
	_mat.shader = load("res://jogo/visao/shaders/chama.gdshader")
	_mat.set_shader_parameter("cauda", 1.1)
	_gota.mesh = esfera
	_gota.material_override = _mat
	_gota.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_gota)


func nascer(_e: Efeito, cor: Color) -> void:
	_cor = cor
	_mat.set_shader_parameter("miolo", cor.lightened(0.6))
	_mat.set_shader_parameter("meio", cor)
	_mat.set_shader_parameter("fora", cor.darkened(0.45))


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	if e.velocidade.length() > 0.1:
		look_at(onde + e.velocidade)
	_gota.scale = Vector3.ONE * e.raio * 0.95 * minf(1.0, 0.4 + e.idade * 0.2)
	if EfeitosPoder.as_vezes(40.0, delta):
		casa.baforadas.soltar(onde, Vector3(randf_range(-1, 1), randf_range(0, 1), randf_range(-1, 1)) * 1.5, _cor, _cor.darkened(0.4), 0.14, 0.05, 0.4, 14.0)
