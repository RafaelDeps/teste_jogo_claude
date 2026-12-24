class_name EfeitosImpacto
extends Node3D
## Clarao, anel e estilhacos. Tudo sai de um estoque fixo, para nunca travar no meio da luta.

const ESTILHACOS := 160
const ANEIS := 16
const CLAROES := 10
## O azul e do parry: a defesa solta faisca creme, e laranja quando a habilidade passa.
const CREME := Color(1.0, 0.93, 0.78)
const PASSOU := Color(1.0, 0.5, 0.08)
const AZUL := Color(0.25, 0.7, 1.0)


class Peca:
	extends RefCounted
	var no: MeshInstance3D
	var material: StandardMaterial3D
	var velocidade := Vector3.ZERO
	var idade := 1.0
	var dura := 1.0
	var tamanho := 1.0
	var chao := 0.05


var _estilhacos: Array[Peca] = []
var _aneis: Array[Peca] = []
var _claroes: Array[Peca] = []
var _proximo := {}
## Altura do chao onde caem os cacos do proximo evento.
var chao := 0.0


func _ready() -> void:
	var caco := BoxMesh.new()
	caco.size = Vector3(0.09, 0.09, 0.34)
	var aro := TorusMesh.new()
	aro.inner_radius = 0.82
	aro.outer_radius = 1.0
	aro.rings = 32
	aro.ring_segments = 6
	_estocar(_estilhacos, ESTILHACOS, caco)
	_estocar(_aneis, ANEIS, aro)
	_estocar(_claroes, CLAROES, _estrela())
	for p in _claroes:
		p.material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		p.material.billboard_keep_scale = true
		p.material.cull_mode = BaseMaterial3D.CULL_DISABLED
		p.material.vertex_color_use_as_albedo = true


static func cores_da_defesa(forca: float) -> Array[Color]:
	return [CREME, PASSOU] if forca > 0.0 else [CREME]


## Reage a um evento da luta. `rumo` aponta para onde a pancada empurra.
func reagir(e: Evento, rumo: Vector3) -> void:
	match e.tipo:
		Evento.Tipo.ACERTO:
			var f := clampf(e.forca / 110.0, 0.2, 1.0)
			_clarao(e.posicao, 0.25 + 0.55 * f, Color(1, 0.97, 0.8))
			_anel(e.posicao, rumo, 0.6 + 1.6 * f, Color(1.0, 0.72, 0.15))
			_espalhar(e.posicao, rumo, int(6 + 20 * f), 5.0 + 9.0 * f, Color(1.0, 0.55, 0.12))
		Evento.Tipo.DEFENDIDO:
			for cor in cores_da_defesa(e.forca):
				_anel(e.posicao, rumo, 0.7 if cor == CREME else 1.1, cor)
				_espalhar(e.posicao, -rumo if cor == CREME else rumo, 5 if cor == CREME else 9, 4.0 if cor == CREME else 6.0, cor)
		Evento.Tipo.PARRY_ABRIU:
			_anel(e.posicao + Vector3.UP * 1.1, rumo, 1.3, AZUL)
		Evento.Tipo.DEFESA_PERFEITA:
			_clarao(e.posicao, 1.0, Color(0.6, 1.0, 1.0))
			_anel(e.posicao, rumo, 3.2, Color(0.2, 1.0, 0.95))
			_anel(e.posicao, Vector3.UP, 2.4, Color.WHITE)
			_anel(e.posicao, rumo.rotated(Vector3.UP, 0.9), 2.0, Color(1.0, 0.8, 0.2))
			_espalhar(e.posicao, -rumo, 34, 13.0, Color(0.3, 1.0, 0.95))
		Evento.Tipo.BATEU_NO_MURO:
			var p := e.posicao + Vector3.UP
			_clarao(p, 0.9, Color(1, 0.95, 0.85))
			_anel(p, rumo, 2.6, Color(0.95, 0.85, 0.7))
			_espalhar(p, rumo, 26, 9.0, Color(0.62, 0.42, 0.28))
		Evento.Tipo.DASH, Evento.Tipo.PULO, Evento.Tipo.ATERRISSOU:
			_anel(e.posicao + Vector3.UP * 0.08, Vector3.UP, 0.9, Color(0.95, 0.88, 0.75))
			_espalhar(e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.4 - rumo, 5, 3.0, Color(0.9, 0.78, 0.6))
		Evento.Tipo.ESCAPOU_DO_COMBO:
			_anel(e.posicao + Vector3.UP, Vector3.UP, 2.2, Color.WHITE)


