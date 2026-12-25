class_name LutadorVisao
extends Node3D
## Corpo do lutador: partes do modelo ligadas por juntas. A pose sai do estado da luta e muda ja no
## primeiro passo de cada acao. Bracos e pernas esticam um pouco para alcancar o alvo, como em desenho.

const E := Lutador.Estado
## Quem muda de corpo no meio da luta. So um dos dois aparece.
const OUTRO_CORPO := { "maldita": "maldita_fera" }
const MODELOS := "res://arte/modelos/lutadores/%s.glb"
const MODELO_PADRAO := "elementos"
## Quanto o corpo corre atras da pose, por segundo. No golpe ele estala.
const PRESSA := 26.0
const PRESSA_GOLPE := 60.0

const ALTURA_QUADRIL := 0.82
const OMBRO := Vector3(0.27, 0.4, 0)
const PESCOCO := Vector3(0, 0.5, 0)
const QUADRIL := Vector3(0.115, -0.04, 0)
const BRACO := 0.27
const ANTEBRACO := 0.25
const COXA := 0.36
const CANELA := 0.32
const ESTICA_MAXIMO := 1.6
## Da cintura ate quase o chao.
const GOMOS_DA_ABA := 5
const DURA_O_PETELECO := 0.24
## Quao rapido o Capoeirista troca de pe parado.
const GINGA := 5.2
## Brilho das marcas em repouso, e quanto sobe e desce por segundo em volta de um poder.
const MARCA_CALMA := 0.12
const MARCA_SOBE := 7.0
const MARCA_DESCE := 2.4
## Energia do parry no corpo e no contorno. Nenhum outro sinal usa este azul no corpo.
const ENERGIA := Color(0.1, 0.45, 1.0)
const ENERGIA_CONTORNO := Color(0.35, 0.85, 1.0)
const ENERGIA_GROSSA := 2.6
## Clarao de quem perdeu vida atras da defesa.
## A pausa valeu: quente, para nunca parecer parry.
const RITMO := Color(1.0, 0.9, 0.7)
const DOEU := Color(1.0, 0.45, 0.05)

var kit := ""
## Entrada, provocacao ou vitoria em andamento, e o momento dela.
var cena := &""
var tempo_cena := 0.0
var _cena_antes := -1.0
## Corpo de malha unica com esqueleto; vazio nos lutadores de partes soltas.
var corpo: CorpoOssos
var _corpos: Array[CorpoOssos] = []
var _partes := {}
var _fitas: Array[Fita] = []
## Abas de casaco: como as fitas, mas presas na cintura.
var _abas: Array[Fita] = []
var _material: ShaderMaterial
var _aro: MeshInstance3D
var _pulso := 0.0
var _pose := Poses.DESCANSO.duplicate()
var _passada := 0.0
var _tempo := 0.0
var _brilho := 0.0
var _cor_brilho := Color.WHITE
var _energia := false
## Cor e grossura do contorno sem energia.
var _contorno := []
var _amassa := 0.0
var _acende := 0.0
var _no_ar := false
## Tempo que falta do gesto de parry.
var _aparando := 0.0
## Tempo que falta do peteleco de esquerda que joga um dado no meio de outro golpe.
var _jogando := 0.0
## Como o corpo fica na mao de quem o segura.
var _preso := {}
## Lugar dele antes de a moto deitar ou empinar os dois.
var _em_pe := Transform3D()
var _apoiado := false


## `cor` marca o jogador no chao. `giro_cor` diferencia dois lutadores iguais.
func montar(nome: String, cor: Color, giro_cor := 0.0) -> void:
	kit = nome
	var caminho := MODELOS % nome
	var cena: Node = (load(caminho if ResourceLoader.exists(caminho) else MODELOS % MODELO_PADRAO) as PackedScene).instantiate()
	var inteiro := CorpoOssos.tem_esqueleto(cena)
	_material = Objetos.novo_material(CorpoOssos.desenho(nome) if inteiro else "lutador")
	_material.set_shader_parameter("giro_cor", giro_cor)
	if inteiro:
		corpo = CorpoOssos.new(self, cena, nome, _material)
		_corpos.append(corpo)
		if OUTRO_CORPO.has(nome):
			_montar_outro(OUTRO_CORPO[nome], giro_cor)
	for no in cena.get_children():
		var parte := no as MeshInstance3D
		if parte == null:
			continue
		if parte.name == &"fita":
			for lado: float in [-1.0, 1.0]:
				_fitas.append(Fita.new(self, parte.mesh, _material, lado))
			continue
		if parte.name == &"aba":
			for lado: float in [-1.0, 1.0]:
				_abas.append(Fita.new(self, parte.mesh, _material, lado, GOMOS_DA_ABA))
			continue
		var m := MeshInstance3D.new()
		m.mesh = parte.mesh
		m.material_override = _material
		add_child(m)
		_partes[String(parte.name)] = m
	cena.free()
	_montar_aro(cor)


