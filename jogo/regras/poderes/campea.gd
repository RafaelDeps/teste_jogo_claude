class_name KitCampea
extends RefCounted
## Agarrao, investida, pisao, a plateia e o golpe final. Quem ela segura fica AGARRADO: nao age e vai onde ela for.

## Mais alto do que isto acima dos pes dela, a mao nao pega.
const MAO_ALTA := 0.75
## Onde fica quem ela segura: no agarrao, sobre a cabeca; na investida, no ombro.
const NO_ALTO := 1.95
const AO_JOGAR := 1.3
const NA_FRENTE := 0.9
## Investida: em que passo do preparo ela escolhe o rumo, e quanto tempo o outro cambaleia se nao houver parede.
const MIRA_ATE := 9
const CAMBALEIA := 16
## Pisao: impulso para cima (menor se ja estava no ar), peso na descida e ate que altura a onda levanta.
const SALTO := 11.5
const SALTO_NO_AR := 6.0
const PESO := 2.2
const ONDA_ALTA := 0.8
const ANTES_DO_ALVO := 0.7
## Plateia: quanto o muro machuca a mais, e quando um corpo jogado derruba outro.
const MURO := 1.6
const TROMBA_PERTO := 1.25
const TROMBA_RAPIDO := 5.0
## Golpe final: metros para cima e parte do tempo no ar em que ela sobe, para e desce.
const ALTO := 5.0
const SOBE := 0.6
const PARA := 0.76
const CRAVA := 0.88
const VOLTAS := 2.0


static func agarrar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not l.golpe_ativo() or l.ja_acertou:
		return
	var mao := l.posicao + l.direcao * p.alcance + Vector3.UP * p.altura
	for alvo in luta.inimigos_de(l):
		if not alvo.vulneravel(luta.gerais) or alvo.posicao.y - l.posicao.y > MAO_ALTA or not Efeitos.toca(luta.gerais, mao, p.raio, alvo):
			continue
		Combate.golpear(luta, l, p.filho)
		_segurar(luta, l, alvo)
		luta.avisar(Evento.Tipo.AGARROU, l.indice, alvo.posicao + Vector3.UP, 0.0, p.nome, alvo.indice)
		return


## Levanta quem esta na mao e joga para onde ela aponta.
static func arremessar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var alvo := na_mao(luta, l)
	if alvo == null:
		return
	if l.passos_no_estado <= p.preparo:
		var t := float(l.passos_no_estado) / p.preparo
		var sobe := smoothstep(0.0, 0.55, t)
		var vai := smoothstep(0.8, 1.0, t)
		_levar(luta, alvo, l.posicao + l.direcao * NA_FRENTE * (1.0 - sobe + vai) + Vector3.UP * lerpf(NO_ALTO * sobe, AO_JOGAR, vai))
		return
	var rumo := l.direcao
	if l.pedido.length() > 0.1:
		rumo = Vector3(l.pedido.x, 0, l.pedido.y).normalized()
	elif l.solto:
		rumo = Alvo.plano(l.olhar).normalized()
	l.direcao = rumo
	l.segurando = -1
	l.ja_acertou = true
	if Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP * 0.5, rumo, p.dano) == Combate.Resultado.ACERTOU:
		l.conectou = true


static func investir(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if l.passos_no_estado == MIRA_ATE and not l.solto:
		Movimento.olhar_para(l, luta.inimigo_de(l).posicao)
	if not l.golpe_ativo() or l.ja_acertou:
		return
	var peito := l.posicao + l.direcao * p.alcance + Vector3.UP * p.altura
	Efeitos.ferir_quebraveis(luta, l, peito, p.raio, p.dano)
	for alvo in luta.inimigos_de(l):
		if alvo.indice in l.feridos or not alvo.vulneravel(luta.gerais) or not Efeitos.toca(luta.gerais, peito, p.raio, alvo):
			continue
		l.feridos.append(alvo.indice)
		match Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, l.direcao, p.dano):
			Combate.Resultado.APARADO:
				Combate.expor(luta, l)
				return
			Combate.Resultado.DEFENDIDO:
				_parar(l, p)
				return
			Combate.Resultado.ACERTOU when l.segurando < 0:
				_segurar(luta, l, alvo)
	var preso := na_mao(luta, l)
	if preso == null:
		return
	if _na_parede(luta, preso.posicao, l.direcao):
		Combate.atingir(luta, l, preso, p.filho, preso.posicao + Vector3.UP, -l.direcao, p.filho.dano)
		_parar(l, p)
	elif l.passos_no_estado == p.preparo + p.ativo:
		preso.mudar(Lutador.Estado.ATORDOADO, CAMBALEIA)
		preso.velocidade = Vector3.ZERO
		preso.passos_recuo = 0
		_parar(l, p)
	else:
		_levar(luta, preso, l.posicao + l.direcao * NA_FRENTE)


