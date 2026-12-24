class_name EncomendaVisao
extends EfeitoVisao
## A caixa que ela joga: roda no ar, gruda no peito de quem pegar, pisca cada vez mais depressa e explode.

const TAMANHO := 0.62
const MEIA := 0.155
const NO_PEITO := Vector3(0, 0.02, -0.26)
const INCHA := 14.0
const AVISA := 0.04

var _caixa: MeshInstance3D
var _aro := AvisoChao.new()
var _dono := -1
var _pisca := 0.0


func caixa() -> MeshInstance3D:
	return _caixa


func aviso() -> AvisoChao:
	return _aro


func montar() -> void:
	_caixa = Objetos.peca("entregadora", "pacote")
	_caixa.top_level = true
	_aro.top_level = true
	add_child(_caixa)
	add_child(_aro)


func nascer(e: Efeito, _cor: Color) -> void:
	_dono = -1
	_pisca = 0.0
	_aro.hide()
	_caixa.show()
	_caixa.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * TAMANHO), e.posicao)


func viver(e: Efeito, onde: Vector3, delta: float) -> void:
	position = onde
	var escala := TAMANHO
	if e.fase == KitEntregadora.Pacote.VOANDO:
		_aro.hide()
		var rumo := e.velocidade.normalized()
		_caixa.global_transform = Transform3D(Basis(Vector3.UP.cross(rumo).normalized(), e.idade * 0.3) * Basis.from_scale(Vector3.ONE * escala), onde)
		casa.baforadas.soltar(onde, -e.velocidade * 0.08, EntregadoraVisao.NEON, EntregadoraVisao.LARANJA, 0.09, 0.02, 0.28)
		return
	var falta := float(e.passos_restantes) / maxf(1.0, e.golpe.estopim)
	_pisca += delta * lerpf(34.0, 9.0, falta)
	var aceso := pow(maxf(0.0, sin(_pisca)), 3.0)
	if e.passos_restantes < INCHA:
		escala *= 1.0 + 0.5 * (1.0 - e.passos_restantes / INCHA)
		aceso = maxf(aceso, 1.0 - e.passos_restantes / INCHA)
	(_caixa.material_override as ShaderMaterial).set_shader_parameter("clarao", aceso * 0.85)
	var medida := Basis.from_scale(Vector3.ONE * escala * (1.0 + 0.08 * aceso))
	if e.fase == KitEntregadora.Pacote.GRUDADO:
		var peito := casa.bonecos[e.numero]._onde("peito").orthonormalized()
		_caixa.global_transform = Transform3D(peito.basis * Basis(Vector3.BACK, 0.16) * medida, peito * NO_PEITO)
	else:
		_caixa.global_transform = Transform3D(Basis(Vector3.UP, 0.5) * medida, e.posicao + Vector3.UP * MEIA * escala / TAMANHO)
	if _dono != e.dono or not _aro.visible:
		_dono = e.dono
		_aro.marcar(e.golpe.filho.raio, casa.cores[e.dono])
	_aro.global_position = _no_chao(e) + Vector3.UP * AVISA
	_aro.encher(1.0 - falta)


func sair(_delta: float) -> bool:
	_aro.hide()
	(_caixa.material_override as ShaderMaterial).set_shader_parameter("clarao", 0.0)
	var b := casa.baforadas
	b.estourar(26, position, Vector3.UP * 0.4, 1.2, 12.0, Color.WHITE, EntregadoraVisao.NEON, 0.4, 0.42)
	b.estourar(18, position, Vector3.UP * 0.5, 1.2, 9.0, EntregadoraVisao.LARANJA, Color(0.35, 0.12, 0.05), 0.34, 0.55, -1.0)
	b.estourar(22, position, Vector3.UP * 1.1, 1.1, 9.0, EntregadoraVisao.PAPELAO, EntregadoraVisao.PAPELAO.darkened(0.35), 0.1, 1.0, 12.0)
	return false


## O circulo fica no chao mesmo com o alvo no alto.
func _no_chao(e: Efeito) -> Vector3:
	if e.fase != KitEntregadora.Pacote.GRUDADO:
		return e.posicao
	var alvo := casa._luta.lutadores[e.numero]
	return Vector3(alvo.posicao.x, alvo.chao if alvo.chao != Mapa.VAZIO else alvo.posicao.y, alvo.posicao.z)
