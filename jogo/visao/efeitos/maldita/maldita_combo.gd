class_name MalditaCombo
extends DesenhoCombo
## Golpes de combo das duas formas: riscos de garra, a corrente da coleira de chicote, e os dentes da fome.

const BRASA := MalditaVisao.BRASA
const CLARA := MalditaVisao.CLARA
const VINHO := MalditaVisao.VINHO
const FUMO := MalditaVisao.FUMO
const PO := MalditaVisao.PO
const PO_FUNDO := MalditaVisao.PO_FUNDO
const JEANS := Color(0.42, 0.55, 0.85)
const FERRO := Color(0.62, 0.6, 0.66)
const CHICOTE := 3.1

var _corrente := Elos.new(46, FERRO)


func _montar() -> void:
	for i in 2:
		nova_peca("mandibula%d" % i, Objetos.malha("mandibula"), Objetos.material())
	add_child(_corrente)


func limpar() -> void:
	super()
	_corrente.hide()


func _sempre() -> void:
	if curto != "chicotada" or volta > 0.6:
		_corrente.hide()


func _desenhar() -> void:
	var frente := l.direcao
	var de := pe()
	match curto:
		"unhadas":
			if nova:
				_garras(-0.55 if batida == 0 else 0.55, batida == 1, 1.15, 1.6, 0.26)
				_brasas(8, alvo(), frente * 0.4)
		"chicotada":
			_chicote(frente)
		"casaco":
			if nova:
				arco(0.12, false, 1.35, 2.0, JEANS, 0.34)
				arco(0.2, false, 1.15, 1.7, VINHO, 0.3, 0.02)
				estourar(12, alvo(), frente * 0.5, 0.9, 7.0, PO, PO_FUNDO, 0.26, 0.4)
		"cabecada":
			if nova:
				var testa := osso("cabeca").origin + frente * 0.35
				for i in 5:
					var rumo := (frente * 0.4 + base() * Vector3(cos(TAU * i / 5.0 + 0.3), sin(TAU * i / 5.0 + 0.3), 0)).normalized()
					reta(testa + rumo * 0.15, testa + rumo * 1.1, 0.12, CLARA if i % 2 else BRASA, 0.24)
				estourar(16, testa, frente * 0.5, 1.1, 9.0, Color.WHITE, BRASA, 0.17, 0.35, 8.0)
		"bota":
			if nova:
				arco(-PI / 2, false, 1.15, 1.8, BRASA, 0.36)
				_poeira(12, de)
				_brasas(10, alvo() + Vector3.UP * 0.4, Vector3.UP)
		"arranhao":
			if nova:
				_descendo(1.25, 1.5, 0.3)
				_brasas(10, alvo(), Vector3.DOWN * 0.3)
		"salto":
			if n > g.preparo and l.no_ar():
				for pe_dela: String in ["pe_d", "pe_e"]:
					soltar(50.0, osso(pe_dela).origin, 0.08, Vector3.UP * 4.0, CLARA, BRASA, 0.1, 0.3)
			if pousou:
				onda(l.posicao + frente * 0.4, 1.7, BRASA)
				_poeira(24, l.posicao + frente * 0.4)
		"fera_despedaca":
			if nova:
				_garras([-0.6, 0.6, -0.1][batida], batida == 1, 1.1, 2.0 + 0.15 * batida, 0.3)
				_brasas(10, alvo(), frente * 0.5)
		"fera_mandibula":
			_morder(frente)
		"fera_garras":
			if nova:
				_garras(0.35, false, 1.15, 2.0, 0.34, 2)
				_garras(-0.35, true, 1.15, 2.0, 0.34, 2)
				_brasas(18, alvo(), frente * 0.3)
		"fera_esmaga":
			if ida > 0.5 and n <= g.preparo:
				soltar(90.0, osso("mao_d").origin, 0.15, Vector3.UP, CLARA, BRASA, 0.13, 0.35)
				soltar(90.0, osso("mao_e").origin, 0.15, Vector3.UP, CLARA, BRASA, 0.13, 0.35)
			if nova:
				onda(l.posicao, g.raio, BRASA)
				_poeira(30, l.posicao)
				_brasas(24, l.posicao + Vector3.UP * 0.3, Vector3.UP * 0.8)
		"fera_chifrada":
			if nova:
				for lado: float in [-0.22, 0.22]:
					var meio := base().x * lado
					riscar(Transform3D((base() * Basis(Vector3.BACK, -PI / 2 + lado * 1.4)).scaled_local(Vector3.ONE * 2.0), de + meio + Vector3.UP * 1.25), true, CLARA if lado < 0.0 else BRASA, 0.4)
				_poeira(18, l.posicao)
		"fera_rasante":
			if nova:
				_garras(0.15, false, 0.95, 2.1, 0.32)
				_brasas(12, alvo(), frente)
		"fera_queda":
			if n > g.preparo and l.no_ar():
				soltar(120.0, osso("mao_d").origin, 0.2, Vector3.UP * 5.0, CLARA, BRASA, 0.14, 0.35)
				soltar(60.0, osso("peito").origin, 0.3, Vector3.UP * 4.0, VINHO, FUMO, 0.26, 0.35)
			if pousou:
				onda(l.posicao + frente * 0.4, 2.1, BRASA)
				_poeira(32, l.posicao + frente * 0.4)
				_brasas(20, l.posicao + frente * 0.4, Vector3.UP * 0.8)