## Segundos entre saltar e bater no chao.
static func voo(luta: Luta, l: Lutador, sobe: float) -> float:
	var g := luta.gerais.gravidade
	return sobe / g + sqrt((sobe * sobe / g + 2.0 * l.altura()) / (g * PESO))


static func pisar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		var sobe := SALTO_NO_AR if l.no_ar() else SALTO
		var tempo := voo(luta, l, sobe)
		var ate := Alvo.plano(Alvo.lugar(luta, l, p.distancia) - l.posicao)
		var metros := clampf(ate.length() - ANTES_DO_ALVO, 0.0, p.distancia)
		l.velocidade = ate.normalized() * metros / tempo + Vector3.UP * sobe
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, metros, p.nome)
		return
	if not l.golpe_ativo() or l.ja_acertou or l.no_ar():
		return
	_onda(luta, l, p, p.dano)
	_parar(l, p)


## Tudo em volta que esta com o pe no chao sobe. Fica fora quem ja levou.
static func _onda(luta: Luta, l: Lutador, p: DadosPoder, dano: float, menos := -1) -> void:
	luta.avisar(Evento.Tipo.EFEITO_ACABOU, l.indice, l.posicao, p.raio, p.nome)
	Efeitos.ferir_quebraveis(luta, l, l.posicao, p.raio, dano)
	for alvo in luta.inimigos_de(l):
		var fora := Alvo.plano(alvo.posicao - l.posicao)
		if alvo.indice == menos or not alvo.vulneravel(luta.gerais) or absf(alvo.posicao.y - l.posicao.y) > ONDA_ALTA or fora.length() > p.raio + luta.gerais.raio_corpo:
			continue
		var rumo := fora.normalized() if fora.length() > 0.05 else l.direcao
		if Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP * 0.5, rumo, dano) == Combate.Resultado.ACERTOU:
			l.conectou = true


## Agarra, sobe girando e crava no chao. Defesa nao segura; quem saiu do alcance escapa.
static func cravar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var n := l.passos_no_estado - p.preparo - 1
	if n < 0 or n > p.ativo:
		return
	if n == 0:
		var alvo := luta.inimigo_de(l)
		l.prendeu = alvo.vulneravel(luta.gerais) and l.posicao.distance_to(alvo.posicao) <= p.distancia
		if not l.prendeu:
			_parar(l, p)
			return
		_segurar(luta, l, alvo)
		l.destino = Vector3(l.posicao.x, l.chao if l.chao != Mapa.VAZIO else l.posicao.y, l.posicao.z)
		luta.avisar(Evento.Tipo.AGARROU, l.indice, alvo.posicao + Vector3.UP, 0.0, p.nome, alvo.indice)
	if not l.prendeu:
		return
	var preso := na_mao(luta, l)
	var t := float(n) / p.ativo
	l.velocidade = Vector3.ZERO
	l.posicao = l.destino + Vector3.UP * _altura_da_cravada(luta, l, t)
	if t < CRAVA:
		l.direcao = l.direcao.rotated(Vector3.UP, TAU * VOLTAS / ceilf(CRAVA * p.ativo))
		if preso:
			_levar(luta, preso, l.posicao + l.direcao * NA_FRENTE * 0.7 + Vector3.UP * 0.2)
			preso.direcao = -l.direcao
		return
	l.prendeu = false
	l.segurando = -1
	if preso:
		preso.posicao = l.posicao + l.direcao * NA_FRENTE * 0.7
		Combate.atingir(luta, l, preso, p, preso.posicao + Vector3.UP * 0.3, l.direcao, p.dano)
	_onda(luta, l, p, p.dano_minimo, preso.indice if preso else -1)


static func _altura_da_cravada(luta: Luta, l: Lutador, t: float) -> float:
	var alto := ALTO
	if luta.config.mapa:
		alto = minf(alto, Mapa.teto(luta, l.destino, luta.gerais.altura_corpo) - luta.gerais.altura_corpo * 2.0 - l.destino.y)
	if t < SOBE:
		var u := 1.0 - t / SOBE
		return maxf(0.0, alto) * (1.0 - u * u)
	if t < PARA:
		return maxf(0.0, alto)
	var v := clampf((t - PARA) / (CRAVA - PARA), 0.0, 1.0)
	return maxf(0.0, alto) * (1.0 - v * v)


## Quem ela segura agora, ou nulo.
static func na_mao(luta: Luta, l: Lutador) -> Lutador:
	if l.segurando < 0:
		return null
	var alvo := luta.lutadores[l.segurando]
	return alvo if alvo.estado == Lutador.Estado.AGARRADO and alvo.preso_a == l.indice else null


