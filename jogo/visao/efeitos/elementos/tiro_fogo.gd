extends EfeitoVisao
## Bola de fogo com cauda e fagulhas.

const AMARELO := Color(1.0, 0.68, 0.08)
const VERMELHO := Color(0.75, 0.12, 0.05)

var _bola := MeshInstance3D.new()
var _luz := OmniLight3D.new()


func montar() -> void:
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 20
	esfera.rings = 12
	var m := ShaderMaterial.new()
	m.shader = load("res://jogo/visao/shaders/chama.gdshader")
	var casca := ShaderMaterial.new()
	casca.shader = load("res://jogo/visao/shaders/casca.gdshader")
	_bola.mesh = esfera
	_bola.material_override = m
	_bola.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_bola)
	_luz.light_color = Color(1.0, 0.5, 0.15)
	_luz.omni_range = 5.0
	_luz.light_energy = 2.5
	add_child(_luz)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	if e.velocidade.length() > 0.1:
		look_at(onde + e.velocidade)
	_bola.scale = Vector3.ONE * e.raio * 1.35 * minf(1.0, 0.4 + e.idade * 0.15)
	for i in 2:
		if EfeitosPoder.as_vezes(45.0, delta):
			var solta := Vector3(randf_range(-1, 1), randf_range(-0.3, 1.2), randf_range(-1, 1)) * 1.6
			casa.baforadas.soltar(onde - e.velocidade * randf() * 0.04, solta, AMARELO, VERMELHO, 0.3, 0.1, 0.4, -4.0)
