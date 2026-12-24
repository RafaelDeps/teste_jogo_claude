class_name PrensaVisao
extends EfeitoVisao
## A sombra segue o alvo, para, e o carro prensado despenca nela. Fica um instante e se desmancha em sucata.

const ALTO := 15.0
const LADO := 3.1
const MEIO := 1.45
## Passos de queda, contados do fim.
const CAI := 16
const FICA := 0.55
const SOME := 0.28

var _aro := AvisoChao.new()
var _sombra := MeshInstance3D.new()
var _carro: MeshInstance3D
var _onda := OndaChao.new()
var _resta := 0.0
var _estopim := 1.0


func aviso() -> AvisoChao:
	return _aro


func sombra() -> MeshInstance3D:
	return _sombra


func carro() -> MeshInstance3D:
	return _carro


func montar() -> void:
	_carro = Objetos.peca("sucateiro", "prensa")
	add_child(_carro)
	add_child(_aro)
	var mancha := PlaneMesh.new()
	mancha.size = Vector2.ONE
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _borrao()
	mancha.material = m
	_sombra.mesh = mancha
	_sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_sombra)
	add_child(_onda)


func nascer(e: Efeito, cor: Color) -> void:
	position = e.posicao
	_estopim = maxf(1.0, e.passos_restantes)
	_resta = -1.0
	_aro.marcar(e.raio, cor)
	_aro.position.y = 0.045
	_carro.scale = Vector3(LADO, LADO * 0.94, LADO)
	# Pneu, farol e para-choque ficam no lado -Z do modelo: esse lado olha para quem chamou.
	var ate := casa.bonecos[e.dono].global_position - e.posicao
	_carro.rotation = Vector3(0, atan2(-ate.x, -ate.z) + randf_range(-0.35, 0.35), 0)
	_sombra.rotation.y = _carro.rotation.y
	_sombra.position.y = 0.05
	_sombra.show()
	_carro.position = Vector3.UP * ALTO
	_carro.show()


func viver(e: Efeito, onde: Vector3, _delta: float) -> void:
	position = onde
	var falta := e.passos_restantes / _estopim
	_aro.encher(1.0 - falta)
	_sombra.scale = Vector3.ONE * lerpf(LADO * 1.7, LADO * 0.7, falta)
	(_sombra.mesh as PlaneMesh).material.set("albedo_color", Color(1, 1, 1, lerpf(0.75, 0.3, falta)))
	# Balanca la em cima, preso; solto, ganha velocidade ate o chao.
	var k := clampf(1.0 - float(e.passos_restantes) / CAI, 0.0, 1.0)
	_carro.position = Vector3.UP * lerpf(ALTO, MEIO, k * k)
	_carro.rotation.z = 0.12 * sin(e.idade * 0.12) * (1.0 - k)
	if k > 0.0:
		for i in 2:
			casa.baforadas.soltar(onde + _carro.position + Vector3(randf_range(-1.3, 1.3), 1.4, randf_range(-1.3, 1.3)), Vector3.UP * 3.0, SucateiroVisao.PO, SucateiroVisao.PO_FUNDO, 0.3, 0.05, 0.3)


func sair(delta: float) -> bool:
	if _resta < 0.0:
		_resta = FICA + SOME
		_aro.hide()
		_sombra.hide()
		_carro.position = Vector3.UP * MEIO
		_carro.rotation.z = 0.0
		_onda.bater(global_position, _aro.scale.x * 1.25, SucateiroVisao.LARANJA)
		casa.baforadas.estourar(40, position + Vector3.UP * 0.2, Vector3.UP * 0.2, 1.6, 13.0, SucateiroVisao.PO, SucateiroVisao.PO_FUNDO, 0.55, 0.7, 2.0)
		casa.baforadas.estourar(26, position + Vector3.UP * 0.4, Vector3.UP * 0.8, 1.3, 12.0, SucateiroVisao.FAISCA, SucateiroVisao.BRASA, 0.12, 0.6, 16.0)
	_resta -= delta
	_onda.passar(delta)
	# Amassa ao bater e volta; no fim encolhe no meio da poeira.
	var bate := exp(-(FICA + SOME - _resta) * 11.0)
	var fim := clampf(_resta / SOME, 0.0, 1.0)
	_carro.scale = Vector3(LADO * (1.0 + 0.16 * bate), LADO * 0.94 * (1.0 - 0.3 * bate), LADO * (1.0 + 0.16 * bate)) * maxf(0.01, fim)
	_carro.position.y = MEIO * (1.0 - 0.3 * bate) * fim
	if _carro.visible and _resta <= 0.0:
		_carro.hide()
	elif _carro.visible and _resta <= SOME and _resta + delta > SOME:
		casa.baforadas.estourar(24, position + Vector3.UP, Vector3.UP * 0.5, 1.4, 8.0, SucateiroVisao.PO, SucateiroVisao.PO_FUNDO, 0.5, 0.5)
	return _resta > 0.0 or _onda.visible


## Quadrado escuro de borda macia: a sombra do que vem caindo.
static func _borrao() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	g.colors = PackedColorArray([Color(0.1, 0.05, 0.12, 1), Color(0.1, 0.05, 0.12, 0.9), Color(0.1, 0.05, 0.12, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_SQUARE
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	return t
