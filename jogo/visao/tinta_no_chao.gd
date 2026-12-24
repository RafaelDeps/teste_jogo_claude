class_name TintaNoChao
extends MultiMeshInstance3D
## Todas as pocas num desenho so. A cor diz de quem e a tinta.

const VAGAS := Efeitos.POCAS_MAXIMO + 8

var _dona := {}
var _livres: Array[int] = []
var _agora := 0.0
var _camada := 0
var _mat := ShaderMaterial.new()


func _init() -> void:
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * 2.0
	_mat.shader = load("res://jogo/visao/shaders/poca.gdshader")
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = plano
	multimesh.instance_count = VAGAS
	material_override = _mat
	custom_aabb = AABB(Vector3(-60, -12, -60), Vector3(120, 30, 120))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	limpar()


func limpar() -> void:
	_dona.clear()
	_livres.clear()
	for i in VAGAS:
		_apagar(i)


func acompanhar(luta: Luta, cores: Array[Color], delta: float) -> void:
	_agora += delta
	_mat.set_shader_parameter("agora", _agora)
	for e: Efeito in _dona.keys():
		if not e in luta.efeitos:
			_apagar(_dona[e])
			_dona.erase(e)
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.POCA and not _dona.has(e) and not _livres.is_empty():
			_dona[e] = _livres.pop_front()
			_pintar(_dona[e], e, cores[e.dono])


func _pintar(i: int, e: Efeito, cor: Color) -> void:
	# Cada poca nova fica um fio acima da anterior, para nunca piscarem brigando.
	_camada = (_camada + 1) % 60
	var onde := Vector3(e.posicao.x, e.posicao.y + 0.012 + _camada * 0.0006, e.posicao.z)
	# A mancha desenhada ocupa uns 80% do quadro; assim ela bate com o raio das regras.
	var lado := e.raio * 1.25
	multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(lado, 1, lado)), onde))
	multimesh.set_instance_color(i, cor.srgb_to_linear())
	multimesh.set_instance_custom_data(i, Color(_agora, _agora + e.passos_restantes / 60.0, randf(), e.raio))


func _apagar(i: int) -> void:
	multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -5, 0)))
	_livres.append(i)
