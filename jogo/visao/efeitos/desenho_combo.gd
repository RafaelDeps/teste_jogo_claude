class_name DesenhoCombo
extends Node3D
## Base do que cada lutador mostra nos golpes de combo: pecas que crescem e encolhem, arcos de luz e pancada no chao.
## Um para cada lutador da luta. Tudo sai do estado dela: cortou o golpe, a peca encolhe e some sozinha.

const ARCOS := 6


class Peca:
	extends RefCounted
	var no: MeshInstance3D
	var onde := Transform3D()
	var quer := 0.0
	var esta := 0.0
	var pressa := 14.0


var casa: EfeitosPoder
var quem := 0
var l: Lutador
var boneco: LutadorVisao
var g: DadosAssinatura
var cor := Color.WHITE
var delta := 0.0
## Nome do golpe sem o do lutador, e onde ele esta: passo, batida, e de 0 a 1 no preparo e na recuperacao.
var curto := ""
var n := 0
var batida := -1
var ida := 0.0
var volta := 1.0
var batendo := false
## So verdadeiro no quadro em que a batida comeca, e naquele em que ele toca o chao depois de cair.
var nova := false
var pousou := false
var _caiu := false
var _pecas := {}
var _arcos: Array[CorteLuz] = []
var _vez := 0
var _onda := OndaChao.new()


func preparar(em: EfeitosPoder, indice: int) -> void:
	casa = em
	quem = indice
	cor = em.cores[indice] if indice < em.cores.size() else Color.WHITE
	top_level = true
	for i in ARCOS:
		_arcos.append(CorteLuz.new())
		add_child(_arcos[i])
	add_child(_onda)
	_montar()


func limpar() -> void:
	for p: Peca in _pecas.values():
		p.esta = 0.0
		p.quer = 0.0
		p.no.hide()
	for a in _arcos:
		a.hide()
	_onda.hide()
	curto = ""
	batida = -1


func seguir(dele: Lutador, passou: float) -> void:
	l = dele
	delta = passou
	boneco = casa.bonecos[quem]
	cor = casa.cores[quem]
	for a in _arcos:
		a.passar(delta)
	_onda.passar(delta)
	g = l.golpe_atual as DadosAssinatura if l.estado == Lutador.Estado.ATACANDO else null
	# O nome do golpe comeca com o do dono: ninguem desenha o golpe de outro.
	var agora := String(g.nome).trim_prefix(boneco.kit + "_") if g else ""
	if agora != curto or (g and l.passos_no_estado < n):
		batida = -1
		_caiu = false
	curto = agora
	n = l.passos_no_estado
	batendo = g != null and n > g.preparo and n <= g.preparo + g.ativo
	nova = false
	pousou = false
	if batendo:
		var b := Assinatura.batida(l, g)
		nova = b != batida
		batida = b
	ida = clampf(float(n) / g.preparo, 0.0, 1.0) if g else 0.0
	volta = clampf(float(n - g.preparo - g.ativo) / g.recuperacao, 0.0, 1.0) if g else 1.0
	if g and g.puxa and n > g.preparo and not _caiu and not l.no_ar():
		_caiu = true
		pousou = true
	for p: Peca in _pecas.values():
		p.quer = 0.0
	_sempre()
	if g:
		_desenhar()
	for p: Peca in _pecas.values():
		p.esta = move_toward(p.esta, p.quer, delta * p.pressa * maxf(1.0, p.quer))
		p.no.visible = p.esta > 0.02 and boneco.visible
		if p.no.visible:
			p.no.global_transform = p.onde.scaled_local(Vector3.ONE * p.esta)


## Cria as pecas. Cada lutador diz as suas.
func _montar() -> void:
	pass


## Um quadro do golpe, com `curto`, `ida`, `batida` e o resto ja contados.
func _desenhar() -> void:
	pass


func _sempre() -> void:
	pass


