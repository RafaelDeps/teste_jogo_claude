class_name CartaVisao
extends EfeitoVisao
## Carta de sombra: gira deitada no ar e deixa um rastro. O estouro no contato e do ApostadorVisao.

const MEIA := Vector2(0.2, 0.29)
const CANTO := 0.07
const BORDA := 0.035

static var _malha: ArrayMesh
static var _tinta: StandardMaterial3D

var _carta := nova()


## Uma carta em pe, de frente para +Z e para -Z.
static func nova() -> MeshInstance3D:
	if _malha == null:
		_malha = _fazer()
		_tinta = ApostadorVisao.tinta()
	var m := MeshInstance3D.new()
	m.mesh = _malha
	m.material_override = _tinta
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


func montar() -> void:
	add_child(_carta)


func nascer(_e: Efeito, _cor: Color) -> void:
	_carta.basis = Basis.from_euler(Vector3(-0.75, 0, randf() * TAU)).scaled(Vector3.ONE * 1.7)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	if e.velocidade.length() > 0.1:
		look_at(onde + e.velocidade)
	_carta.rotate_object_local(Vector3.BACK, 26.0 * delta)
	if e.idade > 3 and EfeitosPoder.as_vezes(30.0, delta):
		casa.baforadas.soltar(onde, -e.velocidade * 0.06, ApostadorVisao.BORDA, ApostadorVisao.SOMBRA, 0.13, 0.03, 0.25)


func sair(_delta: float) -> bool:
	casa.baforadas.estourar(3, position, Vector3.UP * 0.3, 1.0, 2.5, ApostadorVisao.FUMACA, ApostadorVisao.SOMBRA, 0.2, 0.3)
	return false


static func _fazer() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var losango := PackedVector2Array([Vector2(0, 0.17), Vector2(-0.1, 0), Vector2(0, -0.17), Vector2(0.1, 0)])
	var camadas := [[_contorno(MEIA, CANTO), ApostadorVisao.BORDA], [_contorno(MEIA - Vector2.ONE * BORDA, CANTO - 0.02), ApostadorVisao.SOMBRA],
			[losango, ApostadorVisao.NUMERO]]
	for frente: float in [1.0, -1.0]:
		for i in camadas.size():
			var pontos: PackedVector2Array = camadas[i][0]
			st.set_color((camadas[i][1] as Color))
			for t in range(1, pontos.size() - 1):
				for p: Vector2 in [pontos[0], pontos[t], pontos[t + 1]]:
					st.add_vertex(Vector3(p.x, p.y, frente * (0.004 + i * 0.006)))
	return st.commit()


static func _contorno(meia: Vector2, canto: float) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	var cantos := [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]
	for i in 4:
		var centro: Vector2 = cantos[i] * (meia - Vector2.ONE * canto)
		for j in 4:
			pontos.append(centro + Vector2.from_angle(PI / 2 * (i + j / 3.0)) * canto)
	return pontos