func _montar_outro(nome: String, giro_cor: float) -> void:
	var cena: Node = (load(MODELOS % nome) as PackedScene).instantiate()
	var dele := Objetos.novo_material(CorpoOssos.desenho(nome))
	dele.set_shader_parameter("giro_cor", giro_cor)
	_corpos.append(CorpoOssos.new(self, cena, nome, dele))
	_corpos[1].aparecer(false)
	cena.free()


## O corpo novo ja nasce na pose do antigo, encolhido, e estica.
func _trocar_corpo(qual: int) -> void:
	_energizar(false)
	corpo.aparecer(false)
	corpo = _corpos[qual]
	corpo.aparecer(true)
	_material = corpo.malha.material_override
	_amassa = -0.32


func brilhar(forca := 1.0, cor := Color.WHITE) -> void:
	_brilho = maxf(_brilho, forca * 0.85)
	_cor_brilho = cor


func com_energia() -> bool:
	return _energia


func material() -> ShaderMaterial:
	return _material


## Troca a pose da luta pela de uma cena. Vazio volta para a luta.
func encenar(qual: StringName, momento: float) -> void:
	_cena_antes = tempo_cena if qual == cena else -1.0
	cena = qual
	tempo_cena = momento


## Verdadeiro so no quadro em que a cena passa por `momento`.
func passou(qual: StringName, momento: float) -> bool:
	return cena == qual and _cena_antes < momento and tempo_cena >= momento


func amassar(quanto: float) -> void:
	_amassa = -quanto


## Gesto de rebater, por cima da pose livre.
func aparar() -> void:
	_aparando = 0.3


## So a mao esquerda: o golpe da direita continua.
func jogar_de_esquerda() -> void:
	_jogando = DURA_O_PETELECO


## Na mao de alguem. `quanto` leva do corpo solto ate a pose pedida.
func prender(pose: Dictionary, quanto: float) -> void:
	_preso = Poses.misturar(Poses.completa(Poses.VOANDO), Poses.completa(pose), quanto)


## Onde esta uma mao no mundo, para os efeitos sairem dela.
func mao(direita: bool) -> Vector3:
	return _onde("mao_d" if direita else "mao_e").origin


## Onde a arma encaixa. A marreta gira com o golpe; as outras apontam para a frente.
func arma_na_mao(gira: bool, direita := true) -> Transform3D:
	var m := _onde("mao_d" if direita else "mao_e").orthonormalized()
	m.origin += m.basis * Vector3(0, -0.12, 0)
	if gira:
		return m
	return Transform3D(global_transform.basis.orthonormalized() * Basis(Vector3.RIGHT, PI / 2), m.origin)


func _onde(parte: String) -> Transform3D:
	return corpo.junta_no_mundo(parte) if corpo else (_partes[parte] as Node3D).global_transform


## Deita ou vira o corpo inteiro junto com o que ele monta. Vale ate o quadro seguinte.
func apoiar(em: Transform3D) -> void:
	_em_pe = transform
	_apoiado = true
	transform = transform * em


