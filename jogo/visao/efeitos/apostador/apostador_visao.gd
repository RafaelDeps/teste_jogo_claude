class_name ApostadorVisao
extends KitVisao
## Corrente e sombras do Apostador. Tudo dele e quase preto com borda violeta, para ser lido em qualquer fundo.

const SOMBRA := Color(0.07, 0.03, 0.13)
const FUMACA := Color(0.33, 0.12, 0.6)
const BORDA := Color(0.62, 0.3, 1.0)
const NUMERO := Color(1.0, 1.0, 1.0)

## Tamanho do estouro de cada golpe de combo em quem ele pega.
const FORCA_DO_COMBO := { &"apostador_eco": 0.6, &"apostador_punho": 0.8, &"apostador_garra": 0.35, &"apostador_braco": 0.95, &"apostador_gancho": 0.6, &"apostador_baralho": 0.45, &"apostador_mergulho": 0.75 }

var _correntes: Array[CorrenteVisao] = []
## O que aparece na mao durante o aviso de cada poder.
var _leques: Array[Node3D] = []
var _laminas: Array[MeshInstance3D] = []
## O dado com que ele brinca nas cenas.
var _dados: Array[MeshInstance3D] = []
var _combos: Array[SombrasCombo] = []

## Quando o dado sai da mao e quando volta, em cada cena.
const BRINCA := { &"entrada": Vector2(0.85, 1.35), &"provocacao": Vector2(0.16, 0.62) }


static func contorno(espessura: float) -> ShaderMaterial:
	var aro := ShaderMaterial.new()
	aro.shader = load("res://jogo/visao/shaders/casca.gdshader")
	aro.set_shader_parameter("cor", BORDA)
	aro.set_shader_parameter("espessura", espessura)
	return aro


