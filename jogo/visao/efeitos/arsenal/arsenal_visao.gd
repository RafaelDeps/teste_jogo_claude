class_name ArsenalVisao
extends KitVisao
## Armas que aparecem na mao, disparos e a roda de armas do especial.

const MALHAS := "res://arte/modelos/lutadores/arsenal_armas.glb"
const CLARO := Color(1.0, 0.86, 0.3)
const QUENTE := Color(1.0, 0.36, 0.08)
const FUMACA := Color(0.75, 0.72, 0.7)
const CINZA := Color(0.3, 0.27, 0.3)
const ARMAS := ["escopeta", "marreta", "torreta_cabeca", "escopeta", "marreta", "torreta_cabeca"]
## O que ela carrega nas costas e segura na mao, e a malha de cada um.
const DE_MAO := { "escopeta": "escopeta", "marreta": "marreta", "torreta": "torreta_cabeca" }
## Rapidez com que a arma sai das costas e volta, por segundo.
const SACA := 14.0
## Ferramentas que ela tira do cinto so nos combos.
const DO_CINTO: Array[String] = ["chave", "pistola"]
## Quanto da volta do golpe a arma ainda fica na mao.
const GUARDA := 0.6
const VIDA_DA_RACHA := 0.8

static var _malhas := {}
static var _malha_da_racha: ArrayMesh

class Mao:
	extends RefCounted
	var armas := {}
	var roda: Array[MeshInstance3D] = []
	var tamanho := 0.0
	var qual := ""
	var brasa := 0.0
	## A pistola da esquerda e o chao rachado.
	var outra: MeshInstance3D
	var racha: MeshInstance3D
	var vida_da_racha := 0.0
	var golpe := ""
	var batida := -1
	var costas := { "escopeta": 1.0, "marreta": 1.0, "torreta": 1.0 }


var _maos: Array[Mao] = []


## As armas da mao sao as mesmas das costas, na medida da mao.
static func malha(nome: String) -> Mesh:
	if _malhas.is_empty():
		var cena: Node = (load(MALHAS) as PackedScene).instantiate()
		for no in cena.get_children():
			_malhas[String(no.name)] = (no as MeshInstance3D).mesh
		cena.free()
	return _malhas[nome]


static func novo_material() -> ShaderMaterial:
	var m := Objetos.novo_material("pintado")
	m.set_shader_parameter("cor", load(CorpoOssos.COR % "arsenal"))
	m.set_shader_parameter("relevo", load(CorpoOssos.RELEVO % "arsenal"))
	m.set_shader_parameter("ganho", CorpoOssos.GANHO.get("arsenal", 1.0))
	(m.next_pass as ShaderMaterial).set_shader_parameter("espessura", CorpoOssos.CONTORNO)
	return m


## Arma que esta agora na mao, ou vazio.
func na_mao(quem: int) -> String:
	return _maos[quem].qual if _maos[quem].tamanho > 0.02 else ""


func montar(em: EfeitosPoder) -> void:
	super(em)
	for i in LUGARES:
		var m := Mao.new()
		var material := novo_material()
		for nome: String in DE_MAO:
			m.armas[nome] = _peca(DE_MAO[nome], material)
		for nome: String in ARMAS:
			m.roda.append(_peca(nome, material))
		for nome in DO_CINTO:
			m.armas[nome] = _solta(Objetos.malha(nome), Objetos.material())
		m.outra = _solta(Objetos.malha("pistola"), Objetos.material())
		m.racha = _solta(_rachado(), ApostadorVisao.tinta())
		_maos.append(m)


