class_name MotoqueiraVisao
extends KitVisao
## A moto que aparece embaixo dela, o fogo dos canos, a curva deitada, o cavalo de pau, a empinada e o laco.

const FOGO := Color(1.0, 0.42, 0.06)
const CLARA := Color(1.0, 0.86, 0.5)
const VERMELHO := Color(0.82, 0.1, 0.03)
const PO := Color(0.74, 0.7, 0.68)
const PO_FUNDO := Color(0.42, 0.38, 0.38)
const ELO := Color(1.0, 0.52, 0.14)

## Onde fica cada peca da moto, com a frente em -Z e o chao em zero. Sao as medidas de moto.py.
const PECAS := { "moto": Vector3.ZERO, "roda_f": Vector3(0, 0.355, -1.0), "roda_t": Vector3(0, 0.375, 0.66), "guidao": Vector3(0, 1.02, -0.5), "cano": Vector3(0.19, 0.4, 0.28) }
const PUNHO := Vector3(0.385, 1.345, -0.365)
const BOCAS: Array[Vector3] = [Vector3(0.21, 0.4, 1.1), Vector3(0.21, 0.515, 1.1)]
## Onde a roda de tras encosta no chao.
const APOIO := Vector3(0, 0, 0.66)
const RAIO_DA_RODA := 0.37
const GIRO_MAXIMO := 34.0

const NASCE := 0.09
const SOME := 0.16
## Quanto ela deita por radiano de curva em um segundo, e o maximo.
const DEITA := 0.17
const DEITA_MAXIMO := 0.62
const EMPINA := 0.98
## Passos em que a frente volta para o chao.
const CAI := 6
## Altura e raio do laco girando, e passos que a corrente leva para chegar e para voltar.
const LACO_ALTO := 0.5
const LACO_RAIO := 0.8
const VAI := 3
const VOLTA := 10
const RISCOS := 10


class Dela:
	extends RefCounted
	var moto := Node3D.new()
	var rodas: Array[Node3D] = []
	var laco := Elos.new(90, ELO)
	var esta := 0.0
	var anda := Vector3.ZERO
	var deita := 0.0
	var rumo := Vector3.FORWARD
	## Ponta do laco, e quem ele pegou.
	var fim := Vector3.ZERO
	var pego := -1
	var n := 0


var _delas: Array[Dela] = []
var _riscos: Array[CorteLuz] = []
var _ondas: Array[OndaChao] = []
var _vez := 0


func moto(quem: int) -> Node3D:
	return _delas[quem].moto


func laco(quem: int) -> Elos:
	return _delas[quem].laco


func montar(em: EfeitosPoder) -> void:
	super(em)
	for i in LUGARES:
		var d := Dela.new()
		d.moto.top_level = true
		d.moto.hide()
		for nome: String in PECAS:
			var m := Objetos.peca("motoqueira", nome, "moto")
			m.name = nome
			m.position = PECAS[nome]
			d.moto.add_child(m)
			if nome.begins_with("roda"):
				d.rodas.append(m)
		em.add_child(d.moto)
		em.add_child(d.laco)
		_delas.append(d)
		_ondas.append(OndaChao.new())
		em.add_child(_ondas[i])
	for i in RISCOS:
		_riscos.append(CorteLuz.new())
		em.add_child(_riscos[i])


func limpar() -> void:
	for d in _delas:
		d.moto.hide()
		d.laco.hide()
		d.esta = 0.0
		d.deita = 0.0
	for r in _riscos:
		r.hide()
	for o in _ondas:
		o.hide()


