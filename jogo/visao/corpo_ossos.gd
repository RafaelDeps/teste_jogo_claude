class_name CorpoOssos
extends RefCounted
## Corpo de uma malha so, com esqueleto. Recebe as mesmas poses dos corpos de partes soltas e as leva para
## as medidas deste lutador. Todo osso fica solto no esqueleto: a conta de cada um sai pronta daqui.

const COR := "res://arte/texturas/lutadores/%s_cor.png"
const RELEVO := "res://arte/texturas/lutadores/%s_relevo.png"
## Quanto a arena clareia a textura de quem veste claro; os outros usam o valor do desenho.
const GANHO := { "tinta": 1.45, "elementos": 1.5, "arsenal": 1.5, "invocadora": 1.55, "dj": 1.5, "ronin": 1.5, "campea": 1.5, "entregadora": 1.5, "medica": 1.5, "sucateiro": 1.5, "capoeirista": 1.5 }
## Perna mais grossa que a comum empurra o pano para mais longe.
const GROSSO := { "elementos": 1.35 }
## As poses foram feitas para um corpo destas medidas.
const FEITO_QUADRIL := 0.82
const FEITO_OMBRO := 1.22
const FEITO_BRACO := 0.52
const FEITO_PERNA := 0.68
const FEITO_PE := 0.12
## O braco estica um pouco no soco, como borrao de desenho; a perna quase nada.
const ESTICA_MAXIMO := 1.3
const ESTICA_PERNA := 1.06
## Quanto o punho grande das poses aparece em uma mao de tamanho natural.
const PUNHO := 0.22
const FECHA_NO_DEDO := 1.6
const FECHA_NO_POLEGAR := 1.0
const CONTORNO := 0.009
const RECUO_DO_CONTORNO := 0.03
const LADOS: Array[String] = ["e", "d"]
## Tudo que balanca: comeco do nome dos ossos, onde prende, quanto volta sozinho e, se nao puder ir longe, ate
## onde a ponta sai do lugar. Cada lutador traz so os seus.
const PANOS := [["saia_", "quadril", 0.35, INF], ["cauda_", "quadril", 0.3, INF], ["capa_", "peito", 0.6, INF],
	["mecha_", "cabeca", 0.7, 0.07], ["dread_", "cabeca", 0.7, 0.045], ["barba_", "cabeca", 0.6, 0.06], ["tranca_", "cabeca", 0.35, 0.09], ["trancao_", "peito", 0.3, 0.13],
	["cabaca_", "quadril", 0.35, 0.06], ["dados_", "quadril", 0.04, INF], ["ponta_", "quadril", 0.35, 0.16], ["vareta_", "peito", 0.55, 0.16],
	["soroe_", "peito", 0.22, 0.13], ["sorod_", "peito", 0.26, 0.11]]

## Arma presa nas costas: some dali quando vai para a mao.
const ARMA := "arma_%s"

var esqueleto: Skeleton3D
var malha: MeshInstance3D
var _dono: Node3D
var _ossos := {}
var _repouso: Array[Transform3D] = []
## Onde cada osso esta, no espaco do lutador. Os que dobram guardam o eixo -Y no rumo do membro.
var _juntas := {}
## Quadro de cada osso com o corpo na pose do modelo.
var _quadro := {}
var _panos: Array[PanoOssos] = []
var _quadril_alto := 0.0
var _ombro_alto := 0.0
var _perna := 0.0
var _braco_longo := 0.0
var grosso := 1.0
var _eixo_dedo := {}
## Quanto de cada arma aparece nas costas, de 0 a 1.
var _guardadas := {}


static func tem_esqueleto(cena: Node) -> bool:
	return not cena.find_children("*", "Skeleton3D", true, false).is_empty()


