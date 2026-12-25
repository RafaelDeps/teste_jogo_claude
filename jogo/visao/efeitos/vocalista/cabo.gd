class_name Cabo
extends MultiMeshInstance3D
## Cabo do microfone: gomos curtos ao longo de uma curva. A ponta diz para onde ele aponta.

const GOMOS := 22

var ponta := Vector3.ZERO
var rumo := Vector3.FORWARD


func _init(cor: Color, grosso := 0.016) -> void:
	var gomo := CylinderMesh.new()
	gomo.top_radius = grosso
	gomo.bottom_radius = grosso
	gomo.height = 1.0
	gomo.radial_segments = 6
	gomo.rings = 0
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = gomo
	multimesh.instance_count = GOMOS
	for i in GOMOS:
		multimesh.set_instance_color(i, cor)
	material_override = Objetos.novo_material()
	custom_aabb = AABB(Vector3(-30, -5, -30), Vector3(60, 40, 60))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	hide()


## `curva` diz o ponto de cada fracao, de 0 (mao) a 1 (microfone).
func estender(curva: Callable) -> void:
	var antes: Vector3 = curva.call(0.0)
	for i in GOMOS:
		var agora: Vector3 = curva.call((i + 1.0) / GOMOS)
		var linha := agora - antes
		var y := linha.normalized() if linha.length() > 0.001 else Vector3.DOWN
		var x := y.cross(Vector3.UP if absf(y.y) < 0.9 else Vector3.RIGHT).normalized()
		multimesh.set_instance_transform(i, Transform3D(Basis(x, y * maxf(0.001, linha.length() * 1.15), x.cross(y)), (antes + agora) / 2.0))
		rumo = y
		antes = agora
	ponta = antes
	show()