func _process(delta: float) -> void:
	for p in _estilhacos:
		# Quase todos estao guardados: esses nem passam pela conta.
		if p.idade >= 1.0 or not _envelhecer(p, delta):
			continue
		p.velocidade.y -= 16.0 * delta
		p.no.position += p.velocidade * delta
		if p.no.position.y < p.chao:
			p.no.position.y = p.chao
			p.velocidade *= 0.4
		p.no.scale = Vector3.ONE * p.tamanho * (1.0 - p.idade)
	for p in _aneis:
		if p.idade < 1.0 and _envelhecer(p, delta):
			var t := 1.0 - pow(1.0 - p.idade, 3.0)
			p.no.scale = Vector3(t, maxf(0.05, 1.0 - p.idade), t) * p.tamanho
			p.material.albedo_color.a = 1.0 - p.idade
	for p in _claroes:
		if p.idade < 1.0 and _envelhecer(p, delta):
			p.no.scale = Vector3.ONE * p.tamanho * (1.0 - p.idade * p.idade)


func _envelhecer(p: Peca, delta: float) -> bool:
	p.idade += delta / p.dura
	p.no.visible = p.idade < 1.0
	return p.idade < 1.0


func _espalhar(onde: Vector3, rumo: Vector3, quantos: int, forca: float, cor: Color) -> void:
	for i in quantos:
		var p := _nascer(_estilhacos, onde, cor, randf_range(0.25, 0.55), randf_range(0.6, 1.5))
		var v := rumo.normalized() * 0.7 + Vector3(randf_range(-1, 1), randf_range(-0.3, 1), randf_range(-1, 1)) * 0.8
		p.velocidade = v * forca * randf_range(0.5, 1.0)
		if p.velocidade.length() > 0.1 and absf(p.velocidade.normalized().y) < 0.99:
			p.no.look_at_from_position(onde, onde + p.velocidade)


func _anel(onde: Vector3, eixo: Vector3, tamanho: float, cor: Color) -> void:
	var p := _nascer(_aneis, onde, cor, 0.28, tamanho)
	if eixo.length() > 0.01:
		p.no.quaternion = Quaternion(Vector3.UP, eixo.normalized())
	p.no.scale = Vector3.ONE * 0.01


func _clarao(onde: Vector3, tamanho: float, cor: Color) -> void:
	_nascer(_claroes, onde, cor, 0.1, tamanho).no.scale = Vector3.ONE * tamanho


## Estouro de quadrinho: miolo branco e pontas na cor pedida.
func _estrela() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for camada: Array in [[1.5, 0.55, Color(1, 1, 1, 0.9), 0.0], [0.85, 0.36, Color(4, 4, 4, 1), 0.02]]:
		st.set_color(camada[2])
		for i in 22:
			var pontos := [Vector3(0, 0, camada[3])]
			for k in 2:
				var ponta: float = camada[0] * (1.0 if (i + k) % 4 == 0 else 0.72)
				var raio: float = ponta if (i + k) % 2 == 0 else camada[1]
				var a := (i + k) * TAU / 22
				pontos.append(Vector3(cos(a) * raio, sin(a) * raio, camada[3]))
			for v: Vector3 in pontos:
				st.add_vertex(v)
	return st.commit()


func _nascer(estoque: Array[Peca], onde: Vector3, cor: Color, dura: float, tamanho: float) -> Peca:
	var chave := estoque[0].get_instance_id()
	var i: int = _proximo.get(chave, 0)
	_proximo[chave] = (i + 1) % estoque.size()
	var p := estoque[i]
	p.no.position = onde
	p.no.visible = true
	p.material.albedo_color = cor
	p.chao = chao + 0.05
	p.idade = 0.0
	p.dura = dura
	p.tamanho = tamanho
	return p


func _estocar(estoque: Array[Peca], quantos: int, malha: Mesh) -> void:
	for i in quantos:
		var p := Peca.new()
		p.material = StandardMaterial3D.new()
		p.material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		p.material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		p.no = MeshInstance3D.new()
		p.no.mesh = malha
		p.no.material_override = p.material
		p.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.no.visible = false
		add_child(p.no)
		estoque.append(p)
