class_name KitTinta
extends RefCounted
## Pocas no chao, spray, lata, mergulho e a explosao de tudo.

const RAPIDO := 1.25
const LENTO := 0.7
## Passos debaixo da tinta, e quantos antes de sair a poca escolhida borbulha.
const SUBMERSO := 20
const BORBULHA := 12
## Quem esta acima disso nao leva tinta do chao.
const ALTURA := 2.0
## Ate onde, solto, ele procura a poca de saida.
const LONGE_DO_MERGULHO := 14.0
const RAIO_AMOSTRA := 0.9
## De quanto em quanto se confere o caminho ate a beira da poca.
const PEDACO_DA_SAIDA := 0.25
## No lugar do dono, quando a tinta de qualquer um serve.
const QUALQUER := -1


## Quanto a tinta sob os pes muda a velocidade de quem anda.
static func ritmo(luta: Luta, l: Lutador) -> float:
	if luta.efeitos.is_empty() or l.no_ar():
		return 1.0
	var fator := 1.0
	for x in luta.lutadores:
		if x != l and not luta.hostis(x, l):
			continue
		if x.dados.passiva == &"tinta_fresca" and sobre(luta, x.indice, l.posicao):
			fator *= RAPIDO if x == l else LENTO
	return maxf(fator, LENTO)


static func sobre(luta: Luta, dono: int, onde: Vector3) -> bool:
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.POCA and dono in [e.dono, QUALQUER] and _plano(e.posicao, onde) <= e.raio and (luta.config.mapa == null or absf(e.posicao.y - onde.y) <= ALTURA):
			return true
	return false


## Poca do dono mais perto de um ponto, ou null.
static func mais_perto(luta: Luta, dono: int, de: Vector3) -> Efeito:
	var melhor: Efeito = null
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.POCA and e.dono == dono:
			if melhor == null or _plano(e.posicao, de) < _plano(melhor.posicao, de):
				melhor = e
	return melhor


static func rajada(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var n := l.passos_no_estado - p.preparo - 1
	if n < 0 or n % p.intervalo != 0 or n / p.intervalo >= p.batidas:
		return
	if n == 0:
		l.salva = [false]
	Efeitos.atirar(luta, l, p, Efeito.Tipo.RAJADA).salva = l.salva


## A lata voa num arco e cai onde o inimigo estava.
static func lata(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		Efeitos.lancar(luta, l, p, Efeito.Tipo.LATA)


static func mergulhar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if l.estado == Lutador.Estado.ATACANDO:
		if Poder.na_hora(l, p) and not l.emergiu:
			l.mudar(Lutador.Estado.MERGULHADO)
			l.velocidade = Vector3.ZERO
			l.destino = l.posicao
			luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, 1.0, &"mergulhou")
		return
	var inimigo := Alvo.lugar(luta, l, LONGE_DO_MERGULHO)
	if l.passos_no_estado == SUBMERSO - BORBULHA + 1:
		var poca := mais_perto(luta, l.indice, inimigo)
		if poca:
			l.destino = _saida(luta, poca, inimigo)
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.destino, p.raio, &"borbulha")
	elif l.passos_no_estado > SUBMERSO:
		l.posicao = l.destino
		Movimento.olhar_para(l, inimigo)
		l.mudar(Lutador.Estado.ATACANDO, p.duracao())
		l.passos_no_estado = p.preparo + 1
		l.ja_acertou = false
		l.emergiu = true


## Estoura toda a tinta. O dano depende de quanta tinta ha sob o inimigo.
static func explodir(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	# Roubada, ela usa a tinta que houver, de quem for.
	var dono := l.indice if p == l.dados.especial else QUALQUER
	var pegos: Array[Lutador] = []
	var quanto: Array[float] = []
	for alvo in luta.inimigos_de(l):
		var coberto := cobertura(luta, dono, alvo.posicao)
		if alvo.altura() <= ALTURA and (coberto > 0.0 or _plano(l.posicao, alvo.posicao) <= p.distancia):
			pegos.append(alvo)
			quanto.append(coberto)
	for e: Efeito in luta.efeitos.duplicate():
		if e.tipo == Efeito.Tipo.POCA and dono in [e.dono, QUALQUER]:
			luta.efeitos.erase(e)
			luta.avisar(Evento.Tipo.EFEITO_ACABOU, e.dono, e.posicao, e.raio, p.nome)
	for i in pegos.size():
		var alvo := pegos[i]
		if not alvo.vulneravel(luta.gerais):
			continue
		var fora := Vector3(alvo.posicao.x - l.posicao.x, 0, alvo.posicao.z - l.posicao.z)
		var rumo := fora.normalized() if fora.length() > 0.05 else l.direcao
		Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, rumo, lerpf(p.dano_minimo, p.dano, quanto[i]))


## Parte do chao em volta de um ponto que tem tinta do dono, de 0 a 1.
static func cobertura(luta: Luta, dono: int, onde: Vector3) -> float:
	if luta.config.mapa == null and onde.y > ALTURA:
		return 0.0
	var pontos := 1 if sobre(luta, dono, onde) else 0
	for i in 12:
		var a := i * TAU / 6.0
		var r := RAIO_AMOSTRA if i < 6 else RAIO_AMOSTRA / 2.0
		pontos += 1 if sobre(luta, dono, onde + Vector3(cos(a), 0, sin(a)) * r) else 0
	return pontos / 13.0


## Sai na beira da poca do lado do inimigo, para o golpe alcancar, sem passar por parede, vao nem muro.
static func _saida(luta: Luta, poca: Efeito, inimigo: Vector3) -> Vector3:
	var g := luta.gerais
	var ate := Vector3(inimigo.x - poca.posicao.x, 0, inimigo.z - poca.posicao.z)
	ate = ate.limit_length(maxf(0.0, minf(poca.raio, ate.length() - 2.0 * g.raio_corpo)))
	if luta.config.mapa == null:
		return Efeitos.dentro(g, poca.posicao + ate)
	var onde: Vector3 = Mapa.empurrar(luta, poca.posicao, g.raio_corpo, g.altura_corpo)[0]
	var pedacos := ceili(ate.length() / PEDACO_DA_SAIDA)
	for i in pedacos:
		var novo := poca.posicao + ate * (i + 1.0) / pedacos
		novo.y = Mapa.chao(luta, novo, onde.y)
		if novo.y == Mapa.VAZIO or novo.y < onde.y - ALTURA or Mapa.empurrar(luta, novo, g.raio_corpo, g.altura_corpo)[1] != Vector3.ZERO:
			break
		onde = novo
	return onde


static func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