func nova_peca(nome: String, malha: Mesh, material: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = malha
	m.material_override = material
	return guardar(nome, m)


func guardar(nome: String, m: MeshInstance3D) -> MeshInstance3D:
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.top_level = true
	m.hide()
	add_child(m)
	var p := Peca.new()
	p.no = m
	_pecas[nome] = p
	return m


## Mostra a peca neste quadro. Quem nao e pedido encolhe no ultimo lugar em que esteve.
func por(nome: String, onde: Transform3D, tamanho := 1.0, pressa := 14.0) -> void:
	var p: Peca = _pecas[nome]
	p.onde = onde
	p.quer = tamanho
	p.pressa = pressa


## Aparece ja do tamanho certo, sem crescer.
func ja(nome: String, onde: Transform3D, tamanho := 1.0, pressa := 14.0) -> void:
	por(nome, onde, tamanho, pressa)
	(_pecas[nome] as Peca).esta = tamanho


## Some na hora, sem encolher: quebrou ou foi embora.
func sumir(nome: String) -> void:
	(_pecas[nome] as Peca).esta = 0.0


func peca(nome: String) -> MeshInstance3D:
	return (_pecas[nome] as Peca).no


## Arco de luz em volta dele: giro em volta da frente, se vem ao contrario, altura e raio.
func arco(giro: float, ao_contrario: bool, altura: float, raio: float, tinta := cor, fica := 0.22, espera := 0.0) -> void:
	riscar(Transform3D((base() * Basis(Vector3.BACK, giro)).scaled_local(Vector3(-raio if ao_contrario else raio, raio, raio)), pe() + Vector3.UP * altura), true, tinta, fica, espera)


## Arco de pe: passa por cima dele, de tras para a frente, ou da frente para tras.
func arco_por_cima(para_tras: bool, altura: float, raio: float, tinta := cor, fica := 0.25) -> void:
	var gira := base() * Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.FORWARD, PI / 2)
	riscar(Transform3D(gira.scaled_local(Vector3(raio if para_tras else -raio, raio, raio)), pe() + Vector3.UP * altura), true, tinta, fica)


func reta(de: Vector3, ate: Vector3, grosso: float, tinta := cor, fica := 0.25, espera := 0.0) -> void:
	var linha := ate - de
	if linha.length() < 0.05:
		return
	var x := linha.normalized()
	var olho := get_viewport().get_camera_3d()
	var para_ca := (olho.global_position - de).normalized() if olho else Vector3.UP
	var lado := x.cross(para_ca).normalized()
	if lado.length() < 0.5:
		lado = x.cross(Vector3.UP).normalized()
	riscar(Transform3D(Basis(x * linha.length() / 2.0, lado * grosso, x.cross(lado)), (de + ate) / 2.0), false, tinta, fica, espera)


func riscar(onde: Transform3D, em_arco: bool, tinta: Color, fica: float, espera := 0.0) -> void:
	_vez = (_vez + 1) % _arcos.size()
	_arcos[_vez].riscar(onde, tinta, em_arco, 0.05, fica, espera)


func onda(onde: Vector3, raio: float, tinta := cor) -> void:
	_onda.bater(onde, raio, tinta)


func base() -> Basis:
	return boneco.global_basis.orthonormalized()


func pe() -> Vector3:
	return boneco.global_position


## Onde o golpe pega, pela regra.
func alvo() -> Vector3:
	return l.posicao + l.direcao * g.alcance + Vector3.UP * g.altura


## Osso da mao ou do pe no mundo: a peca segue o corpo.
func osso(nome: String) -> Transform3D:
	if boneco.corpo:
		var t := boneco.corpo.junta_no_mundo(nome)
		return Transform3D(t.basis.orthonormalized(), t.origin)
	return Transform3D(base(), boneco.mao(nome.ends_with("d")))


func estourar(quantas: int, onde: Vector3, rumo: Vector3, abre: float, forca: float, de: Color, para: Color, tamanho: float, dura: float, peso := 0.0) -> void:
	casa.baforadas.estourar(quantas, onde, rumo, abre, forca, de, para, tamanho, dura, peso)


## Um punhado por quadro, `por_segundo` em media, espalhado em volta.
func soltar(por_segundo: float, onde: Vector3, espalha: float, rumo: Vector3, de: Color, para: Color, tamanho: float, dura: float, peso := 0.0) -> void:
	for i in 3:
		if EfeitosPoder.as_vezes(por_segundo / 3.0, delta):
			casa.baforadas.soltar(onde + Vector3(randf_range(-espalha, espalha), randf_range(-espalha, espalha), randf_range(-espalha, espalha)), rumo, de, para, tamanho, tamanho * 0.2, dura, peso)


static func aceso(tinta: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = tinta
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Aro de raio 1, deitado, com o furo para cima.
static func aro(fino := 0.07) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = 1.0 - fino
	t.outer_radius = 1.0
	t.rings = 40
	t.ring_segments = 6
	return t