func mostrar(l: Lutador, posicao: Vector3, vencendo: bool, delta: float) -> void:
	if _apoiado:
		transform = _em_pe
		_apoiado = false
	_tempo += delta
	if _corpos.size() > 1 and corpo != _corpos[int(l.fera())]:
		_trocar_corpo(int(l.fera()))
	position = posicao
	var frente := Vector3(l.velocidade.x, 0, l.velocidade.z) if l.estado == E.DASH or _puxado_de_lado(l) else l.direcao
	if frente.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-frente.x, -frente.z), 1.0 - exp(-(90.0 if l.estado == E.AGARRADO or l.segurando >= 0 else 30.0) * delta))
	var alvo := _escolher_pose(l, vencendo, delta) if cena == &"" else Cenas.pose(OUTRO_CORPO[kit] if l.fera() else kit, cena, tempo_cena)
	if cena != &"":
		_pose.corpo = alvo.corpo
	if _aparando > 0.0 and l.estado == E.LIVRE:
		alvo = Poses.misturar(alvo, Poses.completa(Poses.APARANDO), _aparando / 0.3)
	_aparando = maxf(0.0, _aparando - delta)
	if _jogando > 0.0 and l.golpe_atual != null:
		var solta := 1.0 - _jogando / DURA_O_PETELECO
		alvo.mao_e = Vector3(-0.35, 1.55, -0.1).lerp(Vector3(-0.2, 1.2, -1.0), minf(1.0, solta * 2.5))
	_jogando = maxf(0.0, _jogando - delta)
	var batendo := l.golpe_atual != null and l.passos_no_estado > l.golpe_atual.preparo
	var k := 1.0 - exp(-(PRESSA_GOLPE if batendo or l.estado == E.APARANDO else PRESSA) * delta)
	# Depois de uma volta inteira de lado ele segue dali, em vez de desfazer o giro.
	if absf(_pose.corpo.z - alvo.corpo.z) > PI:
		_pose.corpo.z = alvo.corpo.z + wrapf(_pose.corpo.z - alvo.corpo.z, -PI, PI)
	for chave: String in _pose:
		_pose[chave] = lerp(_pose[chave], alvo[chave], k)
	_amassar(l, delta)
	if corpo:
		corpo.posar(_pose, l.estado in [E.LEVANTANDO, E.DERROTADO, E.ARREMESSADO])
		corpo.balancar(_tempo, delta)
	else:
		_posar(l)
	_pintar(l, delta)
	for f in _fitas:
		f.balancar(global_transform * _tronco().translated_local(Vector3(0.05 * f.lado, 0.5, 0.17)), _tempo, delta)
	for f in _abas:
		f.balancar(global_transform * _tronco().translated_local(Vector3(0.115 * f.lado, 0.05, 0.17)), _tempo, delta)
	_aro.visible = l.chao != Mapa.VAZIO
	if _aro.visible:
		_aro.global_position = Vector3(global_position.x, l.chao + 0.03, global_position.z)
	_aro.scale = Vector3(1.0 + _pulso, 0.1, 1.0 + _pulso)


func _escolher_pose(l: Lutador, vencendo: bool, delta: float) -> Dictionary:
	match l.estado:
		E.LIVRE:
			return _livre(l, vencendo, delta)
		E.ATACANDO, E.EM_ESPECIAL:
			return Poses.golpe(l)
		E.DASH:
			return Poses.completa(Poses.DASH)
		E.PUXADO:
			# Vindo de um mortal, chega pelo caminho curto.
			_pose.corpo.x = wrapf(_pose.corpo.x, -PI, PI)
			return Poses.completa(Poses.PUXADO_DE_LADO if _puxado_de_lado(l) else Poses.PUXADO)
		E.DEFENDENDO:
			return Poses.completa(Poses.GUARDA)
		E.APARANDO:
			return Poses.completa(Poses.PARRY if l.aparando() else Poses.PARRY_ERROU)
		E.ATORDOADO:
			var tonto := Poses.completa(Poses.ATORDOADO)
			tonto.quadril += Vector3(sin(_tempo * 70.0) * 0.04, 0, 0)
			return tonto
		E.AGARRADO:
			return _preso if not _preso.is_empty() else Poses.completa(Poses.ATORDOADO)
		E.ARREMESSADO:
			var voa := Poses.completa(Poses.VOANDO)
			voa.corpo = Vector3(l.passos_no_estado * 0.25, 0, 0)
			_pose.corpo = voa.corpo
			return voa
		E.LEVANTANDO:
			var chao := Poses.completa(Poses.CAIDO)
			var falta := 1.0 - smoothstep(4.0, 22.0, l.passos_no_estado)
			chao.corpo = Vector3(1.5 * falta, 0, 0)
			chao.quadril = Vector3(0, -0.62 * falta, 0)
			if l.passos_no_estado <= 1:
				_pose.corpo = chao.corpo
			return chao
		E.EXPOSTO:
			var mole := Poses.completa(Poses.EXPOSTO)
			mole.corpo = Vector3(0, 0, sin(_tempo * 8.0) * 0.16)
			mole.cabeca += Vector3(0, 0, sin(_tempo * 8.0) * 0.4)
			return mole
		E.DERROTADO:
			var fim := Poses.completa(Poses.CAIDO)
			fim.corpo = Vector3(1.5, 0, 0)
			fim.quadril = Vector3(0, -0.62, 0)
			return fim
	return Poses.DESCANSO.duplicate()


