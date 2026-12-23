class_name CameraLuta
extends Camera3D

var contas := CameraContas.new()
var _tremor := 0.0
var _tempo := 0.0


func _ready() -> void:
	fov = CameraContas.CAMPO


func encaixar(jogador: Vector3, inimigo: Vector3) -> void:
	contas.encaixar(jogador, inimigo, _aspecto())
	_olhar()


func seguir(jogador: Vector3, inimigo: Vector3, delta: float) -> void:
	contas.atualizar(jogador, inimigo, delta, _aspecto())
	_tremor = maxf(0.0, _tremor - delta * 3.2)
	_tempo += delta
	_olhar()
	var f := _tremor * _tremor
	h_offset = sin(_tempo * 71.0) * f * 0.28
	v_offset = sin(_tempo * 93.0 + 1.0) * f * 0.28
	rotate_object_local(Vector3.BACK, sin(_tempo * 57.0) * f * 0.025)


func tremer(forca: float) -> void:
	_tremor = clampf(maxf(_tremor, forca), 0.0, 1.0)


func _olhar() -> void:
	look_at_from_position(contas.posicao, contas.alvo)


func _aspecto() -> float:
	var t := get_viewport().get_visible_rect().size
	return t.x / t.y
