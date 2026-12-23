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
const RAIO_AMOSTRA := 0.9
## No lugar do dono, quando a tinta de qualquer um serve.
const QUALQUER := -1


## Quanto a tinta sob os pes muda a velocidade de quem anda.
static func ritmo(luta: Luta, l: Lutador) -> float:
	if luta.efeitos.is_empty() or l.no_ar():
		return 1.0
	var fator := 1.0
	for i in 2:
		if luta.lutadores[i].dados.passiva == &"tinta_fresca" and sobre(luta, i, l.posicao):
			fator *= RAPIDO if i == l.indice else LENTO
	return fator


static func sobre(luta: Luta, dono: int, onde: Vector3) -> bool:
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.POCA and dono in [e.dono, QUALQUER] and _plano(e.posicao, onde) <= e.raio:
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
	if not Poder.na_hora(l, p):
		return
	var mao := l.posicao + l.direcao * p.alcance + Vector3.UP * p.altura
	var ate := luta.inimigo_de(l).posicao - l.posicao
	var alvo := l.posicao + Vector3(ate.x, 0, ate.z).limit_length(p.distancia)
	var e := Efeito.new(Efeito.Tipo.LATA, l.indice, p, mao, p.raio, p.estopim)
	e.velocidade = Vector3(alvo.x - mao.x, 0, alvo.z - mao.z) * Movimento.PASSOS_POR_SEGUNDO / Efeitos.VOO_DA_LATA
	var tempo := Efeitos.VOO_DA_LATA / Movimento.PASSOS_POR_SEGUNDO
	e.velocidade.y = (luta.gerais.gravidade * tempo * tempo / 2.0 - mao.y) / tempo
	Efeitos.criar(luta, e)


static func mergulhar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if l.estado == Lutador.Estado.ATACANDO:
		if Poder.na_hora(l, p) and not l.emergiu:
			l.mudar(Lutador.Estado.MERGULHADO)
			l.velocidade = Vector3.ZERO
			l.destino = l.posicao
			luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, 1.0, &"mergulhou")
		return
	var inimigo := luta.inimigo_de(l)
	if l.passos_no_estado == SUBMERSO - BORBULHA + 1:
		var poca := mais_perto(luta, l.indice, inimigo.posicao)
		if poca:
			l.destino = _saida(luta.gerais, poca, inimigo.posicao)
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.destino, p.raio, &"borbulha")
	elif l.passos_no_estado > SUBMERSO:
		l.posicao = l.destino
		Movimento.olhar_para(l, inimigo.posicao)
		l.mudar(Lutador.Estado.ATACANDO, p.duracao())
		l.passos_no_estado = p.preparo + 1
		l.ja_acertou = false
		l.emergiu = true


## Estoura toda a tinta. O dano depende de quanta tinta ha sob o inimigo.
static func explodir(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var alvo := luta.inimigo_de(l)
	# Roubada, ela usa a tinta que houver, de quem for.
	var dono := l.indice if p == l.dados.especial else QUALQUER
	var coberto := cobertura(luta, dono, alvo.posicao)
	var pega := alvo.posicao.y <= ALTURA and (coberto > 0.0 or _plano(l.posicao, alvo.posicao) <= p.distancia)
	for e: Efeito in luta.efeitos.duplicate():
		if e.tipo == Efeito.Tipo.POCA and dono in [e.dono, QUALQUER]:
			luta.efeitos.erase(e)
			luta.avisar(Evento.Tipo.EFEITO_ACABOU, e.dono, e.posicao, e.raio, p.nome)
	if pega and alvo.vulneravel(luta.gerais):
		var fora := Vector3(alvo.posicao.x - l.posicao.x, 0, alvo.posicao.z - l.posicao.z)
		var rumo := fora.normalized() if fora.length() > 0.05 else l.direcao
		Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, rumo, lerpf(p.dano_minimo, p.dano, coberto))


## Parte do chao em volta de um ponto que tem tinta do dono, de 0 a 1.
static func cobertura(luta: Luta, dono: int, onde: Vector3) -> float:
	if onde.y > ALTURA:
		return 0.0
	var pontos := 1 if sobre(luta, dono, onde) else 0
	for i in 12:
		var a := i * TAU / 6.0
		var r := RAIO_AMOSTRA if i < 6 else RAIO_AMOSTRA / 2.0
		pontos += 1 if sobre(luta, dono, onde + Vector3(cos(a), 0, sin(a)) * r) else 0
	return pontos / 13.0


## Sai na beira da poca do lado do inimigo, para o golpe alcancar.
static func _saida(g: DadosGerais, poca: Efeito, inimigo: Vector3) -> Vector3:
	var ate := Vector3(inimigo.x - poca.posicao.x, 0, inimigo.z - poca.posicao.z)
	return poca.posicao + ate.limit_length(maxf(0.0, minf(poca.raio, ate.length() - 2.0 * g.raio_corpo)))


static func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