func _init(dono: Node3D, cena: Node, nome: String, material: ShaderMaterial) -> void:
	_dono = dono
	esqueleto = cena.find_children("*", "Skeleton3D", true, false)[0]
	malha = esqueleto.find_children("*", "MeshInstance3D", true, false)[0]
	esqueleto.owner = null
	malha.owner = null
	esqueleto.get_parent().remove_child(esqueleto)
	dono.add_child(esqueleto)
	esqueleto.transform = Transform3D.IDENTITY
	material.set_shader_parameter("cor", load(COR % nome))
	material.set_shader_parameter("relevo", load(RELEVO % nome))
	if GANHO.has(nome):
		material.set_shader_parameter("ganho", GANHO[nome])
	# Malha detalhada pede contorno mais fino: nas pecas pequenas ele viraria mancha.
	(material.next_pass as ShaderMaterial).set_shader_parameter("espessura", CONTORNO)
	(material.next_pass as ShaderMaterial).set_shader_parameter("recuo", RECUO_DO_CONTORNO)
	malha.material_override = material
	# O pano balanca para fora da caixa do modelo parado.
	malha.custom_aabb = AABB(Vector3(-1.6, -1.2, -1.6), Vector3(3.2, 4.0, 3.2))
	for i in esqueleto.get_bone_count():
		_ossos[esqueleto.get_bone_name(i)] = i
		_repouso.append(esqueleto.get_bone_global_rest(i))
		if esqueleto.get_bone_name(i).begins_with(ARMA % ""):
			_guardadas[esqueleto.get_bone_name(i).trim_prefix(ARMA % "")] = 1.0
	for i in esqueleto.get_bone_count():
		esqueleto.set_bone_parent(i, -1)
		esqueleto.set_bone_rest(i, _repouso[i])
	grosso = GROSSO.get(nome, 1.0)
	_medir()
	repousar()
	for pano: Array in PANOS:
		_vestir_pano(pano[0], pano[1], pano[2], pano[3])


func repouso(i: int) -> Transform3D:
	return _repouso[i]


## Lugar do osso com o corpo na pose do modelo.
func onde_nasce(nome: String) -> Vector3:
	return _repouso[_ossos[nome]].origin


func distancia_no_repouso(a: String, b: String) -> float:
	return onde_nasce(a).distance_to(onde_nasce(b))


## Quadro da junta no espaco do lutador.
func junta(nome: String) -> Transform3D:
	return _juntas[nome]


func junta_no_mundo(nome: String) -> Transform3D:
	return _dono.global_transform * (_juntas[nome] as Transform3D)


## Volta ao corpo como saiu do modelo.
func repousar() -> void:
	for nome: String in _ossos:
		esqueleto.set_bone_pose(_ossos[nome], _repouso[_ossos[nome]])
		_juntas[nome] = _quadro[nome]


func tiras() -> Array:
	var todas := []
	for p in _panos:
		todas.append(p.pontos())
	return todas


## `no_chao` solta a trava do pe: deitado, ele pode encostar de qualquer jeito.
func posar(pose: Dictionary, no_chao: bool) -> void:
	var perna := _perna / FEITO_PERNA
	var q := Transform3D(Basis.from_euler(pose.corpo), Vector3.UP * _quadril_alto + (pose.quadril as Vector3) * Vector3(1, perna, 1))
	_por("quadril", q)
	var tronco := Basis.from_euler(pose.tronco)
	var cintura := Transform3D(q.basis * Basis(Quaternion.IDENTITY.slerp(Quaternion(tronco), 0.5)), q * _salto("quadril", "cintura"))
	_por("cintura", cintura)
	var peito := Transform3D(q.basis * tronco, cintura * _salto("cintura", "peito"))
	_por("peito", peito)
	for arma: String in _guardadas:
		var quanto := maxf(_guardadas[arma], 0.001)
		_por(ARMA % arma, Transform3D(peito.basis * Basis.from_scale(Vector3.ONE * quanto), peito * _salto("peito", ARMA % arma)))
	var olhar := q.basis * Basis.from_euler(Vector3(pose.tronco.x * 0.35, pose.tronco.y * 0.2, 0) + pose.cabeca)
	_por("cabeca", Transform3D(olhar, peito * _salto("peito", "cabeca")))
	for lado in LADOS:
		_braco(pose, q, peito, lado)
		_por_perna(pose, q, lado, no_chao)


