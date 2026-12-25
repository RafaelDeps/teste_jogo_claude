class_name MotoqueiraCombo
extends DesenhoCombo
## Golpes de combo dela: a corrente em brasa e pedacos da propria moto, cada um na mao em um golpe.

const FOGO := MotoqueiraVisao.FOGO
const CLARA := MotoqueiraVisao.CLARA
const VERMELHO := MotoqueiraVisao.VERMELHO
const PO := MotoqueiraVisao.PO
const PO_FUNDO := MotoqueiraVisao.PO_FUNDO
const CROMO := Color(0.85, 0.88, 1.0)

var _corrente := Elos.new(64, MotoqueiraVisao.ELO)


func _montar() -> void:
	for nome: String in ["roda_t", "guidao", "cano"]:
		guardar(nome, Objetos.peca("motoqueira", nome, "moto"))
	add_child(_corrente)


func limpar() -> void:
	super()
	_corrente.hide()


func _sempre() -> void:
	if curto not in ["roda", "correntada", "helice"] or volta > 0.55:
		_corrente.hide()


func _desenhar() -> void:
	var frente := l.direcao
	match curto:
		"roda":
			_girar(1.15, g.raio, 1.0)
			if nova:
				arco(0.06 * (batida - 1), batida % 2 == 1, 1.05 + 0.12 * batida, g.raio, FOGO if batida < 2 else CLARA, 0.26)
				_brasas(10, l.posicao + Vector3.UP * 1.1, Vector3.UP * 0.2)
		"helice":
			_girar(1.05, g.raio, 1.0)
			if nova:
				arco(0.0, false, 0.95, g.raio, FOGO, 0.24)
				arco(0.0, true, 0.95, g.raio * 0.8, CLARA, 0.2)
				_brasas(10, l.posicao + Vector3.UP, Vector3.DOWN * 0.3)
		"pneu":
			_pneu(frente)
		"guidao":
			_guidao(frente)
		"correntada":
			_correntada(frente)
		"escapamento":
			_escapamento(frente)
		"do_ceu":
			# A moto quem mostra e a visao dos poderes; aqui e a queda.
			if n > g.preparo and l.no_ar():
				soltar(140.0, l.posicao + Vector3.UP * 0.4, 0.4, Vector3.UP * 6.0, CLARA, FOGO, 0.24, 0.35)
			if nova:
				reta(l.posicao + Vector3.UP * 3.0, l.posicao + Vector3.UP * 0.4, 0.5, FOGO, 0.24)
			if pousou:
				onda(l.posicao + frente * 0.3, 2.2, FOGO)
				_poeira(30, l.posicao + frente * 0.3)
				_brasas(24, l.posicao + Vector3.UP * 0.3, Vector3.UP * 0.8)


## A corrente roda em volta dela, esticada, mais depressa na batida.
func _girar(alto: float, raio: float, sentido: float) -> void:
	if volta > 0.55:
		return
	var mao := osso("mao_d").origin
	var estica := smoothstep(0.1, 0.9, ida) * (1.0 - smoothstep(0.1, 0.55, volta))
	var a := -PI / 2 + sentido * (0.5 * minf(n, g.preparo) + 1.05 * maxf(0.0, n - g.preparo))
	var meio := pe() + Vector3.UP * alto
	var curva := func(t: float) -> Vector3:
		# A ponta vem atrasada: a corrente faz uma curva, nao um pau.
		var b := a - sentido * 1.5 * t * t
		return mao.lerp(meio + Vector3(cos(b), 0.05 * sin(n * 0.9 + t * 5.0), sin(b)) * raio * (0.25 + 0.75 * t) * estica, smoothstep(0.0, 0.35, t))
	var fim := _corrente.estender(curva, maxf(0.4, raio * 1.9 * estica))
	soltar(110.0, fim, 0.1, Vector3.UP, CLARA, FOGO, 0.17, 0.32)


## O pneu rodando na cara, seguro pelas duas maos.
func _pneu(frente: Vector3) -> void:
	if volta > 0.4:
		return
	var onde := osso("mao_d").origin.lerp(osso("mao_e").origin, 0.5) + frente * 0.22
	por("roda_t", Transform3D(base() * Basis(Vector3.RIGHT, -n * 0.85), onde), 1.05, 16.0)
	if batendo:
		soltar(150.0, onde + frente * 0.4 + Vector3.UP * 0.2, 0.12, Vector3.UP * 4.0 - frente * 3.0, CLARA, FOGO, 0.15, 0.3, 7.0)
		soltar(40.0, onde + frente * 0.3, 0.15, Vector3.UP * 1.5, PO, PO_FUNDO, 0.26, 0.45)
	if nova:
		estourar(9, onde + frente * 0.4, Vector3.UP * 0.5 + frente * 0.4, 0.7, 9.0, Color.WHITE, FOGO, 0.13, 0.3, 9.0)
		arco(PI / 2, false, onde.y - pe().y, 0.95, CLARA if batida % 2 else FOGO, 0.14)


