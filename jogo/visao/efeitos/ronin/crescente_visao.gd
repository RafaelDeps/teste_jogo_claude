class_name CrescenteVisao
extends EfeitoVisao
## Meia-lua de luz que vai e volta. A largura desenhada e a mesma que corta.

const PARTES := 24
const VIRA := 11.0

static var _malha: ArrayMesh

var _lua := MeshInstance3D.new()
var _mat := StandardMaterial3D.new()
var _giro := 0.0
var _cor := Color.WHITE
var _some := 0.0


func meia_largura() -> float:
	return _lua.scale.x


func montar() -> void:
	if _malha == null:
		_malha = _fazer()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.vertex_color_use_as_albedo = true
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_lua.mesh = _malha
	_lua.material_override = _mat
	_lua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_lua)


func nascer(e: Efeito, cor: Color) -> void:
	_cor = cor
	_some = 0.12
	_mat.albedo_color = Color(cor.lightened(0.15) * 1.3, 1.0)
	_giro = atan2(-e.velocidade.x, -e.velocidade.z)
	viver(e, e.posicao, 0.0)
	casa.baforadas.estourar(10, e.posicao, e.velocidade.normalized() * 0.5, 0.9, 7.0, Color.WHITE, cor, 0.11, 0.25)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	# Na volta ela da meia-volta no ar em vez de pular de lado.
	_giro = lerp_angle(_giro, atan2(-e.velocidade.x, -e.velocidade.z), 1.0 - exp(-VIRA * delta))
	rotation = Vector3(0, _giro, sin(e.idade * 0.5) * 0.08)
	var meia := e.golpe.meia_largura + e.raio
	_lua.scale = Vector3(meia, 1.0, 1.15)
	for i in 2:
		if EfeitosPoder.as_vezes(45.0, delta):
			var lado := randf_range(-1, 1)
			casa.baforadas.soltar(onde + basis.x * lado * meia + basis.z * (0.2 + lado * lado * 0.7), -e.velocidade * 0.08 + Vector3.UP * 0.4, Color.WHITE, _cor, 0.07, 0.01, 0.3)


func sair(delta: float) -> bool:
	_some -= delta
	_lua.scale = Vector3(meia_largura() * 0.86, 1.0, 1.0)
	return _some > 0.0


static func _fazer() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in PARTES:
		var a := _fatia(-1.0 + 2.0 * i / PARTES)
		var b := _fatia(-1.0 + 2.0 * (i + 1) / PARTES)
		for lado: float in [1.0, -1.0]:
			for k in 2:
				for v: Array in [[a, k], [b, k], [b, k + 1], [a, k], [b, k + 1], [a, k + 1]]:
					# Fio branco e opaco na frente; costas de cor, quase transparentes.
					st.set_color([Color.WHITE, Color(0.75, 0.9, 1.0, 0.95), Color(0.5, 0.75, 1.0, 0.12)][v[1]])
					st.add_vertex((v[0][v[1]] as Vector3) * Vector3(1, lado, 1))
	return st.commit()


## Fio, cume e costas da lua naquele ponto da largura.
static func _fatia(x: float) -> Array[Vector3]:
	var cheio := 1.0 - x * x
	var frente := 0.55 - cheio * 0.8
	return [Vector3(x, 0, frente), Vector3(x, 0.13 * cheio, frente + 0.16 * cheio), Vector3(x, 0.02 * cheio, frente + 0.62 * cheio)]
