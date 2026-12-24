class_name BuracoNegroVisao
extends EfeitoVisao
## Bola preta com aro aceso, sombra correndo para dentro e, no chao, ate onde ela puxa.

const FECHA := 0.18

var _bola := MeshInstance3D.new()
var _aro := MeshInstance3D.new()
var _alcance := MeshInstance3D.new()
var _idade := 0.0
var _saindo := 0.0
var _raio := 1.0


func montar() -> void:
	var b := SphereMesh.new()
	b.radius = 1.0
	b.height = 2.0
	b.radial_segments = 28
	b.rings = 14
	_bola.mesh = b
	_bola.material_override = ApostadorVisao.escuro(0.07)
	_aro.mesh = _anel(1.25, 1.62)
	_alcance.mesh = _anel(0.965, 1.0)
	_alcance.top_level = true
	for m: MeshInstance3D in [_aro, _alcance]:
		m.material_override = ApostadorVisao.tinta()
	for m: MeshInstance3D in [_bola, _aro, _alcance]:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)


func nascer(e: Efeito, _cor: Color) -> void:
	position = e.posicao
	_idade = 0.0
	_saindo = 0.0
	_raio = e.raio
	_alcance.visible = true


func viver(e: Efeito, _onde: Vector3, delta: float) -> void:
	_idade += delta
	var abre := clampf(float(e.idade) / e.golpe.preparo, 0.0, 1.0)
	_tamanho(abre * abre)
	_alcance.global_transform = Transform3D(Basis.from_scale(Vector3(1, 1, 1) * e.golpe.distancia * lerpf(0.3, 1.0, abre)), Vector3(position.x, e.posicao.y - e.golpe.altura + 0.05, position.z))
	var alcance := e.golpe.distancia * (1.0 if abre >= 1.0 else 0.5)
	for i in 3:
		if EfeitosPoder.as_vezes(55.0, delta):
			var a := randf() * TAU
			var fora := Vector3(cos(a), randf_range(-0.12, 0.25), sin(a))
			var de := position + fora * alcance * randf_range(0.45, 0.95)
			var giro := Vector3(-fora.z, 0, fora.x) * 2.0
			casa.baforadas.soltar(de, (position - de) * 2.6 + giro, ApostadorVisao.BORDA, ApostadorVisao.SOMBRA, 0.2, 0.05, 0.5)


func sair(delta: float) -> bool:
	if _saindo == 0.0:
		_alcance.hide()
		casa.baforadas.estourar(16, position, Vector3.UP * 0.2, 1.0, 9.0, ApostadorVisao.BORDA, ApostadorVisao.SOMBRA, 0.4, 0.4)
	_saindo += delta
	_tamanho(maxf(0.0, 1.0 - _saindo / FECHA))
	return _saindo < FECHA


func _tamanho(quanto: float) -> void:
	var treme := 1.0 + 0.05 * sin(_idade * 31.0)
	_bola.scale = Vector3.ONE * maxf(0.01, _raio * quanto * treme)
	_aro.basis = (Basis(Vector3.RIGHT, 0.42) * Basis(Vector3.UP, _idade * 5.0)).scaled(Vector3.ONE * maxf(0.01, _raio * quanto))


## Anel chato, claro num lado e escuro no outro para o giro aparecer.
static func _anel(dentro: float, fora: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 64:
		var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 64)
		var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 1) / 64)
		st.set_color(ApostadorVisao.BORDA if (i / 8) % 2 else ApostadorVisao.FUMACA)
		for v: Vector3 in [a * dentro, a * fora, b * fora, a * dentro, b * fora, b * dentro]:
			st.add_vertex(v)
	return st.commit()
