class_name SombrasCombo
extends Node3D
## O que a sombra dele faz nos golpes de combo: repete o soco, vira punho, sai do chao, estica um braco.
## Um jogo de pecas para cada lutador da luta. Tudo sai do estado da luta: cortou o golpe, ela se desfaz.

const DOBRA := 9.0
const PUNHO_GIGANTE := 2.3
## Do tamanho de fechar em volta das pernas de alguem.
const GARRA := Vector3(1.45, 1.2, 1.45)
const TIROS_DA_LAMINA := [0.3, PI - 0.35, 1.25]
const VIDA_DA_LAMINA := 0.13

static var _poca: ArrayMesh

var _casa: EfeitosPoder
var _eco: Skeleton3D
var _eco_em := Vector3.ZERO
var _punho: MeshInstance3D
var _braco: MeshInstance3D
var _aberta: MeshInstance3D
var _fechada: MeshInstance3D
var _mancha: MeshInstance3D
var _laminas: Array[MeshInstance3D] = []
var _vida_da_lamina: Array[float] = [0.0, 0.0, 0.0]
var _em_pe := 0.0
var _do_punho := 0.0
var _do_braco := 0.0
var _da_garra := 0.0
var _da_mancha := 0.0
var _curto := ""
var _batida := -1
var _pousou := false


func montar(casa: EfeitosPoder) -> void:
	_casa = casa
	top_level = true
	var carne := ApostadorVisao.tinta()
	carne.vertex_color_is_srgb = false
	carne.next_pass = ApostadorVisao.contorno(0.022)
	_punho = _peca(Objetos.malha("punho_sombra"), carne)
	_braco = _peca(Objetos.malha("braco_sombra"), carne)
	_aberta = _peca(Objetos.malha("garra_aberta"), carne)
	_fechada = _peca(Objetos.malha("garra_fechada"), carne)
	_mancha = _peca(_malha_da_mancha(), ApostadorVisao.tinta())
	for i in TIROS_DA_LAMINA.size():
		_laminas.append(CorteVisao.nova())
		_laminas[i].hide()
		add_child(_laminas[i])


## Copia do corpo dele, com esqueleto proprio, para poder parar no meio do soco.
func vestir(corpo: CorpoOssos) -> void:
	if _eco or corpo == null:
		return
	_eco = Skeleton3D.new()
	for i in corpo.esqueleto.get_bone_count():
		_eco.add_bone(corpo.esqueleto.get_bone_name(i))
		_eco.set_bone_rest(i, corpo.esqueleto.get_bone_rest(i))
	var pele := MeshInstance3D.new()
	pele.mesh = corpo.malha.mesh
	pele.skin = corpo.malha.skin
	pele.material_override = ApostadorVisao.escuro(0.02)
	pele.custom_aabb = corpo.malha.custom_aabb
	pele.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_eco.add_child(pele)
	pele.skeleton = NodePath("..")
	add_child(_eco)
	_eco.hide()


func limpar() -> void:
	_em_pe = 0.0
	_do_punho = 0.0
	_do_braco = 0.0
	_da_garra = 0.0
	_da_mancha = 0.0
	_vida_da_lamina.fill(0.0)
	_curto = ""
	for no: Node3D in [_punho, _braco, _aberta, _fechada, _mancha, _eco] + _laminas:
		if no:
			no.hide()


func punho() -> Vector3:
	return _punho.global_position


## Onde as garras se fecham: o braco sai um pouco atras de quem ele agarra.
func garra() -> Vector3:
	return _aberta.global_transform * Vector3(0, 0, -0.235)