## O guidao inteiro de taco, com as duas maos.
func _guidao(frente: Vector3) -> void:
	if volta > 0.5:
		return
	var d := osso("mao_d")
	var e := osso("mao_e")
	var meio := d.origin.lerp(e.origin, 0.5)
	var rumo := (meio - (pe() + Vector3.UP * (meio.y - pe().y))).normalized()
	if rumo.length() < 0.5:
		rumo = frente
	# O pe do guidao fica nas maos e as pontas vao na frente.
	var y := (rumo + Vector3.UP * 0.25).normalized()
	var x := Vector3.UP.cross(y).normalized()
	por("guidao", Transform3D(Basis(x, y, x.cross(y)) * Basis(Vector3.UP, PI / 2), meio - y * 0.05), 1.55, 18.0)
	if nova:
		arco(0.1, false, 1.2, 1.9, CROMO, 0.26)
		arco(0.16, false, 1.05, 1.6, FOGO, 0.24, 0.02)
		estourar(18, alvo(), frente * 0.5, 1.0, 11.0, Color.WHITE, CLARA, 0.15, 0.35, 9.0)


## De cima para baixo, e o chao pega fogo na linha em que ela caiu.
func _correntada(frente: Vector3) -> void:
	if volta > 0.55:
		return
	var mao := osso("mao_d").origin
	var bate := clampf(float(n - g.preparo + 1) / 3.0, 0.0, 1.0)
	var some := smoothstep(0.2, 0.55, volta)
	var tras := mao - frente * 1.3 * ida + Vector3.UP * 0.5 * ida
	var chao := l.posicao + frente * (g.alcance + g.raio * 0.6) + Vector3.UP * 0.12
	var ponta := tras.lerp(chao, bate).lerp(mao, some)
	var alto := Vector3.UP * (1.3 * sin(PI * bate) + 0.35 * (1.0 - bate)) * (1.0 - some)
	var curva := func(t: float) -> Vector3:
		return mao.lerp(ponta, t) + alto * sin(PI * t)
	_corrente.estender(curva, maxf(0.4, mao.distance_to(ponta) * 1.25))
	soltar(90.0, ponta, 0.1, Vector3.UP, CLARA, FOGO, 0.18, 0.35)
	if nova:
		arco_por_cima(false, 1.2, 2.5, FOGO, 0.3)
		onda(l.posicao + frente * g.alcance, g.raio, FOGO)
		_poeira(22, l.posicao + frente * g.alcance)
		for i in 9:
			estourar(3, l.posicao + frente * (0.5 + 0.34 * i) + Vector3.UP * 0.1, Vector3.UP * 0.9, 0.35, 5.5, CLARA, VERMELHO, 0.32, 0.55, -1.0)


## O cano na mao vira canhao: um tiro de fogo para cima.
func _escapamento(frente: Vector3) -> void:
	if volta > 0.5:
		return
	var mao := osso("mao_d").origin
	var y := (Vector3.UP * lerpf(0.2, 1.0, ida) + frente * 0.75).normalized()
	var x := y.cross(frente).normalized() if absf(y.dot(frente)) < 0.98 else base().x
	# O cano foi feito deitado, com a boca em +Z.
	por("cano", Transform3D(Basis(x, y.cross(x), y).orthonormalized(), mao), 0.72, 16.0)
	var boca := mao + y * 0.62
	if ida > 0.4 and n <= g.preparo:
		soltar(80.0, boca, 0.06, y, CLARA, FOGO, 0.1, 0.2)
	if nova:
		reta(boca, boca + y * 2.0, 0.42, CLARA, 0.2)
		reta(boca, boca + y * 1.5, 0.7, FOGO, 0.26)
		estourar(26, boca, y * 1.3, 0.45, 10.0, CLARA, FOGO, 0.28, 0.4)
		estourar(8, boca, y * 0.8, 0.6, 5.0, PO, PO_FUNDO, 0.34, 0.5)


func _brasas(quantas: int, onde: Vector3, rumo: Vector3) -> void:
	estourar(quantas, onde, rumo, 0.9, 8.0, CLARA, FOGO, 0.16, 0.4, 7.0)


func _poeira(quantas: int, onde: Vector3) -> void:
	estourar(quantas, onde + Vector3.UP * 0.1, Vector3.UP * 0.2, 1.3, 7.0, PO, PO_FUNDO, 0.32, 0.45)
