class_name CorpoOssos
extends RefCounted
## Corpo de uma malha so, com esqueleto. Recebe as mesmas poses dos corpos de partes soltas e as leva para
## as medidas deste lutador. Todo osso fica solto no esqueleto: a conta de cada um sai pronta daqui.

const COR := "res://arte/texturas/lutadores/%s_cor.png"
const RELEVO := "res://arte/texturas/lutadores/%s_relevo.png"
## Quem ja tem a pintura feita a mao por cima do modelo (021): a luz dela vem na textura.
const PINTADOS_A_MAO := ["tinta", "arsenal", "maldita", "invocadora", "dj", "ronin"]
## Voltaram ao modelo de antes da 014, que foi pintado para outra luz e outro contorno.
const DE_ANTES := ["apostador", "elementos", "campea", "entregadora", "medica", "sucateiro", "capoeirista", "maldita_fera"]
## Quanto a arena clareia a textura de quem veste claro; os outros usam o valor do desenho.
const GANHO := { "tinta": 1.1, "elementos": 1.5, "arsenal": 1.1, "invocadora": 1.1, "dj": 1.1, "ronin": 1.1, "campea": 1.5, "entregadora": 1.5, "medica": 1.5, "sucateiro": 1.5, "capoeirista": 1.5, "maldita": 1.1, "maldita_fera": 1.5, "motoqueira": 1.1, "vocalista": 1.1, "apostador": 2.1 }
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
## Quanto o queixo solto da fera desce com a boca toda aberta.
const ABRE_BOCA := 0.62
const CONTORNO := 0.0045
## A casca fica atras do corpo: o contorno so aparece em volta dele, nunca riscando por dentro.
const RECUO_DO_CONTORNO := 0.16
const CONTORNO_DE_ANTES := 0.009
const RECUO_DE_ANTES := 0.03
const LADOS: Array[String] = ["e", "d"]
## Tudo que balanca: comeco do nome dos ossos, onde prende, quanto volta sozinho e, se nao puder ir longe, ate
## onde a ponta sai do lugar. Cada lutador traz so os seus.
const PANOS := [["saia_", "quadril", 0.35, INF], ["cauda_", "quadril", 0.3, INF], ["capa_", "peito", 0.6, INF],
	["mecha_", "cabeca", 0.7, 0.07], ["dread_", "cabeca", 0.7, 0.045], ["barba_", "cabeca", 0.6, 0.06], ["tranca_", "cabeca", 0.35, 0.09], ["trancao_", "peito", 0.3, 0.13],
	["cabaca_", "quadril", 0.35, 0.06], ["dados_", "quadril", 0.04, INF], ["ponta_", "quadril", 0.35, 0.16], ["vareta_", "peito", 0.55, 0.16],
	["corrente_", "peito", 0.12, 0.2], ["elo_", "ante_d", 0.2, 0.12], ["soroe_", "peito", 0.22, 0.13], ["sorod_", "peito", 0.26, 0.11]]

## Arma presa nas costas: some dali quando vai para a mao.
const ARMA := "arma_%s"

var esqueleto: Skeleton3D
var malha: MeshInstance3D
var _dono: Node3D
var _ossos := {}
var _nomes: Array[String] = []
var _repouso: Array[Transform3D] = []
## Do quadro de cada osso ate a pose que o esqueleto pede. Nunca muda.
var _ate_o_osso: Array[Transform3D] = []
## Onde cada osso esta, no espaco do lutador. Os que dobram guardam o eixo -Y no rumo do membro.
var _juntas: Array[Transform3D] = []
## Quadro de cada osso com o corpo na pose do modelo.
var _quadro := {}
var _panos: Array[PanoOssos] = []
var _tronco: Meio
var _lados: Array[Lado] = []
var _quadril_alto := 0.0
var _ombro_alto := 0.0
var _pe_alto := 0.0
var _perna := 0.0
var _braco_longo := 0.0
var grosso := 1.0
var _eixo_dedo := {}
## Quanto de cada arma aparece nas costas, de 0 a 1.
var _guardadas := {}


## Ossos do meio do corpo e a distancia de um ao outro, medidos uma vez so.
class Meio:
	var quadril: int
	var cintura: int
	var peito: int
	var cabeca: int
	## So quem tem o queixo solto; os outros, -1.
	var queixo := -1
	var ate_queixo: Vector3
	var ate_cintura: Vector3
	var ate_peito: Vector3
	var ate_cabeca: Vector3
	var ate_arma := {}


