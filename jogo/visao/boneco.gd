class_name Boneco
extends Node3D
## Boneco simples de corpo, cabeca, maos e pes soltos. A pose sai do estado da luta, por conta, e muda
## ja no primeiro passo de cada acao. A frente e -Z.

const E := Lutador.Estado
## Quanto as partes correm atras da pose, por segundo.
const PRESSA := 34.0

var _partes := {}
var _materiais: Array[StandardMaterial3D] = []
var _corpo_todo: Node3D
var _pose := {}
var _giro := Vector3.ZERO
var _passada := 0.0
var _tempo := 0.0
var _brilho := 0.0
## Tempo que falta do gesto de parry.
var _aparando := 0.0
var _cor := Color.WHITE


func montar(cor: Color) -> void:
	_cor = cor
	_corpo_todo = Node3D.new()
	add_child(_corpo_todo)
	var tronco := CapsuleMesh.new()
	tronco.radius = 0.27
	tronco.height = 0.85
	_parte("tronco", tronco, cor)
	_parte("cabeca", _bola(0.25), cor.lightened(0.25))
	_parte("mao_e", _bola(0.17), cor.darkened(0.45))
	_parte("mao_d", _bola(0.17), cor.darkened(0.45))
	_parte("pe_e", _bola(0.16), cor.darkened(0.6))
	_parte("pe_d", _bola(0.16), cor.darkened(0.6))
	var visor := BoxMesh.new()
	visor.size = Vector3(0.36, 0.1, 0.12)
	var v := MeshInstance3D.new()
	v.mesh = visor
	v.position = Vector3(0, 0.04, -0.2)
	var preto := StandardMaterial3D.new()
	preto.albedo_color = Color(0.08, 0.06, 0.1)
	v.material_override = preto
	_partes["cabeca"].add_child(v)
	_pose = _descanso()


func brilhar(forca := 1.0) -> void:
	_brilho = maxf(_brilho, forca)


## Gesto de rebater, por cima da pose livre.
func aparar() -> void:
	_aparando = 0.3


func mostrar(l: Lutador, posicao: Vector3, vencendo: bool, delta: float) -> void:
	_tempo += delta
	position = posicao
	var frente := Vector3(l.velocidade.x, 0, l.velocidade.z) if l.estado == E.DASH else l.direcao
	if frente.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-frente.x, -frente.z), 1.0 - exp(-30.0 * delta))
	var alvo := _descanso()
	_giro = Vector3.ZERO
	match l.estado:
		E.LIVRE:
			_livre(l, alvo, vencendo, delta)
		E.ATACANDO:
			_golpe(l, alvo)
		E.DASH:
			_giro.x = -1.0
			alvo.mao_e = Vector3(-0.35, 0.9, 0.5)
			alvo.mao_d = Vector3(0.35, 0.9, 0.5)
			alvo.pe_e = Vector3(-0.15, 0.3, 0.55)
			alvo.pe_d = Vector3(0.15, 0.2, 0.75)
		E.DEFENDENDO:
			alvo.tronco.y -= 0.14
			alvo.cabeca = Vector3(0, 1.38, 0.05)
			alvo.mao_e = Vector3(-0.16, 1.3, -0.42)
			alvo.mao_d = Vector3(0.16, 1.1, -0.42)
			alvo.pe_e = Vector3(-0.3, 0.14, 0.2)
			alvo.pe_d = Vector3(0.3, 0.14, -0.1)
		E.ATORDOADO:
			var treme := sin(_tempo * 70.0) * 0.05
			_giro.x = 0.45
			alvo.cabeca += Vector3(treme, -0.05, 0.22)
			alvo.mao_e = Vector3(-0.6, 1.25, -0.2)
			alvo.mao_d = Vector3(0.6, 1.15, -0.25)
		E.ARREMESSADO:
			_giro.x = l.passos_no_estado * 0.28
			alvo.mao_e = Vector3(-0.7, 1.4, 0.0)
			alvo.mao_d = Vector3(0.7, 1.4, 0.0)
			alvo.pe_e = Vector3(-0.4, 0.2, -0.2)
			alvo.pe_d = Vector3(0.4, 0.2, -0.2)
		E.LEVANTANDO:
			_giro.x = 1.5 * (1.0 - clampf(l.passos_no_estado / 16.0, 0.0, 1.0))
		E.EXPOSTO:
			_giro = Vector3(0.2, 0, sin(_tempo * 9.0) * 0.25)
			alvo.mao_e = Vector3(-0.35, 0.55, 0.1)
			alvo.mao_d = Vector3(0.35, 0.55, 0.1)
			alvo.cabeca += Vector3(sin(_tempo * 9.0) * 0.12, -0.08, 0.05)
		E.DERROTADO:
			_giro.x = 1.5
			alvo.mao_e = Vector3(-0.7, 1.2, 0.0)
			alvo.mao_d = Vector3(0.7, 1.2, 0.0)
	if _aparando > 0.0 and l.estado == E.LIVRE:
		var forca := _aparando / 0.3
		alvo.mao_d = (alvo.mao_d as Vector3).lerp(Vector3(0.75, 1.75, -0.55), forca)
		alvo.mao_e = (alvo.mao_e as Vector3).lerp(Vector3(-0.35, 0.8, 0.45), forca)
		alvo.punho = 1.0 + 0.5 * forca
		_giro = Vector3(0.15, -0.8, 0) * forca
	_aparando = maxf(0.0, _aparando - delta)
	_aplicar(alvo, delta)
	_pintar(l, delta)