## Largou, caiu ou apanhou? Quem estava preso fica livre.
static func conferir(luta: Luta, l: Lutador) -> void:
	if l.estado == Lutador.Estado.AGARRADO and luta.lutadores[l.preso_a].segurando != l.indice:
		l.mudar(Lutador.Estado.LIVRE)


## Correndo, o primeiro golpe tira vida mas nao para ela. Especial sempre para.
static func aguenta(luta: Luta, de: Lutador, em: Lutador) -> bool:
	var p := em.golpe_atual as DadosPoder
	if p == null or p.nome != &"investida" or em.couro or de.estado == Lutador.Estado.EM_ESPECIAL or em.passos_no_estado > p.preparo + p.ativo:
		return false
	em.couro = true
	luta.avisar(Evento.Tipo.AGUENTOU, em.indice, em.posicao + Vector3.UP, 0.0, p.nome, de.indice)
	return true


## O especial fica de fora, para ser igual ao roubado.
static func jogou(de: Lutador, em: Lutador, golpe: DadosGolpe) -> void:
	if de.dados.passiva == &"plateia" and golpe != de.dados.especial:
		em.jogado_por = de.indice


static func muro(l: Lutador) -> float:
	return MURO if l.jogado_por >= 0 else 1.0


## Corpo jogado por ela que passa em cima de outro inimigo derruba os dois.
static func plateia(luta: Luta) -> void:
	for l in luta.lutadores:
		if l.jogado_por < 0 or l.estado != Lutador.Estado.ARREMESSADO:
			continue
		var de := luta.lutadores[l.jogado_por]
		var rumo := Alvo.plano(l.velocidade)
		if rumo.length() < TROMBA_RAPIDO:
			continue
		for outro in luta.inimigos_perto(de, l.posicao):
			if outro == l or outro.estado == Lutador.Estado.ARREMESSADO or not outro.vulneravel(luta.gerais) or absf(outro.posicao.y - l.posicao.y) > luta.gerais.altura_corpo * 0.9:
				continue
			if Alvo.plano(outro.posicao - l.posicao).length() > TROMBA_PERTO:
				continue
			var golpe := de.dados.poderes[0].filho.filho
			var meio := (l.posicao + outro.posicao) / 2.0 + Vector3.UP
			Combate.atingir(luta, de, outro, golpe, meio, rumo.normalized(), golpe.dano)
			Combate.atingir(luta, de, l, golpe, meio, -rumo.normalized() * 0.3, golpe.dano)
			outro.jogado_por = -1
			l.jogado_por = -1
			break


## Caindo do pisao ela pesa mais.
static func peso(l: Lutador) -> float:
	return PESO if l.velocidade.y < 0.0 else 1.0


## Caindo do pisao: passos que faltam para tocar o chao.
static func passos_ate_o_chao(luta: Luta, l: Lutador) -> int:
	var g := luta.gerais.gravidade * PESO
	var desce := -l.velocidade.y
	return int((sqrt(desce * desce + 2.0 * g * maxf(0.0, l.altura())) - desce) / g * Movimento.PASSOS_POR_SEGUNDO)


static func pisando(l: Lutador) -> bool:
	return l.estado == Lutador.Estado.ATACANDO and l.golpe_atual.nome == &"pisao" and l.golpe_ativo()


static func _segurar(luta: Luta, l: Lutador, alvo: Lutador) -> void:
	Provocacao.interromper(luta, alvo)
	alvo.mudar(Lutador.Estado.AGARRADO)
	alvo.preso_a = l.indice
	alvo.preso_por = l.indice
	alvo.derrubado_por = l.indice
	alvo.passos_recuo = 0
	alvo.velocidade = Vector3.ZERO
	alvo.direcao = -l.direcao
	l.segurando = alvo.indice


static func _levar(luta: Luta, alvo: Lutador, onde: Vector3) -> void:
	alvo.posicao = Mapa.dentro(luta, onde)
	alvo.velocidade = Vector3.ZERO


## Vai direto para a recuperacao.
static func _parar(l: Lutador, p: DadosPoder) -> void:
	l.ja_acertou = true
	l.segurando = -1
	l.passos_no_estado = p.preparo + p.ativo


static func _na_parede(luta: Luta, onde: Vector3, rumo: Vector3) -> bool:
	var adiante := onde + rumo * (luta.gerais.raio_corpo + 0.25)
	if luta.config.mapa == null:
		return Alvo.plano(adiante).length() >= luta.gerais.raio_arena - 0.05
	return Mapa.bate(luta, adiante + Vector3.UP * 0.9, 0.1)