func limpar() -> void:
	for m in _maos:
		m.tamanho = 0.0
		m.qual = ""
		m.golpe = ""
		m.vida_da_racha = 0.0
		m.outra.hide()
		m.racha.hide()
		for nome: String in m.costas:
			m.costas[nome] = 1.0
		for arma: MeshInstance3D in m.armas.values() + m.roda:
			arma.hide()


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.TROCA_QUENTE:
			_maos[e.quem].brasa = 1.0
			b.estourar(14, casa.bonecos[e.quem].mao(true), Vector3.UP * 0.5, 1.0, 6.0, CLARO, QUENTE, 0.24, 0.35, -3.0)
		Evento.Tipo.EFEITO_NASCEU:
			if e.nome == &"escopeta":
				var frente := luta.lutadores[e.quem].mira
				b.estourar(26, e.posicao + frente * 0.7, frente * 1.5, 0.55, 15.0, CLARO, QUENTE, 0.36, 0.28)
				b.estourar(8, e.posicao + frente * 0.6, Vector3.UP * 0.7 + frente * 0.4, 0.7, 3.0, FUMACA, CINZA, 0.4, 0.7, -1.0)
		Evento.Tipo.ACERTO:
			if e.nome == &"todas_as_armas":
				var de := _maos[e.quem].roda[randi() % ARMAS.size()].global_position
				for i in 9:
					b.soltar(de.lerp(e.posicao, i / 9.0), Vector3.ZERO, CLARO, QUENTE, 0.2, 0.04, 0.16)
				b.estourar(10, e.posicao, Vector3.UP * 0.4, 1.0, 8.0, CLARO, QUENTE, 0.36, 0.35)
			elif e.nome == &"marreta":
				b.estourar(24, e.posicao, luta.lutadores[e.quem].direcao + Vector3.UP * 0.4, 0.8, 11.0, CLARO, CINZA, 0.42, 0.5)
			elif e.nome in [&"arsenal_coronha", &"arsenal_chave"]:
				b.estourar(16, e.posicao, luta.lutadores[e.quem].direcao * 0.6 + Vector3.UP * 0.6, 0.8, 9.0, CLARO, QUENTE, 0.2, 0.4, 10.0)
			elif e.nome == &"arsenal_giro":
				b.estourar(22, e.posicao, luta.lutadores[e.quem].direcao + Vector3.UP * 0.4, 0.9, 11.0, CLARO, CINZA, 0.26, 0.4)


func acompanhar(l: Lutador, luta: Luta, tempo: float, delta: float) -> void:
	var golpe := String(l.golpe_atual.nome) if l.golpe_atual else ""
	var combo := l.golpe_atual as DadosAssinatura if l.estado == Lutador.Estado.ATACANDO else null
	if combo:
		golpe = String(combo.arma) if l.passos_no_estado < combo.preparo + combo.ativo + combo.recuperacao * GUARDA else ""
	# A roda e do especial, que pode ter sido roubado; o resto e do corpo dele.
	_girar_roda(l, luta, golpe == "todas_as_armas", tempo, delta)
	if l.dados.passiva != &"troca_quente":
		return
	var m := _maos[l.indice]
	var boneco := casa.bonecos[l.indice]
	# A torreta fica na mao so ate ser fincada.
	if golpe == "torreta" and l.passos_no_estado > l.golpe_atual.preparo:
		golpe = "fincada"
	var usando := golpe if golpe in m.armas else Cenas.arma(boneco.kit, boneco.cena)
	_encenar(l, boneco)
	if usando != "" and usando != m.qual:
		m.qual = usando
		m.tamanho = 0.0
	# A arma estala na mao quando sai e encolhe quando termina.
	m.tamanho = move_toward(m.tamanho, 1.0 if usando != "" else 0.0, delta * (14.0 if usando != "" else 7.0))
	m.brasa = maxf(0.0, m.brasa - delta * 1.6)
	_guardar_nas_costas(l, luta, golpe, delta)
	for nome: String in m.armas:
		var arma: MeshInstance3D = m.armas[nome]
		arma.visible = nome == m.qual and m.tamanho > 0.02
		if arma.visible:
			arma.global_transform = _pegada(boneco, nome, combo, l.passos_no_estado).scaled_local(Vector3.ONE * m.tamanho * (0.85 if nome == "chave" else 1.0) * (1.0 + 0.3 * m.brasa))
	m.outra.visible = m.qual == "pistola" and m.tamanho > 0.02
	if m.outra.visible:
		m.outra.global_transform = boneco.arma_na_mao(false, false).scaled_local(Vector3.ONE * m.tamanho)
	_bater_combo(l, luta, m, combo, delta)
	if golpe == "marreta" and l.passos_no_estado > l.golpe_atual.preparo - 5 and l.passos_no_estado <= l.golpe_atual.preparo + l.golpe_atual.ativo:
		var jato := m.armas["marreta"] as MeshInstance3D
		for i in 2:
			if EfeitosPoder.as_vezes(80.0, delta):
				casa.baforadas.soltar(jato.global_transform * Vector3(randf_range(-0.06, 0.06), -0.97, 0.36), -l.direcao * 1.5, CLARO, QUENTE, 0.22, 0.05, 0.2)