## Poe ou tira das costas. Quem nao carrega essa arma ignora o pedido.
func guardar(arma: String, quanto: float) -> void:
	if _guardadas.has(arma):
		_guardadas[arma] = quanto


func guardada(arma: String) -> float:
	return _guardadas.get(arma, 0.0)


func balancar(tempo: float, delta: float) -> void:
	for p in _panos:
		p.balancar(tempo, delta)


## Coxas e canelas, no mundo, para o casaco nao atravessar.
func pernas() -> PackedVector3Array:
	var r := PackedVector3Array()
	for lado in LADOS:
		for par: Array in [["coxa_", "canela_"], ["canela_", "pe_"]]:
			r.append(junta_no_mundo(par[0] + lado).origin)
			r.append(junta_no_mundo(par[1] + lado).origin)
	return r


## Gira o osso de `nasce` para `agora`, os dois no espaco do lutador.
func por_solto(nome: String, onde: Transform3D) -> void:
	_por(nome, onde)


## Os ossos chamam `saia_2_0`, `saia_2_1`... quando ha varias tiras, ou `dados_0`, `dados_1`... quando e uma so.
func _vestir_pano(comeco: String, preso: String, firme: float, folga: float) -> void:
	var tiras_dele: Array[String] = []
	if _ossos.has(comeco + "0"):
		tiras_dele.append(comeco)
	while _ossos.has("%s%d_0" % [comeco, tiras_dele.size()]):
		tiras_dele.append("%s%d_" % [comeco, tiras_dele.size()])
	for tira in tiras_dele:
		var gomos := 0
		while _ossos.has(tira + str(gomos)):
			gomos += 1
		_panos.append(PanoOssos.new(self, tira, preso, gomos, firme, folga))


func _medir() -> void:
	for nome: String in _ossos:
		_quadro[nome] = Transform3D(Basis.IDENTITY, onde_nasce(nome))
	_quadril_alto = onde_nasce("quadril").y
	_ombro_alto = onde_nasce("braco_d").y
	_perna = distancia_no_repouso("coxa_d", "canela_d") + distancia_no_repouso("canela_d", "pe_d")
	_braco_longo = distancia_no_repouso("braco_d", "ante_d") + distancia_no_repouso("ante_d", "mao_d")
	for lado in LADOS:
		var s := -1.0 if lado == "e" else 1.0
		_medir_membro("braco_" + lado, "ante_" + lado, "mao_" + lado, _para_o_cotovelo(s))
		_medir_membro("coxa_" + lado, "canela_" + lado, "pe_" + lado, _para_o_joelho(s))
		_quadro["pe_" + lado] = Transform3D(Basis.IDENTITY, onde_nasce("pe_" + lado))
		_quadro["mao_" + lado] = Transform3D((_quadro["ante_" + lado] as Transform3D).basis, onde_nasce("mao_" + lado))
		# Os dedos fecham para dentro: o giro leva o rumo da mao para o meio do corpo.
		var rumo := (onde_nasce("dedos_" + lado) - onde_nasce("mao_" + lado)).normalized()
		var eixo := (Vector3.FORWARD + rumo * rumo.z).normalized()
		if eixo.cross(rumo).x * s > 0.0:
			eixo = -eixo
		_eixo_dedo[lado] = eixo


func _medir_membro(a: String, b: String, c: String, dobra: Vector3) -> void:
	var de := onde_nasce(a)
	var meio := onde_nasce(b)
	var fim := onde_nasce(c)
	var lado := _lado_da_dobra(fim - de, dobra)
	_quadro[a] = Transform3D(_ao_longo(meio - de, lado, 1.0), de)
	_quadro[b] = Transform3D(_ao_longo(fim - meio, lado, 1.0), meio)