func _descanso() -> Dictionary:
	return {
		"tronco": Vector3(0, 0.82, 0), "cabeca": Vector3(0, 1.52, 0),
		"mao_e": Vector3(-0.42, 1.02, -0.3), "mao_d": Vector3(0.42, 0.95, -0.22),
		"pe_e": Vector3(-0.2, 0.14, -0.12), "pe_d": Vector3(0.2, 0.14, 0.14), "punho": 1.0,
	}


func _livre(l: Lutador, alvo: Dictionary, vencendo: bool, delta: float) -> void:
	var local := l.velocidade.rotated(Vector3.UP, -rotation.y)
	if l.no_ar():
		alvo.pe_e = Vector3(-0.2, 0.42, -0.2)
		alvo.pe_d = Vector3(0.2, 0.25, 0.2)
		alvo.mao_e = Vector3(-0.6, 1.35, 0.0)
		alvo.mao_d = Vector3(0.6, 1.35, 0.0)
		if l.pulos_restantes == 0 and l.velocidade.y > 0.0:
			_giro.x = -TAU * (1.0 - clampf(l.velocidade.y / 11.0, 0.0, 1.0))
		return
	var andar := Vector2(local.x, local.z).length()
	if andar > 0.8:
		_passada += andar * delta * 2.1
		var s := sin(_passada)
		var rumo := Vector3(local.x, 0, local.z) / 8.0
		alvo.pe_e += rumo * s * 0.55 + Vector3.UP * maxf(0.0, cos(_passada)) * 0.28
		alvo.pe_d += -rumo * s * 0.55 + Vector3.UP * maxf(0.0, -cos(_passada)) * 0.28
		alvo.mao_e.z -= -s * 0.3
		alvo.mao_d.z -= s * 0.3
		alvo.tronco.y += absf(s) * 0.06
		_giro = Vector3(rumo.z * 0.35, 0, -rumo.x * 0.3)
		return
	# Parado ele balanca no ritmo, nunca fica duro.
	var balanco := sin(_tempo * 9.0)
	alvo.tronco.y += balanco * 0.035
	alvo.cabeca.y += balanco * 0.05
	alvo.mao_e.y += balanco * 0.05
	alvo.mao_d.y -= balanco * 0.05
	if vencendo:
		alvo.mao_e = Vector3(-0.4, 1.95 + balanco * 0.1, 0)
		alvo.mao_d = Vector3(0.4, 1.95 - balanco * 0.1, 0)


