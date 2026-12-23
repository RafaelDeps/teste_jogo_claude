extends EfeitoVisao
## Chao racha, a pedra estoura para cima, treme e afunda de volta.

const FICA := 0.45
const AFUNDA := 0.25
const POEIRA := Color(0.93, 0.8, 0.6)
const TERRA := Color(0.5, 0.37, 0.25)

var _aviso := AvisoChao.new()
var _pedra := MeshInstance3D.new()
var _saiu := false
var _idade := 0.0


func montar() -> void:
	add_child(_aviso)
	_pedra.mesh = Objetos.malha("pedra")
	_pedra.material_override = Objetos.material()
	add_child(_pedra)


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao
	rotation.y = randf() * TAU
	_aviso.marcar(e.raio, cor)
	_pedra.hide()
	_saiu = false
	_idade = 0.0


func viver(e: Efeito, _onde: Vector3, delta: float) -> void:
	if e.idade <= e.golpe.preparo:
		_aviso.encher(float(e.idade) / e.golpe.preparo)
		if EfeitosPoder.as_vezes(40.0, delta):
			var a := randf() * TAU
			var onde := e.posicao + Vector3(cos(a), 0.05, sin(a)) * e.raio * randf()
			casa.baforadas.soltar(onde, Vector3.UP * 2.5, POEIRA, TERRA, 0.14, 0.05, 0.35, 6.0)
		return
	estourar()
	_crescer(delta)


## Tambem usada pelo especial, sem aviso.
func estourar() -> void:
	if _saiu:
		return
	_saiu = true
	_idade = 0.0
	_aviso.hide()
	_pedra.show()
	for i in 22:
		var a := randf() * TAU
		var rumo := Vector3(cos(a), randf_range(0.6, 2.2), sin(a))
		casa.baforadas.soltar(global_position + Vector3(rumo.x, 0.1, rumo.z) * 0.9, rumo * 5.0, POEIRA, TERRA, randf_range(0.2, 0.45), 0.1, 0.6, 9.0)


func sair(delta: float) -> bool:
	if not _saiu:
		return false
	_crescer(delta)
	return _idade < FICA + AFUNDA


func _crescer(delta: float) -> void:
	_idade += delta
	var sobe := minf(1.0, _idade / 0.07)
	var salto := sobe * (1.0 + 0.25 * exp(-_idade * 14.0) * cos(_idade * 40.0))
	var desce := smoothstep(FICA, FICA + AFUNDA, _idade)
	_pedra.scale = Vector3(1, maxf(0.02, salto * (1.0 - desce * 0.4)), 1)
	_pedra.position.y = -2.2 * desce