static func _para_o_cotovelo(s: float) -> Vector3:
	return Vector3(0.7 * s, -0.75, 0.45)


static func _para_o_joelho(s: float) -> Vector3:
	return Vector3(0.25 * s, 0.1, -1)


func _salto(de: String, ate: String) -> Vector3:
	return onde_nasce(ate) - onde_nasce(de)


## Altura feita para o corpo antigo, na altura equivalente deste.
func _altura(y: float) -> float:
	if y < FEITO_QUADRIL:
		return y * _quadril_alto / FEITO_QUADRIL
	if y < FEITO_OMBRO:
		return remap(y, FEITO_QUADRIL, FEITO_OMBRO, _quadril_alto, _ombro_alto)
	return _ombro_alto + (y - FEITO_OMBRO) * _braco_longo / FEITO_BRACO


func _alvo_da_mao(v: Vector3) -> Vector3:
	var k := _braco_longo / FEITO_BRACO
	return Vector3(v.x * k, _altura(v.y), v.z * k)


func _alvo_do_pe(v: Vector3) -> Vector3:
	var k := _perna / FEITO_PERNA
	return Vector3(v.x * lerpf(1.0, k, 0.5), onde_nasce("pe_d").y + (v.y - FEITO_PE) * k, v.z * k)


## Alvo acompanhando o giro do corpo inteiro em volta do quadril.
func _girado(q: Transform3D, alvo: Vector3, pose: Dictionary) -> Vector3:
	if (pose.corpo as Vector3).length_squared() < 0.0001:
		return alvo
	return q.origin + q.basis * (alvo - q.origin)


func _braco(pose: Dictionary, q: Transform3D, peito: Transform3D, lado: String) -> void:
	var s := -1.0 if lado == "e" else 1.0
	var alvo := _girado(q, _alvo_da_mao(pose["mao_" + lado]), pose)
	# O ombro vai um pouco atras da mao: levanta, avanca e recua com ela.
	var raiz := peito * _salto("peito", "ombro_" + lado)
	var reto := peito.basis * _salto("ombro_" + lado, "braco_" + lado)
	var puxa := Quaternion(reto.normalized(), (alvo - raiz).normalized())
	var ombro := Transform3D(Basis(Quaternion.IDENTITY.slerp(puxa, 0.18)) * peito.basis, raiz)
	_por("ombro_" + lado, ombro)
	var de := ombro * _salto("ombro_" + lado, "braco_" + lado)
	var fim := _membro(de, alvo, "braco_" + lado, "ante_" + lado, "mao_" + lado, q.basis * _para_o_cotovelo(s), ESTICA_MAXIMO)
	var punho: float = pose["punho_" + lado]
	var mao := Transform3D((_juntas["ante_" + lado] as Transform3D).basis.orthonormalized().scaled(Vector3.ONE * (1.0 + (punho - 1.0) * PUNHO)), fim)
	_por("mao_" + lado, mao)
	var fecha := clampf(pose["dedos_" + lado] + smoothstep(1.0, 1.35, punho), 0.0, 1.0)
	var antes := mao
	var nasce := _quadro["mao_" + lado] as Transform3D
	var giro := Basis.IDENTITY
	for osso: String in ["dedos_", "pontas_"]:
		# Quadro da mao na pose do modelo, girado junta a junta.
		var de_onde := "mao_" if osso == "dedos_" else "dedos_"
		var salto := nasce.basis.inverse() * giro * _salto(de_onde + lado, osso + lado)
		giro = Basis(_eixo_dedo[lado], fecha * FECHA_NO_DEDO) * giro
		var aqui := Transform3D(mao.basis * nasce.basis.inverse() * giro * nasce.basis, antes.origin + mao.basis * salto)
		_por(osso + lado, aqui, nasce.basis)
		antes = aqui
	# O polegar cruza na frente dos dedos fechados.
	var rumo := (onde_nasce("dedos_" + lado) - onde_nasce("mao_" + lado)).normalized()
	var cruza := Basis(rumo, fecha * FECHA_NO_POLEGAR * -s)
	var volta := nasce.basis.inverse()
	_por("polegar_" + lado, Transform3D(mao.basis * volta * cruza * nasce.basis, fim + mao.basis * volta * _salto("mao_" + lado, "polegar_" + lado)), nasce.basis)