## Nas costas fica so o que nao esta em uso: na mao, girando no especial ou fincado no chao.
func _guardar_nas_costas(l: Lutador, luta: Luta, golpe: String, delta: float) -> void:
	var m := _maos[l.indice]
	var corpo := casa.bonecos[l.indice].corpo
	var fincada := golpe == "fincada" or luta.efeitos.any(func(e: Efeito) -> bool: return e.dono == l.indice and e.golpe.nome == &"torreta")
	for nome: String in m.costas:
		var fora := golpe == "todas_as_armas" or (nome == m.qual and m.tamanho > 0.02) or (nome == "torreta" and fincada)
		m.costas[nome] = move_toward(m.costas[nome], 0.0 if fora else 1.0, delta * SACA)
		if corpo:
			corpo.guardar(nome, m.costas[nome])


## Como ela segura a arma: de coronha para a frente, de cano para baixo, ou apontada.
func _pegada(boneco: LutadorVisao, nome: String, combo: DadosAssinatura, passo: int) -> Transform3D:
	var t := boneco.arma_na_mao(nome in ["marreta", "chave"])
	if combo and combo.nome == &"arsenal_coronha":
		t.basis = Basis(Vector3.UP, PI) * t.basis
	elif combo and combo.nome == &"arsenal_racha" and passo > combo.preparo:
		# A cabeca da marreta termina no chao, na frente dela.
		t.basis = boneco.global_basis.orthonormalized() * Basis(Vector3.RIGHT, 0.75)
	elif combo and combo.puxa:
		t.basis = boneco.global_basis.orthonormalized() * Basis(Vector3.RIGHT, 0.3)
	return t


