class_name Mapa
extends RefCounted
## Contas de chao, parede e queda. Sem mapa vale o coliseu: chao em 0 e muro redondo.

## Altura que se sobe andando.
const DEGRAU := 0.45
## Quanto do pe pode ficar para fora da beirada.
const BEIRA := 0.25
## Descendo rampa, ate aqui o pe cola no chao em vez de voar.
const COLA := 0.35
const VAZIO := -INF
const PARTE_DO_PEITO := 0.6
## Um lugar e seguro se ha chao parado a esta distancia em volta.
const FIRME := 0.8


static func centro_de(b: BlocoMapa, passo: float) -> Vector3:
	if b.orbita:
		return b.pivo + (b.centro - b.pivo).rotated(Vector3.UP, b.gira * passo / Movimento.PASSOS_POR_SEGUNDO)
	return b.centro if b.periodo <= 0 else b.centro + b.balanca * sin(TAU * passo / b.periodo)


static func giro_de(b: BlocoMapa, passo: float) -> float:
	return b.giro if b.gira == 0.0 else b.giro + b.gira * passo / Movimento.PASSOS_POR_SEGUNDO


## O ponto visto do bloco, com a base dele em y = 0.
static func local(b: BlocoMapa, passo: int, onde: Vector3) -> Vector3:
	return (onde - centro_de(b, passo)).rotated(Vector3.UP, -giro_de(b, passo))


static func dentro_do_contorno(b: BlocoMapa, p: Vector3, folga: float) -> bool:
	if b.redondo:
		return Vector2(p.x, p.z).length() <= b.tamanho.x / 2.0 + folga
	return absf(p.x) <= b.tamanho.x / 2.0 + folga and absf(p.z) <= b.tamanho.z / 2.0 + folga


static func topo(b: BlocoMapa, p: Vector3) -> float:
	return b.tamanho.y + b.rampa * clampf(p.x / b.tamanho.x + 0.5, 0.0, 1.0)


## Altura do chao embaixo de `onde` para quem tem os pes em `pes`, ou VAZIO.
static func chao(luta: Luta, onde: Vector3, pes: float, folga := BEIRA) -> float:
	var m := luta.config.mapa
	if m == null:
		return 0.0
	var melhor := 0.0 if m.tem_chao else VAZIO
	for b in m.perto(onde):
		if b.longe_de(onde, folga):
			continue
		var c := centro_de(b, luta.passo)
		if c.y + b.tamanho.y + maxf(0.0, b.rampa) <= melhor:
			continue
		var p := local(b, luta.passo, onde)
		if not dentro_do_contorno(b, p, folga):
			continue
		var alto := c.y + topo(b, p)
		if alto > melhor and alto <= pes + DEGRAU:
			melhor = alto
	return melhor


static func bloco_do_chao(luta: Luta, onde: Vector3, alto: float) -> BlocoMapa:
	for b in luta.config.mapa.perto(onde):
		if b.longe_de(onde, BEIRA):
			continue
		var p := local(b, luta.passo, onde)
		if dentro_do_contorno(b, p, BEIRA) and absf(centro_de(b, luta.passo).y + topo(b, p) - alto) < 0.02:
			return b
	return null


## Esse ponto esta dentro de alguma coisa? Para tiros e para a camera.
static func bate(luta: Luta, onde: Vector3, folga := 0.0) -> bool:
	var m := luta.config.mapa
	if m.tem_chao and onde.y < folga:
		return true
	for b in m.perto(onde):
		if b.longe_de(onde, folga):
			continue
		var p := local(b, luta.passo, onde)
		if p.y > -folga and dentro_do_contorno(b, p, folga) and p.y < topo(b, p) + folga:
			return true
	return false


## Empurra um corpo para fora do que for mais alto que um degrau. Devolve [posicao, normal, bloco]; sem toque, normal zero.
static func empurrar(luta: Luta, onde: Vector3, raio: float, alto: float) -> Array:
	var m := luta.config.mapa
	var normal := Vector3.ZERO
	var em: BlocoMapa = null
	for b in m.perto(onde):
		if b.longe_de(onde, raio):
			continue
		var c := centro_de(b, luta.passo)
		# Fundo acima do peito e teto, nao parede.
		if c.y >= onde.y + alto * PARTE_DO_PEITO or c.y + b.tamanho.y + maxf(0.0, b.rampa) <= onde.y + DEGRAU:
			continue
		var p := local(b, luta.passo, onde)
		if not dentro_do_contorno(b, p, raio) or c.y + topo(b, p) <= onde.y + DEGRAU:
			continue
		var fora := _saida(b, p, raio)
		if fora == Vector3.ZERO:
			continue
		var mundo := fora.rotated(Vector3.UP, giro_de(b, luta.passo))
		onde += mundo
		normal = mundo.normalized()
		em = b
	var limite := m.limite - Vector2.ONE * raio
	if absf(onde.x) > limite.x:
		normal = Vector3(-signf(onde.x), 0, 0)
		onde.x = signf(onde.x) * limite.x
		em = null
	if absf(onde.z) > limite.y:
		normal = Vector3(0, 0, -signf(onde.z))
		onde.z = signf(onde.z) * limite.y
		em = null
	return [onde, normal, em]


