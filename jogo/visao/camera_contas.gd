class_name CameraContas
extends RefCounted
## Onde a camera fica e para onde olha: atras do jogador, com os dois na tela.
## Encostado no muro ela passa por cima dele, e por isso o muro so e desenhado pelo lado de dentro.

const CAMPO := 60.0
const GIRO_MAXIMO := deg_to_rad(270.0)
const AFASTAMENTO := 4.4
const AFASTAMENTO_MAXIMO := 15.0
const PEITO := 0.95
## De perto a camera abre para o lado, para o jogador nao tampar o inimigo.
const DESVIO_PERTO := deg_to_rad(30.0)
const DESVIO_LONGE := deg_to_rad(7.0)
## Parte da tela em que os dois precisam caber.
const FOLGA := 0.8
## Na altura sobra mais espaco, por causa do painel no topo e da cabeca acima do peito.
const FOLGA_ALTURA := 0.54
## Quanto a camera pode ficar para tras de quem sobe ou cai, em metros.
const ATRASO_ALTURA := 0.1
## Ela abre depressa, para ninguem sair da tela, e fecha devagar.
const ABRE := 16.0
const FECHA := 6.0

## Rumo do jogador ao inimigo. E o que os controles usam; a camera soma o desvio.
var giro := 0.0
var posicao := Vector3.ZERO
var alvo := Vector3.FORWARD
var _jogador := Vector3.ZERO
var _inimigo := Vector3.ZERO
var _afastamento := AFASTAMENTO


static func altura_do_cenario(r: float) -> float:
	if r < 12.0:
		return 0.0
	if r < 12.75:
		return 2.15
	var degrau := floorf(r - 12.6)
	return 1.5 + 0.6 * degrau + (1.2 if degrau >= 6.0 else 0.0)


func encaixar(jogador: Vector3, inimigo: Vector3, aspecto: float) -> void:
	_jogador = jogador
	_inimigo = inimigo
	giro = _giro_para(jogador, inimigo, giro)
	_afastamento = _afastamento_ideal(aspecto)
	_montar(_afastamento)


func atualizar(jogador: Vector3, inimigo: Vector3, delta: float, aspecto: float) -> void:
	var segue := 1.0 - exp(-20.0 * delta)
	_jogador = _jogador.lerp(jogador, segue)
	_inimigo = _inimigo.lerp(inimigo, segue)
	_jogador.y = clampf(_jogador.y, jogador.y - ATRASO_ALTURA, jogador.y + ATRASO_ALTURA)
	_inimigo.y = clampf(_inimigo.y, inimigo.y - ATRASO_ALTURA, inimigo.y + ATRASO_ALTURA)
	var falta := angle_difference(giro, _giro_para(jogador, inimigo, giro))
	giro = wrapf(giro + clampf(falta * 12.0, -GIRO_MAXIMO, GIRO_MAXIMO) * delta, -PI, PI)
	var ideal := _afastamento_ideal(aspecto)
	_afastamento = lerpf(_afastamento, ideal, 1.0 - exp(-(ABRE if ideal > _afastamento else FECHA) * delta))
	_montar(_afastamento)


func _frente() -> Vector3:
	return Vector3(-sin(giro), 0, -cos(giro))


static func _giro_para(de: Vector3, ate: Vector3, atual: float) -> float:
	var rumo := Vector2(ate.x - de.x, ate.z - de.z)
	return atan2(-rumo.x, -rumo.y) if rumo.length() > 0.6 else atual


func _afastamento_ideal(aspecto: float) -> float:
	var a := AFASTAMENTO
	while a < AFASTAMENTO_MAXIMO and not _cabem(a, aspecto):
		a *= 1.08
	if a == AFASTAMENTO:
		return a
	# Entre o ultimo que nao cabia e este: sem degraus, a camera abre sem tranco.
	var perto := a / 1.08
	for i in 5:
		var meio := (perto + a) / 2.0
		if _cabem(meio, aspecto):
			a = meio
		else:
			perto = meio
	return a


func _lugar(afastamento: float) -> Vector3:
	var entre := Vector2(_inimigo.x - _jogador.x, _inimigo.z - _jogador.z).length()
	var desvio := lerpf(DESVIO_PERTO, DESVIO_LONGE, smoothstep(1.5, 7.0, entre))
	var lado := Vector3(cos(giro), 0, -sin(giro))
	var p := _jogador - _frente().rotated(Vector3.UP, desvio) * afastamento + lado * 0.4
	p.y = _jogador.y * 0.6 + 1.9 + afastamento * 0.24
	var r := Vector2(p.x, p.z).length()
	var livre := smoothstep(10.5, 12.0, r) * 3.05 + maxf(0.0, r - 12.6) * 0.6
	p.y = maxf(p.y, livre)
	return p


## O inimigo, ou um ponto a frente enquanto ele esta atras da camera e ela ainda gira.
func _foco() -> Vector3:
	var rumo := Vector3(_inimigo.x - _jogador.x, 0, _inimigo.z - _jogador.z)
	if rumo.length() < 0.6:
		return _inimigo
	var peso := clampf((rumo.normalized().dot(_frente()) + 0.2) / 0.6, 0.0, 1.0)
	return (_jogador + _frente() * 4.0).lerp(_inimigo, peso)


func _angulos(de: Vector3, ponto: Vector3) -> Vector2:
	var v := ponto + Vector3.UP * PEITO - de
	var plano := Vector2(v.x, v.z).length()
	return Vector2(angle_difference(giro, atan2(-v.x, -v.z)), atan2(v.y, plano))


func _cabem(afastamento: float, aspecto: float) -> bool:
	var de := _lugar(afastamento)
	var a := _angulos(de, _jogador)
	var b := _angulos(de, _foco())
	var meia := deg_to_rad(CAMPO) / 2.0
	var meia_larga := atan(tan(meia) * aspecto)
	return absf(a.y - b.y) / 2.0 <= meia * FOLGA_ALTURA and absf(a.x - b.x) / 2.0 <= meia_larga * FOLGA


func _montar(afastamento: float) -> void:
	posicao = _lugar(afastamento)
	var meio := (_angulos(posicao, _jogador) + _angulos(posicao, _foco())) / 2.0
	var rumo := giro + meio.x
	alvo = posicao + Vector3(-sin(rumo) * cos(meio.y), sin(meio.y), -cos(rumo) * cos(meio.y)) * 5.0
