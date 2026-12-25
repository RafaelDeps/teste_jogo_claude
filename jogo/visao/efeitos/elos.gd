class_name Elos
extends MultiMeshInstance3D
## Corrente de elos ao longo de uma curva: em pe e deitados, um dentro do outro.

const PASSO := 0.1

var _cabem := 0


func _init(cabem: int, cor: Color, grosso := 1.0) -> void:
	_cabem = cabem
	var elo := TorusMesh.new()
	elo.inner_radius = 0.03 * grosso
	elo.outer_radius = 0.062 * grosso
	elo.rings = 10
	elo.ring_segments = 6
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = elo
	multimesh.instance_count = cabem
	for i in cabem:
		multimesh.set_instance_color(i, cor)
	material_override = Objetos.novo_material()
	custom_aabb = AABB(Vector3(-30, -5, -30), Vector3(60, 40, 60))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	hide()


## `curva` diz o ponto de cada fracao, de 0 (mao) a 1 (ponta). Devolve onde ficou a ponta.
func estender(curva: Callable, comprimento: float) -> Vector3:
	var n := clampi(ceili(comprimento / PASSO), 2, _cabem)
	multimesh.visible_instance_count = n
	var antes: Vector3 = curva.call(0.0)
	for i in n:
		var agora: Vector3 = curva.call((i + 1.0) / n)
		var rumo := (agora - antes).normalized() if agora.distance_to(antes) > 0.001 else Vector3.DOWN
		var lado := rumo.cross(Vector3.UP if absf(rumo.y) < 0.9 else Vector3.RIGHT).normalized()
		var a := lado if i % 2 else rumo.cross(lado)
		multimesh.set_instance_transform(i, Transform3D(Basis(rumo * maxf(1.45, antes.distance_to(agora) * 11.0), a, rumo.cross(a)), (antes + agora) / 2.0))
		antes = agora
	show()
	return antes