## Riscos paralelos de unha, um atras do outro.
func _garras(giro: float, ao_contrario: bool, altura: float, raio: float, fica: float, quantas := 3) -> void:
	for i in quantas:
		arco(giro, ao_contrario, altura + 0.2 * (i - (quantas - 1) / 2.0), raio * (1.0 - 0.07 * absf(i - 1.0)), CLARA if i == 1 else BRASA, fica, 0.012 * i)


## As duas maos de cima para baixo: riscos em pe, lado a lado.
func _descendo(altura: float, raio: float, fica: float) -> void:
	for i in 4:
		var lado := base().x * (0.16 * (i - 1.5) + (0.1 if i > 1 else -0.1))
		var gira := base() * Basis(Vector3.BACK, PI / 2 + 0.12 * (i - 1.5))
		riscar(Transform3D(gira.scaled_local(Vector3.ONE * raio), pe() + lado + Vector3.UP * altura), true, CLARA if i in [1, 2] else BRASA, fica, 0.01 * i)


## No preparo a corrente cai para tras; na batida ela corre inteira e estala na ponta.
func _chicote(frente: Vector3) -> void:
	if volta > 0.6:
		return
	var mao := osso("mao_d").origin
	var solta := clampf(float(n - g.preparo + 1) / 3.0, 0.0, 1.0)
	var some := smoothstep(0.15, 0.6, volta)
	var fim := l.posicao + frente * CHICOTE + Vector3.UP * lerpf(1.15, 0.2, smoothstep(0.0, 0.5, volta))
	var tras := mao - frente * 1.1 * ida + Vector3.DOWN * 0.5
	var ponta := tras.lerp(fim, solta).lerp(mao, some)
	var barriga := Vector3.UP * (0.75 * sin(PI * solta) + 0.25) * (1.0 - some)
	var curva := func(t: float) -> Vector3:
		return mao.lerp(ponta, t) + barriga * sin(PI * t) + Vector3.UP * 0.09 * sin(t * 14.0 - n * 1.3) * t * (1.0 - solta * 0.5)
	_corrente.estender(curva, maxf(0.3, mao.distance_to(ponta) * 1.15))
	if nova:
		arco(0.25, false, 1.2, 2.6, FERRO, 0.2)
		estourar(18, fim, frente * 0.3, 1.2, 11.0, Color.WHITE, BRASA, 0.17, 0.35, 8.0)
	elif batendo:
		soltar(90.0, ponta, 0.08, Vector3.UP, CLARA, BRASA, 0.12, 0.3)


## Duas arcadas de dentes na frente do focinho, abertas no preparo e fechadas na batida.
func _morder(frente: Vector3) -> void:
	if volta > 0.45:
		return
	var fecha := clampf(float(n - g.preparo) / 2.0, 0.0, 1.0)
	var deita := Basis(base().x, frente, base().x.cross(frente))
	var onde := l.posicao + frente * lerpf(0.45, 0.65, fecha) + Vector3.UP * 1.2
	for i in 2:
		por("mandibula%d" % i, Transform3D(deita * Basis(Vector3.UP, PI * i) * Basis(Vector3.RIGHT, lerpf(0.25, 1.42, fecha)), onde), 0.9 * smoothstep(0.2, 0.8, ida), 16.0)
	if nova:
		estourar(22, onde + frente * 0.8, frente * 0.3, 1.2, 11.0, CLARA, BRASA, 0.18, 0.4, 9.0)


func _brasas(quantas: int, onde: Vector3, rumo: Vector3) -> void:
	estourar(quantas, onde, rumo, 0.9, 8.0, CLARA, BRASA, 0.14, 0.4, 7.0)


func _poeira(quantas: int, onde: Vector3) -> void:
	estourar(quantas, onde + Vector3.UP * 0.1, Vector3.UP * 0.2, 1.3, 7.0, PO, PO_FUNDO, 0.32, 0.45)
