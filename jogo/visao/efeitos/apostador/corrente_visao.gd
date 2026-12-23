class_name CorrenteVisao
extends Node3D
## Corrente de sombra: sai da mao, crava numa fenda no ar e encurta enquanto puxa. Depois volta para a mao.

const PASSO := 0.14
const ELOS := 80
## Segundos ate a ponta chegar na fenda, e para a corrente sumir depois.
const LANCA := 0.05
const RECOLHE := 0.12
## A fenda fica um pouco alem de onde ele vai parar.
const FOLGA := 1.6
const COR := Color(0.42, 0.2, 0.78, 0.55)

var _elos := MultiMeshInstance3D.new()
var _fenda := MeshInstance3D.new()
var _ponta := Vector3.ZERO
var _tempo := 0.0
var _solta := -1.0


func _init() -> void:
	var elo := TorusMesh.new()
	elo.inner_radius = 0.034
	elo.outer_radius = 0.074
	elo.rings = 10
	elo.ring_segments = 6
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.mesh = elo
	m.instance_count = ELOS
	for i in ELOS:
		m.set_instance_color(i, COR)
	_elos.multimesh = m
	_elos.material_override = Objetos.novo_material()
	_elos.custom_aabb = AABB(Vector3(-30, -5, -30), Vector3(60, 40, 60))
	_elos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_elos)
	var bola := SphereMesh.new()
	bola.radius = 0.5
	bola.height = 1.0
	bola.radial_segments = 16
	bola.rings = 8
	_fenda.mesh = bola
	_fenda.material_override = ApostadorVisao.escuro(0.045)
	_fenda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_fenda)
	top_level = true
	hide()


func lancar(ate: Vector3) -> void:
	_ponta = ate
	_tempo = 0.0
	_solta = -1.0
	show()


## Uma vez por quadro. `presa` enquanto ele esta sendo puxado.
func seguir(mao: Vector3, presa: bool, delta: float) -> void:
	if not visible:
		return
	_tempo += delta
	if not presa and _solta < 0.0:
		_solta = 0.0
	if _solta >= 0.0:
		_solta += delta
		if _solta >= RECOLHE:
			hide()
			return
	var quanto := clampf(_tempo / LANCA, 0.0, 1.0) if _solta < 0.0 else 1.0 - _solta / RECOLHE
	var ate := mao.lerp(_ponta, quanto)
	var linha := ate - mao
	var rumo := linha.normalized() if linha.length() > 0.01 else Vector3.UP
	var lado := rumo.cross(Vector3.UP if absf(rumo.y) < 0.9 else Vector3.RIGHT).normalized()
	var outro := rumo.cross(lado)
	var m := _elos.multimesh
	var n := mini(ELOS, ceili(linha.length() / PASSO))
	m.visible_instance_count = n
	for i in n:
		# Elos em pe e deitados, um dentro do outro. O anel nasce deitado em XZ.
		var a := lado if i % 2 else outro
		var treme := outro * sin(i * 0.9 - _tempo * 60.0) * 0.05 * (1.0 - quanto)
		m.set_instance_transform(i, Transform3D(Basis(rumo * 1.45, a, rumo.cross(a)), mao + rumo * PASSO * (i + 0.5) + treme))
	var abre := clampf(_tempo / 0.08, 0.0, 1.0) if _solta < 0.0 else 1.0 - _solta / RECOLHE
	_fenda.global_transform = Transform3D(Basis(lado * 0.55, rumo * 0.16, outro * 0.55).scaled(Vector3.ONE * maxf(abre, 0.01)), _ponta)
