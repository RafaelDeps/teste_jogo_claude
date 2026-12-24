class_name RodaVisao
extends EfeitoVisao
## A roda fechada, com o berimbau de luz tocando no meio, e a marca de cada chute que vem.

const ALTO := 1.25
const ABRE := 0.22
const SOME := 0.4
## Quem toca fica na borda do outro lado da camera, para nao tampar a luta: altura e tamanho.
const FLUTUA := 1.7
const GRANDE := 2.1
const RAIO_DO_ARCO := 1.35

var _borda := MeshInstance3D.new()
var _mat := ShaderMaterial.new()
var _berimbau: MeshInstance3D
var _marca := AvisoChao.new()
var _tempo := 0.0
var _resta := 1.0
var _toque := 0.0
var _vez := -1
var _de_roda := true
var _raio := 1.0
var _la := Vector3.FORWARD


func borda() -> MeshInstance3D:
	return _borda


func berimbau() -> MeshInstance3D:
	return _berimbau


func marca() -> AvisoChao:
	return _marca


func montar() -> void:
	_borda.mesh = AnelSom._fazer_parede()
	_mat.shader = load("res://jogo/visao/shaders/roda.gdshader")
	_borda.material_override = _mat
	_borda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_berimbau = CapoeiristaVisao.novo_berimbau()
	for no: Node3D in [_borda, _berimbau, _marca]:
		add_child(no)


func nascer(e: Efeito, cor: Color) -> void:
	_tempo = 0.0
	_resta = 1.0
	_toque = 1.0
	_vez = -1
	_raio = e.raio
	_la = _do_outro_lado()
	_de_roda = e.tipo == Efeito.Tipo.RODA
	_borda.visible = _de_roda
	_berimbau.visible = _de_roda
	if _de_roda:
		_marca.hide()
		_mat.set_shader_parameter("cor_a", cor.lerp(CapoeiristaVisao.VERDE, 0.6))
		_crescer()
	else:
		_marca.marcar(e.raio, cor)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	_tempo += delta
	position = onde
	if not _de_roda:
		_marca.encher(1.0 - float(e.passos_restantes) / e.golpe.estopim)
		return
	_crescer()
	# Uma batida por chute: a mesma conta das regras.
	var vez := int(_tempo * 60.0) / e.golpe.intervalo
	if vez != _vez:
		_vez = vez
		_toque = 1.0
		casa.baforadas.estourar(14, position + _la * _raio + Vector3.UP * FLUTUA, Vector3.UP * 0.1, 1.5, 5.0, Color.WHITE, CapoeiristaVisao.VERDE, 0.13, 0.5)
	_tocar(delta)


func sair(delta: float) -> bool:
	if _de_roda:
		_resta -= delta / SOME
		_tocar(delta)
		_mat.set_shader_parameter("forca", maxf(0.0, _resta))
		_berimbau.scale = Vector3.ONE * GRANDE * maxf(0.01, _resta)
		return _resta > 0.0
	(casa._kits[&"capoeirista"] as CapoeiristaVisao).riscar_chute(position, _raio * RAIO_DO_ARCO)
	return false


func _crescer() -> void:
	var k := smoothstep(0.0, 1.0, _tempo / ABRE)
	_borda.scale = Vector3(_raio * lerpf(1.12, 1.0, k), ALTO * maxf(0.05, k), _raio * lerpf(1.12, 1.0, k))
	_mat.set_shader_parameter("forca", k)
	_berimbau.scale = Vector3.ONE * GRANDE * maxf(0.05, k)


func _tocar(delta: float) -> void:
	_toque = maxf(0.0, _toque - delta * 3.0)
	_mat.set_shader_parameter("toque", _toque)
	_mat.set_shader_parameter("momento", _tempo)
	_la = _la.slerp(_do_outro_lado(), minf(1.0, delta * 1.5))
	_berimbau.position = _la * _raio + Vector3.UP * (FLUTUA + 0.08 * sin(_tempo * 3.0) + 0.12 * _toque)
	_berimbau.basis = (Basis.looking_at(_la) * Basis(Vector3.UP, 0.9 + 0.35 * sin(_tempo * 1.7)) * Basis(Vector3.BACK, 0.25 + 0.12 * _toque * sin(_tempo * 50.0)) * CapoeiristaVisao.DE_PE).scaled(_berimbau.scale)


func _do_outro_lado() -> Vector3:
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	var rumo := (global_position - camera.global_position) * Vector3(1, 0, 1) if camera else Vector3.FORWARD
	return rumo.normalized() if rumo.length() > 0.5 else _la
