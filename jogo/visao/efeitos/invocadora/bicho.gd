class_name Bicho
extends Node3D
## Corpo de uma fera: partes soltas ligadas por juntas. A pose sai do que ela faz agora; as pernas andam pela
## distancia percorrida, para a pata nao escorregar.

const MALHAS := "res://arte/modelos/efeitos/feras.glb"
const PERNAS: Array[String] = ["fe", "fd", "te", "td"]
## Momento de cada pata na passada: no trote as de cruz vao juntas; no galope, as da frente e as de tras.
const TROTE := { "fe": 0.0, "td": 0.0, "fd": PI, "te": PI }
const GALOPE := { "fe": 0.0, "fd": 0.7, "te": PI, "td": PI + 0.7 }
## Metros de uma passada inteira, e o quanto a perna abre.
const PASSADA := { "lobo": 1.9, "urso": 1.7, "unica": 4.2 }
const ABRE := { "lobo": 0.75, "urso": 0.5, "unica": 0.7 }
const PESCOCO := { "lobo": Vector3(0, 1.14, -0.68), "urso": Vector3(0, 1.26, -0.86), "unica": Vector3(0, 1.98, -1.24) }
const COLEIRA := { "lobo": 1.0, "urso": 1.75, "unica": 2.4 }

static var _malhas := {}
static var _lugares := {}

var qual := ""
var material: ShaderMaterial
var _nos := {}
var _fase := 0.0
var _galopa := false
var _tempo := 0.0
## O que a pose pede, e onde ela esta: cada numero corre atras do pedido.
var _pede := { "inclina": 0.0, "desce": 0.0, "cabeca": 0.0, "queixo": 0.0, "rabo": 0.0, "frente": 0.0, "tras": 0.0, "dobra": 0.0 }
var _esta := {}
var _raiz := Node3D.new()


static func malha(nome: String) -> Mesh:
	_carregar()
	return _malhas[nome]


static func _carregar() -> void:
	if not _malhas.is_empty():
		return
	var cena: Node = (load(MALHAS) as PackedScene).instantiate()
	for no in cena.find_children("*", "MeshInstance3D", true, false):
		_malhas[String(no.name)] = (no as MeshInstance3D).mesh
		_lugares[String(no.name)] = (no as MeshInstance3D).position
	cena.free()


func _init(nome: String) -> void:
	qual = nome
	_galopa = nome != "urso"
	material = Objetos.novo_material()
	_esta = _pede.duplicate()
	_carregar()
	add_child(_raiz)
	var tronco := _peca("tronco", _raiz, Vector3.ZERO)
	var cabeca := _peca("cabeca", tronco, _onde("tronco"))
	_peca("queixo", cabeca, _onde("cabeca"))
	_peca("rabo", tronco, _onde("tronco"))
	for p in PERNAS:
		var coxa := _peca("coxa_" + p, _raiz, Vector3.ZERO)
		_peca("canela_" + p, coxa, _onde("coxa_" + p))
	var aro := MeshInstance3D.new()
	aro.mesh = malha("coleira")
	aro.material_override = material
	tronco.add_child(aro)
	aro.position = (PESCOCO[qual] as Vector3) - _onde("tronco")
	aro.basis = Basis(Vector3.RIGHT, -0.75).scaled(Vector3.ONE * float(COLEIRA[qual]))
	aro.name = "coleira"


func triangulos() -> int:
	var n := 0
	for no: MeshInstance3D in _nos.values():
		n += no.mesh.get_faces().size() / 3
	return n


## Altura da pata mais baixa sobre o chao dela.
func pata_mais_baixa() -> float:
	var baixo := INF
	for p in PERNAS:
		var canela: MeshInstance3D = _nos["canela_" + p]
		var ponta := _pata(p)
		baixo = minf(baixo, (global_transform.affine_inverse() * (canela.global_transform * ponta)).y)
	return baixo


func boca() -> Vector3:
	var c: MeshInstance3D = _nos["queixo"]
	var caixa := c.mesh.get_aabb()
	return c.global_transform * Vector3(0, caixa.end.y, caixa.position.z)


func peito() -> Vector3:
	return (_nos["tronco"] as Node3D).global_position


## Move as pernas por `velocidade` metros por segundo e leva a pose ate o que foi pedido.
func andar(velocidade: float, delta: float, pressa := 14.0) -> void:
	_tempo += delta
	_fase += velocidade * delta / float(PASSADA[qual]) * TAU
	var k := 1.0 - exp(-pressa * delta)
	for chave: String in _pede:
		_esta[chave] = lerpf(_esta[chave], _pede[chave], k)
	var corre := clampf(velocidade / 6.0, 0.0, 1.0)
	var ritmo: Dictionary = GALOPE if _galopa else TROTE
	var salto := sin(_fase + 0.4) if _galopa else absf(sin(_fase))
	var folego := sin(_tempo * 3.2)
	_raiz.position.y = -_esta.desce + corre * salto * 0.07 * _tamanho()
	_raiz.rotation.x = _esta.inclina + (corre * cos(_fase + 0.4) * 0.09 if _galopa else 0.0)
	(_nos["cabeca"] as Node3D).rotation.x = _esta.cabeca - _esta.inclina * 0.6 + folego * 0.03 - corre * sin(_fase) * 0.06
	(_nos["queixo"] as Node3D).rotation.x = -_esta.queixo - 0.10 - maxf(0.0, folego) * 0.10
	(_nos["rabo"] as Node3D).rotation = Vector3(_esta.rabo + corre * sin(_fase + 1.2) * 0.18, sin(_tempo * 4.0) * 0.22, 0)
	for p in PERNAS:
		var f: float = _fase + ritmo[p]
		var frente := p.begins_with("f")
		var abre: float = float(ABRE[qual]) * corre
		(_nos["coxa_" + p] as Node3D).rotation.x = sin(f) * abre + (_esta.frente if frente else _esta.tras) - _esta.inclina * (0.75 if frente else 0.9)
		(_nos["canela_" + p] as Node3D).rotation.x = -maxf(0.0, cos(f)) * abre * 1.35 - _esta.dobra * (1.0 if frente else 0.8)
	# Quem abaixa ou levanta a pata nao pode furar o chao nem flutuar.
	if _esta.desce > -0.1:
		_raiz.position.y -= minf(0.0, pata_mais_baixa()) + maxf(0.0, pata_mais_baixa() - 0.12) * (1.0 - corre)


func pedir(pose: Dictionary) -> void:
	for chave: String in _pede:
		_pede[chave] = pose.get(chave, 0.0)


func _tamanho() -> float:
	return 1.8 if qual == "unica" else 1.0


func _onde(parte: String) -> Vector3:
	return _lugares["%s_%s" % [qual, parte]]


func _pata(p: String) -> Vector3:
	return Vector3(0, (_nos["canela_" + p] as MeshInstance3D).mesh.get_aabb().position.y, 0)


func _peca(parte: String, em: Node3D, de: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = malha("%s_%s" % [qual, parte])
	m.material_override = material
	em.add_child(m)
	m.position = _onde(parte) - de
	_nos[parte] = m
	return m