static func _puxado_de_lado(l: Lutador) -> bool:
	return l.estado == E.PUXADO and absf(l.velocidade.y) < 0.1


func _livre(l: Lutador, vencendo: bool, delta: float) -> Dictionary:
	var local := l.velocidade.rotated(Vector3.UP, -rotation.y)
	if l.no_ar():
		var ar := Poses.completa(Poses.SUBINDO if l.velocidade.y > 0.0 else Poses.DESCENDO)
		if l.pulos_restantes < l.dados.pulos - 1 and l.velocidade.y > 0.0 and not l.corrente_usada:
			# Do segundo pulo em diante ele da um mortal.
			ar.corpo = Vector3(-TAU * (1.0 - clampf(l.velocidade.y / 11.0, 0.0, 1.0)), 0, 0)
			_pose.corpo = ar.corpo
		elif absf(_pose.corpo.x) > PI:
			_pose.corpo = Vector3.ZERO
		return ar
	if absf(_pose.corpo.x) > PI:
		_pose.corpo = Vector3.ZERO
	var andar := Vector2(local.x, local.z).length()
	if l.fera() and not vencendo:
		if andar > 0.8:
			_passada += andar * delta * 1.25
			return PosesFera.galope(_passada, Vector3(local.x, 0, local.z) / 8.0)
		return PosesFera.espreita(_tempo)
	if andar > 0.8:
		return _patinar(local, andar, delta) if kit == "entregadora" else _correr(local, andar, delta)
	if kit == "capoeirista" and not vencendo:
		return Poses.ginga(sin(_tempo * GINGA))
	var p := Poses.completa(Poses.VITORIA if vencendo else {})
	# Parado ele balanca no ritmo, nunca fica duro.
	var balanco := sin(_tempo * (12.0 if vencendo else 8.0))
	p.quadril += Vector3(0, balanco * (0.06 if vencendo else 0.03), 0)
	p.mao_e += Vector3(0, balanco * 0.045, 0)
	p.mao_d += Vector3(0, -balanco * 0.045, 0)
	p.tronco += Vector3(0, balanco * 0.06, 0)
	return p


func _correr(local: Vector3, andar: float, delta: float) -> Dictionary:
	_passada += andar * delta * 1.75
	var s := sin(_passada)
	var c := cos(_passada)
	var rumo := Vector3(local.x, 0, local.z) / 8.0
	var p := Poses.DESCANSO.duplicate()
	p.quadril = Vector3(0, -0.12 + absf(c) * 0.1, 0)
	p.pe_e = Vector3(-0.13, 0.12, 0) + rumo * s * 0.52 + Vector3.UP * maxf(0.0, c) * 0.34
	p.pe_d = Vector3(0.13, 0.12, 0) - rumo * s * 0.52 + Vector3.UP * maxf(0.0, -c) * 0.34
	p.mao_e = Vector3(-0.36, 1.02 + 0.12 * s, -0.12 + s * 0.42)
	p.mao_d = Vector3(0.36, 1.02 - 0.12 * s, -0.12 - s * 0.42)
	p.tronco = Vector3(rumo.z * 0.42, s * 0.35, -rumo.x * 0.3)
	return p


