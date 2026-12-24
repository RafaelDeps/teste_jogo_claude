class_name CameraLuta
extends Camera3D

## Campo de visao mais fechado, no comeco de um especial.
const CAMPO_DESTAQUE := 43.0

var contas := CameraContas.new()
var _tremor := 0.0
var _tempo := 0.0
var _destaque := 0.0


func _ready() -> void:
	fov = CameraContas.CAMPO


func encaixar(jogador: Vector3, inimigo: Vector3) -> void:
	contas.encaixar(jogador, inimigo, _aspecto())
	_olhar()


func seguir(jogador: Vector3, inimigo: Vector3, delta: float) -> void:
	contas.atualizar(jogador, inimigo, delta, _aspecto())
	_viver(delta)


## Sem inimigo travado.
func seguir_solta(jogador: Vector3, delta: float) -> void:
	contas.atualizar_solta(jogador, delta, _aspecto())
	_viver(delta)


func _viver(delta: float) -> void:
	_tremor = maxf(0.0, _tremor - delta * 3.2)
	_tempo += delta
	_destaque = maxf(0.0, _destaque - delta)
	fov = lerpf(fov, CAMPO_DESTAQUE if _destaque > 0.0 else CameraContas.CAMPO, 1.0 - exp(-14.0 * delta))
	_olhar()
	var f := _tremor * _tremor
	h_offset = sin(_tempo * 71.0) * f * 0.28
	v_offset = sin(_tempo * 93.0 + 1.0) * f * 0.28
	rotate_object_local(Vector3.BACK, sin(_tempo * 57.0) * f * 0.025)


func tremer(forca: float) -> void:
	_tremor = clampf(maxf(_tremor, forca), 0.0, 1.0)


## Fecha nos lutadores por um instante.
func destacar(segundos: float) -> void:
	_destaque = segundos


func _olhar() -> void:
	look_at_from_position(contas.posicao, contas.alvo)


func _aspecto() -> float:
	var t := get_viewport().get_visible_rect().size
	return t.x / t.y