## O mesmo para um braco e uma perna.
class Lado:
	var nome: String
	var sinal: float
	var ombro: int
	var braco: int
	var ante: int
	var mao: int
	var dedos: int
	var pontas: int
	var polegar: int
	var coxa: int
	var canela: int
	var pe: int
	var ate_ombro: Vector3
	var ate_braco: Vector3
	var ate_dedos: Vector3
	var ate_pontas: Vector3
	var ate_polegar: Vector3
	var ate_coxa: Vector3
	var longo_braco: float
	var longo_ante: float
	var longo_coxa: float
	var longo_canela: float
	var base_da_mao: Basis
	var volta_da_mao: Basis
	var volta_da_canela: Basis
	var rumo_da_mao: Vector3
	var eixo_dedo: Vector3
	var chave_mao: String
	var chave_punho: String
	var chave_dedos: String
	var chave_pe: String


static func desenho(nome: String) -> String:
	if nome in DE_ANTES:
		return "heroi"
	return "pintura" if nome in PINTADOS_A_MAO else "pintado"


static func contorno(nome: String) -> float:
	return CONTORNO_DE_ANTES if nome in DE_ANTES else CONTORNO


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
	(material.next_pass as ShaderMaterial).set_shader_parameter("espessura", contorno(nome))
	(material.next_pass as ShaderMaterial).set_shader_parameter("recuo", RECUO_DE_ANTES if nome in DE_ANTES else RECUO_DO_CONTORNO)
	malha.material_override = material
	# O pano balanca para fora da caixa do modelo parado.
	malha.custom_aabb = AABB(Vector3(-1.6, -1.2, -1.6), Vector3(3.2, 4.0, 3.2))
	for i in esqueleto.get_bone_count():
		_ossos[esqueleto.get_bone_name(i)] = i
		_nomes.append(esqueleto.get_bone_name(i))
		_repouso.append(esqueleto.get_bone_global_rest(i))
		_juntas.append(Transform3D.IDENTITY)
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
	return _juntas[_ossos[nome]]


func junta_no_mundo(nome: String) -> Transform3D:
	return _dono.global_transform * junta(nome)


## Volta ao corpo como saiu do modelo.
func repousar() -> void:
	for nome: String in _ossos:
		esqueleto.set_bone_pose(_ossos[nome], _repouso[_ossos[nome]])
		_juntas[_ossos[nome]] = _quadro[nome]


func tiras() -> Array:
	var todas := []
	for p in _panos:
		todas.append(p.pontos())
	return todas


## `no_chao` solta a trava do pe: deitado, ele pode encostar de qualquer jeito.
func posar(pose: Dictionary, no_chao: bool) -> void:
	var perna := _perna / FEITO_PERNA
	var inclina: Vector3 = pose.tronco
	var q := Transform3D(Basis.from_euler(pose.corpo), Vector3.UP * _quadril_alto + (pose.quadril as Vector3) * Vector3(1, perna, 1))
	por_osso(_tronco.quadril, q)
	var tronco := Basis.from_euler(inclina)
	var cintura := Transform3D(q.basis * Basis(Quaternion.IDENTITY.slerp(Quaternion(tronco), 0.5)), q * _tronco.ate_cintura)
	por_osso(_tronco.cintura, cintura)
	var peito := Transform3D(q.basis * tronco, cintura * _tronco.ate_peito)
	por_osso(_tronco.peito, peito)
	for arma: String in _guardadas:
		var quanto := maxf(_guardadas[arma], 0.001)
		por_osso(_ossos[ARMA % arma], Transform3D(peito.basis * Basis.from_scale(Vector3.ONE * quanto), peito * (_tronco.ate_arma[arma] as Vector3)))
	var olhar := q.basis * Basis.from_euler(Vector3(inclina.x * 0.35, inclina.y * 0.2, 0) + pose.cabeca)
	por_osso(_tronco.cabeca, Transform3D(olhar, peito * _tronco.ate_cabeca))
	if _tronco.queixo >= 0:
		var cabeca := junta("cabeca")
		por_osso(_tronco.queixo, Transform3D(cabeca.basis * Basis(Vector3.RIGHT, -ABRE_BOCA * pose.boca), cabeca * _tronco.ate_queixo))
	for l in _lados:
		_braco(pose, q, peito, l)
		_por_perna(pose, q, l, no_chao)


## Poe ou tira das costas. Quem nao carrega essa arma ignora o pedido.
func guardar(arma: String, quanto: float) -> void:
	if _guardadas.has(arma):
		_guardadas[arma] = quanto


