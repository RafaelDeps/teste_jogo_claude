class_name ExplosaoSombraVisao
extends EfeitoVisao
## Circulo no chao que enche e depois uma coluna de sombra. O estouro so vem se a explosao aconteceu.

const DURA := 0.32

var _aviso := AvisoChao.new()
var _coluna := MeshInstance3D.new()
var _aconteceu := false
var _idade := 0.0


func montar() -> void:
	add_child(_aviso)
	_coluna.mesh = _chama()
	_coluna.material_override = ApostadorVisao.escuro(0.09)
	_coluna.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_coluna)


func nascer(e: Efeito, _cor: Color) -> void:
	position = e.posicao
	_aviso.marcar(e.raio, ApostadorVisao.BORDA)
	_coluna.hide()
	_aconteceu = false
	_idade = 0.0


func viver(e: Efeito, _onde: Vector3, delta: float) -> void:
	_aviso.encher(float(e.idade) / e.golpe.preparo)
	_aconteceu = e.idade >= e.golpe.preparo
	if EfeitosPoder.as_vezes(70.0, delta):
		var a := randf() * TAU
		var de := e.posicao + Vector3(cos(a), 0.05, sin(a)) * e.raio * sqrt(randf())
		casa.baforadas.soltar(de, Vector3.UP * 3.0, ApostadorVisao.FUMACA, ApostadorVisao.SOMBRA, 0.22, 0.05, 0.4, -3.0)


## Coroa de lascas em pe, umas atras das outras: um estouro parado, com base 1 e altura 1.
static func _chama() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for volta: Array in [[1.0, 11, 0.62, 0.0], [0.62, 7, 1.0, 0.3], [0.3, 4, 0.85, 0.7]]:
		var n: int = volta[1]
		for i in n:
			var meio: float = TAU * i / n + volta[3]
			var fora := Vector3(cos(meio), 0, sin(meio))
			var lado: Vector3 = fora.cross(Vector3.UP) * volta[0] * PI / n * 1.25
			var raiz: Vector3 = fora * volta[0] * 0.75
			var alto: float = volta[2] * (1.0 if i % 2 else 0.68)
			var ponta: Vector3 = fora * volta[0] * 1.2 + Vector3.UP * alto + lado * 0.4
			var cantos := [raiz - lado, raiz + fora * 0.22, raiz + lado, raiz - fora * 0.22]
			for j in 4:
				var a: Vector3 = cantos[j]
				var b: Vector3 = cantos[(j + 1) % 4]
				for v: Vector3 in [a, b, ponta]:
					st.set_normal((v - raiz + Vector3.UP * 0.01).normalized())
					st.add_vertex(v)
	return st.commit()


func sair(delta: float) -> bool:
	if not _aconteceu:
		return false
	if _idade == 0.0:
		_aviso.hide()
		_coluna.show()
		for i in 26:
			var a := randf() * TAU
			var rumo := Vector3(cos(a), randf_range(0.5, 2.4), sin(a))
			casa.baforadas.soltar(position + Vector3(rumo.x, 0.2, rumo.z), rumo * 5.5, ApostadorVisao.BORDA if i % 3 else ApostadorVisao.NUMERO,
					ApostadorVisao.SOMBRA, randf_range(0.3, 0.6), 0.08, 0.55, 5.0)
	_idade += delta
	var t := minf(1.0, _idade / DURA)
	var alto := 3.4 * (1.0 - pow(1.0 - minf(1.0, t * 2.5), 3.0))
	var largo := 1.7 * (1.0 - t * t)
	_coluna.scale = Vector3(maxf(largo, 0.01), maxf(alto, 0.01), maxf(largo, 0.01))
	return t < 1.0
