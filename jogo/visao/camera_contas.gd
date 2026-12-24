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

## Solta: atras do ombro direito, a esta distancia.
const DISTANCIA_SOLTA := 4.6
const OMBRO := 0.55
const ALTURA_SOLTA := 1.62
const INCLINA_CIMA := deg_to_rad(38.0)
const INCLINA_BAIXO := deg_to_rad(-62.0)
const INCLINA_COMUM := deg_to_rad(-11.0)
## Segundos para passar de travada a solta e de volta.
const MISTURA := 0.28
const RAIO_DO_COLISEU := 11.6
## A mira solta converge em quem passa a esta distancia do centro da tela, em metros.
const PERTO_DA_MIRA := 1.1
const MIRA_LONGE := 24.0

## Diz se um ponto esta dentro de algo solido. Sem ela, vale o muro do coliseu.
var tapa := Callable()
## Altura do chao debaixo do jogador, nos mapas com andares. A camera chega nela aos poucos.
var piso := 0.0
var _piso := 0.0
var inclina := INCLINA_COMUM
var solta := false
var _misturando := 0.0
var _de_posicao := Vector3.ZERO
var _de_rumo := Vector3.FORWARD
var _perto := DISTANCIA_SOLTA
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
	_piso = piso
	giro = _giro_para(jogador, inimigo, giro)
	_afastamento = _afastamento_ideal(aspecto)
	_montar(_afastamento)
	solta = false
	_misturando = 0.0


func atualizar(jogador: Vector3, inimigo: Vector3, delta: float, aspecto: float) -> void:
	var segue := 1.0 - exp(-20.0 * delta)
	_jogador = _jogador.lerp(jogador, segue)
	_inimigo = _inimigo.lerp(inimigo, segue)
	_jogador.y = clampf(_jogador.y, jogador.y - ATRASO_ALTURA, jogador.y + ATRASO_ALTURA)
	_inimigo.y = clampf(_inimigo.y, inimigo.y - ATRASO_ALTURA, inimigo.y + ATRASO_ALTURA)
	_piso = lerpf(_piso, piso, 1.0 - exp(-5.0 * delta))
	var falta := angle_difference(giro, _giro_para(jogador, inimigo, giro))
	giro = wrapf(giro + clampf(falta * 12.0, -GIRO_MAXIMO, GIRO_MAXIMO) * delta, -PI, PI)
	var ideal := _afastamento_ideal(aspecto)
	_afastamento = lerpf(_afastamento, ideal, 1.0 - exp(-(ABRE if ideal > _afastamento else FECHA) * delta))
	_mudar_modo(false, jogador)
	_montar(_afastamento)
	if tapa.is_valid():
		_aproximar(jogador + Vector3.UP * ALTURA_SOLTA, delta)
	_misturar(jogador, delta)


## Sem inimigo travado: gira so com o mouse, em volta do jogador.
func atualizar_solta(jogador: Vector3, delta: float, _aspecto: float) -> void:
	_piso = piso
	_mudar_modo(true, jogador)
	_jogador = _jogador.lerp(jogador, 1.0 - exp(-22.0 * delta))
	_jogador.y = clampf(_jogador.y, jogador.y - ATRASO_ALTURA * 3.0, jogador.y + ATRASO_ALTURA * 3.0)
	var rumo := Vector3(-sin(giro) * cos(inclina), sin(inclina), -cos(giro) * cos(inclina))
	var cabeca := _jogador + Vector3.UP * ALTURA_SOLTA
	posicao = cabeca + Vector3(cos(giro), 0, -sin(giro)) * OMBRO - rumo * DISTANCIA_SOLTA
	alvo = posicao + rumo * 5.0
	_aproximar(cabeca, delta)
	_misturar(jogador, delta)


## Direita e baixo positivos, em radianos.
func girar(quanto: Vector2) -> void:
	giro = wrapf(giro - quanto.x, -PI, PI)
	inclina = clampf(inclina - quanto.y, INCLINA_BAIXO, INCLINA_CIMA)


func frente() -> Vector3:
	return (alvo - posicao).normalized()


## Ponto que o centro da tela mostra: em quem estiver debaixo da mira, ou longe.
func mirado(jogador: Vector3, inimigos: Array[Vector3]) -> Vector3:
	var rumo := frente()
	var longe := MIRA_LONGE
	var melhor := PERTO_DA_MIRA
	var minimo := (jogador - posicao).dot(rumo)
	for pe in inimigos:
		var peito := pe + Vector3.UP
		var ao_longo := (peito - posicao).dot(rumo)
		var fora := peito.distance_to(posicao + rumo * ao_longo)
		if ao_longo > minimo and fora < melhor:
			melhor = fora
			longe = ao_longo
	return posicao + rumo * longe


func _mudar_modo(novo: bool, jogador: Vector3) -> void:
	if novo == solta:
		return
	solta = novo
	_misturando = 1.0
	_de_posicao = posicao - jogador
	_de_rumo = frente()
	_perto = posicao.distance_to(jogador + Vector3.UP * ALTURA_SOLTA)
	if novo:
		inclina = clampf(asin(_de_rumo.y), INCLINA_BAIXO, INCLINA_CIMA)


func _misturar(jogador: Vector3, delta: float) -> void:
	if _misturando <= 0.0:
		return
	_misturando = maxf(0.0, _misturando - delta / MISTURA)
	var k := smoothstep(0.0, 1.0, _misturando)
	var rumo := frente().lerp(_de_rumo, k)
	posicao = posicao.lerp(jogador + _de_posicao, k)
	alvo = posicao + (rumo.normalized() if rumo.length() > 0.01 else frente()) * 5.0


## Encurta a distancia ate a cabeca quando ha parede no caminho. Chega na hora e volta devagar.
func _aproximar(cabeca: Vector3, delta: float) -> void:
	var rumo := frente()
	var ate := posicao - cabeca
	var inteiro := ate.length()
	var livre := inteiro
	var passos := maxi(2, ceili(inteiro / 0.25))
	for i in range(1, passos + 1):
		if _tapado(cabeca + ate * i / passos):
			livre = inteiro * (i - 1) / passos
			break
	_perto = livre if livre < _perto else minf(livre, _perto + (livre - _perto) * (1.0 - exp(-7.0 * delta)) + 0.2 * delta)
	posicao = cabeca + ate / maxf(inteiro, 0.001) * maxf(0.35, _perto)
	alvo = posicao + rumo * 5.0


func _tapado(ponto: Vector3) -> bool:
	if ponto.y < 0.25 and not tapa.is_valid():
		return true
	if tapa.is_valid():
		return tapa.call(ponto)
	return Vector2(ponto.x, ponto.z).length() > RAIO_DO_COLISEU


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
	p.y = _piso + (_jogador.y - _piso) * 0.6 + 1.9 + afastamento * 0.24
	if tapa.is_valid():
		return p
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
