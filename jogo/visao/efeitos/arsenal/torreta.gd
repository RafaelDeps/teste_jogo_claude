extends EfeitoVisao
## Torreta: cai do ceu dobrada, abre, segue o inimigo e solta fumaca quando esta para quebrar.

var _base := MeshInstance3D.new()
var _cabeca := MeshInstance3D.new()
var _mat := Objetos.novo_material()
var _aro := AvisoChao.new()
var _idade := 0.0
var _vida := 0.0
var _coice := 0.0
var _clarao := 0.0


func montar() -> void:
	_base.mesh = Objetos.malha("torreta_base")
	_cabeca.mesh = Objetos.malha("torreta_cabeca")
	for m: MeshInstance3D in [_base, _cabeca]:
		m.material_override = _mat
		add_child(m)
	add_child(_aro)


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao
	_idade = 0.0
	_vida = e.vida
	_aro.marcar(0.75, cor)
	for i in 10:
		casa.baforadas.estourar(1, e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.2, 5.0, Color(0.95, 0.86, 0.7), Color(0.6, 0.5, 0.4), 0.3, 0.45)


func viver(e: Efeito, _onde: Vector3, delta: float) -> void:
	_idade += delta
	_coice = maxf(0.0, _coice - delta * 7.0)
	_clarao = maxf(0.0, _clarao - delta * 6.0)
	if e.vida < _vida:
		_vida = e.vida
		_clarao = 1.0
	var inimigo := casa.bonecos[1 - e.dono].global_position
	var ate := inimigo - e.posicao
	_cabeca.rotation.y = lerp_angle(_cabeca.rotation.y, atan2(-ate.x, -ate.z), 1.0 - exp(-14.0 * delta))
	if e.idade % e.golpe.intervalo == 0 and _coice <= 0.0 and e.idade > 1:
		_coice = 1.0
		var frente := -_cabeca.global_transform.basis.z
		casa.baforadas.estourar(5, _cabeca.global_position + frente * 0.7 + Vector3.UP * 0.15, frente, 0.4, 5.0, Color(1, 0.85, 0.3), Color(1, 0.4, 0.1), 0.2, 0.15)
	var abre := minf(1.0, _idade / 0.16)
	abre *= 1.0 + 0.3 * exp(-_idade * 9.0) * sin(_idade * 38.0)
	_cabeca.position = Vector3(0, 0.42, 0) + _cabeca.basis.z * _coice * 0.12
	scale = Vector3(1, maxf(0.05, abre), 1)
	_mat.set_shader_parameter("clarao", _clarao)
	if e.vida < e.golpe.efeito_vida * 0.6 and EfeitosPoder.as_vezes(16.0, delta):
		casa.baforadas.soltar(e.posicao + Vector3.UP * 0.9, Vector3.UP * 1.5, Color(0.45, 0.42, 0.45), Color(0.15, 0.13, 0.16), 0.2, 0.35, 0.6, -2.0)


func sair(_delta: float) -> bool:
	casa.baforadas.estourar(24, position + Vector3.UP * 0.5, Vector3.UP * 0.6, 1.1, 8.0, Color(1, 0.7, 0.15), Color(0.3, 0.2, 0.2), 0.42, 0.55)
	return false
