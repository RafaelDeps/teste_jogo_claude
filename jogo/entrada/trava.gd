class_name Trava
extends RefCounted
## Em quem o jogador travou a mira: travar, soltar e trocar de inimigo.

## Meia largura da tela em que um inimigo conta como visto.
const NA_TELA := deg_to_rad(46.0)
## Passos sem sinal nenhum ate a roda, ou dois dedos no touchpad, valer de novo.
const DESCANSO := 12
const EMPURRAO := 0.75
const SOLTOU_O_ANALOGICO := 0.4

var alvo := Comando.SOLTO
## Estava travada quando o ultimo inimigo caiu: volta a travar no round seguinte.
var _espera_alguem := false
var _alterna := false
var _troca := 0
var _roda := 0
var _calada := 0
var _empurrado := false


func receber(e: InputEvent) -> void:
	if e.is_action_pressed(&"travar"):
		_alterna = not _alterna
	elif e.is_action_pressed(&"trocar_alvo"):
		_troca = 1
	elif e is InputEventMouseButton and e.pressed:
		match (e as InputEventMouseButton).button_index:
			MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT:
				_girou(1)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT:
				_girou(-1)
	elif e is InputEventPanGesture:
		var d := (e as InputEventPanGesture).delta
		var forte := d.y if absf(d.y) >= absf(d.x) else d.x
		if absf(forte) > 0.1:
			_girou(int(signf(forte)))
	elif e is InputEventJoypadMotion and (e as InputEventJoypadMotion).axis == JOY_AXIS_RIGHT_X:
		var v := (e as InputEventJoypadMotion).axis_value
		if absf(v) < SOLTOU_O_ANALOGICO:
			_empurrado = false
		elif absf(v) > EMPURRAO and not _empurrado and alvo != Comando.SOLTO:
			_empurrado = true
			_troca = int(signf(v))


## Sinais colados sao o mesmo gesto: so o primeiro troca.
func _girou(lado: int) -> void:
	if _calada == 0:
		_roda = lado
	_calada = DESCANSO


func soltar() -> void:
	alvo = Comando.SOLTO
	_espera_alguem = false
	_alterna = false
	_troca = 0
	_roda = 0


## Um passo: atende o que foi apertado e larga quem ja caiu.
func passar(luta: Luta, eu: int, camera: Vector3, giro: float) -> void:
	_calada = maxi(0, _calada - 1)
	var l := luta.lutadores[eu]
	if _espera_alguem or (alvo != Comando.SOLTO and not Alvo.vale(luta, l, alvo)):
		alvo = Alvo.mais_perto(luta, l)
		_espera_alguem = alvo == Comando.SOLTO and not _alterna
	var troca := _troca if _troca != 0 else _roda
	if _alterna:
		alvo = Comando.SOLTO if alvo != Comando.SOLTO else _no_meio(luta, l, camera, giro)
	elif troca != 0:
		alvo = _no_meio(luta, l, camera, giro) if alvo == Comando.SOLTO else _do_lado(luta, l, camera, giro, troca)
	_alterna = false
	_troca = 0
	_roda = 0


## O mais perto do centro da tela; sem ninguem nela, o mais perto do lutador.
func _no_meio(luta: Luta, l: Lutador, camera: Vector3, giro: float) -> int:
	var melhor := Comando.SOLTO
	var menor := NA_TELA
	for x in luta.inimigos_de(l):
		var a := absf(_angulo(camera, giro, x.posicao))
		if a < menor and Alvo.vale(luta, l, x.indice):
			menor = a
			melhor = x.indice
	return melhor if melhor != Comando.SOLTO else Alvo.mais_perto(luta, l)


func _do_lado(luta: Luta, l: Lutador, camera: Vector3, giro: float, lado: int) -> int:
	var fila: Array[Lutador] = luta.inimigos_de(l).filter(func(x: Lutador) -> bool: return Alvo.vale(luta, l, x.indice))
	fila.sort_custom(func(a: Lutador, b: Lutador) -> bool: return _angulo(camera, giro, a.posicao) < _angulo(camera, giro, b.posicao))
	for i in fila.size():
		if fila[i].indice == alvo:
			return fila[posmod(i + lado, fila.size())].indice
	return alvo


## Positivo a direita do centro.
static func _angulo(camera: Vector3, giro: float, onde: Vector3) -> float:
	var v := onde - camera
	return -angle_difference(giro, atan2(-v.x, -v.z))
