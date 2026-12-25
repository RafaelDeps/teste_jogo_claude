class_name ClimaVisao
extends Node3D
## Chuva, neve, petalas, poeira, polen ou confete em volta da camera, onde quer que ela va.

const CHUVA := preload("res://jogo/visao/shaders/chuva.gdshader")
## Raio de cada tubo de chuva, e quantos riscos ele tem.
const TUBOS := { 2.6: 70.0, 5.0: 130.0, 9.5: 230.0 }
const ALTURA := 9.0
const FOLHAS := {
	"petalas": { quantas = 420, cor = Color(1.0, 0.62, 0.74), tamanho = 0.13, cai = 0.55, vento = Vector3(1.1, 0, 0.5), dura = 9.0 },
	"poeira": { quantas = 110, cor = Color(1.0, 0.8, 0.55, 0.55), tamanho = 0.05, cai = 0.05, vento = Vector3(2.4, 0, 0.6), dura = 7.0 },
	"cinzas": { quantas = 90, cor = Color(0.75, 0.78, 0.7, 0.8), tamanho = 0.07, cai = 0.3, vento = Vector3(0.5, 0, -0.3), dura = 9.0 },
	"neve": { quantas = 260, cor = Color(1.0, 0.95, 0.97, 0.85), tamanho = 0.07, cai = 0.5, vento = Vector3(1.6, -0.5, 0.7), dura = 8.0 },
	"polen": { quantas = 130, cor = Color(1.0, 0.97, 0.62, 0.8), tamanho = 0.045, cai = -0.12, vento = Vector3(0.35, 0, 0.25), dura = 9.0 },
	"confete": { quantas = 170, cor = Color.WHITE, cores = [Color(1.0, 0.25, 0.55), Color(1.0, 0.78, 0.2), Color(0.2, 0.85, 0.7), Color(1.0, 0.5, 0.15), Color(0.98, 0.95, 0.85)], tamanho = 0.1, cai = 0.45, vento = Vector3(0.5, 0, 0.3), dura = 9.0 },
}

@export var tipo := "chuva"


func _ready() -> void:
	if tipo == "chuva":
		_chover()
	else:
		_soltar(FOLHAS[tipo])


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		global_position = camera.global_position


func _chover() -> void:
	for raio: float in TUBOS:
		var tubo := CylinderMesh.new()
		tubo.top_radius = raio
		tubo.bottom_radius = raio
		tubo.height = ALTURA
		tubo.cap_top = false
		tubo.cap_bottom = false
		tubo.radial_segments = 24
		tubo.rings = 1
		var m := ShaderMaterial.new()
		m.shader = CHUVA
		m.set_shader_parameter("colunas", TUBOS[raio])
		m.set_shader_parameter("forca", 0.2 + 0.025 * raio)
		var malha := MeshInstance3D.new()
		malha.mesh = tubo
		malha.material_override = m
		malha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(malha)


func _soltar(f: Dictionary) -> void:
	var p := GPUParticles3D.new()
	p.amount = f.quantas
	p.lifetime = f.dura
	p.preprocess = f.dura
	p.local_coords = false
	p.visibility_aabb = AABB(Vector3.ONE * -20.0, Vector3.ONE * 40.0)
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(13, 5, 13)
	m.direction = f.vento.normalized()
	m.spread = 18.0
	m.initial_velocity_min = f.vento.length() * 0.6
	m.initial_velocity_max = f.vento.length() * 1.3
	m.gravity = Vector3(0, -f.cai * 0.35, 0)
	m.angle_max = 360.0
	m.angular_velocity_min = -120.0
	m.angular_velocity_max = 120.0
	m.turbulence_enabled = true
	m.turbulence_noise_strength = 0.6
	m.scale_min = 0.6
	m.scale_max = 1.2
	if f.has("cores"):
		m.color_initial_ramp = _sorteio(f.cores)
	p.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(f.tamanho, f.tamanho * 0.62)
	var tinta := StandardMaterial3D.new()
	tinta.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tinta.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	tinta.cull_mode = BaseMaterial3D.CULL_DISABLED
	tinta.albedo_color = f.cor
	tinta.vertex_color_use_as_albedo = f.has("cores")
	if f.cor.a < 1.0:
		tinta.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.material = tinta
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)


## Faixas de cor sem mistura; cada papel sorteia uma.
func _sorteio(cores: Array) -> GradientTexture1D:
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	g.offsets = PackedFloat32Array(range(cores.size()).map(func(i: int) -> float: return float(i) / cores.size()))
	g.colors = PackedColorArray(cores)
	var t := GradientTexture1D.new()
	t.gradient = g
	return t
