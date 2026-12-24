class_name PanoOssos
extends RefCounted
## Tira de pano ou corrente feita de ossos: presa em cima, segue o corpo com atraso e voa com o movimento.

const TIQUE := 1.0 / 60.0
const GRAVIDADE := 9.0
const FREIO := 0.90
## Grossura da coxa e da canela vestidas.
const COXA := 0.14
const CANELA := 0.115
## A perna levanta tambem as tiras vizinhas, senao ela escaparia entre duas.
const LARGO := 1.9
const CHAO := 0.04

var _corpo: CorpoOssos
var _nomes: Array[String] = []
var _preso := ""
## Quanto o pano volta sozinho para o corte dele, de 0 a 1.
var _firme := 0.3
## Quanto a ponta pode sair do lugar, em metros.
var _folga := INF
var _nasce := PackedVector3Array()
## Para onde o pano abre, visto do meio do corpo.
var _fora := Vector3.ZERO
var _pontos := PackedVector3Array()
var _antes := PackedVector3Array()
var _sobra := 0.0


func _init(corpo: CorpoOssos, comeco: String, preso: String, quantos: int, firme: float, folga := INF) -> void:
	_corpo = corpo
	_preso = preso
	_firme = firme
	_folga = folga
	for i in quantos:
		_nomes.append(comeco + str(i))
		_nasce.append(corpo.onde_nasce(comeco + str(i)) - corpo.onde_nasce(preso))
	_fora = (_nasce[0] * Vector3(1, 0, 1)).normalized()


## Pontos da tira no mundo, de cima para baixo.
func pontos() -> PackedVector3Array:
	return _pontos


func balancar(tempo: float, delta: float) -> void:
	var dono := _corpo.junta_no_mundo(_preso)
	var alvo := PackedVector3Array()
	for n in _nasce:
		alvo.append(dono * n)
	if _pontos.is_empty() or _pontos[0].distance_to(alvo[0]) > 2.0:
		_pontos = alvo.duplicate()
		_antes = alvo.duplicate()
	var raiz := _pontos[0]
	_sobra = minf(_sobra + delta, TIQUE * 4.0)
	var voltas := int(_sobra / TIQUE + 0.001)
	var fora := (dono.basis * _fora).normalized()
	var pernas := _corpo.pernas() if _preso == "quadril" else PackedVector3Array()
	for v in voltas:
		_sobra = maxf(0.0, _sobra - TIQUE)
		_mover(raiz.lerp(alvo[0], float(v + 1) / voltas), alvo, pernas, fora, tempo)
	_pontos[0] = alvo[0]
	_prender(alvo)
	_segurar(alvo)
	_vestir(dono, alvo)


func _mover(raiz: Vector3, alvo: PackedVector3Array, pernas: PackedVector3Array, fora: Vector3, tempo: float) -> void:
	_pontos[0] = raiz
	for i in range(1, _pontos.size()):
		var v := (_pontos[i] - _antes[i]) * FREIO
		_antes[i] = _pontos[i]
		_pontos[i] += v.limit_length(0.25) + Vector3.DOWN * GRAVIDADE * TIQUE * TIQUE
		_pontos[i].x += sin(tempo * 3.1 + i * 0.8 + alvo[0].z * 3.0) * 0.0004
		# A ponta e mais solta que a parte de cima.
		var volta := _firme * lerpf(1.0, 0.35, float(i) / (_pontos.size() - 1)) if _pontos.size() > 2 else _firme
		_pontos[i] = _pontos[i].lerp(raiz + alvo[i] - alvo[0], volta * 0.5)
	for vez in 3:
		_prender(alvo)
		_desviar(pernas, fora)


## Mantem o comprimento de cada gomo.
func _prender(alvo: PackedVector3Array) -> void:
	for i in range(1, _pontos.size()):
		var rumo := _pontos[i] - _pontos[i - 1]
		if rumo.length() < 0.001:
			rumo = Vector3.DOWN
		_pontos[i] = _pontos[i - 1] + rumo.normalized() * alvo[i].distance_to(alvo[i - 1])
		if _pontos[i].y < CHAO:
			_pontos[i].y = CHAO


## Cabelo preso perto do rosto nao pode entrar nele.
func _segurar(alvo: PackedVector3Array) -> void:
	if _folga == INF:
		return
	for i in range(1, _pontos.size()):
		_pontos[i] = alvo[i] + (_pontos[i] - alvo[i]).limit_length(_folga * i / (_pontos.size() - 1))


## A perna sempre empurra o pano para fora do corpo, mesmo quando ja passou por ele.
func _desviar(pernas: PackedVector3Array, fora: Vector3) -> void:
	for i in range(1, _pontos.size()):
		for k in range(0, pernas.size(), 2):
			var grossura := (COXA if k % 4 == 0 else CANELA) * _corpo.grosso
			var perto := Geometry3D.get_closest_point_to_segment(_pontos[i], pernas[k], pernas[k + 1])
			var d := _pontos[i] - perto
			var longe := d.dot(fora)
			var ao_lado := (d - fora * longe).length()
			var perto_de_mais := ao_lado / (grossura * LARGO)
			if perto_de_mais < 1.0:
				var pede := grossura * sqrt(1.0 - perto_de_mais * perto_de_mais)
				if longe < pede:
					_pontos[i] += fora * (pede - longe)


## Cada osso gira do rumo que teria parado para o rumo que o pano tomou.
func _vestir(dono: Transform3D, alvo: PackedVector3Array) -> void:
	var volta := _corpo.junta(_preso) * dono.affine_inverse()
	for i in _pontos.size():
		var k := mini(i, _pontos.size() - 2)
		var antes := (volta.basis * (alvo[k + 1] - alvo[k])).normalized()
		var agora := (volta.basis * (_pontos[k + 1] - _pontos[k])).normalized()
		# Um pedaco amassado num ponto so fica no rumo que teria parado.
		var torce := Quaternion(antes, agora) if antes != Vector3.ZERO and agora != Vector3.ZERO else Quaternion.IDENTITY
		_corpo.por_solto(_nomes[i], Transform3D(Basis(torce) * _corpo.junta(_preso).basis.orthonormalized(), volta * _pontos[i]))
