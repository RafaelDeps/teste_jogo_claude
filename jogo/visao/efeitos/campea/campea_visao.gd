class_name CampeaVisao
extends KitVisao
## O cinturao, quem esta na mao dela, o aviso do pisao, o chao que racha e as luzes do golpe final.

const OURO := Color(1.0, 0.74, 0.2)
const CLARO := Color(1.0, 0.95, 0.75)
const POEIRA := Color(0.9, 0.82, 0.7)
const POEIRA_FIM := Color(0.55, 0.47, 0.4)
const ONDAS := 6
const LUZ_ALTA := 9.0
const LUZ_LARGA := 1.7
## Meio do cinturao a partir da origem dele, que e o osso do quadril.
const MEIO := Vector3(0, 0.11, 0)
const FLASHES := 26.0


class Dela:
	extends RefCounted
	var cinto: MeshInstance3D
	var aviso := AvisoChao.new()
	var facho := MeshInstance3D.new()
	var mat := ShaderMaterial.new()
	var erguido := 0.0
	var luz := 0.0
	var voa := 1.0
	var voando := 0.0


var _delas: Array[Dela] = []
var _ondas: Array[OndaChao] = []
var _vez := 0


func cinturao(quem: int) -> MeshInstance3D:
	return _delas[quem].cinto


func aviso(quem: int) -> AvisoChao:
	return _delas[quem].aviso


func luz(quem: int) -> float:
	return _delas[quem].luz


## Pancadas no chao a vista.
func ondas() -> int:
	return _ondas.filter(func(o: OndaChao) -> bool: return o.visible).size()


func montar(em: EfeitosPoder) -> void:
	super(em)
	var cone := CylinderMesh.new()
	cone.top_radius = 0.16
	cone.bottom_radius = LUZ_LARGA
	cone.height = LUZ_ALTA
	cone.radial_segments = 28
	cone.rings = 1
	cone.cap_top = false
	cone.cap_bottom = false
	for i in LUGARES:
		var d := Dela.new()
		d.cinto = Objetos.peca("campea", "cinturao")
		d.mat.shader = load("res://jogo/visao/shaders/holofote.gdshader")
		d.facho.mesh = cone
		d.facho.material_override = d.mat
		d.facho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for no: Node3D in [d.cinto, d.aviso, d.facho]:
			no.top_level = true
			no.hide()
			em.add_child(no)
		_delas.append(d)
	for i in ONDAS:
		_ondas.append(OndaChao.new())
		em.add_child(_ondas[i])


func limpar() -> void:
	for d in _delas:
		d.cinto.hide()
		d.aviso.hide()
		d.facho.hide()
		d.luz = 0.0
		d.erguido = 0.0
	for o in _ondas:
		o.hide()


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.AGARROU:
			b.estourar(12, e.posicao, Vector3.UP * 0.2, 1.0, 6.0, CLARO, OURO, 0.09, 0.3)
			casa.bonecos[e.quem].amassar(0.12)
		Evento.Tipo.AGUENTOU:
			# Quem aguenta por causa da adrenalina solta a cor do remedio, e nao a do ouro.
			var cor := OURO if luta.lutadores[e.quem].dados.passiva == &"plateia" else MedicaVisao.ROSA
			b.estourar(22, e.posicao, Vector3.UP * 0.2, 1.2, 9.0, Color.WHITE, cor, 0.1, 0.35)
			casa.bonecos[e.quem].brilhar(0.8)
		Evento.Tipo.EFEITO_NASCEU:
			if e.nome == &"pisao":
				_marcar(luta, e)
		Evento.Tipo.EFEITO_ACABOU:
			if e.nome in [&"pisao", &"cravada"]:
				_bater(e, 1.5 if e.nome == &"cravada" else 1.0)
		Evento.Tipo.BATEU_NO_MURO:
			if luta.lutadores[e.quem].jogado_por >= 0:
				b.estourar(24, e.posicao + Vector3.UP, Vector3.UP * 0.3, 1.2, 10.0, Color.WHITE, OURO, 0.1, 0.45, 6.0)


