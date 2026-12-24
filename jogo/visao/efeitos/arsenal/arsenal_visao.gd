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

static var _malhas := {}

class Mao:
	extends RefCounted
	var armas := {}
	var roda: Array[MeshInstance3D] = []
	var tamanho := 0.0
	var qual := ""
	var brasa := 0.0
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
	var m := Objetos.novo_material("heroi")
	m.set_shader_parameter("cor", load(CorpoOssos.COR % "arsenal"))
	m.set_shader_parameter("relevo", load(CorpoOssos.RELEVO % "arsenal"))
	m.set_shader_parameter("ganho", CorpoOssos.GANHO.get("arsenal", 2.1))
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
		_maos.append(m)


func limpar() -> void:
	for m in _maos:
		m.tamanho = 0.0
		m.qual = ""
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


func acompanhar(l: Lutador, luta: Luta, tempo: float, delta: float) -> void:
	var golpe := String(l.golpe_atual.nome) if l.golpe_atual else ""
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
			arma.global_transform = casa.bonecos[l.indice].arma_na_mao(nome == "marreta").scaled_local(Vector3.ONE * m.tamanho * (1.0 + 0.3 * m.brasa))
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
	var arma := MeshInstance3D.new()
	arma.mesh = malha(nome)
	arma.material_override = material
	arma.top_level = true
	arma.hide()
	casa.add_child(arma)
	return arma