## Clarao, bala e chao rachado, uma vez por batida.
func _bater_combo(l: Lutador, luta: Luta, m: Mao, combo: DadosAssinatura, delta: float) -> void:
	m.vida_da_racha = maxf(0.0, m.vida_da_racha - delta)
	m.racha.visible = m.vida_da_racha > 0.0
	if m.racha.visible:
		m.racha.scale = Vector3.ONE * lerpf(1.0, 0.75, smoothstep(0.35, 0.0, m.vida_da_racha))
	var nome := String(combo.nome) if combo else ""
	if nome != m.golpe:
		m.golpe = nome
		m.batida = -1
	if combo == null or l.passos_no_estado <= combo.preparo or l.passos_no_estado > combo.preparo + combo.ativo:
		return
	var agora := Assinatura.batida(l, combo)
	if agora == m.batida:
		return
	m.batida = agora
	var b := casa.baforadas
	var boneco := casa.bonecos[l.indice]
	var frente := l.direcao
	match nome:
		"arsenal_queima_roupa":
			var cano := boneco.mao(true) + frente * 1.0
			b.estourar(26, cano, frente * 1.4, 0.7, 13.0, CLARO, QUENTE, 0.34, 0.24)
			b.estourar(10, cano, Vector3.UP * 0.8, 0.8, 3.5, FUMACA, CINZA, 0.26, 0.6, -1.0)
		"arsenal_pistolas":
			if agora < 2:
				var cano := boneco.mao(agora == 0) + frente * 0.45
				var alvo := luta.inimigo_de(l).posicao + Vector3.UP
				b.estourar(9, cano, frente * 1.2, 0.5, 9.0, CLARO, QUENTE, 0.26, 0.18)
				for i in 7:
					b.soltar(cano.lerp(alvo, i / 7.0), frente * 2.0, Color.WHITE, CLARO, 0.11, 0.03, 0.12)
			else:
				b.estourar(8, boneco.global_position + frente * 1.1 + Vector3.UP, frente, 0.7, 6.0, Color.WHITE, FUMACA, 0.24, 0.25)
		"arsenal_coice":
			b.estourar(26, boneco.mao(true) + Vector3.DOWN * 0.7, Vector3.DOWN * 1.3 + frente * 0.3, 0.6, 14.0, CLARO, QUENTE, 0.32, 0.26)
			b.estourar(10, boneco.mao(true), Vector3.UP, 0.7, 4.0, FUMACA, CINZA, 0.26, 0.6, -1.0)
		"arsenal_racha":
			var chao := l.posicao + frente * combo.alcance
			m.vida_da_racha = VIDA_DA_RACHA
			m.racha.global_transform = Transform3D(Basis(Vector3.UP, randf() * TAU), chao + Vector3.UP * 0.03)
			b.estourar(26, chao + Vector3.UP * 0.15, Vector3.UP * 0.7, 1.6, 9.0, Color(0.95, 0.86, 0.7), Color(0.6, 0.5, 0.4), 0.27, 0.5)
			b.estourar(14, chao + Vector3.UP * 0.2, Vector3.UP * 1.2, 0.8, 11.0, Color(0.55, 0.46, 0.38), Color(0.4, 0.33, 0.28), 0.18, 0.7, 18.0)
		"arsenal_giro":
			for i in 22:
				var a := randf() * TAU
				b.soltar(l.posicao + Vector3(cos(a), 0.1, sin(a)) * combo.raio * randf_range(0.4, 0.9), Vector3(cos(a + 1.1), 0.15, sin(a + 1.1)) * randf_range(3.0, 7.0), Color(0.95, 0.86, 0.7), Color(0.6, 0.5, 0.4), randf_range(0.1, 0.26), 0.04, 0.4)
		"arsenal_chave":
			b.estourar(14, l.posicao + frente * 0.9 + Vector3.UP * 0.1, Vector3.UP * 1.4, 0.5, 10.0, CLARO, QUENTE, 0.17, 0.45, 14.0)


## Rachaduras em volta do lugar da pancada: raios tortos que afinam, escuros com a beira clara.
static func _rachado() -> ArrayMesh:
	if _malha_da_racha:
		return _malha_da_racha
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 11
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const RAIOS := 9
	for r in RAIOS:
		var a := TAU * r / RAIOS + sorte.randf_range(-0.2, 0.2)
		var pontos := [Vector3.ZERO]
		for k in 4:
			a += sorte.randf_range(-0.45, 0.45)
			pontos.append(pontos[-1] + Vector3(cos(a), 0, sin(a)) * sorte.randf_range(0.28, 0.5))
		for camada: Array in [[0.15, 0.0, Color(0.93, 0.8, 0.58)], [0.1, 0.006, Color(0.16, 0.1, 0.1)]]:
			st.set_color(camada[2])
			for k in 4:
				var de: Vector3 = pontos[k]
				var ate: Vector3 = pontos[k + 1]
				var lado: Vector3 = (ate - de).cross(Vector3.UP).normalized() * (camada[0] as float)
				var alto := Vector3.UP * (camada[1] as float)
				var w0 := 1.0 - k / 4.0
				var w1 := 1.0 - (k + 1) / 4.0
				for p: Vector3 in [de - lado * w0, de + lado * w0, ate + lado * w1, de - lado * w0, ate + lado * w1, ate - lado * w1]:
					st.add_vertex(p + alto)
	_malha_da_racha = st.commit()
	return _malha_da_racha