func _por_perna(pose: Dictionary, q: Transform3D, lado: String, no_chao: bool) -> void:
	var s := -1.0 if lado == "e" else 1.0
	var pedido: Vector3 = pose["pe_" + lado]
	var alvo := _girado(q, _alvo_do_pe(pedido), pose)
	if not no_chao:
		alvo.y = maxf(alvo.y, onde_nasce("pe_d").y)
	var bacia := q * _salto("quadril", "coxa_" + lado)
	var fim := _membro(bacia, alvo, "coxa_" + lado, "canela_" + lado, "pe_" + lado, q.basis * _para_o_joelho(s), ESTICA_PERNA)
	# No chao a sola fica reta; no ar o pe acompanha a canela.
	var solto := clampf((pedido.y - 0.16) / 0.3, 0.0, 1.0) * 0.7
	var canela := (_juntas["canela_" + lado] as Transform3D).basis.orthonormalized() * (_quadro["canela_" + lado] as Transform3D).basis.inverse()
	_por("pe_" + lado, Transform3D(Basis(Quaternion(Basis.from_euler(pose.corpo)).slerp(Quaternion(canela.orthonormalized()), solto)), fim))


## Duas juntas ate o alvo; devolve onde a ponta parou.
func _membro(de: Vector3, ate: Vector3, a_nome: String, b_nome: String, c_nome: String, dobra: Vector3, maximo: float) -> Vector3:
	var a := distancia_no_repouso(a_nome, b_nome)
	var b := distancia_no_repouso(b_nome, c_nome)
	var linha := ate - de
	var d := maxf(linha.length(), 0.12)
	var rumo := linha / maxf(linha.length(), 0.001)
	var estica := clampf(d / ((a + b) * 0.99), 1.0, maximo)
	a *= estica
	b *= estica
	d = clampf(d, absf(a - b) + 0.02, (a + b) * 0.995)
	var x := (a * a - b * b + d * d) / (2.0 * d)
	var fora := (dobra - rumo * dobra.dot(rumo)).normalized()
	var meio := de + rumo * x + fora * sqrt(maxf(0.0, a * a - x * x))
	var fim := de + rumo * d
	var lado := _lado_da_dobra(linha, dobra)
	_por(a_nome, Transform3D(_ao_longo(meio - de, lado, estica), de))
	_por(b_nome, Transform3D(_ao_longo(fim - meio, lado, estica), meio))
	return fim


## Eixo em que o cotovelo ou o joelho dobra. O braco nao torce em volta de si.
static func _lado_da_dobra(linha: Vector3, dobra: Vector3) -> Vector3:
	return linha.cross(dobra).normalized()


## Base com -Y no rumo do osso e X no eixo da dobra.
static func _ao_longo(rumo: Vector3, lado: Vector3, estica: float) -> Basis:
	var y := -rumo.normalized()
	var x := (lado - y * y.dot(lado)).normalized()
	return Basis(x, y * estica, x.cross(y))


func _por(nome: String, onde: Transform3D, base_do_repouso: Variant = null) -> void:
	_juntas[nome] = onde
	var i: int = _ossos[nome]
	var nasce: Transform3D = _quadro[nome]
	if base_do_repouso != null:
		nasce.basis = base_do_repouso
	esqueleto.set_bone_pose(i, onde * nasce.affine_inverse() * _repouso[i])
