extends EfeitoVisao
## Lata que gira no ar, pisca no chao e estoura.

var _lata := MeshInstance3D.new()
var _mat := Objetos.novo_material()
var _aviso := AvisoChao.new()
var _tempo := 0.0


func montar() -> void:
	_lata.mesh = Objetos.malha("lata")
	_lata.material_override = _mat
	add_child(_lata)
	_aviso.top_level = true
	add_child(_aviso)


func nascer(e: Efeito, cor: Color) -> void:
	_tempo = 0.0
	_aviso.marcar(e.raio, cor)
	_aviso.hide()


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	_tempo += delta
	position = onde + Vector3.UP * 0.25
	if e.velocidade != Vector3.ZERO:
		_lata.rotation = Vector3(_tempo * 14.0, 0, 0.4)
		return
	_lata.rotation = Vector3(0, 0, sin(_tempo * 60.0) * 0.12)
	_aviso.visible = visible
	_aviso.global_position = Vector3(onde.x, 0.045, onde.z)
	_aviso.encher(float(e.idade) / e.golpe.estopim)
	var perto := float(e.idade) / e.golpe.estopim
	_mat.set_shader_parameter("clarao", 0.75 if fmod(_tempo * (4.0 + 14.0 * perto), 1.0) > 0.5 else 0.0)
	_lata.scale = Vector3.ONE * (1.0 + 0.35 * maxf(0.0, perto - 0.7) / 0.3)


func sair(_delta: float) -> bool:
	_aviso.hide()
	_lata.scale = Vector3.ONE
	return false
