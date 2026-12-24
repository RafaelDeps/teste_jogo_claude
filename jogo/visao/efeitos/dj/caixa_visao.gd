class_name CaixaVisao
extends EfeitoVisao
## Caixa de som no chao: cai de cima, incha a cada batida e solta fumaca quando esta para quebrar.

const CAI := 0.12
const DE_CIMA := 2.4

var _caixa: MeshInstance3D
var _aro := AvisoChao.new()
var _idade := 0.0
var _vida := 0.0
var _clarao := 0.0


func montar() -> void:
	_caixa = Objetos.peca("dj")
	add_child(_caixa)
	add_child(_aro)


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao
	rotation.y = atan2(-e.direcao.x, -e.direcao.z)
	_idade = 0.0
	_vida = e.vida
	_aro.marcar(0.8, cor)


func viver(e: Efeito, _onde: Vector3, delta: float) -> void:
	var antes := _idade
	_idade += delta
	_clarao = maxf(0.0, _clarao - delta * 6.0)
	if e.vida < _vida:
		_vida = e.vida
		_clarao = 1.0
	_caixa.position.y = DE_CIMA * maxf(0.0, 1.0 - _idade / CAI)
	if antes < CAI and _idade >= CAI:
		casa.baforadas.estourar(12, e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.2, 1.3, 5.0, Color(0.9, 0.85, 0.8), Color(0.5, 0.45, 0.45), 0.26, 0.4)
	var amassa := 0.35 * exp(-maxf(0.0, _idade - CAI) * 9.0) * cos(_idade * 34.0) if _idade > CAI else 0.0
	var bate := DjVisao.pulso(casa.passo(), KitDj.DA_CAIXA)
	_caixa.scale = Vector3(1.0 + amassa * 0.5 + bate * 0.12, 1.0 - amassa + bate * 0.10, 1.0 + amassa * 0.5 + bate * 0.12)
	(_caixa.material_override as ShaderMaterial).set_shader_parameter("clarao", _clarao)
	if e.vida < e.golpe.efeito_vida * 0.6 and EfeitosPoder.as_vezes(16.0, delta):
		casa.baforadas.soltar(e.posicao + Vector3.UP * 1.1, Vector3.UP * 1.5, Color(0.45, 0.42, 0.45), Color(0.15, 0.13, 0.16), 0.2, 0.35, 0.6, -2.0)


func sair(_delta: float) -> bool:
	casa.baforadas.estourar(24, position + Vector3.UP * 0.6, Vector3.UP * 0.6, 1.1, 8.0, Color(1, 0.8, 0.9), DjVisao.ROSA, 0.4, 0.5)
	casa.baforadas.estourar(12, position + Vector3.UP * 0.6, Vector3.UP * 0.8, 1.0, 7.0, Color(0.75, 0.5, 0.28), Color(0.3, 0.2, 0.14), 0.16, 0.7, 12.0)
	return false
