class_name GloboVisao
extends EfeitoVisao
## O globo da morte: a marca enche no chao, a gaiola cai do alto por cima de quem ficou, e no fim ela se abre em fogo.

const FERRO := Color(0.62, 0.6, 0.68)
const VINHO := Color(0.72, 0.1, 0.2)
## Um pouco maior que a volta dela: a roda encosta na grade por dentro.
const RAIO := KitMotoqueira.VOLTA + 0.1
const PE := 6
const DEITADOS: Array[float] = [-60.0, -32.0, 0.0, 32.0, 60.0]
## Passos da queda, e de que altura.
const CAI := 12
const ALTO := 11.0
const ABRE := 0.24

var _aviso := AvisoChao.new()
var _grade := MultiMeshInstance3D.new()
var _fechou := false
var _depois := 0.0
var _cor := Color.WHITE


func aviso() -> AvisoChao:
	return _aviso


func grade() -> Node3D:
	return _grade


func montar() -> void:
	add_child(_aviso)
	var aro := TorusMesh.new()
	aro.inner_radius = 0.982
	aro.outer_radius = 1.0
	aro.rings = 36
	aro.ring_segments = 5
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = aro
	mm.instance_count = PE + DEITADOS.size()
	for i in PE:
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, PI * i / PE) * Basis(Vector3.RIGHT, PI / 2), Vector3.ZERO))
		mm.set_instance_color(i, VINHO if i % 3 == 0 else FERRO)
	for i in DEITADOS.size():
		var a := deg_to_rad(DEITADOS[i])
		mm.set_instance_transform(PE + i, Transform3D(Basis.from_scale(Vector3(cos(a), 1.0, cos(a))), Vector3.UP * sin(a)))
		mm.set_instance_color(PE + i, VINHO if i == 2 else FERRO)
	_grade.multimesh = mm
	_grade.material_override = Objetos.novo_material()
	_grade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_grade)


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao
	_cor = cor
	_fechou = false
	_depois = 0.0
	_aviso.marcar(e.raio, cor)
	_grade.hide()


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	if e.fase == KitMotoqueira.Globo.FECHADO:
		if not _fechou:
			_fechou = true
			_aviso.hide()
			casa.baforadas.estourar(30, onde + Vector3.UP * 0.1, Vector3.UP * 0.15, 1.5, 11.0, MotoqueiraVisao.PO, MotoqueiraVisao.PO_FUNDO, 0.4, 0.55)
		# Balanca com o peso da moto passando.
		var n := e.idade - e.na_fase
		var t := TAU * n / e.golpe.intervalo
		_grade.show()
		_grade.transform = Transform3D(Basis(Vector3.RIGHT, 0.02 * sin(t)).scaled(Vector3.ONE * RAIO), Vector3(0, KitMotoqueira.VOLTA + 0.02 * sin(t * 2.0), 0))
		return
	_aviso.encher(1.0 - float(e.passos_restantes) / e.golpe.estopim)
	var cai := 1.0 - float(e.passos_restantes) / CAI
	_grade.visible = cai > 0.0
	_grade.transform = Transform3D(Basis(Vector3.UP, (1.0 - cai) * 1.5).scaled(Vector3.ONE * RAIO), Vector3(0, KitMotoqueira.VOLTA + ALTO * (1.0 - cai * cai), 0))
	if EfeitosPoder.as_vezes(40.0, delta):
		var a := randf() * TAU
		casa.baforadas.soltar(onde + Vector3(cos(a), 0.04, sin(a)) * e.raio * 0.95, Vector3.UP * randf_range(1.0, 2.6), MotoqueiraVisao.CLARA, MotoqueiraVisao.FOGO, 0.14, 0.02, 0.5, -1.0)


func sair(delta: float) -> bool:
	if _depois == 0.0:
		_aviso.hide()
		var meio := position + Vector3.UP * KitMotoqueira.VOLTA
		casa.baforadas.estourar(34 if _fechou else 14, meio, Vector3.UP * 0.1, 1.4, 14.0, MotoqueiraVisao.CLARA, MotoqueiraVisao.FOGO, 0.34, 0.5)
		casa.baforadas.estourar(14, meio, Vector3.ZERO, 1.4, 7.0, MotoqueiraVisao.PO, MotoqueiraVisao.PO_FUNDO, 0.5, 0.7)
	_depois += delta
	var k := clampf(_depois / ABRE, 0.0, 1.0)
	var grande := RAIO * (1.0 + 0.5 * k) * (1.0 if k < 0.5 else 2.0 * (1.0 - k))
	_grade.transform = Transform3D(Basis(Vector3.UP, 1.2 * k).scaled(Vector3.ONE * maxf(0.01, grande)), Vector3.UP * KitMotoqueira.VOLTA)
	return k < 1.0