func seguir(l: Lutador, boneco: LutadorVisao, delta: float) -> void:
	var g := l.golpe_atual as DadosAssinatura if l.estado == Lutador.Estado.ATACANDO else null
	var curto := String(g.nome).trim_prefix("apostador_") if g else ""
	if curto != _curto:
		_batida = -1
		_pousou = false
	_curto = curto
	var n := l.passos_no_estado
	var batendo := g != null and n > g.preparo and n <= g.preparo + g.ativo
	var nova := false
	if batendo:
		var b := Assinatura.batida(l, g)
		nova = b != _batida
		_batida = b
	var ida := clampf(float(n) / g.preparo, 0.0, 1.0) if g else 0.0
	var volta := clampf(float(n - g.preparo - g.ativo) / g.recuperacao, 0.0, 1.0) if g else 1.0
	_repetir(l, boneco, curto, g, batendo, volta, delta)
	_fechar_o_punho(l, boneco, curto, ida, volta, delta)
	_esticar(l, boneco, curto, g, batendo, nova, ida, volta, delta)
	_sair_do_chao(l, curto, g, batendo, nova, ida, volta, delta)
	_cortar(l, curto, nova, delta)


func _repetir(l: Lutador, boneco: LutadorVisao, curto: String, g: DadosAssinatura, batendo: bool, volta: float, delta: float) -> void:
	if _eco == null:
		return
	var frente := l.direcao
	var de_pe := false
	if curto == "eco" and batendo and _batida == 0:
		_copiar(boneco)
		_eco_em = boneco.global_position
	elif curto == "eco" and _batida == 1 and volta < 0.55:
		# Ele ja recuou; quem ficou no soco foi a sombra, que ainda avanca.
		de_pe = true
		_eco_em += frente * lerpf(7.0, 0.0, volta / 0.55) * delta
		_fumacar(_eco_em, 25.0, delta)
	elif curto == "gancho" and l.passos_no_estado > g.preparo and volta < 0.5:
		de_pe = true
		_copiar(boneco)
		_eco_em = boneco.global_position + frente * 0.5 + frente.cross(Vector3.UP) * -0.5 + Vector3.UP * 0.25
		_fumacar(_eco_em, 60.0, delta)
	# Ela nao some: dobra e volta para o chao, de onde saiu.
	_em_pe = 1.0 if de_pe else move_toward(_em_pe, 0.0, delta * DOBRA)
	_eco.visible = _em_pe > 0.02
	if _eco.visible:
		var tamanho := 1.12 if curto == "gancho" else 1.04
		_eco.global_transform = Transform3D(boneco.global_basis.orthonormalized().scaled(Vector3(tamanho, tamanho * _em_pe, tamanho)), _eco_em)


func _copiar(boneco: LutadorVisao) -> void:
	for i in _eco.get_bone_count():
		_eco.set_bone_pose(i, boneco.corpo.esqueleto.get_bone_pose(i))


func _fechar_o_punho(_l: Lutador, boneco: LutadorVisao, curto: String, ida: float, volta: float, delta: float) -> void:
	var quer := 0.0
	if curto == "punho":
		quer = lerpf(0.35, 1.25, ida) if volta < 0.6 else 0.0
	elif curto == "mergulho":
		quer = 0.95 * ida if volta < 0.5 else 0.0
	_do_punho = move_toward(_do_punho, quer, delta * 9.0)
	if curto == "braco":
		return
	_punho.visible = _do_punho > 0.03
	if not _punho.visible:
		return
	var m := boneco.corpo.junta_no_mundo("mao_d") if boneco.corpo else Transform3D(boneco.global_basis, boneco.mao(true))
	_punho.global_transform = Transform3D((m.basis.orthonormalized() * Basis(Vector3.RIGHT, -PI / 2)).scaled(Vector3.ONE * _do_punho), m.origin)
	for i in 3:
		if EfeitosPoder.as_vezes(70.0, delta):
			var de := m.origin + Vector3(randf_range(-0.2, 0.2), randf_range(-0.2, 0.2), randf_range(-0.2, 0.2))
			_casa.baforadas.soltar(de, Vector3.UP * 0.9, ApostadorVisao.BORDA if i == 0 else ApostadorVisao.FUMACA, ApostadorVisao.SOMBRA, 0.12 + 0.1 * _do_punho, 0.04, 0.28)


