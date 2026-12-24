class_name CondicoesVisao
extends KitVisao
## O que esta grudado em quem luta: marcado, lento e envenenado. Vale para qualquer lutador que cause.

const MARCA := Color(1.0, 0.9, 0.62)
const GELO := Color(0.7, 0.9, 1.0)
const NEVE := Color(0.96, 1.0, 1.0)
const VENENO := Color(0.55, 0.95, 0.25)
const VENENO_ESCURO := Color(0.12, 0.35, 0.12)

var _sinais: Array[Node3D] = []


## Tres riscos de garra que flutuam sobre a cabeca do marcado.
func sinal(quem: int) -> Node3D:
	return _sinais[quem]


func montar(em: EfeitosPoder) -> void:
	super(em)
	for i in LUGARES:
		var s := Node3D.new()
		s.top_level = true
		for k in 3:
			var risco := MeshInstance3D.new()
			risco.mesh = _garra()
			risco.material_override = _luz()
			risco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			risco.position = Vector3((k - 1) * 0.13, -absf(k - 1) * 0.04, 0)
			s.add_child(risco)
		s.hide()
		em.add_child(s)
		_sinais.append(s)


func limpar() -> void:
	for s in _sinais:
		s.hide()


func acompanhar(l: Lutador, _luta: Luta, tempo: float, delta: float) -> void:
	var boneco := casa.bonecos[l.indice]
	var s := _sinais[l.indice]
	s.visible = l.marca > 0 and boneco.visible
	if s.visible:
		var camera := casa.get_viewport().get_camera_3d()
		var onde := boneco.global_position + Vector3.UP * (2.25 + sin(tempo * 5.0) * 0.05)
		var olha := (camera.global_position - onde) * Vector3(1, 0, 1) if camera else Vector3.BACK
		# No fim da marca ele pisca.
		var tamanho := 1.0 if l.marca > 60 or int(tempo * 12.0) % 2 == 0 else 0.6
		s.global_transform = Transform3D(Basis.looking_at(-olha.normalized() if olha.length() > 0.1 else Vector3.FORWARD).scaled(Vector3.ONE * tamanho), onde)
	var b := casa.baforadas
	var corpo := boneco.global_position + Vector3(randf_range(-0.35, 0.35), randf_range(0.05, 1.2), randf_range(-0.35, 0.35))
	if l.lento > 0 and EfeitosPoder.as_vezes(24.0, delta):
		b.soltar(corpo * Vector3(1, 0, 1) + Vector3.UP * (boneco.global_position.y + randf_range(0.05, 0.5)), Vector3.UP * 0.3, NEVE, GELO, 0.17, 0.03, 0.5, 1.0)
	if l.veneno_vezes > 0 and EfeitosPoder.as_vezes(20.0, delta):
		b.soltar(corpo, Vector3.UP * 1.1, VENENO, VENENO_ESCURO, 0.13, 0.04, 0.6, -1.0)


static func _garra() -> Mesh:
	var m := SurfaceTool.new()
	m.begin(Mesh.PRIMITIVE_TRIANGLES)
	var altos := [0.2, 0.1, 0.0, -0.1, -0.2]
	for i in 4:
		var a := 0.036 * (1.0 - pow(absf(i - 2) / 2.0, 2.0))
		var c := 0.036 * (1.0 - pow(absf(i - 1) / 2.0, 2.0))
		var de := Vector3(0.05 * altos[i] / 0.2, altos[i], 0)
		var ate := Vector3(0.05 * altos[i + 1] / 0.2, altos[i + 1], 0)
		for v: Vector3 in [de + Vector3.LEFT * a, de + Vector3.RIGHT * a, ate + Vector3.RIGHT * c, de + Vector3.LEFT * a, ate + Vector3.RIGHT * c, ate + Vector3.LEFT * c]:
			m.set_normal(Vector3.BACK)
			m.add_vertex(v)
	return m.commit()


static func _luz() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = MARCA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