func guardada(arma: String) -> float:
	return _guardadas.get(arma, 0.0)


## Guardado enquanto o outro corpo do mesmo lutador esta a vista.
func aparecer(sim: bool) -> void:
	esqueleto.visible = sim
	for p in _panos:
		p.largar()


func balancar(tempo: float, delta: float) -> void:
	if _panos.is_empty():
		return
	var mundo := _dono.global_transform
	var volta := mundo.affine_inverse()
	var no_caminho := pernas()
	var livre := PackedVector3Array()
	for p in _panos:
		p.balancar(tempo, delta, mundo, volta, no_caminho if p.preso() == "quadril" else livre)


## Coxas e canelas, no mundo, para o casaco nao atravessar.
func pernas() -> PackedVector3Array:
	var r := PackedVector3Array()
	for lado in LADOS:
		for par: Array in [["coxa_", "canela_"], ["canela_", "pe_"]]:
			r.append(junta_no_mundo(par[0] + lado).origin)
			r.append(junta_no_mundo(par[1] + lado).origin)
	return r


func osso(nome: String) -> int:
	return _ossos[nome]


## Quadro do osso, no espaco do lutador.
func por_osso(i: int, onde: Transform3D) -> void:
	_juntas[i] = onde
	esqueleto.set_bone_pose(i, onde * _ate_o_osso[i])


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
	_pe_alto = onde_nasce("pe_d").y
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
	for nome in _nomes:
		var nasce: Transform3D = _quadro[nome]
		for dedo: String in ["dedos_", "pontas_", "polegar_"]:
			if nome.begins_with(dedo):
				nasce.basis = (_quadro["mao_" + nome.trim_prefix(dedo)] as Transform3D).basis
		_ate_o_osso.append(nasce.affine_inverse() * _repouso[_ossos[nome]])
	_medir_meio()
	for lado in LADOS:
		_lados.append(_medir_lado(lado))


func _medir_meio() -> void:
	var m := Meio.new()
	m.quadril = _ossos["quadril"]
	m.cintura = _ossos["cintura"]
	m.peito = _ossos["peito"]
	m.cabeca = _ossos["cabeca"]
	m.ate_cintura = _salto("quadril", "cintura")
	m.ate_peito = _salto("cintura", "peito")
	m.ate_cabeca = _salto("peito", "cabeca")
	if _ossos.has("queixo"):
		m.queixo = _ossos["queixo"]
		m.ate_queixo = _salto("cabeca", "queixo")
	for arma: String in _guardadas:
		m.ate_arma[arma] = _salto("peito", ARMA % arma)
	_tronco = m


func _medir_lado(lado: String) -> Lado:
	var l := Lado.new()
	l.nome = lado
	l.sinal = -1.0 if lado == "e" else 1.0
	for osso_dele: String in ["ombro", "braco", "ante", "mao", "dedos", "pontas", "polegar", "coxa", "canela", "pe"]:
		l.set(osso_dele, _ossos[osso_dele + "_" + lado])
	l.ate_ombro = _salto("peito", "ombro_" + lado)
	l.ate_braco = _salto("ombro_" + lado, "braco_" + lado)
	l.ate_dedos = _salto("mao_" + lado, "dedos_" + lado)
	l.ate_pontas = _salto("dedos_" + lado, "pontas_" + lado)
	l.ate_polegar = _salto("mao_" + lado, "polegar_" + lado)
	l.ate_coxa = _salto("quadril", "coxa_" + lado)
	l.longo_braco = distancia_no_repouso("braco_" + lado, "ante_" + lado)
	l.longo_ante = distancia_no_repouso("ante_" + lado, "mao_" + lado)
	l.longo_coxa = distancia_no_repouso("coxa_" + lado, "canela_" + lado)
	l.longo_canela = distancia_no_repouso("canela_" + lado, "pe_" + lado)
	l.base_da_mao = (_quadro["mao_" + lado] as Transform3D).basis
	l.volta_da_mao = l.base_da_mao.inverse()
	l.volta_da_canela = (_quadro["canela_" + lado] as Transform3D).basis.inverse()
	l.rumo_da_mao = l.ate_dedos.normalized()
	l.eixo_dedo = _eixo_dedo[lado]
	l.chave_mao = "mao_" + lado
	l.chave_punho = "punho_" + lado
	l.chave_dedos = "dedos_" + lado
	l.chave_pe = "pe_" + lado
	return l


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
	return Vector3(v.x * lerpf(1.0, k, 0.5), _pe_alto + (v.y - FEITO_PE) * k, v.z * k)