func reagir(e: Evento, luta: Luta) -> void:
	var b := casa.baforadas
	match e.tipo:
		Evento.Tipo.EFEITO_NASCEU:
			if e.nome == &"laco":
				var d := _delas[e.quem]
				d.fim = e.posicao
				d.pego = e.em
				b.estourar(18 if e.em >= 0 else 8, e.posicao, Vector3.UP * 0.2, 1.1, 8.0, CLARA, FOGO, 0.15, 0.4, 6.0)
			elif e.nome == &"roda_segurou":
				b.estourar(16, e.posicao, luta.lutadores[e.quem].direcao * 0.6, 1.0, 11.0, Color.WHITE, CLARA, 0.12, 0.3, 10.0)
			elif e.nome == &"globo_fechou":
				# Ela estava longe: um risco de fogo diz por onde entrou.
				var de := casa.bonecos[e.quem].global_position
				_reta(de + Vector3.UP * 0.8, e.posicao + Vector3.UP * 0.8, 0.5, FOGO, 0.35)
				b.estourar(24, de + Vector3.UP * 0.5, Vector3.UP * 0.3, 1.2, 8.0, CLARA, VERMELHO, 0.24, 0.45)
				_onda(e.quem, e.posicao, e.forca)
		Evento.Tipo.EFEITO_ACABOU:
			if e.nome == &"empinada":
				_onda(e.quem, e.posicao, e.forca)
				_poeira(22, e.posicao)
				b.estourar(20, e.posicao + Vector3.UP * 0.2, Vector3.UP * 0.5, 1.2, 10.0, CLARA, FOGO, 0.2, 0.4, 8.0)
		Evento.Tipo.ACERTO:
			if e.nome in [&"arrancada", &"cavalo_de_pau", &"empinada", &"globo"]:
				b.estourar(18, e.posicao, luta.lutadores[e.quem].direcao * 0.6 + Vector3.UP * 0.3, 0.9, 12.0, CLARA, FOGO, 0.2, 0.4, 8.0)
			if e.quem >= 0 and e.em >= 0 and luta.lutadores[e.quem].dados.passiva == &"gasolina" and luta.lutadores[e.em].queima_vezes > 0:
				# Gasolina: o fogo de quem apanhou cresce.
				b.estourar(12, e.posicao, Vector3.UP * 0.9, 0.7, 6.0, CLARA, VERMELHO, 0.3, 0.5, -3.0)


func acompanhar(l: Lutador, luta: Luta, tempo: float, delta: float) -> void:
	if l.indice == 0:
		for r in _riscos:
			r.passar(delta)
		for o in _ondas:
			o.passar(delta)
	var d := _delas[l.indice]
	var boneco := casa.bonecos[l.indice]
	var lutando := boneco.cena == &"" and l.estado in [Lutador.Estado.ATACANDO, Lutador.Estado.EM_ESPECIAL]
	var g: DadosGolpe = l.golpe_atual if lutando else null
	_lacar(l, luta, g, d, boneco)
	var montada := _montada(l, g, boneco)
	if montada:
		boneco.apoiar(_postura(l, luta, g, d, boneco, tempo, delta))
		d.anda = l.velocidade
		if d.esta == 0.0:
			_nascer(boneco.global_transform)
		d.moto.global_transform = Transform3D(boneco.global_basis.orthonormalized(), boneco.global_position)
	elif d.esta > 0.0:
		d.deita = 0.0
		d.moto.global_position += Vector3(d.anda.x, 0, d.anda.z) * 0.5 * delta
	var antes := d.esta
	d.esta = move_toward(d.esta, 1.0 if montada else 0.0, delta / (NASCE if montada else SOME))
	d.moto.visible = d.esta > 0.0 and boneco.visible
	if not d.moto.visible:
		if antes > 0.0:
			casa.baforadas.estourar(14, d.moto.global_position + Vector3.UP * 0.5, Vector3.UP * 0.4, 1.2, 4.0, PO, PO_FUNDO, 0.34, 0.5)
		return
	d.moto.global_basis = d.moto.global_basis.orthonormalized().scaled_local(Vector3.ONE * maxf(0.05, d.esta))
	_rodar(l, g, d, boneco, delta)
	if montada:
		_queimar(l, g, d, delta)
	d.n = l.passos_no_estado


