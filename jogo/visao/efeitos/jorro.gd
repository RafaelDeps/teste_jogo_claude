class_name Jorro
extends MeshInstance3D
## Jato que liga dois pontos do mundo.

var _mat := ShaderMaterial.new()


func _init() -> void:
	var tubo := CylinderMesh.new()
	tubo.top_radius = 1.0
	tubo.bottom_radius = 1.0
	tubo.height = 1.0
	tubo.rings = 40
	tubo.radial_segments = 10
	# O cilindro nasce em Y; o shader quer Z de 0 a 1, e espelha o X: sem espelhar aqui, o jato sai pelo avesso, todo escuro.
	var st := SurfaceTool.new()
	st.append_from(tubo, 0, Transform3D(Basis.from_scale(Vector3(-1, 1, 1)) * Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, 0.5)))
	mesh = st.commit()
	_mat.shader = load("res://jogo/visao/shaders/jorro.gdshader")
	material_override = _mat
	custom_aabb = AABB(Vector3(-30, -5, -30), Vector3(60, 40, 60))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	hide()


func pintar(claro: Color, cor: Color, escuro: Color) -> void:
	_mat.set_shader_parameter("claro", claro)
	_mat.set_shader_parameter("cor", cor)
	_mat.set_shader_parameter("escuro", escuro)


func ligar(de: Vector3, ate: Vector3, grossura: float, onda: float) -> void:
	_mat.set_shader_parameter("de", de)
	_mat.set_shader_parameter("ate", ate)
	_mat.set_shader_parameter("grossura", grossura)
	_mat.set_shader_parameter("onda", onda)
	show()