## De patins: uma perna empurra para fora e para tras enquanto a outra desliza embaixo do corpo.
func _patinar(local: Vector3, andar: float, delta: float) -> Dictionary:
	_passada += andar * delta * 0.72
	var s := sin(_passada)
	var c := cos(_passada)
	var rumo := Vector3(local.x, 0, local.z) / 8.0
	var fora := Vector3(-rumo.z, 0, rumo.x)
	var p := Poses.DESCANSO.duplicate()
	# O peso vai de um pe para o outro.
	p.quadril = Vector3(0, -0.2 + 0.05 * absf(c), 0) + fora * s * 0.1
	var empurra := maxf(0.0, -s)
	p.pe_e = Vector3(-0.1, 0.12, 0) + rumo * (0.16 - 0.62 * empurra) + Vector3(-0.3 * empurra, 0.16 * maxf(0.0, c) * empurra, 0)
	empurra = maxf(0.0, s)
	p.pe_d = Vector3(0.1, 0.12, 0) + rumo * (0.16 - 0.62 * empurra) + Vector3(0.3 * empurra, 0.16 * maxf(0.0, -c) * empurra, 0)
	p.mao_e = Vector3(-0.42, 0.98 + 0.14 * absf(s), -0.05 - s * 0.45)
	p.mao_d = Vector3(0.42, 0.98 + 0.14 * absf(s), -0.05 + s * 0.45)
	p.tronco = Vector3(rumo.z * 0.6, -s * 0.4, -rumo.x * 0.35 - s * 0.1)
	p.cabeca = Vector3(-rumo.z * 0.25, s * 0.25, 0)
	return p


## Estica ao subir e amassa ao cair no chao.
func _amassar(l: Lutador, delta: float) -> void:
	if _no_ar and not l.no_ar():
		_amassa = -0.22
	elif not _no_ar and l.no_ar():
		_amassa = 0.16
	_no_ar = l.no_ar()
	_amassa = lerpf(_amassa, 0.0, 1.0 - exp(-14.0 * delta))
	scale = Vector3(1.0 - _amassa * 0.5, 1.0 + _amassa, 1.0 - _amassa * 0.5)


func _quadril() -> Transform3D:
	return Transform3D(Basis.from_euler(_pose.corpo), Vector3.UP * ALTURA_QUADRIL + _pose.quadril)


func _tronco() -> Transform3D:
	var q := _quadril()
	return Transform3D(q.basis * Basis.from_euler(_pose.tronco), q.origin)


func _posar(l: Lutador) -> void:
	var quadril := _quadril()
	var tronco := _tronco()
	_por("tronco", tronco)
	var olhar := quadril.basis * Basis.from_euler(Vector3(_pose.tronco.x * 0.35, _pose.tronco.y * 0.2, 0) + _pose.cabeca)
	_por("cabeca", Transform3D(olhar, tronco * PESCOCO))
	for lado: String in ["e", "d"]:
		var s := -1.0 if lado == "e" else 1.0
		var ombro := tronco * (OMBRO * Vector3(s, 1, 1))
		var mao_em := _girado(quadril, _pose["mao_" + lado])
		var cotovelo := quadril.basis * Vector3(0.7 * s, -0.75, 0.45)
		_membro(ombro, mao_em, BRACO, ANTEBRACO, cotovelo, ["braco_", "ante_", "mao_"], lado, _pose["punho_" + lado])
		var bacia := quadril * (QUADRIL * Vector3(s, 1, 1))
		var pe_em := _girado(quadril, _pose["pe_" + lado])
		_membro(bacia, pe_em, COXA, CANELA, quadril.basis * Vector3(0.25 * s, 0.1, -1), ["coxa_", "canela_", "pe_"], lado, 1.0)
	# Deitado, o corpo encosta no chao em vez de afundar.
	if l.estado in [E.LEVANTANDO, E.DERROTADO] and absf(_pose.corpo.x) > 0.8:
		position.y = maxf(position.y, minf(l.chao, l.posicao.y))


## Alvo de mao ou pe acompanhando o giro do corpo inteiro em volta do quadril.
func _girado(quadril: Transform3D, alvo: Vector3) -> Vector3:
	if _pose.corpo.length_squared() < 0.0001:
		return alvo
	return quadril.origin + quadril.basis * (alvo - Vector3.UP * ALTURA_QUADRIL - _pose.quadril)


