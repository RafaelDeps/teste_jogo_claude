class_name EcoVisao
extends EfeitoVisao
## Scratch: o corpo do alvo como estava, feito de fita velha, no lugar para onde ele volta.

const SOME := 0.2

var _mat := ShaderMaterial.new()
var _corpo: Skeleton3D
var _aro := AvisoChao.new()
var _some := 0.0


func imagem() -> MeshInstance3D:
	return _corpo.find_children("*", "MeshInstance3D", true, false)[0] if _corpo else null


func montar() -> void:
	_mat.shader = load("res://jogo/visao/shaders/holograma.gdshader")
	add_child(_aro)


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao
	_some = SOME
	_aro.marcar(0.95, cor)
	if _corpo:
		_corpo.queue_free()
		_corpo = null
	var boneco := casa.bonecos[e.numero]
	if boneco.corpo:
		_corpo = boneco.corpo.esqueleto.duplicate()
		add_child(_corpo)
		_corpo.transform = Transform3D(Basis.looking_at(e.direcao) if e.direcao.length() > 0.1 else Basis.IDENTITY, Vector3.ZERO)
		imagem().material_override = _mat


func viver(e: Efeito, _onde: Vector3, _delta: float) -> void:
	var t := float(e.idade) / e.golpe.estopim
	_aro.encher(t)
	_mat.set_shader_parameter("forca", minf(1.0, t * 4.0))
	_mat.set_shader_parameter("falha", t)
	# Riscos de fita indo do alvo para a imagem dele.
	var de := casa.bonecos[e.numero].global_position + Vector3.UP * randf_range(0.3, 1.6)
	var ate := e.posicao + Vector3.UP * randf_range(0.3, 1.6)
	var k := randf()
	casa.baforadas.soltar(de.lerp(ate, k), (ate - de) * 1.4, DjVisao.AGUA, DjVisao.ROSA, 0.07, 0.01, 0.22)


func sair(delta: float) -> bool:
	_aro.hide()
	_some -= delta
	_mat.set_shader_parameter("forca", maxf(0.0, _some / SOME))
	_mat.set_shader_parameter("falha", 2.0)
	return _some > 0.0
