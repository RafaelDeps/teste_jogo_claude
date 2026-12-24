class_name AnelSom
extends EfeitoVisao
## Anel de som rente ao chao: uma parede baixa de barras de volume. A altura desenhada e a que se pula.

const LADOS := 72
const SOME := 0.16
## O do especial pega ate quem pula, mas desenhado inteiro taparia a luta.
const MAIS_ALTO := 1.3

static var _parede: ArrayMesh

var _malha := MeshInstance3D.new()
var _risco := MeshInstance3D.new()
var _mat := ShaderMaterial.new()
var _mat_risco := StandardMaterial3D.new()
var _tempo := 0.0
var _some := 0.0


func raio() -> float:
	return _malha.scale.x


func alto() -> float:
	return _malha.scale.y


func montar() -> void:
	_mat.shader = load("res://jogo/visao/shaders/anel_som.gdshader")
	_malha.mesh = _fazer_parede()
	_malha.material_override = _mat
	var toro := TorusMesh.new()
	toro.inner_radius = 0.96
	toro.outer_radius = 1.04
	toro.rings = 64
	toro.ring_segments = 4
	_risco.mesh = toro
	_mat_risco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_risco.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_risco.material_override = _mat_risco
	for m: MeshInstance3D in [_malha, _risco]:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao + Vector3.UP * 0.04
	_tempo = randf() * 5.0
	_some = SOME
	_mat.set_shader_parameter("forca", 1.0)
	_mat_risco.albedo_color = Color(cor.lightened(0.35), 0.9)
	_medir(e)
	if e.golpe.nome == &"drop":
		casa.baforadas.estourar(18, e.posicao + Vector3.UP * 0.2, Vector3.UP * 0.4, 1.4, 13.0, Color(1.0, 0.75, 0.9), DjVisao.ROSA, 0.4, 0.5)
	else:
		casa.baforadas.estourar(8, e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.2, 1.4, 6.0, Color.WHITE, DjVisao.AGUA, 0.2, 0.3)


func viver(e: Efeito, _onde: Vector3, delta: float) -> void:
	_tempo += delta
	_medir(e)
	_mat.set_shader_parameter("momento", _tempo)
	# Perto do fim ele ja vai sumindo, mas ainda se ve ate onde machuca.
	_mat.set_shader_parameter("forca", clampf(e.passos_restantes / 8.0, 0.45, 1.0))


func sair(delta: float) -> bool:
	_some -= delta
	var k := maxf(0.0, _some / SOME)
	_mat.set_shader_parameter("forca", 0.45 * k)
	_mat_risco.albedo_color.a = 0.9 * k
	_malha.scale.y *= 0.8
	return _some > 0.0


func _medir(e: Efeito) -> void:
	_malha.scale = Vector3(e.raio, minf(e.golpe.altura * 1.15, MAIS_ALTO), e.raio)
	_risco.scale = Vector3(e.raio, 0.25, e.raio)


static func _fazer_parede() -> ArrayMesh:
	if _parede:
		return _parede
	var f := SurfaceTool.new()
	f.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in LADOS:
		var cantos: Array[Vector3] = []
		var uvs: Array[Vector2] = []
		for p: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			var a := TAU * (i + p.x) / LADOS
			cantos.append(Vector3(cos(a), 1.0 - p.y, sin(a)))
			uvs.append(Vector2((i + p.x) / LADOS, p.y))
		for k: int in [0, 1, 2, 0, 2, 3]:
			f.set_uv(uvs[k])
			f.add_vertex(cantos[k])
	_parede = f.commit()
	return _parede
