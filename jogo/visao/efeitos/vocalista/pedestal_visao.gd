class_name PedestalVisao
extends EfeitoVisao
## O pedestal fora da mao: voa com as garras na frente, finca em pe tremendo e volta girando.

const TREME := 0.45

var _ferro := Node3D.new()
var _cabo := Cabo.new(Color(0.32, 0.03, 0.06))
var _roda := 0.0
var _fase := -1
var _na_fase := 0.0


func ferro() -> Node3D:
	return _ferro


func montar() -> void:
	_ferro.add_child(Objetos.peca("vocalista", "pedestal", "pedestal"))
	var mic := Objetos.peca("vocalista", "microfone", "pedestal")
	mic.position = VocalistaVisao.MICROFONE
	_ferro.add_child(mic)
	add_child(_ferro)
	add_child(_cabo)


func nascer(e: Efeito, _cor: Color) -> void:
	position = e.posicao
	_fase = -1
	_roda = 0.0
	_ferro.show()


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	if _fase != e.fase:
		_fase = e.fase
		_na_fase = 0.0
	_na_fase += delta
	var dono := casa.bonecos[e.dono]
	match e.fase:
		KitVocalista.Mastro.VOANDO:
			var rumo := e.velocidade.normalized() if e.velocidade.length() > 0.1 else dono.global_basis.orthonormalized() * Vector3.FORWARD
			_roda += delta * 16.0
			var de_pe := VocalistaVisao._em_pe(Vector3.ZERO, -rumo, rumo.cross(Vector3.UP).normalized())
			_ferro.transform = Transform3D(Basis(rumo, _roda) * de_pe.basis, Vector3.ZERO)
			if EfeitosPoder.as_vezes(70.0, delta):
				casa.baforadas.soltar(onde - rumo * 0.6, -rumo * 2.0, VocalistaVisao.OSSO, VocalistaVisao.SANGUE, 0.16, 0.03, 0.3, 0.0)
		KitVocalista.Mastro.FINCADO:
			var t := maxf(0.0, 1.0 - _na_fase / TREME)
			var torto := Basis(Vector3.RIGHT, 0.09 + 0.22 * t * sin(_na_fase * 55.0)) * Basis(Vector3.BACK, 0.05)
			_ferro.transform = Transform3D(torto, torto.y * VocalistaVisao.PES + Vector3.DOWN * 0.06)
			if EfeitosPoder.as_vezes(5.0, delta):
				casa.baforadas.soltar(onde + Vector3.UP * randf_range(0.2, 1.5), Vector3.UP * 1.2, VocalistaVisao.SANGUE, VocalistaVisao.FUNDO, 0.12, 0.02, 0.5, -1.0)
		KitVocalista.Mastro.VOLTANDO:
			_roda += delta * 24.0
			_ferro.transform = Transform3D(Basis(Vector3.UP, _roda) * Basis(Vector3.BACK, PI / 2), Vector3.ZERO)
			if EfeitosPoder.as_vezes(90.0 if not e.acertou else 20.0, delta):
				var ponta := _ferro.global_transform * Vector3(0, 0.8 if randf() < 0.5 else -0.7, 0)
				casa.baforadas.soltar(ponta, Vector3.UP * 0.6, VocalistaVisao.OSSO, VocalistaVisao.SANGUE, 0.16, 0.03, 0.28, 0.0)
	# O cabo liga o ferro a mao dele, e e por ele que o pedestal volta.
	var de := dono.mao(true)
	var ate := _ferro.global_transform * Vector3(0, 0.55, 0)
	var cai := 0.12 if e.fase != KitVocalista.Mastro.FINCADO else minf(1.1, 0.12 * de.distance_to(ate) + 0.3)
	_cabo.estender(func(t: float) -> Vector3:
		var p := de.lerp(ate, t)
		p.y = maxf(p.y - sin(PI * t) * cai, onde.y - 1.0 if e.fase != KitVocalista.Mastro.FINCADO else onde.y + 0.03)
		return p)


func sair(_delta: float) -> bool:
	_cabo.hide()
	return false
