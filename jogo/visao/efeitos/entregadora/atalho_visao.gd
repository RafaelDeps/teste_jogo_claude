class_name AtalhoVisao
extends EfeitoVisao
## Alfinete de mapa em cima do lugar marcado. Gira devagar, e depressa quando ela esta para voltar.

const ALTO := 0.55
const LARGO := 0.36
const GROSSO := 0.05
const ESCURO := Color(0.09, 0.08, 0.13)

static var _malha: ArrayMesh

var _pino := MeshInstance3D.new()
var _mat := StandardMaterial3D.new()
var _aro := AvisoChao.new()
var _gira := 0.0
var _some := 0.0


func montar() -> void:
	if _malha == null:
		_malha = _fazer()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.vertex_color_use_as_albedo = true
	_mat.vertex_color_is_srgb = true
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_pino.mesh = _malha
	_pino.material_override = _mat
	_pino.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_pino)
	add_child(_aro)


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao
	_some = 0.16
	_mat.albedo_color = cor.lightened(0.15)
	_aro.marcar(e.raio * 1.5, cor)
	casa.baforadas.estourar(14, e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.5, 1.2, 5.0, Color.WHITE, cor, 0.09, 0.35)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	var dona := casa._luta.lutadores[e.dono]
	var voltando := dona.golpe_atual == e.golpe.filho
	_gira += delta * (22.0 if voltando else 2.6)
	var t := e.idade / 60.0
	# Cai espetando e quica uma vez.
	var cai := 1.6 * maxf(0.0, 1.0 - t / 0.12)
	var pula := absf(sin(t * 3.0)) * 0.12
	_pino.position = Vector3.UP * (0.12 + cai + pula)
	_pino.basis = Basis(Vector3.UP, _gira) * Basis.from_scale(Vector3.ONE * (1.35 if voltando else 1.0))
	# O circulo esvazia com o tempo que falta.
	_aro.encher(float(e.passos_restantes) / e.golpe.efeito_passos)
	if voltando:
		var de := casa.bonecos[e.dono].global_position + Vector3.UP * randf_range(0.2, 1.5)
		var ate := onde + Vector3.UP * randf_range(0.2, 1.2)
		casa.baforadas.soltar(de.lerp(ate, randf()), (ate - de) * 1.6, Color.WHITE, casa.cores[e.dono], 0.07, 0.01, 0.2)


func sair(delta: float) -> bool:
	_some -= delta
	_pino.position.y += delta * 6.0
	_pino.scale = Vector3.ONE * maxf(0.01, _some / 0.16)
	_aro.hide()
	return _some > 0.0


static func _fazer() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gota := PackedVector2Array([Vector2.ZERO])
	for i in 25:
		gota.append(Vector2(0, ALTO + LARGO * 0.35) + Vector2.from_angle(lerpf(-0.45, PI + 0.45, i / 24.0)) * LARGO)
	var olho := PackedVector2Array()
	for i in 18:
		olho.append(Vector2(0, ALTO + LARGO * 0.35) + Vector2.from_angle(TAU * i / 18.0) * LARGO * 0.42)
	for frente: float in [1.0, -1.0]:
		_leque(st, gota, frente * GROSSO, Color.WHITE)
		_leque(st, olho, frente * (GROSSO + 0.006), ESCURO)
	st.set_color(Color(0.62, 0.62, 0.62))
	for i in gota.size():
		var a := gota[i]
		var b := gota[(i + 1) % gota.size()]
		for p: Vector3 in [Vector3(a.x, a.y, GROSSO), Vector3(b.x, b.y, GROSSO), Vector3(b.x, b.y, -GROSSO), Vector3(a.x, a.y, GROSSO), Vector3(b.x, b.y, -GROSSO), Vector3(a.x, a.y, -GROSSO)]:
			st.add_vertex(p)
	return st.commit()


static func _leque(st: SurfaceTool, pontos: PackedVector2Array, z: float, cor: Color) -> void:
	st.set_color(cor)
	var volta := range(1, pontos.size() - 1)
	for t: int in volta:
		for p: Vector2 in ([pontos[0], pontos[t + 1], pontos[t]] if z > 0.0 else [pontos[0], pontos[t], pontos[t + 1]]):
			st.add_vertex(Vector3(p.x, p.y, z))
