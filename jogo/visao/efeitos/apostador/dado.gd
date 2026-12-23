class_name DadoVisao
extends EfeitoVisao
## Dado de sombra. Rola, assenta com a face certa para cima e so entao mostra o numero, grande, com o que ele faz.

const NOMES := ["", "AZAR", "PRESSA", "CURA", "CARTAS", "EXPLOSÃO", "BURACO"]
## Metade do lado, desenhado um pouco maior do que nas regras para ser visto de longe.
const MEIO := 0.27
const PONTO := 0.055
const LONGE := 0.13
## Onde fica cada ponto na face, por numero.
const PONTOS := [[], [Vector2.ZERO], [Vector2(-1, 1), Vector2(1, -1)], [Vector2(-1, 1), Vector2.ZERO, Vector2(1, -1)],
		[Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1)],
		[Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1), Vector2.ZERO],
		[Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0)]]
## Lado de cada numero; os opostos somam 7.
const LADOS := [Vector3.ZERO, Vector3.UP, Vector3.BACK, Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.DOWN]

static var _malha: ArrayMesh
static var _tinta: StandardMaterial3D

var _dado := novo()
var _numero := Label3D.new()
var _nome := Label3D.new()
var _eixo := Vector3.RIGHT
var _mostrando := 0.0


static func novo() -> MeshInstance3D:
	if _malha == null:
		_malha = _fazer()
		_tinta = ApostadorVisao.tinta()
		_tinta.next_pass = ApostadorVisao.contorno(0.03)
	var m := MeshInstance3D.new()
	m.mesh = _malha
	m.material_override = _tinta
	return m


func montar() -> void:
	add_child(_dado)
	for l: Label3D in [_numero, _nome]:
		l.font = Estilo.fonte()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.modulate = ApostadorVisao.NUMERO
		l.outline_modulate = Color(0.16, 0.04, 0.32)
		add_child(l)
	_numero.font_size = 190
	_numero.outline_size = 60
	_numero.render_priority = 6
	_numero.outline_render_priority = 5
	_nome.font_size = 62
	_nome.outline_size = 30
	_nome.render_priority = 6
	_nome.outline_render_priority = 5


func nascer(e: Efeito, _cor: Color) -> void:
	_mostrando = 0.0
	_numero.hide()
	_nome.hide()
	_dado.scale = Vector3.ONE
	_dado.basis = Basis.from_euler(Vector3(randf(), randf(), randf()) * TAU)
	_eixo = Vector3(e.velocidade.z, 0.4, -e.velocidade.x).normalized()


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = Vector3(onde.x, maxf(onde.y + MEIO - e.raio, MEIO), onde.z)
	# Sai pequeno da mao: inteiro, ele taparia o lutador da camera.
	scale = Vector3.ONE * lerpf(0.35, 1.0, smoothstep(2.0, 18.0, e.idade)) if not e.parado else Vector3.ONE
	if not e.parado:
		_dado.basis = Basis(_eixo, (6.0 + e.velocidade.length() * 1.6) * delta) * _dado.basis
		if EfeitosPoder.as_vezes(35.0, delta):
			casa.baforadas.soltar(position, Vector3.UP * 0.4, ApostadorVisao.FUMACA, ApostadorVisao.SOMBRA, 0.2, 0.04, 0.35)
		return
	# A face sorteada vira para cima, com um pulinho quando o numero aparece.
	var certo := Basis(Quaternion(LADOS[e.numero], Vector3.UP)) if e.numero != 6 else Basis(Vector3.RIGHT, PI)
	_dado.basis = Basis(_dado.basis.get_rotation_quaternion().slerp(certo.get_rotation_quaternion(), 1.0 - exp(-22.0 * delta)))
	if _mostrando == 0.0:
		_numero.text = str(e.numero)
		_nome.text = NOMES[e.numero]
		_numero.show()
		_nome.show()
	_mostrando += delta
	var salto := 1.0 + 0.9 * exp(-_mostrando * 13.0) * cos(_mostrando * 26.0)
	# De longe o numero cresce, para continuar legivel do outro lado da arena.
	var camera := get_viewport().get_camera_3d()
	var longe := clampf(camera.global_position.distance_to(global_position) / 9.0, 0.45, 2.2) if camera else 1.0
	_numero.pixel_size = 0.0055 * longe * salto
	_nome.pixel_size = 0.0055 * longe
	_numero.position = Vector3.UP * (0.3 + 0.85 * longe)
	_nome.position = Vector3.UP * (0.3 + 0.12 * longe)


func sair(_delta: float) -> bool:
	casa.baforadas.estourar(8, position, Vector3.UP * 0.5, 1.0, 4.5, ApostadorVisao.BORDA, ApostadorVisao.SOMBRA, 0.32, 0.35)
	return false


static func _fazer() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for n in range(1, 7):
		var fora: Vector3 = LADOS[n]
		var lado := Vector3.UP if absf(fora.y) < 0.5 else Vector3.RIGHT
		var outro := fora.cross(lado)
		_quadro(st, fora * MEIO, lado * MEIO, outro * MEIO, ApostadorVisao.BORDA)
		_quadro(st, fora * (MEIO + 0.003), lado * MEIO * 0.88, outro * MEIO * 0.88, Color(0.12, 0.05, 0.22))
		for p: Vector2 in PONTOS[n]:
			var meio := fora * (MEIO + 0.007) + (lado * p.x + outro * p.y) * LONGE
			_quadro(st, meio, (lado + outro) * PONTO * 0.8, (outro - lado) * PONTO * 0.8, ApostadorVisao.NUMERO)
	return st.commit()


static func _quadro(st: SurfaceTool, meio: Vector3, a: Vector3, b: Vector3, cor: Color) -> void:
	st.set_color(cor)
	for v: Vector3 in [a + b, a - b, -a - b, a + b, -a - b, b - a]:
		st.set_normal((meio + v).normalized())
		st.add_vertex(meio + v)