static func _montada(l: Lutador, g: DadosGolpe, boneco: LutadorVisao) -> bool:
	if boneco.kit == "motoqueira" and boneco.cena != &"":
		return boneco.cena == Cenas.VITORIA or (boneco.cena == Cenas.ENTRADA and boneco.tempo_cena < Cenas.DESMONTA)
	if g == null:
		return false
	var n := l.passos_no_estado
	match g.nome:
		&"arrancada", &"globo":
			return n > 2 and n <= g.preparo + g.ativo
		&"cavalo_de_pau", &"empinada":
			return n <= g.preparo + g.ativo + 4
		&"motoqueira_do_ceu":
			return n > 2 and (l.no_ar() or n <= g.preparo + g.ativo)
	return false


## Como ela e a moto ficam em relacao ao rumo dela: deitadas, empinadas ou de cabeca para baixo.
func _postura(l: Lutador, luta: Luta, g: DadosGolpe, d: Dela, boneco: LutadorVisao, tempo: float, delta: float) -> Transform3D:
	var treme := Vector3(0, 0.007 * sin(tempo * 71.0), 0)
	if boneco.cena != &"":
		var acelera := 0.0 if boneco.cena == Cenas.VITORIA else 0.45 * sin(PI * clampf((boneco.tempo_cena - Cenas.QUEDA) / 0.5, 0.0, 1.0))
		return _empinada(acelera).translated(treme)
	var n := l.passos_no_estado
	match g.nome:
		&"arrancada":
			var vira := d.rumo.signed_angle_to(l.direcao, Vector3.UP) if d.rumo.length() > 0.5 else 0.0
			d.rumo = l.direcao
			var quer := 0.0
			if n > g.preparo and delta > 0.0:
				quer = clampf(vira / delta * DEITA, -DEITA_MAXIMO, DEITA_MAXIMO)
			d.deita = lerpf(d.deita, quer, 1.0 - exp(-9.0 * delta))
			return _empinada(0.4 * sin(PI * clampf((n - 4.0) / g.preparo, 0.0, 1.0))) * Transform3D(Basis(Vector3.BACK, d.deita), treme)
		&"cavalo_de_pau":
			d.rumo = l.direcao
			var t := smoothstep(0.0, 1.0, clampf(float(n) / (g.preparo + g.ativo + 2), 0.0, 1.0))
			return Transform3D(Basis(Vector3.UP, TAU * t) * Basis(Vector3.BACK, 0.5 * sin(PI * t)), treme)
		&"empinada":
			var cai := g.preparo + g.ativo
			var sobe := smoothstep(0.0, 1.0, clampf(float(n) / g.preparo, 0.0, 1.0)) * clampf(float(cai - n) / CAI, 0.0, 1.0)
			return _empinada(sobe * (EMPINA + 0.05 * sin(tempo * 13.0)))
		&"globo":
			var e := _globo(luta, l.indice)
			if e == null:
				return _empinada(0.12 * absf(sin(tempo * 9.0))).translated(treme)
			return Transform3D(Basis(Vector3.RIGHT, TAU * float((e.idade - e.na_fase - 1) % e.golpe.intervalo + 1) / e.golpe.intervalo), Vector3.ZERO)
		&"motoqueira_do_ceu":
			# Perto do chao ela endireita, senao a roda da frente entra no piso.
			var cabe := asin(clampf((l.posicao.y - maxf(0.0, l.chao)) / (APOIO.z - (PECAS.roda_f as Vector3).z), 0.0, 1.0))
			return _empinada(maxf(-cabe, lerpf(0.35, -0.45, smoothstep(0.0, 1.0, clampf(float(n) / g.preparo, 0.0, 1.0)))))
	return Transform3D.IDENTITY


static func _globo(luta: Luta, dono: int) -> Efeito:
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.GLOBO and e.dono == dono and e.fase == KitMotoqueira.Globo.FECHADO:
			return e
	return null


## Frente no alto, com a roda de tras parada no lugar.
static func _empinada(quanto: float) -> Transform3D:
	var gira := Basis(Vector3.RIGHT, quanto)
	# Em volta do eixo de tras: em volta do chao a roda afundaria.
	var eixo: Vector3 = PECAS.roda_t
	return Transform3D(gira, eixo - gira * eixo)