func _golpe(l: Lutador, alvo: Dictionary) -> void:
	var g := l.golpe_atual
	var n := l.passos_no_estado
	var preparando := n <= g.preparo
	var volta := clampf(float(n - g.preparo - g.ativo) / g.recuperacao, 0.0, 1.0)
	var peso := 1.0 - volta * volta
	match g.nome:
		&"leve_1":
			_soco(alvo, "mao_d", preparando, peso, Vector3(0.05, 1.25, -1.35), 0.5)
		&"leve_2":
			_soco(alvo, "mao_e", preparando, peso, Vector3(-0.05, 1.2, -1.4), -0.6)
		&"leve_3":
			_soco(alvo, "mao_d", preparando, peso, Vector3(-0.1, 1.75, -1.2), 0.9)
			alvo.tronco.y += 0.0 if preparando else 0.12 * peso
		&"leve_4":
			alvo.pe_d = Vector3(0.25, 0.5, 0.5) if preparando else alvo.pe_d.lerp(Vector3(0.0, 1.2, -1.65), peso)
			_giro = Vector3(-0.25 if preparando else 0.5 * peso, 0.9 if preparando else -0.7 * peso, 0)
			alvo.mao_e.z = 0.2
			alvo.mao_d.z = 0.3
		&"aereo":
			alvo.pe_d = Vector3(0.2, 0.9, 0.3) if preparando else alvo.pe_d.lerp(Vector3(0, 0.35, -1.25), peso)
			alvo.pe_e = Vector3(-0.15, 0.6, 0.2)
			_giro = Vector3(0.4 if preparando else -0.3 * peso, 0, 0.35)
		_:
			var alto := Vector3(0, 2.1, 0.35)
			var baixo := Vector3(0, 0.85, -1.5)
			for mao: String in ["mao_e", "mao_d"]:
				var lado := Vector3(-0.16 if mao == "mao_e" else 0.16, 0, 0)
				alvo[mao] = (alto if preparando else (alvo[mao] as Vector3 - lado).lerp(baixo, peso)) + lado
			alvo.punho = 1.35 if preparando else 1.0 + 0.8 * peso
			_giro.x = 0.4 if preparando else -0.65 * peso


func _soco(alvo: Dictionary, mao: String, preparando: bool, peso: float, longe: Vector3, torce: float) -> void:
	if preparando:
		alvo[mao] = Vector3(0.5 * signf(alvo[mao].x), 1.15, 0.4)
		_giro.y = -torce
		return
	alvo[mao] = (alvo[mao] as Vector3).lerp(longe, peso)
	alvo.punho = 1.0 + 0.45 * peso
	_giro = Vector3(-0.15 * peso, torce * 0.7 * peso, 0)


func _aplicar(alvo: Dictionary, delta: float) -> void:
	var k := 1.0 - exp(-PRESSA * delta)
	for nome: String in _partes:
		_pose[nome] = (_pose[nome] as Vector3).lerp(alvo[nome], k)
		(_partes[nome] as Node3D).position = _pose[nome] - Vector3.UP * 0.8
	_pose.punho = lerpf(_pose.punho, alvo.punho, k)
	for mao: String in ["mao_e", "mao_d"]:
		(_partes[mao] as Node3D).scale = Vector3.ONE * _pose.punho
	# Gira em volta do quadril, nao dos pes.
	_corpo_todo.position = Vector3.UP * 0.8
	if absf(_giro.x) > 1.6:
		_corpo_todo.rotation = _giro
	else:
		_corpo_todo.quaternion = _corpo_todo.quaternion.slerp(Quaternion.from_euler(_giro), k)
	if absf(_giro.x) >= 1.4 and position.y < 0.05:
		_corpo_todo.position.y = 0.35


func _pintar(l: Lutador, delta: float) -> void:
	_brilho = maxf(0.0, _brilho - delta * 7.0)
	var pisca := 0.0
	if l.estado == E.LEVANTANDO or l.imune:
		pisca = 0.35 + 0.35 * sin(_tempo * 45.0)
	elif l.estado == E.DASH and l.passos_no_estado <= 6:
		pisca = 0.6
	for m in _materiais:
		m.emission_energy_multiplier = maxf(_brilho, pisca)


func _parte(nome: String, malha: Mesh, cor: Color) -> void:
	var m := MeshInstance3D.new()
	m.mesh = malha
	var mat := StandardMaterial3D.new()
	mat.albedo_color = cor
	mat.roughness = 1.0
	mat.metallic_specular = 0.0
	mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	mat.emission_enabled = true
	mat.emission = Color.WHITE
	mat.emission_energy_multiplier = 0.0
	mat.next_pass = _casca()
	m.material_override = mat
	_materiais.append(mat)
	_corpo_todo.add_child(m)
	_partes[nome] = m


## Contorno proprio, mais grosso que o do cenario: uma casca escura por fora do corpo.
func _casca() -> StandardMaterial3D:
	var c := StandardMaterial3D.new()
	c.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	c.albedo_color = Color(0.07, 0.04, 0.08)
	c.cull_mode = BaseMaterial3D.CULL_FRONT
	c.grow = true
	c.grow_amount = 0.03
	return c


func _bola(raio: float) -> SphereMesh:
	var b := SphereMesh.new()
	b.radius = raio
	b.height = raio * 2.0
	return b