func acompanhar(l: Lutador, luta: Luta, _tempo: float, delta: float) -> void:
	if l.indice == 0:
		for o in _ondas:
			o.passar(delta)
	var boneco := casa.bonecos[l.indice]
	if l.estado == Lutador.Estado.AGARRADO:
		_segurar(l, luta, boneco)
	elif l.jogado_por >= 0 and l.estado == Lutador.Estado.ARREMESSADO and EfeitosPoder.as_vezes(70.0, delta):
		casa.baforadas.soltar(boneco.global_position + Vector3(randf_range(-0.4, 0.4), randf_range(0.3, 1.4), randf_range(-0.4, 0.4)), -l.velocidade * 0.12, CLARO, OURO, 0.09, 0.02, 0.4)
	var d := _delas[l.indice]
	_avisar(l, luta, d, delta)
	_iluminar(l, d, boneco, delta)
	if l.dados.passiva != &"plateia":
		d.cinto.hide()
		return
	_vestir(d, boneco, delta)
	var g := l.golpe_atual
	if g != null and g.nome == &"investida" and l.golpe_ativo() and not l.ja_acertou and EfeitosPoder.as_vezes(55.0, delta):
		casa.baforadas.soltar(l.posicao + Vector3(randf_range(-0.4, 0.4), 0.1, randf_range(-0.4, 0.4)), -l.direcao * randf_range(1.0, 3.0) + Vector3.UP * randf_range(0.5, 1.8), POEIRA, POEIRA_FIM, 0.3, 0.05, 0.5)
		casa.baforadas.soltar(l.posicao + Vector3(randf_range(-0.5, 0.5), randf_range(0.5, 1.7), randf_range(-0.5, 0.5)), -l.direcao * 4.0, CLARO, OURO, 0.06, 0.01, 0.25)
	if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		boneco.amassar(0.3)
		_novo().bater(l.posicao, 2.4, OURO)
		casa.baforadas.estourar(26, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.4, 8.0, POEIRA, POEIRA_FIM, 0.4, 0.6)
	elif boneco.cena == Cenas.ENTRADA and boneco.tempo_cena > 0.8 and EfeitosPoder.as_vezes(FLASHES, delta):
		_flash(l.posicao)


## Cada jeito de segurar deixa o corpo preso de um jeito.
func _segurar(l: Lutador, luta: Luta, boneco: LutadorVisao) -> void:
	var dela := luta.lutadores[l.preso_a]
	var g := dela.golpe_atual
	if g == null:
		return
	if g.nome == &"investida":
		boneco.prender(Poses.NO_OMBRO, 1.0)
	elif g == dela.dados.especial or dela.estado == Lutador.Estado.EM_ESPECIAL:
		boneco.prender(Poses.DE_CABECA, clampf(float(dela.passos_no_estado - g.preparo) / 14.0, 0.0, 1.0))
	else:
		boneco.prender(Poses.NO_ALTO, clampf((l.posicao.y - dela.posicao.y) / KitCampea.NO_ALTO, 0.0, 1.0))


func _marcar(luta: Luta, e: Evento) -> void:
	var l := luta.lutadores[e.quem]
	var d := _delas[e.quem]
	if not l.golpe_atual is DadosPoder:
		return
	d.aviso.marcar((l.golpe_atual as DadosPoder).raio, casa.cores[e.quem])
	d.aviso.global_position = Vector3(e.posicao.x, l.chao if l.chao != Mapa.VAZIO else e.posicao.y, e.posicao.z) + Alvo.plano(l.velocidade).normalized() * e.forca + Vector3.UP * 0.04
	d.voa = KitCampea.voo(luta, l, l.velocidade.y)
	d.voando = 0.0
	casa.baforadas.estourar(16, e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.2, 1.3, 6.0, POEIRA, POEIRA_FIM, 0.32, 0.5)