## Alvo acompanhando o giro do corpo inteiro em volta do quadril.
func _girado(q: Transform3D, alvo: Vector3, pose: Dictionary) -> Vector3:
	if (pose.corpo as Vector3).length_squared() < 0.0001:
		return alvo
	return q.origin + q.basis * (alvo - q.origin)


func _braco(pose: Dictionary, q: Transform3D, peito: Transform3D, l: Lado) -> void:
	var alvo := _girado(q, _alvo_da_mao(pose[l.chave_mao]), pose)
	# O ombro vai um pouco atras da mao: levanta, avanca e recua com ela.
	var raiz := peito * l.ate_ombro
	var reto := peito.basis * l.ate_braco
	var puxa := Quaternion(reto.normalized(), (alvo - raiz).normalized())
	var ombro := Transform3D(Basis(Quaternion.IDENTITY.slerp(puxa, 0.18)) * peito.basis, raiz)
	por_osso(l.ombro, ombro)
	var fim := _membro(ombro * l.ate_braco, alvo, l.braco, l.ante, l.longo_braco, l.longo_ante, q.basis * _para_o_cotovelo(l.sinal), ESTICA_MAXIMO)
	var punho: float = pose[l.chave_punho]
	var mao := Transform3D(_juntas[l.ante].basis.orthonormalized().scaled(Vector3.ONE * (1.0 + (punho - 1.0) * PUNHO)), fim)
	por_osso(l.mao, mao)
	var fecha := clampf(pose[l.chave_dedos] + smoothstep(1.0, 1.35, punho), 0.0, 1.0)
	# Quadro da mao na pose do modelo, girado junta a junta.
	var base := mao.basis * l.volta_da_mao
	var dobra := Basis(l.eixo_dedo, fecha * FECHA_NO_DEDO)
	var junta_do_dedo := fim + base * l.ate_dedos
	por_osso(l.dedos, Transform3D(base * dobra * l.base_da_mao, junta_do_dedo))
	por_osso(l.pontas, Transform3D(base * dobra * dobra * l.base_da_mao, junta_do_dedo + base * dobra * l.ate_pontas))
	# O polegar cruza na frente dos dedos fechados.
	var cruza := Basis(l.rumo_da_mao, fecha * FECHA_NO_POLEGAR * -l.sinal)
	por_osso(l.polegar, Transform3D(base * cruza * l.base_da_mao, fim + base * l.ate_polegar))


func _por_perna(pose: Dictionary, q: Transform3D, l: Lado, no_chao: bool) -> void:
	var pedido: Vector3 = pose[l.chave_pe]
	var alvo := _girado(q, _alvo_do_pe(pedido), pose)
	if not no_chao:
		alvo.y = maxf(alvo.y, _pe_alto)
	var fim := _membro(q * l.ate_coxa, alvo, l.coxa, l.canela, l.longo_coxa, l.longo_canela, q.basis * _para_o_joelho(l.sinal), ESTICA_PERNA)
	# No chao a sola fica reta; no ar o pe acompanha a canela.
	var solto := clampf((pedido.y - 0.16) / 0.3, 0.0, 1.0) * 0.7
	var canela := _juntas[l.canela].basis.orthonormalized() * l.volta_da_canela
	por_osso(l.pe, Transform3D(Basis(Quaternion(Basis.from_euler(pose.corpo)).slerp(Quaternion(canela.orthonormalized()), solto)), fim))


## Duas juntas ate o alvo; devolve onde a ponta parou.
func _membro(de: Vector3, ate: Vector3, osso_a: int, osso_b: int, a: float, b: float, dobra: Vector3, maximo: float) -> Vector3:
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
	por_osso(osso_a, Transform3D(_ao_longo(meio - de, lado, estica), de))
	por_osso(osso_b, Transform3D(_ao_longo(fim - meio, lado, estica), meio))
	return fim


## Eixo em que o cotovelo ou o joelho dobra. O braco nao torce em volta de si.
static func _lado_da_dobra(linha: Vector3, dobra: Vector3) -> Vector3:
	return linha.cross(dobra).normalized()


## Base com -Y no rumo do osso e X no eixo da dobra.
static func _ao_longo(rumo: Vector3, lado: Vector3, estica: float) -> Basis:
	var y := -rumo.normalized()
	var x := (lado - y * y.dot(lado)).normalized()
	return Basis(x, y * estica, x.cross(y))