func _esticar(l: Lutador, boneco: LutadorVisao, curto: String, g: DadosAssinatura, batendo: bool, nova: bool, ida: float, volta: float, delta: float) -> void:
	var antes := _do_braco
	var quer := 0.0
	if curto == "braco" and volta < 0.45:
		quer = lerpf(0.3, 1.0, ida)
	_do_braco = move_toward(_do_braco, quer, delta * 8.0)
	_braco.visible = _do_braco > 0.03
	if not _braco.visible:
		return
	_do_punho = 0.0
	_punho.show()
	var ombro := boneco.global_position + Vector3.UP * 1.3
	var alvo := ombro - l.direcao * 1.3 * ida + Vector3.UP * 0.9 * ida
	if curto == "braco" and (batendo or volta > 0.0):
		alvo = l.posicao + l.direcao * (g.alcance + g.raio * 0.5) + Vector3.UP * g.altura
	elif curto != "braco":
		alvo = ombro
	var onde := alvo if antes <= 0.03 else _punho.global_position.lerp(alvo, 1.0 - exp(-(60.0 if batendo else 22.0) * delta))
	var rumo := l.direcao if batendo or volta > 0.0 else (l.direcao + Vector3.UP * 0.5).normalized()
	_punho.global_transform = Transform3D(Basis.looking_at(rumo).scaled(Vector3.ONE * PUNHO_GIGANTE * _do_braco), onde)
	var ate := onde - ombro
	if ate.length() > 0.1:
		var cima := Vector3.UP if absf(ate.normalized().y) < 0.95 else l.direcao
		_braco.global_transform = Transform3D(Basis.looking_at(ate, cima) * Basis.from_scale(Vector3(1.9 * _do_braco, 1.9 * _do_braco, ate.length())), ombro)
	for i in 3:
		if EfeitosPoder.as_vezes(60.0, delta):
			_casa.baforadas.soltar(ombro.lerp(onde, randf()) + Vector3(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3), randf_range(-0.3, 0.3)), Vector3.UP * 0.6, ApostadorVisao.FUMACA, ApostadorVisao.SOMBRA, 0.22, 0.04, 0.3)
	if nova:
		_casa.baforadas.estourar(12, ombro + l.direcao, l.direcao, 0.6, 13.0, ApostadorVisao.BORDA, ApostadorVisao.SOMBRA, 0.26, 0.3)


## A mancha no chao e o aviso: quem ve, sai de cima.
func _sair_do_chao(l: Lutador, curto: String, g: DadosAssinatura, batendo: bool, nova: bool, ida: float, volta: float, delta: float) -> void:
	var mancha := 0.0
	var garra := 0.0
	if curto == "garra":
		mancha = lerpf(0.3, 1.15, ida) if volta < 0.7 else 0.0
		garra = 1.0 if batendo or (volta > 0.0 and volta < 0.6) else 0.0
		_mancha.global_position = l.destino + Vector3.UP * 0.03
		if nova:
			_casa.baforadas.estourar(12, l.destino + Vector3.UP * 0.1, Vector3.UP * 0.4, 1.2, 8.0, ApostadorVisao.BORDA, ApostadorVisao.SOMBRA, 0.2, 0.35)
		if EfeitosPoder.as_vezes(22.0, delta):
			var a := randf() * TAU
			_casa.baforadas.soltar(l.destino + Vector3(cos(a), 0.05, sin(a)) * 0.95, Vector3.UP * 1.0, ApostadorVisao.FUMACA, ApostadorVisao.SOMBRA, 0.2, 0.03, 0.4)
	elif curto == "mergulho":
		if l.passos_no_estado > g.preparo and l.no_ar():
			_fumacar(l.posicao, 90.0, delta)
		elif l.passos_no_estado > g.preparo and volta < 0.8:
			mancha = 1.6
			_mancha.global_position = Vector3(l.posicao.x, l.posicao.y + 0.03, l.posicao.z)
			if not _pousou:
				_pousou = true
				_casa.baforadas.estourar(26, l.posicao + Vector3.UP * 0.15, Vector3.UP * 0.5, 1.6, 9.0, ApostadorVisao.FUMACA, ApostadorVisao.SOMBRA, 0.3, 0.45)
	_da_mancha = move_toward(_da_mancha, mancha, delta * 8.0)
	_mancha.visible = _da_mancha > 0.03
	_mancha.scale = Vector3(_da_mancha, 1.0, _da_mancha)
	_da_garra = move_toward(_da_garra, garra, delta * (22.0 if garra > 0.0 else 7.0))
	var fechou := curto != "garra" or l.passos_no_estado > g.preparo + 4
	_aberta.visible = _da_garra > 0.03 and not fechou
	_fechada.visible = _da_garra > 0.03 and fechou
	if curto == "garra":
		var onde := Transform3D(Basis.looking_at(-l.direcao).scaled(GARRA * Vector3(1, _da_garra, 1)), l.destino + l.direcao * 0.34)
		_aberta.global_transform = onde
		_fechada.global_transform = onde
	elif _fechada.visible:
		_fechada.scale = GARRA * Vector3(1, _da_garra, 1)


