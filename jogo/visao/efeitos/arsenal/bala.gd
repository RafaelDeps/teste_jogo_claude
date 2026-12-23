extends EfeitoVisao
## Tiro da torreta.

var _bala := MeshInstance3D.new()


func montar() -> void:
	_bala.mesh = Objetos.malha("bala")
	_bala.material_override = Objetos.material()
	_bala.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_bala)


func viver(e: Efeito, onde: Vector3, _delta: float) -> void:
	position = onde
	if e.velocidade.length() > 0.1:
		look_at(onde + e.velocidade)


func sair(_delta: float) -> bool:
	casa.baforadas.estourar(4, position, Vector3.UP * 0.3, 1.0, 4.0, Color(1, 0.85, 0.3), Color(1, 0.4, 0.1), 0.16, 0.25)
	return false