func _avisar(l: Lutador, _luta: Luta, d: Dela, delta: float) -> void:
	var g := l.golpe_atual as DadosPoder
	if g != null and g.nome == &"pisao" and l.golpe_ativo() and not l.ja_acertou:
		d.voando += delta
		d.aviso.encher(d.voando / d.voa)
	elif g != null and g.nome == &"cravada" and l.passos_no_estado <= g.preparo:
		if not d.aviso.visible:
			d.aviso.marcar(g.distancia, casa.cores[l.indice])
		d.aviso.global_position = Vector3(l.posicao.x, l.chao if l.chao != Mapa.VAZIO else l.posicao.y, l.posicao.z) + Vector3.UP * 0.04
		d.aviso.encher(float(l.passos_no_estado) / g.preparo)
	else:
		d.aviso.hide()


func _bater(e: Evento, forte: float) -> void:
	_novo().bater(e.posicao, e.forca, OURO)
	var b := casa.baforadas
	b.estourar(int(20 * forte), e.posicao + Vector3.UP * 0.1, Vector3.UP * 0.25, 1.4, 9.0 * forte, POEIRA, POEIRA_FIM, 0.42, 0.6)
	b.estourar(int(14 * forte), e.posicao + Vector3.UP * 0.2, Vector3.UP * 0.8, 1.0, 11.0 * forte, CLARO, OURO, 0.1, 0.6, 9.0)


## No golpe final e na chegada ela tem a luz so para ela, e a plateia bate foto.
func _iluminar(l: Lutador, d: Dela, boneco: LutadorVisao, delta: float) -> void:
	var g := l.golpe_atual
	var show := g != null and g.nome == &"cravada" and l.passos_no_estado <= g.preparo + (g.ativo if l.prendeu else 0)
	var dona := l.dados.passiva == &"plateia"
	d.luz = move_toward(d.luz, 1.0 if show or (dona and boneco.cena in [Cenas.ENTRADA, Cenas.VITORIA]) else 0.0, delta * 5.0)
	d.facho.visible = d.luz > 0.01 and boneco.visible
	if d.facho.visible:
		d.facho.global_position = Vector3(boneco.global_position.x, (l.chao if l.chao != Mapa.VAZIO else l.posicao.y) + LUZ_ALTA * 0.5, boneco.global_position.z)
		d.mat.set_shader_parameter("forca", d.luz)
	if (show or (dona and boneco.cena == Cenas.VITORIA)) and EfeitosPoder.as_vezes(FLASHES, delta):
		_flash(l.posicao)


func _flash(em_volta: Vector3) -> void:
	var a := randf() * TAU
	casa.baforadas.soltar(em_volta + Vector3(cos(a), 0, sin(a)) * randf_range(6.0, 10.0) + Vector3.UP * randf_range(1.0, 4.5), Vector3.ZERO, Color.WHITE, CLARO, 0.1, 0.02, 0.12)


## Na cintura; na vitoria, aberto entre as duas maos.
func _vestir(d: Dela, boneco: LutadorVisao, delta: float) -> void:
	d.erguido = move_toward(d.erguido, 1.0 if boneco.cena == Cenas.VITORIA else 0.0, delta * 5.0)
	d.cinto.visible = boneco.visible
	var q := boneco._onde("quadril").orthonormalized()
	if d.erguido <= 0.0:
		d.cinto.global_transform = q
		return
	var e := boneco.mao(false)
	var dir := boneco.mao(true)
	var frente := boneco.global_basis.orthonormalized()
	var base := frente * Basis(Vector3.RIGHT, 0.12)
	var alto := Transform3D(base, (e + dir) / 2.0 + Vector3.UP * 0.02 - base * MEIO)
	var k := smoothstep(0.0, 1.0, d.erguido)
	d.cinto.global_transform = Transform3D(Basis(Quaternion(q.basis).slerp(Quaternion(alto.basis), k)), q.origin.lerp(alto.origin, k))


func _novo() -> OndaChao:
	_vez = (_vez + 1) % _ondas.size()
	return _ondas[_vez]
