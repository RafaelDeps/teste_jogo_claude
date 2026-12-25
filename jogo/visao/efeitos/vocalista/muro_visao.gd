class_name MuroVisao
extends EfeitoVisao
## O muro da morte: o risco no chao com setas, e as duas paredes de gente que correm, batem no meio e se desfazem.

const JEITOS: Array[String] = ["fa_corre", "fa_chifre", "fa_ombro", "fa_cabelo"]
const POR_FILA := 8
const FILAS := 2
## A gente se junta atras da linha antes de sair.
const APARECE := 22.0
const SOME := 0.3

var _risco := MeshInstance3D.new()
var _mat_risco := ShaderMaterial.new()
var _gente: Array[MultiMeshInstance3D] = []
var _mat := ShaderMaterial.new()
var _lugares: Array = []
var _vao := KitVocalista.LONGE
var _tempo := 0.0
var _some := 0.0


func risco() -> MeshInstance3D:
	return _risco


## Do meio ate a frente de cada parede.
func vao() -> float:
	return _vao


func montar() -> void:
	var folha := PlaneMesh.new()
	folha.size = Vector2(KitVocalista.LONGE, KitVocalista.METADE) * 2.0
	_risco.mesh = folha
	_mat_risco.shader = load("res://jogo/visao/shaders/risco_muro.gdshader")
	_mat_risco.set_shader_parameter("medida", folha.size)
	_risco.material_override = _mat_risco
	_risco.position.y = 0.05
	_risco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_risco)
	_mat.shader = load("res://jogo/visao/shaders/vulto.gdshader")
	for i in JEITOS.size():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = Objetos.malha(JEITOS[i])
		mm.instance_count = POR_FILA * FILAS * 2 / JEITOS.size()
		var no := MultiMeshInstance3D.new()
		no.multimesh = mm
		no.material_override = _mat
		no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		no.custom_aabb = AABB(Vector3(-12, -1, -6), Vector3(24, 4, 12))
		add_child(no)
		_gente.append(no)
	# Cada um: qual jeito, qual copia, lado, lugar ao longo do risco, quanto fica para tras e tamanho.
	var quantos: Array[int] = [0, 0, 0, 0]
	for lado: float in [-1.0, 1.0]:
		for fila in FILAS:
			for i in POR_FILA:
				var j := (i * 3 + fila * 2 + (1 if lado > 0 else 0)) % JEITOS.size()
				while quantos[j] >= _gente[j].multimesh.instance_count:
					j = (j + 1) % JEITOS.size()
				var sorte := fposmod(sin((i + fila * 11.0 + lado * 5.0) * 12.9) * 43758.5, 1.0)
				var ao_longo := (i + 0.5 + 0.5 * fila * (0.5 if i < POR_FILA / 2 else -0.5) + (sorte - 0.5) * 0.35) / POR_FILA * 2.0 - 1.0
				_gente[j].multimesh.set_instance_custom_data(quantos[j], Color(sorte, 0, 0))
				_lugares.append([j, quantos[j], lado, ao_longo * (KitVocalista.METADE - 0.2), 0.45 + fila * 0.75 + sorte * 0.3, 0.92 + 0.2 * sorte])
				quantos[j] += 1


func nascer(e: Efeito, _cor: Color) -> void:
	position = e.posicao
	# X do desenho atravessa o risco; Z vai ao longo dele.
	rotation = Vector3(0, atan2(e.direcao.x, e.direcao.z), 0)
	_tempo = 0.0
	_some = SOME
	_vao = KitVocalista.LONGE
	_risco.show()
	_mat_risco.set_shader_parameter("forca", 1.0)
	_mat.set_shader_parameter("forca", 0.0)
	_por_gente()


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	_tempo += delta
	var n := e.idade - e.golpe.estopim
	_mat_risco.set_shader_parameter("cheio", clampf(float(e.idade) / e.golpe.estopim, 0.0, 1.0))
	_mat_risco.set_shader_parameter("forca", clampf(e.idade / 6.0, 0.0, 1.0) * (1.0 if n <= 0 else 0.45))
	_mat.set_shader_parameter("momento", _tempo * (0.55 if n <= 0 else 1.6))
	_mat.set_shader_parameter("forca", clampf((e.idade - e.golpe.estopim + APARECE) / APARECE, 0.0, 1.0))
	_vao = KitVocalista.frente(maxi(n, 0))
	_por_gente()
	if n > 0:
		var ao_longo := e.direcao
		var eixo := e.direcao.cross(Vector3.UP)
		for lado: float in [-1.0, 1.0]:
			if EfeitosPoder.as_vezes(60.0, delta):
				casa.baforadas.soltar(onde + eixo * lado * (_vao + 0.8) + ao_longo * randf_range(-3.3, 3.3) + Vector3.UP * 0.15, eixo * lado * 2.0 + Vector3.UP * 1.4, VocalistaVisao.PO, VocalistaVisao.PO_FUNDO, 0.3, 0.5, 0.45, 0.0)


func sair(delta: float) -> bool:
	_some -= delta
	_risco.hide()
	_vao = 0.0
	_mat.set_shader_parameter("forca", maxf(0.0, _some / SOME) * 0.8)
	_por_gente()
	return _some > 0.0


func _por_gente() -> void:
	for p: Array in _lugares:
		var fica := (_vao + float(p[4])) * float(p[2])
		# Cada um olha para o meio.
		var gira := Basis(Vector3.UP, PI / 2 * float(p[2]))
		_gente[p[0]].multimesh.set_instance_transform(p[1], Transform3D(gira.scaled(Vector3.ONE * float(p[5])), Vector3(fica, 0, p[3])))
