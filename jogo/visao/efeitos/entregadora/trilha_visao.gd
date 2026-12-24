class_name TrilhaVisao
extends MultiMeshInstance3D
## Todos os pedacos do rastro num desenho so. A cor diz de quem ele e; a largura e a que queima.

const VAGAS := 280
const ALTO := 0.5
## Pedaco mais longe do anterior do que isto comeca outro risco.
const EMENDA := 2.2
const CURTO := 0.35

var _vaga := {}
var _livres: Array[int] = []
var _ultimo := {}
var _visto := {}
var _quadro := 0


func _init() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://jogo/visao/shaders/rastro_neon.gdshader")
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = _fazer()
	multimesh.instance_count = VAGAS
	material_override = mat
	custom_aabb = AABB(Vector3(-60, -12, -60), Vector3(120, 30, 120))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	limpar()


func acesos() -> int:
	return _vaga.size()


func limpar() -> void:
	_vaga.clear()
	_visto.clear()
	_ultimo.clear()
	_livres.clear()
	for i in VAGAS:
		_apagar(i)


func acompanhar(luta: Luta, cores: Array[Color]) -> void:
	_quadro += 1
	for e in luta.efeitos:
		if e.tipo != Efeito.Tipo.TRILHA:
			continue
		if not _vaga.has(e):
			if _livres.is_empty():
				continue
			_vaga[e] = _livres.pop_back()
			_riscar(e, cores[e.dono])
		_visto[e] = _quadro
		multimesh.set_instance_custom_data(_vaga[e], Color(e.idade / 60.0, float(e.passos_restantes) / maxf(1.0, e.golpe.efeito_passos), 0.0, 0.0))
	for e: Efeito in _vaga.keys():
		if _visto[e] != _quadro:
			_apagar(_vaga[e])
			_vaga.erase(e)
			_visto.erase(e)


## Cada pedaco vai do anterior ate onde ela esta agora.
func _riscar(e: Efeito, cor: Color) -> void:
	var de: Vector3 = _ultimo.get(e.dono, e.posicao)
	_ultimo[e.dono] = e.posicao
	var linha := e.posicao - de
	var longe := linha.length()
	if longe > EMENDA or longe < 0.05:
		linha = Vector3.FORWARD
		longe = CURTO
		de = e.posicao
	var rumo := linha.normalized()
	var lado := Vector3.UP.cross(rumo).normalized() if absf(rumo.y) < 0.95 else Vector3.RIGHT
	var i: int = _vaga[e]
	# Um fio acima do anterior, para nunca piscarem brigando.
	var meio := (de + e.posicao) / 2.0 + Vector3.UP * (0.025 + i % 40 * 0.0005)
	multimesh.set_instance_transform(i, Transform3D(Basis(lado * e.raio, Vector3.UP * ALTO, rumo * longe * 1.02), meio))
	multimesh.set_instance_color(i, cor.srgb_to_linear())


func _apagar(i: int) -> void:
	multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -5, 0)))
	_livres.append(i)


static func _fazer() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for em_pe: float in [0.0, 1.0]:
		for c: Vector2 in [Vector2(-1, -0.5), Vector2(1, -0.5), Vector2(1, 0.5), Vector2(-1, -0.5), Vector2(1, 0.5), Vector2(-1, 0.5)]:
			st.set_uv2(Vector2(em_pe, 0))
			st.set_uv(c if em_pe == 0.0 else Vector2(c.y, (1.0 - c.x) / 2.0))
			st.add_vertex(Vector3(c.x, 0, c.y) if em_pe == 0.0 else Vector3(0, (c.x + 1.0) / 2.0, c.y))
	return st.commit()