func _encenar(l: Lutador, boneco: LutadorVisao) -> void:
	var b := casa.baforadas
	if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		boneco.amassar(0.3)
		b.estourar(30, l.posicao + l.direcao * 1.1 + Vector3.UP * 0.1, Vector3.UP * 0.5, 1.3, 8.0, Color(0.95, 0.86, 0.7), Color(0.6, 0.5, 0.4), 0.42, 0.6)
		b.estourar(14, l.posicao + l.direcao * 1.1 + Vector3.UP * 0.3, Vector3.UP, 0.9, 9.0, CLARO, QUENTE, 0.2, 0.45, 12.0)
	for quando: float in [0.24, 0.54]:
		if boneco.passou(Cenas.PROVOCACAO, quando):
			b.estourar(12, boneco.mao(true), Vector3.UP * 0.5, 1.0, 6.0, CLARO, QUENTE, 0.18, 0.35, 12.0)


## As armas saem do chao, formam um leque atras dele e disparam uma de cada vez.
func _girar_roda(l: Lutador, luta: Luta, ligado: bool, tempo: float, delta: float) -> void:
	var m := _maos[l.indice]
	var n := l.passos_no_estado - (l.golpe_atual.preparo if ligado else 0)
	var sobe := clampf(float(l.passos_no_estado) / l.golpe_atual.preparo, 0.0, 1.0) if ligado else 0.0
	var alvo := luta.inimigo_de(l).posicao + Vector3.UP
	var lado := l.direcao.cross(Vector3.UP)
	for i in m.roda.size():
		var arma := m.roda[i]
		if not ligado:
			arma.scale = arma.scale.lerp(Vector3.ONE * 0.01, 1.0 - exp(-12.0 * delta))
			arma.visible = arma.visible and arma.scale.x > 0.05
			continue
		var a := PI * (i + 0.5) / m.roda.size()
		var centro := casa.bonecos[l.indice].global_position + Vector3.UP * 1.1 - l.direcao * 0.5
		var onde := centro + (lado * cos(a) * 1.7 + Vector3.UP * (sin(a) * 1.35 + sin(tempo * 5.0 + i) * 0.06)) * sobe
		var coice := 0.0
		var p := l.golpe_atual as DadosPoder
		if n > 0 and (n / p.intervalo) % m.roda.size() == i:
			coice = 1.0 - float(n % p.intervalo) / p.intervalo
		onde -= (alvo - onde).normalized() * coice * 0.35
		arma.visible = true
		var mira := Basis.looking_at(alvo - onde) if alvo.distance_to(onde) > 0.2 else Basis.IDENTITY
		if ARMAS[i] == "escopeta":
			mira = mira * Basis(Vector3.RIGHT, PI / 2)
		elif ARMAS[i] == "marreta":
			# De pe, com a cabeca no alto; na vez dela, bate para a frente.
			mira = mira * Basis(Vector3.RIGHT, -1.1 * coice) * Basis(Vector3.BACK, PI)
		arma.global_transform = Transform3D(mira.scaled(Vector3.ONE * maxf(0.05, sobe) * 0.85), onde)


func _peca(nome: String, material: ShaderMaterial) -> MeshInstance3D:
	return _solta(malha(nome), material)


func _solta(desenho: Mesh, material: Material) -> MeshInstance3D:
	var arma := MeshInstance3D.new()
	arma.mesh = desenho
	arma.material_override = material
	arma.top_level = true
	arma.hide()
	casa.add_child(arma)
	return arma
