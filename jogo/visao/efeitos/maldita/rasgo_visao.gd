class_name RasgoVisao
extends EfeitoVisao
## Tres garras de brasa voando em pe, com a do meio na frente.

const GARRAS := 3
const LONGE := 0.34
const TOMBA := 0.5
## A camera fica atras: sem abrir o arco para ela, so se veria o fio.
const ABRE := 0.95
const SOME := 0.14
const ALTO := 1.25

var _garras: Array[CorteLuz] = []
var _some := 0.0


func montar() -> void:
	for i in GARRAS:
		var g := CorteLuz.new()
		_garras.append(g)
		add_child(g)


func nascer(e: Efeito, _cor: Color) -> void:
	_some = SOME
	position = e.posicao
	for g in _garras:
		g.riscar(Transform3D(), MalditaVisao.BRASA, true, 0.05, 9.0)
	_por(e.velocidade, 0.4)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	_por(e.velocidade, minf(1.0, 0.4 + e.idade * 0.1))
	for i in GARRAS:
		_garras[i].passar(delta)
		if EfeitosPoder.as_vezes(34.0, delta):
			var solta := onde + Vector3(randf_range(-0.4, 0.4), randf_range(-0.8, 0.8), randf_range(-0.4, 0.4))
			casa.baforadas.soltar(solta, Vector3.UP * randf_range(0.2, 1.2), MalditaVisao.CLARA, MalditaVisao.BRASA, 0.09, 0.02, 0.4, 3.0)


func sair(delta: float) -> bool:
	_some -= delta
	for g in _garras:
		g.scale *= 1.0 - minf(0.5, delta * 9.0)
	if _some <= 0.0:
		for g in _garras:
			g.hide()
	return _some > 0.0


func _por(velocidade: Vector3, cresce: float) -> void:
	var rumo := velocidade.normalized() if velocidade.length() > 0.1 else Vector3.FORWARD
	# O arco nasce deitado com a barriga para -Z: aqui fica quase em pe, tombado para dar para ver de tras.
	var gira := Basis.looking_at(rumo) * Basis(Vector3.BACK, PI / 2 - TOMBA) * Basis(Vector3.RIGHT, ABRE)
	var lado := Basis.looking_at(rumo).x
	for i in GARRAS:
		var meio := i == 1
		var raio := ALTO * (1.0 if meio else 0.8) * cresce
		_garras[i].global_transform = Transform3D(gira.scaled_local(Vector3.ONE * raio), position + lado * (i - 1) * LONGE - rumo * (raio * 0.6 + (0.0 if meio else 0.18)))
