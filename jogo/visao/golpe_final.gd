class_name GolpeFinal
extends Node3D
## Fim da partida: camera lenta girando no golpe e depois a pose de quem ganhou. A luta ja acabou,
## entao mexer no ritmo do jogo so muda a imagem.

const RITMO := 0.25
const PASSOS := 60
## Segundos de verdade em camera lenta.
const LENTO := 1.5
const RAIO_MAXIMO := 11.2

var ativo := false
var cena: LutaVisao
var _tempo := 0.0
var _vencedor := 0
var _caido := 1
var _camera := Camera3D.new()
var _angulo := 0.0


func _ready() -> void:
	add_child(_camera)


func _exit_tree() -> void:
	parar()


func comecar(vencedor: int, caido: int) -> void:
	ativo = true
	_tempo = 0.0
	_vencedor = vencedor
	_caido = caido
	_ritmo(RITMO)
	var de := cena.camera.global_position - _alvo()
	_angulo = atan2(de.x, de.z) + 0.5
	cena.painel.hide()
	_enquadrar()
	_camera.make_current()


func parar() -> void:
	if not ativo:
		return
	ativo = false
	_ritmo(1.0)
	cena.painel.show()
	if cena.is_inside_tree():
		cena.camera.make_current()


## `delta` vem no ritmo do jogo; aqui conta o tempo de verdade.
func passar(delta: float) -> void:
	if not ativo:
		return
	_tempo += delta / Engine.time_scale
	if _tempo >= LENTO:
		_ritmo(1.0)
	_enquadrar()


## A simulacao anda um passo por passo fisico, entao os passos por segundo mudam junto.
func _ritmo(quanto: float) -> void:
	Engine.time_scale = quanto
	Engine.physics_ticks_per_second = int(PASSOS * quanto)


func _alvo() -> Vector3:
	return cena.luta.lutadores[_caido].posicao.lerp(cena.luta.lutadores[_vencedor].posicao, 0.25) + Vector3.UP


func _enquadrar() -> void:
	if _tempo < LENTO:
		_camera.fov = 44.0
		var a := _angulo + _tempo * 0.75
		_por_camera(_alvo() + Vector3(sin(a) * 3.6, 0.1, cos(a) * 3.6), _alvo())
		return
	# Quem ganhou fica a esquerda, longe do menu.
	_camera.fov = 48.0
	var l := cena.luta.lutadores[_vencedor]
	var chega := 0.5 * exp(-(_tempo - LENTO) * 3.0)
	var frente := l.direcao.rotated(Vector3.UP, 0.35)
	var de := l.posicao + frente * (3.3 + chega) + Vector3.UP * 0.6
	var direita := (l.posicao - de).cross(Vector3.UP).normalized()
	_por_camera(de, l.posicao + Vector3.UP * 1.25 + direita * 1.35)


func _por_camera(de: Vector3, alvo: Vector3) -> void:
	if cena.luta.config.mapa:
		# Chega perto ate nada solido ficar no caminho.
		var livre := 1.0
		while livre > 0.3 and Mapa.bate(cena.luta, alvo.lerp(de, livre), 0.25):
			livre -= 0.1
		_camera.look_at_from_position(alvo.lerp(de, livre), alvo)
		return
	var plano := Vector2(de.x, de.z).limit_length(RAIO_MAXIMO)
	_camera.look_at_from_position(Vector3(plano.x, maxf(0.4, de.y), plano.y), alvo)