func _nascer(onde: Transform3D) -> void:
	casa.baforadas.estourar(20, onde.origin + Vector3.UP * 0.4, Vector3.UP * 0.3, 1.3, 7.0, CLARA, FOGO, 0.24, 0.35)
	casa.baforadas.estourar(8, onde.origin + Vector3.UP * 0.2, Vector3.UP * 0.2, 1.4, 5.0, PO, PO_FUNDO, 0.34, 0.45)


func _rodar(l: Lutador, g: DadosGolpe, d: Dela, boneco: LutadorVisao, delta: float) -> void:
	var anda := clampf(l.velocidade.dot(l.direcao) / RAIO_DA_RODA, -GIRO_MAXIMO, GIRO_MAXIMO)
	var tras := anda
	if g != null and (g.nome != &"arrancada" or l.passos_no_estado <= g.preparo):
		# Parada, ela acelera e so a de tras patina.
		tras = GIRO_MAXIMO
		if g.nome == &"globo" and boneco.global_basis.y.y < 0.95:
			anda = GIRO_MAXIMO
	for i in 2:
		d.rodas[i].rotation.x = wrapf(d.rodas[i].rotation.x - (anda if i == 0 else tras) * delta, -PI, PI)


## Labareda nos canos, rastro de fogo na roda de tras e fumaca do pneu.
func _queimar(l: Lutador, g: DadosGolpe, d: Dela, delta: float) -> void:
	var b := casa.baforadas
	var onde := d.moto.global_transform
	var tras := onde.basis.z.normalized()
	var forca := 0.35 if g == null else 1.0
	for boca in BOCAS:
		if EfeitosPoder.as_vezes(55.0 * forca, delta):
			b.soltar(onde * boca, tras * randf_range(2.0, 6.0) + l.velocidade * 0.35 + Vector3(randf() - 0.5, randf(), randf() - 0.5), CLARA, FOGO, 0.15, 0.03, 0.26, -2.0)
	if g == null:
		return
	var chao := onde * (APOIO + Vector3.UP * 0.06)
	for i in 2:
		if EfeitosPoder.as_vezes(60.0, delta):
			b.soltar(chao + Vector3(randf_range(-0.12, 0.12), 0, randf_range(-0.12, 0.12)), Vector3(randf_range(-0.5, 0.5), randf_range(0.8, 2.6), randf_range(-0.5, 0.5)) + tras * 1.5, CLARA, VERMELHO, 0.2, 0.04, 0.45, -1.5)
	if EfeitosPoder.as_vezes(26.0, delta):
		b.soltar(chao, tras * randf_range(1.0, 3.0) + Vector3(randf() - 0.5, randf_range(0.5, 1.2), randf() - 0.5) * 1.5, PO, PO_FUNDO, 0.2, 0.42, 0.55)
	var n := l.passos_no_estado
	if n == d.n:
		return
	var base := onde.basis.orthonormalized()
	if g.nome == &"cavalo_de_pau" and n == g.preparo + 1:
		for i in 2:
			_riscar(Transform3D((l_base(l) * Basis(Vector3.UP, PI * i)).scaled_local(Vector3.ONE * (g as DadosPoder).raio), l.posicao + Vector3.UP * (0.25 + 0.3 * i)), true, FOGO if i == 0 else CLARA, 0.32)
		for i in 26:
			var a := TAU * i / 26.0
			var fora := Vector3(cos(a), 0, sin(a))
			b.soltar(l.posicao + fora * 0.9 + Vector3.UP * 0.12, fora * 7.0 + Vector3.UP * randf_range(0.5, 2.0), CLARA, VERMELHO, 0.3, 0.05, 0.42)
	elif g.nome == &"globo" and n % 8 == 0 and base.y.y < 0.9:
		# Rastro da volta: o fogo desenha o circulo por dentro da grade.
		_riscar(Transform3D((base * Basis(Vector3.BACK, PI / 2)).scaled_local(Vector3.ONE * KitMotoqueira.VOLTA), onde.origin + base.y * KitMotoqueira.VOLTA), true, FOGO, 0.24)


static func l_base(l: Lutador) -> Basis:
	return Basis.looking_at(l.direcao)


