class_name CorteVisao
extends EfeitoVisao
## Lamina de sombra deitada, em meia-lua. A largura desenhada e a mesma que fere.

const PARTES := 24

static var _malha: ArrayMesh
static var _tinta: StandardMaterial3D

var _lamina := nova()


## Meia-lua de 1 m para cada lado, com a ponta para -Z.
static func nova() -> MeshInstance3D:
	if _malha == null:
		_malha = _fazer()
		_tinta = ApostadorVisao.tinta()
		_tinta.next_pass = ApostadorVisao.contorno(0.045)
	var m := MeshInstance3D.new()
	m.mesh = _malha
	m.material_override = _tinta
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


func montar() -> void:
	add_child(_lamina)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	if e.velocidade.length() > 0.1:
		look_at(onde + e.velocidade)
	var meia := e.golpe.meia_largura + e.raio
	_lamina.scale = Vector3(meia * minf(1.0, 0.5 + e.idade * 0.2), 1.0, 1.0)
	for i in 2:
		if EfeitosPoder.as_vezes(60.0, delta):
			var lado := randf_range(-1, 1)
			var de := onde + basis.x * lado * meia + basis.z * (0.3 + lado * lado * 0.6)
			casa.baforadas.soltar(de, -e.velocidade * 0.05 + Vector3.UP * 0.5, ApostadorVisao.FUMACA, ApostadorVisao.SOMBRA, 0.28, 0.04, 0.35)


func sair(_delta: float) -> bool:
	for i in 7:
		var de := position + basis.x * lerpf(-1.4, 1.4, i / 6.0)
		casa.baforadas.estourar(2, de, -basis.z * 0.4, 0.8, 4.0, ApostadorVisao.BORDA, ApostadorVisao.SOMBRA, 0.26, 0.3)
	return false


static func _fazer() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in PARTES:
		var a := _fatia(-1.0 + 2.0 * i / PARTES)
		var b := _fatia(-1.0 + 2.0 * (i + 1) / PARTES)
		# Fio claro na frente, costas escuras, em cima e embaixo.
		for k in 4:
			var cor_a: Color = ApostadorVisao.NUMERO if k in [0, 3] else ApostadorVisao.SOMBRA
			for v: Array in [[a[k], k], [b[k], k], [b[(k + 1) % 4], k + 1], [a[k], k], [b[(k + 1) % 4], k + 1], [a[(k + 1) % 4], k + 1]]:
				var na_ponta: bool = v[1] % 4 == 0
				# Fio branco na frente, cume escuro, costas acesas para quem ve de tras.
				st.set_color(cor_a if na_ponta else (ApostadorVisao.FUMACA if v[1] % 4 == 2 else ApostadorVisao.SOMBRA))
				st.set_normal((v[0] as Vector3 - Vector3((v[0] as Vector3).x, 0, a[4].z)).normalized())
				st.add_vertex(v[0])
	return st.commit()


## Corte transversal: fio, cume, costas, barriga e o centro.
static func _fatia(x: float) -> Array[Vector3]:
	var cheio := 1.0 - x * x
	var frente := 0.55 - cheio * 0.85
	var tras := 0.6 - cheio * 0.35
	var meio := lerpf(frente, tras, 0.35)
	return [Vector3(x, 0, frente), Vector3(x, 0.17 * cheio, meio), Vector3(x, 0, tras), Vector3(x, -0.17 * cheio, meio), Vector3(x, 0, meio)]