## Sombra solida com borda acesa.
static func escuro(borda: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = SOMBRA
	m.next_pass = contorno(borda)
	return m


## Cor pura dos vertices, dos dois lados.
static func tinta() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func montar(em: EfeitosPoder) -> void:
	super(em)
	for i in LUGARES:
		var c := CorrenteVisao.new()
		em.add_child(c)
		_correntes.append(c)
		var leque := Node3D.new()
		for j in 3:
			var carta := CartaVisao.nova()
			var giro := (j - 1) * 0.6
			carta.transform = Transform3D(Basis(Vector3.BACK, giro), Vector3(-sin(giro) * 0.34, cos(giro) * 0.34, j * 0.03))
			leque.add_child(carta)
		_leques.append(leque)
		_laminas.append(CorteVisao.nova())
		_dados.append(DadoVisao.novo())
		var sombras := SombrasCombo.new()
		em.add_child(sombras)
		sombras.montar(em)
		_combos.append(sombras)
		for no: Node3D in [leque, _laminas[i], _dados[i]]:
			no.top_level = true
			no.hide()
			em.add_child(no)


func limpar() -> void:
	for no: Node3D in _correntes + _leques + _laminas + _dados:
		no.hide()
	for sombras in _combos:
		sombras.limpar()


func punho_do_braco(quem: int) -> Vector3:
	return _combos[quem].punho()


func mao_do_chao(quem: int) -> Vector3:
	return _combos[quem].garra()


func reagir(e: Evento, luta: Luta) -> void:
	match e.tipo:
		Evento.Tipo.CORRENTE:
			_lancar(luta.lutadores[e.quem])
		Evento.Tipo.ACERTO, Evento.Tipo.DEFENDIDO:
			if e.nome in [&"cartas", &"leque_dado"]:
				_estourar(e.posicao, 0.7)
			elif e.nome == &"corte":
				_estourar(e.posicao, 1.2)
			elif FORCA_DO_COMBO.has(e.nome):
				_estourar(e.posicao, FORCA_DO_COMBO[e.nome])
		Evento.Tipo.ESPECIAL_SAIU:
			var l := luta.lutadores[e.quem]
			if l.dados.corrente and e.nome != &"roubo":
				# O roubado estoura na mao que puxou.
				_estourar(casa.bonecos[e.quem].mao(true), 1.5)
		Evento.Tipo.DADO_RESOLVEU:
			_no_corpo(luta.lutadores[e.quem], int(e.forca))


func acompanhar(l: Lutador, luta: Luta, _tempo: float, delta: float) -> void:
	if l.dados.corrente == null:
		return
	var boneco := casa.bonecos[l.indice]
	_na_mao(l)
	_combos[l.indice].vestir(boneco.corpo)
	_combos[l.indice].seguir(l, boneco, delta)
	_encenar(l, boneco, delta)
	_puxar_sombra(l, luta, delta)
	if l.pressa > 0 and _plano(l.velocidade) > 1.0 and EfeitosPoder.as_vezes(75.0, delta):
		var pe := l.posicao + Vector3(randf_range(-0.25, 0.25), randf_range(0.05, 1.3), randf_range(-0.25, 0.25))
		casa.baforadas.soltar(pe, -l.velocidade * 0.35, BORDA, SOMBRA, 0.2, 0.03, 0.4)
	var puxado := l.estado == Lutador.Estado.PUXADO or (boneco.cena == Cenas.ENTRADA and boneco.tempo_cena < Cenas.QUEDA)
	_correntes[l.indice].seguir(casa.bonecos[l.indice].mao(true), puxado, delta)
	if l.estado == Lutador.Estado.PUXADO and EfeitosPoder.as_vezes(80.0, delta):
		var onde := l.posicao + Vector3(randf_range(-0.3, 0.3), randf_range(0.2, 1.4), randf_range(-0.3, 0.3))
		casa.baforadas.soltar(onde, -l.velocidade * 0.12, FUMACA, SOMBRA, 0.3, 0.05, 0.4)


## Entrada, provocacao e vitoria: corrente do alto, dado na mao e leque.
func _encenar(l: Lutador, boneco: LutadorVisao, delta: float) -> void:
	var mao := boneco.mao(true)
	var dado := _dados[l.indice]
	dado.visible = BRINCA.has(boneco.cena) and boneco.visible
	match boneco.cena:
		Cenas.ENTRADA:
			if boneco.passou(Cenas.ENTRADA, 0.0):
				_correntes[l.indice].lancar(l.posicao + Vector3.UP * (Cenas.ALTO + 1.5))
			if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
				boneco.amassar(0.3)
				casa.baforadas.estourar(30, l.posicao + Vector3.UP * 0.2, Vector3.UP * 0.5, 1.3, 9.0, FUMACA, SOMBRA, 0.45, 0.6)
				casa.baforadas.estourar(12, l.posicao + Vector3.UP * 0.2, Vector3.UP * 0.7, 1.2, 8.0, BORDA, FUMACA, 0.26, 0.5)
		Cenas.VITORIA:
			var leque := _leques[l.indice]
			leque.visible = true
			leque.global_transform = Transform3D(boneco.global_basis.orthonormalized().scaled(Vector3.ONE * 0.6), mao)
			if EfeitosPoder.as_vezes(14.0, delta):
				casa.baforadas.soltar(mao + Vector3.UP * 0.4, Vector3.UP * 1.2, BORDA, SOMBRA, 0.14, 0.03, 0.6)
	if dado.visible:
		var quando: Vector2 = BRINCA[boneco.cena]
		var t := clampf((boneco.tempo_cena - quando.x) / (quando.y - quando.x), 0.0, 1.0)
		dado.visible = boneco.tempo_cena > quando.x - 0.2 and boneco.tempo_cena < quando.y + 0.25
		var alto := 4.0 * t * (1.0 - t) * 0.85
		dado.global_transform = Transform3D(Basis.from_euler(Vector3(t * 11.0, t * 7.0, 0.4)).scaled(Vector3.ONE * 0.4), mao + Vector3.UP * (0.16 + alto))


## Cartas abertas ou lamina crescendo na mao: e o aviso para quem vai se defender.
func _na_mao(l: Lutador) -> void:
	var p := l.golpe_atual as DadosPoder
	var avisando := p != null and l.estado == Lutador.Estado.ATACANDO and l.passos_no_estado <= p.preparo
	var leque := _leques[l.indice]
	var lamina := _laminas[l.indice]
	var cortando := p != null and l.estado == Lutador.Estado.ATACANDO and p.nome == &"apostador_baralho" and l.passos_no_estado <= p.preparo + p.ativo
	leque.visible = cortando or (avisando and p.nome == &"cartas")
	lamina.visible = avisando and p.nome == &"corte"
	if not avisando and not cortando:
		return
	var quanto := minf(1.0, float(l.passos_no_estado) / p.preparo) * (0.7 if cortando else 1.0)
	var mao := casa.bonecos[l.indice].mao(true)
	var frente := Basis.looking_at(l.direcao)
	if leque.visible:
		leque.global_transform = Transform3D(frente.scaled(Vector3.ONE * lerpf(0.5, 1.15, quanto)), mao)
	elif lamina.visible:
		var em_pe := frente * Basis(Vector3.BACK, PI / 2 - 0.5)
		lamina.global_transform = Transform3D(em_pe.scaled(Vector3.ONE * lerpf(0.25, 0.95, quanto)), mao)


## No gesto do roubo a sombra do outro sai do corpo dele e corre para a mao.
func _puxar_sombra(l: Lutador, luta: Luta, delta: float) -> void:
	if l.golpe_atual == null or l.golpe_atual.nome != &"roubo" or l.passos_no_estado > l.golpe_atual.preparo:
		return
	var mao := casa.bonecos[l.indice].mao(true)
	var ele := luta.inimigo_de(l).posicao
	for i in 5:
		if not EfeitosPoder.as_vezes(60.0, delta):
			continue
		var de := ele + Vector3(randf_range(-0.45, 0.45), randf_range(0.1, 1.7), randf_range(-0.45, 0.45))
		# A bolota freia sozinha: anda um terco da velocidade dela.
		casa.baforadas.soltar(de, (mao - de) * 3.6, BORDA if i % 2 else FUMACA, SOMBRA, 0.3, 0.08, 0.55)
	if EfeitosPoder.as_vezes(60.0, delta):
		casa.baforadas.soltar(mao, Vector3.UP * 0.5, SOMBRA, BORDA, 0.3 + 0.3 * l.passos_no_estado / l.golpe_atual.preparo, 0.05, 0.2)


## Azar, pressa e cura acontecem nele, e nao onde o dado parou.
func _no_corpo(l: Lutador, numero: int) -> void:
	var peito := l.posicao + Vector3.UP
	match numero:
		1:
			casa.baforadas.estourar(20, peito, l.recuo.normalized() * 0.5, 1.0, 9.0, SOMBRA, FUMACA, 0.5, 0.5)
			casa.baforadas.estourar(8, peito, Vector3.UP * 0.4, 1.0, 11.0, NUMERO, BORDA, 0.26, 0.3)
		2:
			for i in 18:
				var a := TAU * i / 18.0
				casa.baforadas.soltar(l.posicao + Vector3(cos(a), 0.1, sin(a)) * 0.5, Vector3(cos(a), 0.4, sin(a)) * 6.0, BORDA, SOMBRA, 0.28, 0.04, 0.4)
		3:
			for i in 22:
				var a := TAU * i / 11.0
				var volta := Vector3(cos(a), 0, sin(a)) * 0.6
				casa.baforadas.soltar(l.posicao + volta + Vector3.UP * i * 0.07, Vector3.UP * 2.4, NUMERO, BORDA, 0.2, 0.05, 0.7, -2.0)


static func _plano(v: Vector3) -> float:
	return Vector2(v.x, v.z).length()


func _estourar(onde: Vector3, tamanho: float) -> void:
	casa.baforadas.estourar(9, onde, Vector3.UP * 0.2, 1.0, 7.0 * tamanho, SOMBRA, FUMACA, 0.5 * tamanho, 0.4)
	casa.baforadas.estourar(7, onde, Vector3.UP * 0.3, 1.0, 10.0 * tamanho, NUMERO, BORDA, 0.26 * tamanho, 0.28)


func _lancar(l: Lutador) -> void:
	var c := l.dados.corrente
	var passos := c.passos_lado if absf(l.velocidade.y) < 0.1 else c.passos_cima
	var mao := l.posicao + Vector3.UP * 1.4
	var rumo := l.velocidade.normalized()
	_correntes[l.indice].lancar(mao + l.velocidade * passos / Movimento.PASSOS_POR_SEGUNDO + rumo * CorrenteVisao.FOLGA)
	casa.baforadas.estourar(14, mao, -rumo * 0.6, 0.8, 5.0, BORDA, FUMACA, 0.28, 0.35)