## Duas juntas ate o alvo. `dobra` diz para onde o cotovelo ou o joelho aponta.
func _membro(de: Vector3, ate: Vector3, a: float, b: float, dobra: Vector3, nomes: Array, lado: String, tamanho: float) -> void:
	var linha := ate - de
	var d := maxf(linha.length(), 0.05)
	var rumo := linha / d
	var estica := clampf(d / ((a + b) * 0.99), 1.0, ESTICA_MAXIMO)
	a *= estica
	b *= estica
	d = minf(d, (a + b) * 0.995)
	d = maxf(d, absf(a - b) + 0.02)
	var x := (a * a - b * b + d * d) / (2.0 * d)
	var fora := (dobra - rumo * dobra.dot(rumo)).normalized()
	var junta := de + rumo * x + fora * sqrt(maxf(0.0, a * a - x * x))
	var fim := de + rumo * d
	_por(nomes[0] + lado, Transform3D(_ao_longo(junta - de, estica), de))
	_por(nomes[1] + lado, Transform3D(_ao_longo(fim - junta, estica), junta))
	var ponta := _ao_longo(fim - junta, 1.0)
	if nomes[2] == "pe_":
		# No chao a sola fica reta; no ar o pe acompanha a canela.
		var solto := clampf((ate.y - 0.16) / 0.3, 0.0, 1.0) * 0.7
		ponta = Basis(Quaternion(Basis.from_euler(_pose.corpo)).slerp(Quaternion(ponta), solto))
	_por(nomes[2] + lado, Transform3D(ponta.scaled(Vector3.ONE * tamanho), fim))


## Base com -Y na direcao pedida e o lado direito do corpo mantido.
func _ao_longo(rumo: Vector3, estica: float) -> Basis:
	var y := -rumo.normalized()
	var lado := Vector3.RIGHT - y * y.x
	var x := lado.normalized() if lado.length_squared() > 0.001 else Vector3.BACK.cross(y).normalized()
	return Basis(x, y * estica, x.cross(y))


func _por(nome: String, onde: Transform3D) -> void:
	if _partes.has(nome):
		(_partes[nome] as Node3D).transform = onde


func _pintar(l: Lutador, delta: float) -> void:
	_brilho = maxf(0.0, _brilho - delta * 7.0)
	var pisca := 0.0
	if l.estado == E.LEVANTANDO or l.imune:
		pisca = 0.35 + 0.35 * sin(_tempo * 45.0)
	elif l.estado == E.DASH and l.passos_no_estado <= 6:
		pisca = 0.5
	var forte := l.golpe_atual is DadosPoder or cena in [Cenas.ENTRADA, Cenas.VITORIA]
	# A raiva dela se le no corpo: brasa acesa conforme a barra enche.
	var calma := maxf(MARCA_CALMA, l.furia / KitMaldita.CHEIA)
	_acende = move_toward(_acende, 1.0 if forte else calma, delta * (MARCA_SOBE if forte else MARCA_DESCE))
	if corpo:
		_material.set_shader_parameter("acende", _acende)
	_energizar(l.aparando())
	if _energia and _cor_brilho == RITMO:
		_brilho = 0.0
	var energia := 0.27 + 0.06 * sin(_tempo * 40.0) if _energia else 0.0
	_material.set_shader_parameter("cor_clarao", ENERGIA if energia > maxf(_brilho, pisca) else _cor_brilho if _brilho > pisca else Color.WHITE)
	_material.set_shader_parameter("clarao", clampf(maxf(maxf(_brilho, pisca), energia), 0.0, 1.0))


## Sem transicao: a luz diz exatamente quando o parry vale.
func _energizar(ligada: bool) -> void:
	if ligada == _energia:
		return
	_energia = ligada
	var casca := _material.next_pass as ShaderMaterial
	if ligada:
		_contorno = [casca.get_shader_parameter("cor"), casca.get_shader_parameter("espessura")]
	casca.set_shader_parameter("cor", ENERGIA_CONTORNO if ligada else _contorno[0])
	casca.set_shader_parameter("espessura", CorpoOssos.CONTORNO * ENERGIA_GROSSA if ligada else _contorno[1])


func aro() -> MeshInstance3D:
	return _aro


## Aro do chao maior por um instante: a batida de quem luta no ritmo.
func pulsar(quanto: float) -> void:
	_pulso = quanto


func _montar_aro(cor: Color) -> void:
	var malha := TorusMesh.new()
	malha.inner_radius = 0.44
	malha.outer_radius = 0.52
	malha.ring_segments = 4
	malha.rings = 28
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(cor, 0.75)
	_aro = MeshInstance3D.new()
	_aro.mesh = malha
	_aro.material_override = m
	_aro.scale.y = 0.1
	_aro.top_level = true
	_aro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_aro)