static func _saida(b: BlocoMapa, p: Vector3, raio: float) -> Vector3:
	if b.redondo:
		var v := Vector3(p.x, 0, p.z)
		var falta := b.tamanho.x / 2.0 + raio - v.length()
		return (v.normalized() if v.length() > 0.001 else Vector3.RIGHT) * maxf(0.0, falta)
	var meio := Vector2(b.tamanho.x, b.tamanho.z) / 2.0
	var perto := Vector2(clampf(p.x, -meio.x, meio.x), clampf(p.z, -meio.y, meio.y))
	var ate := Vector2(p.x, p.z) - perto
	if ate.length() > 0.0001:
		return Vector3(ate.x, 0, ate.y).normalized() * maxf(0.0, raio - ate.length())
	# Ja la dentro: sai pelo lado mais perto.
	var fx := meio.x - absf(p.x)
	var fz := meio.y - absf(p.z)
	if fx < fz:
		return Vector3((1.0 if p.x >= 0.0 else -1.0) * (fx + raio), 0, 0)
	return Vector3(0, 0, (1.0 if p.z >= 0.0 else -1.0) * (fz + raio))


## Fundo do bloco logo acima da cabeca, ou INF.
static func teto(luta: Luta, onde: Vector3, alto: float) -> float:
	var melhor := INF
	for b in luta.config.mapa.perto(onde):
		if b.longe_de(onde, 0.0):
			continue
		var c := centro_de(b, luta.passo)
		if c.y > onde.y + alto * PARTE_DO_PEITO and c.y < melhor and dentro_do_contorno(b, local(b, luta.passo, onde), 0.0):
			melhor = c.y
	return melhor


## Quem esta em cima de algo que se mexe vai junto.
static func levar(b: BlocoMapa, passo: int, onde: Vector3) -> Vector3:
	return local(b, passo - 1, onde).rotated(Vector3.UP, giro_de(b, passo)) + centro_de(b, passo)


## Metros por segundo do bloco neste passo.
static func velocidade_de(b: BlocoMapa, passo: int) -> Vector3:
	return (centro_de(b, passo) - centro_de(b, passo - 1)) * Movimento.PASSOS_POR_SEGUNDO


## Mantem um efeito dentro do lugar, sem mudar a altura.
static func dentro(luta: Luta, onde: Vector3) -> Vector3:
	if luta.config.mapa == null:
		return Efeitos.dentro(luta.gerais, onde)
	return empurrar(luta, onde, 0.3, 0.6)[0]


## Ponto do chao para algo que nasce em `onde`, vindo da altura `pes`. Sobre o vazio, fica nos pes de `l`.
static func apoio(luta: Luta, l: Lutador, onde: Vector3, pes: float) -> Vector3:
	if luta.config.mapa == null:
		return Efeitos.dentro(luta.gerais, Vector3(onde.x, 0, onde.z))
	var livre: Vector3 = empurrar(luta, Vector3(onde.x, pes, onde.z), 0.3, 1.0)[0]
	var y := chao(luta, livre, pes)
	if y != VAZIO:
		return Vector3(livre.x, y, livre.z)
	if l.chao != VAZIO:
		return Vector3(l.posicao.x, l.chao, l.posicao.z)
	return l.seguro


static func firme(luta: Luta, onde: Vector3) -> bool:
	if luta.config.mapa == null:
		return true
	for q in 6:
		var p := onde + Vector3.FORWARD.rotated(Vector3.UP, q * TAU / 6.0) * FIRME
		if absf(chao(luta, p, onde.y, 0.0) - onde.y) > DEGRAU:
			return false
	var b := bloco_do_chao(luta, onde, onde.y)
	return b == null or not b.mexe()


## Ate onde da para ir naquele rumo sem ficar sobre um vao.
static func ate_a_beira(luta: Luta, l: Lutador, rumo: Vector3, metros: float) -> float:
	while metros > 0.0 and chao(luta, l.posicao + rumo * metros, l.posicao.y, 0.0) == VAZIO:
		metros -= 0.25
	return maxf(0.0, metros)


## Um tiro acaba aqui?
static func para_o_tiro(luta: Luta, onde: Vector3) -> bool:
	var m := luta.config.mapa
	if m == null:
		return onde.y < 0.0 or Vector2(onde.x, onde.z).length() > luta.gerais.raio_arena
	return onde.y < m.queda_altura or absf(onde.x) > m.limite.x or absf(onde.z) > m.limite.y or bate(luta, onde)
