class_name Alvo
extends RefCounted
## Quem cada lutador mira e para onde vao os golpes dele. Travado, vao no alvo; solto, para onde a camera olha.

## Solto, um golpe de mao ainda vira para quem esta ao alcance do braco, neste cone em volta do olhar.
const BRACO := 2.8
const CONE_DO_BRACO := deg_to_rad(60.0)
## Metros a frente em que um poder solto e mirado.
const LONGE := 30.0
## Na escolha do inimigo solto, um grau fora do olhar pesa como estes metros.
const METROS_POR_GRAU := 0.25


## Atualiza o alvo pelo comando deste passo.
static func escolher(luta: Luta, l: Lutador, c: Comando) -> void:
	if l.estado == Lutador.Estado.EM_ESPECIAL:
		# O especial fica em quem ele comecou.
		return
	l.solto = c.alvo == Comando.SOLTO
	if l.solto:
		l.olhar = c.olhar.normalized() if c.olhar.length() > 0.01 else l.direcao
		var perto := mais_no_olhar(luta, l)
		if perto >= 0:
			l.alvo = perto
		return
	if c.alvo >= 0 and vale(luta, l, c.alvo):
		l.alvo = c.alvo
	elif not vale(luta, l, l.alvo):
		var outro := mais_perto(luta, l)
		if outro >= 0:
			l.alvo = outro


static func vale(luta: Luta, l: Lutador, i: int) -> bool:
	return i >= 0 and i < luta.lutadores.size() and luta.hostis(l, luta.lutadores[i]) and luta.lutadores[i].de_pe()


static func mais_perto(luta: Luta, l: Lutador) -> int:
	var melhor := -1
	var menor := INF
	for x in luta.lutadores:
		var longe := l.posicao.distance_squared_to(x.posicao)
		if vale(luta, l, x.indice) and longe < menor:
			menor = longe
			melhor = x.indice
	return melhor


static func mais_no_olhar(luta: Luta, l: Lutador) -> int:
	var melhor := -1
	var menor := INF
	for x in luta.lutadores:
		if not vale(luta, l, x.indice):
			continue
		var ate := x.posicao - l.posicao
		var peso := ate.length() + rad_to_deg(plano(ate).angle_to(plano(l.olhar))) * METROS_POR_GRAU
		if peso < menor:
			menor = peso
			melhor = x.indice
	return melhor


## Onde esta o pe de quem levaria o golpe agora. Para tiros e tudo que tem altura.
static func ponto(luta: Luta, l: Lutador) -> Vector3:
	return l.posicao + l.olhar * LONGE if l.solto else luta.inimigo_de(l).posicao


## Lugar no chao, para o que cai ou nasce nele: solto, onde o olhar encontra o chao dos pes, ate `longe`.
static func lugar(luta: Luta, l: Lutador, longe: float) -> Vector3:
	if not l.solto:
		return luta.inimigo_de(l).posicao
	var rumo := plano(l.olhar).normalized() if plano(l.olhar).length() > 0.01 else l.direcao
	var desce := -l.olhar.y
	var metros := longe
	if desce > 0.02:
		# O olhar sai da altura dos olhos, atras do ombro.
		metros = clampf(ALTURA_DO_OLHAR / desce * plano(l.olhar).length() - ATRAS, 1.5, longe)
	return l.posicao + rumo * metros


const ALTURA_DO_OLHAR := 2.9
const ATRAS := 4.2


## Para onde vira quem comeca um golpe comum.
static func do_golpe(luta: Luta, l: Lutador) -> Vector3:
	if not l.solto:
		return Efeitos.alvo_mais_perto(luta, l)
	var melhor := l.posicao + plano(l.olhar)
	var perto := BRACO
	for x in luta.inimigos_de(l):
		var ate := x.posicao - l.posicao
		if ate.length() < perto and plano(ate).length() > 0.05 and plano(ate).angle_to(plano(l.olhar)) < CONE_DO_BRACO:
			perto = ate.length()
			melhor = x.posicao
	return melhor


static func plano(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)