## No preparo o laco gira no alto; depois corre ate a ponta, prende e volta para a mao.
func _lacar(l: Lutador, _luta: Luta, g: DadosGolpe, d: Dela, boneco: LutadorVisao) -> void:
	var n := l.passos_no_estado
	if g == null or g.nome != &"laco" or not boneco.visible or n > g.preparo + VAI + 2 + VOLTA:
		d.laco.hide()
		return
	var mao := boneco.mao(true)
	if n <= g.preparo:
		var base := boneco.global_basis.orthonormalized()
		var meio := boneco.global_position + Vector3.UP * (1.8 + LACO_ALTO) + base.z * 0.1
		var cresce := smoothstep(0.0, 0.5, float(n) / g.preparo)
		var gira := n * 0.62
		var roda := func(a: float) -> Vector3:
			return meio + (base * Vector3(cos(a), 0.16 * sin(a - gira), sin(a))) * LACO_RAIO * cresce
		var volteio := func(t: float) -> Vector3:
			return mao.lerp(roda.call(gira), smoothstep(0.0, 1.0, t / 0.25)) if t < 0.25 else roda.call(gira - TAU * (t - 0.25) / 0.75)
		casa.baforadas.soltar(roda.call(gira), Vector3.UP, CLARA, FOGO, 0.16, 0.03, 0.3, -1.0)
		d.laco.estender(volteio, 1.2 + TAU * LACO_RAIO * cresce)
		return
	var vai := clampf(float(n - g.preparo) / VAI, 0.0, 1.0)
	var volta := smoothstep(0.0, 1.0, clampf(float(n - g.preparo - VAI - 2) / VOLTA, 0.0, 1.0))
	var ponta := mao.lerp(d.fim, vai * (1.0 - volta))
	var longe := mao.distance_to(ponta)
	if longe < 0.25:
		d.laco.hide()
		return
	var preso := d.pego >= 0 and vai >= 1.0 and volta == 0.0
	var reto := 0.78 if preso else 1.0
	var curva := func(t: float) -> Vector3:
		if t > reto:
			# A sobra da a volta em quem ele pegou.
			var a := TAU * (t - reto) / (1.0 - reto)
			return ponta + Vector3(cos(a) - 1.0, 0.1 * sin(a), sin(a)) * 0.42
		var k := t / reto
		return mao.lerp(ponta, k) + Vector3.UP * (0.12 * sin(k * 11.0 - n * 1.1) * k * (0.3 + volta) - 0.5 * volta * sin(PI * k))
	d.laco.estender(curva, longe * 1.05 + (2.6 if preso else 0.0))
	if vai < 1.0 or volta > 0.0:
		casa.baforadas.soltar(ponta, Vector3.UP, CLARA, FOGO, 0.18, 0.03, 0.35, -1.0)
	else:
		casa.baforadas.soltar(mao.lerp(ponta, randf()), Vector3.UP * 1.2, CLARA, VERMELHO, 0.16, 0.03, 0.4, -1.5)


func _onda(quem: int, onde: Vector3, raio: float) -> void:
	_ondas[quem].bater(onde, raio, FOGO)


func _poeira(quantas: int, onde: Vector3) -> void:
	casa.baforadas.estourar(quantas, onde + Vector3.UP * 0.1, Vector3.UP * 0.25, 1.3, 7.0, PO, PO_FUNDO, 0.34, 0.5)


func _reta(de: Vector3, ate: Vector3, grosso: float, cor: Color, fica: float) -> void:
	var linha := ate - de
	if linha.length() < 0.3:
		return
	var x := linha.normalized()
	var lado := x.cross(Vector3.UP).normalized() if absf(x.y) < 0.95 else Vector3.RIGHT
	_riscar(Transform3D(Basis(x * linha.length() / 2.0, lado.cross(x) * grosso, lado), (de + ate) / 2.0), false, cor, fica)


func _riscar(onde: Transform3D, arco: bool, cor: Color, fica: float) -> void:
	_vez = (_vez + 1) % _riscos.size()
	_riscos[_vez].riscar(onde, cor, arco, 0.06, fica)
