class_name ArenaCrua
extends Node3D
## Arena provisoria: chao, muro e luz. Serve so para julgar a luta (T041).

const RAIO := 12.0


func _ready() -> void:
	_chao(RAIO, 0.0, Color(0.80, 0.62, 0.42))
	# Fundo atras do muro, para nao aparecer ceu entre ele e a arquibancada.
	_chao(RAIO + 3.0, -0.05, Color(0.45, 0.30, 0.21))
	_anel(9.8, 10.1, Color(0.16, 0.55, 0.53))
	_anel(5.8, 6.1, Color(0.90, 0.60, 0.15))
	_anel(2.3, 2.6, Color(0.16, 0.55, 0.53))
	_muro()
	for i in 6:
		_degrau(RAIO + 0.6 + i * 1.4, 1.5 + i * 0.8)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-55, 40, 0)
	sol.light_color = Color(1.0, 0.93, 0.82)
	sol.light_energy = 1.1
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 45.0
	add_child(sol)
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color(0.33, 0.62, 0.64)
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.72, 0.66, 0.78)
	ambiente.ambient_light_energy = 0.55
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	add_child(mundo)


func _chao(raio: float, altura: float, cor: Color) -> void:
	var disco := CylinderMesh.new()
	disco.top_radius = raio
	disco.bottom_radius = raio
	disco.height = 0.4
	disco.radial_segments = 96
	_malha(disco, cor).position.y = altura - 0.2


## Faixa pintada no chao: um triz acima dele, sem sombra.
func _anel(dentro: float, fora: float, cor: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for i in 96:
		var a := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 96)
		var b := Vector3.FORWARD.rotated(Vector3.UP, (i + 1) * TAU / 96)
		for v: Vector3 in [a * dentro, b * fora, a * fora, a * dentro, b * dentro, b * fora]:
			st.add_vertex(v)
	var m := _malha(st.commit(), cor)
	m.position.y = 0.006
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## So a face de dentro e desenhada, para a camera poder ficar atras dele.
func _muro() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 48:
		var a := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 48)
		var b := Vector3.FORWARD.rotated(Vector3.UP, (i + 1) * TAU / 48)
		var cor := Color(0.62, 0.42, 0.28) if i % 2 == 0 else Color(0.55, 0.36, 0.24)
		st.set_color(cor)
		st.set_normal(-(a + b).normalized())
		var ac := a * RAIO + Vector3.UP * 2.1
		var bc := b * RAIO + Vector3.UP * 2.1
		for v: Vector3 in [a * RAIO, b * RAIO, bc, a * RAIO, bc, ac]:
			st.add_vertex(v)
	var m := _malha(st.commit(), Color.WHITE)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(m.material_override as StandardMaterial3D).vertex_color_use_as_albedo = true


func _degrau(raio: float, altura: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 64:
		var a := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 64)
		var b := Vector3.FORWARD.rotated(Vector3.UP, (i + 1) * TAU / 64)
		var cima := Vector3.UP * altura
		var fora := raio + 1.4
		st.set_normal(Vector3.UP)
		for v: Vector3 in [a * raio + cima, b * fora + cima, a * fora + cima, a * raio + cima, b * raio + cima, b * fora + cima]:
			st.add_vertex(v)
		var sobe := Vector3.UP * (altura + 0.8)
		st.set_normal(-(a + b).normalized())
		for v: Vector3 in [a * fora + cima, b * fora + cima, b * fora + sobe, a * fora + cima, b * fora + sobe, a * fora + sobe]:
			st.add_vertex(v)
	var m := _malha(st.commit(), Color(0.66, 0.48, 0.33))
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _malha(malha: Mesh, cor: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = malha
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 1.0
	mat.metallic_specular = 0.0
	m.material_override = mat
	add_child(m)
	return m