func _cortar(l: Lutador, curto: String, nova: bool, delta: float) -> void:
	if curto == "baralho" and nova:
		_vida_da_lamina[_batida] = VIDA_DA_LAMINA
		var onde := l.posicao + Vector3.UP * 1.05 + l.direcao * 0.75
		_laminas[_batida].global_transform = Transform3D(Basis.looking_at(l.direcao) * Basis(Vector3.BACK, TIROS_DA_LAMINA[_batida]), onde)
		_casa.baforadas.estourar(6, onde, l.direcao, 0.8, 8.0, ApostadorVisao.NUMERO, ApostadorVisao.BORDA, 0.16, 0.22)
	for i in _laminas.size():
		_vida_da_lamina[i] = maxf(0.0, _vida_da_lamina[i] - delta)
		_laminas[i].visible = _vida_da_lamina[i] > 0.0
		if _laminas[i].visible:
			var falta := _vida_da_lamina[i] / VIDA_DA_LAMINA
			_laminas[i].global_position += l.direcao * 5.0 * delta
			_laminas[i].global_basis = _laminas[i].global_basis.orthonormalized().scaled(Vector3.ONE * (1.35 - 0.25 * falta))


func _fumacar(onde: Vector3, por_segundo: float, delta: float) -> void:
	for i in 2:
		if EfeitosPoder.as_vezes(por_segundo, delta):
			var de := onde + Vector3(randf_range(-0.35, 0.35), randf_range(0.1, 1.6), randf_range(-0.35, 0.35))
			_casa.baforadas.soltar(de, Vector3.UP * 0.8, ApostadorVisao.BORDA if i else ApostadorVisao.FUMACA, ApostadorVisao.SOMBRA, 0.24, 0.04, 0.35)


func _peca(malha: Mesh, material: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = malha
	m.material_override = material
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.hide()
	add_child(m)
	return m


## Mancha de pontas tortas, com a borda acesa.
static func _malha_da_mancha() -> ArrayMesh:
	if _poca:
		return _poca
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const PONTAS := 26
	for camada: Array in [[1.0, 0.0, ApostadorVisao.BORDA], [0.9, 0.008, ApostadorVisao.SOMBRA], [0.5, 0.016, ApostadorVisao.SOMBRA.lerp(ApostadorVisao.FUMACA, 0.25)]]:
		st.set_color(camada[2])
		for i in PONTAS:
			for k: int in [-1, i, i + 1]:
				var a := TAU * k / PONTAS
				var r: float = camada[0] * (0.84 + 0.16 * sin(k % PONTAS * 2.4) + 0.08 * (k % 2))
				st.add_vertex(Vector3(cos(a) * r, camada[1], sin(a) * r) if k >= 0 else Vector3(0, camada[1], 0))
	_poca = st.commit()
	return _poca
