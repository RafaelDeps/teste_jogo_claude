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

const QUEDA := Vector3.DOWN * GRAVIDADE * TIQUE * TIQUE

var _corpo: CorpoOssos
var _ossos := PackedInt32Array()
var _preso := ""
## Quanto cada gomo volta sozinho para o corte dele, de 0 a 1.
var _voltas := PackedFloat64Array()
## Quanto a ponta pode sair do lugar, em metros.
var _folga := INF
var _nasce := PackedVector3Array()
## Para onde o pano abre, visto do meio do corpo.
var _fora := Vector3.ZERO
var _pontos := PackedVector3Array()
var _antes := PackedVector3Array()
## Desta vez: onde cada ponto estaria parado, e o tamanho de cada gomo.
var _alvo := PackedVector3Array()
var _gomos := PackedFloat64Array()
var _sobra := 0.0


func _init(corpo: CorpoOssos, comeco: String, preso: String, quantos: int, firme: float, folga := INF) -> void:
	_corpo = corpo
	_preso = preso
	_folga = folga
	for i in quantos:
		_ossos.append(corpo.osso(comeco + str(i)))
		_nasce.append(corpo.onde_nasce(comeco + str(i)) - corpo.onde_nasce(preso))
		# A ponta e mais solta que a parte de cima.
		_voltas.append(0.5 * (firme * lerpf(1.0, 0.35, float(i) / (quantos - 1)) if quantos > 2 else firme))
	_alvo.resize(quantos)
	_gomos.resize(quantos)
	_fora = (_nasce[0] * Vector3(1, 0, 1)).normalized()


func preso() -> String:
	return _preso


## Pontos da tira no mundo, de cima para baixo.
func pontos() -> PackedVector3Array:
	return _pontos


## O corpo ficou escondido: a proxima vez comeca do lugar certo.
func largar() -> void:
	_pontos.clear()


## `mundo` e o lugar do lutador; `volta`, o caminho contrario; `pernas`, vazio para o que nao pende do quadril.
func balancar(tempo: float, delta: float, mundo: Transform3D, volta: Transform3D, pernas: PackedVector3Array) -> void:
	var junta := _corpo.junta(_preso)
	var dono := mundo * junta
	for i in _nasce.size():
		_alvo[i] = dono * _nasce[i]
		if i > 0:
			_gomos[i] = _alvo[i].distance_to(_alvo[i - 1])
	if _pontos.is_empty() or _pontos[0].distance_to(_alvo[0]) > 2.0:
		_pontos = _alvo.duplicate()
		_antes = _alvo.duplicate()
	var raiz := _pontos[0]
	_sobra = minf(_sobra + delta, TIQUE * 4.0)
	var voltas := int(_sobra / TIQUE + 0.001)
	var fora := (dono.basis * _fora).normalized()
	for v in voltas:
		_sobra = maxf(0.0, _sobra - TIQUE)
		_mover(raiz.lerp(_alvo[0], float(v + 1) / voltas), pernas, fora, tempo)
	_pontos[0] = _alvo[0]
	_prender()
	_segurar()
	_vestir(junta, volta)


func _mover(raiz: Vector3, pernas: PackedVector3Array, fora: Vector3, tempo: float) -> void:
	_pontos[0] = raiz
	var sai := raiz - _alvo[0]
	for i in range(1, _pontos.size()):
		var aqui := _pontos[i]
		var novo := aqui + ((aqui - _antes[i]) * FREIO).limit_length(0.25) + QUEDA
		novo.x += sin(tempo * 3.1 + i * 0.8 + _alvo[0].z * 3.0) * 0.0004
		_antes[i] = aqui
		_pontos[i] = novo.lerp(sai + _alvo[i], _voltas[i])
	# Ate onde cada pedaco de perna alcanca no rumo do pano: quem ja passou disso nem precisa da conta.
	var alcance := PackedFloat64Array()
	for k in range(0, pernas.size(), 2):
		alcance.append(maxf(pernas[k].dot(fora), pernas[k + 1].dot(fora)) + (COXA if k % 4 == 0 else CANELA) * _corpo.grosso)
	for vez in 3:
		var tocou := _prender()
		# Quem nao tocou em nada ja esta certo: repetir nao muda.
		if not _desviar(pernas, alcance, fora) and not tocou:
			return


## Mantem o comprimento de cada gomo. Diz se algum encostou no chao.
func _prender() -> bool:
	var tocou := false
	var antes := _pontos[0]
	for i in range(1, _pontos.size()):
		var rumo := _pontos[i] - antes
		if rumo.length() < 0.001:
			rumo = Vector3.DOWN
		antes += rumo.normalized() * _gomos[i]
		if antes.y < CHAO:
			antes.y = CHAO
			tocou = true
		_pontos[i] = antes
	return tocou


## Cabelo preso perto do rosto nao pode entrar nele.
func _segurar() -> void:
	if _folga == INF:
		return
	for i in range(1, _pontos.size()):
		_pontos[i] = _alvo[i] + (_pontos[i] - _alvo[i]).limit_length(_folga * i / (_pontos.size() - 1))


## A perna sempre empurra o pano para fora do corpo, mesmo quando ja passou por ele. Diz se empurrou.
func _desviar(pernas: PackedVector3Array, alcance: PackedFloat64Array, fora: Vector3) -> bool:
	var empurrou := false
	for i in range(1, _pontos.size()):
		var ponto := _pontos[i]
		var longe_do_meio := ponto.dot(fora)
		for k in alcance.size():
			if longe_do_meio >= alcance[k]:
				continue
			var grossura := (COXA if k % 2 == 0 else CANELA) * _corpo.grosso
			var d := ponto - Geometry3D.get_closest_point_to_segment(ponto, pernas[k * 2], pernas[k * 2 + 1])
			var longe := d.dot(fora)
			if longe >= grossura:
				continue
			var perto_de_mais := (d - fora * longe).length() / (grossura * LARGO)
			if perto_de_mais < 1.0:
				var pede := grossura * sqrt(1.0 - perto_de_mais * perto_de_mais)
				if longe < pede:
					ponto += fora * (pede - longe)
					longe_do_meio = ponto.dot(fora)
					empurrou = true
		_pontos[i] = ponto
	return empurrou


## Cada osso gira do rumo que teria parado para o rumo que o pano tomou.
func _vestir(junta: Transform3D, volta: Transform3D) -> void:
	var base := junta.basis.orthonormalized()
	var ultimo := _pontos.size() - 1
	for i in ultimo:
		var antes := (junta.basis * (_nasce[i + 1] - _nasce[i])).normalized()
		var agora := (volta.basis * (_pontos[i + 1] - _pontos[i])).normalized()
		# Um pedaco amassado num ponto so fica no rumo que teria parado.
		var torce := Quaternion(antes, agora) if antes != Vector3.ZERO and agora != Vector3.ZERO else Quaternion.IDENTITY
		var giro := Basis(torce) * base
		_corpo.por_osso(_ossos[i], Transform3D(giro, volta * _pontos[i]))
		if i == ultimo - 1:
			_corpo.por_osso(_ossos[ultimo], Transform3D(giro, volta * _pontos[ultimo]))
