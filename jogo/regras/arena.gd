class_name Arena
extends RefCounted
## No coliseu e nos mapas: chao, muro redondo e corpos que nao se atravessam.

const VOLTAS_SEPARACAO := 6
## De quantos em quantos passos se guarda o ultimo lugar firme.
const ENTRE_FIRMES := 10
## Coisa que passa mais depressa do que isto derruba; mais devagar, so empurra.
const ATROPELA := 3.0
## Metros abaixo da beira em que quem foi jogado volta a se mexer, e quanto da velocidade sobra.
const ABAIXO_DA_BEIRA := 0.3
const FREIO_NO_VAO := 0.4
const ATROPELO := Vector2(9.0, 6.5)
## Pisando no chao assim, ainda nao se firmou: se escorregar para o vao, a culpa e de quem bateu.
const FORA_DE_SI := [Lutador.Estado.ATORDOADO, Lutador.Estado.ARREMESSADO, Lutador.Estado.AGARRADO]


static func limitar(luta: Luta) -> void:
	KitCapoeirista.prender(luta)
	for l in luta.lutadores:
		if luta.config.mapa:
			_no_mapa(luta, l)
		else:
			_chao(luta, l)
			_muro(luta, l)
	_separar(luta)


static func _chao(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	if l.posicao.y > g.altura_maxima:
		l.posicao.y = g.altura_maxima
		l.velocidade.y = minf(l.velocidade.y, 0.0)
	if l.posicao.y > 0.0 or l.velocidade.y > 0.0:
		return
	_pousar(luta, l, 0.0)


static func _pousar(luta: Luta, l: Lutador, alto: float) -> void:
	var caiu := l.velocidade.y < 0.0
	l.posicao.y = alto
	l.velocidade.y = 0.0
	if not caiu:
		return
	l.pulos_restantes = l.dados.pulos
	Corrente.renovar(l)
	luta.avisar(Evento.Tipo.ATERRISSOU, l.indice, l.posicao)
	if l.estado == Lutador.Estado.ARREMESSADO:
		l.velocidade = Vector3.ZERO
		l.mudar(Lutador.Estado.LEVANTANDO, luta.gerais.levantar)


static func _no_mapa(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	var m := luta.config.mapa
	var pisando := not l.no_ar() or (l.velocidade.y <= 0.0 and l.posicao.y <= l.chao)
	if pisando and m.tem_moveis:
		var embaixo := Mapa.bloco_do_chao(luta, l.posicao, l.chao)
		if embaixo and embaixo.mexe():
			l.posicao = Mapa.levar(embaixo, luta.passo, l.posicao)
	var toque := Mapa.empurrar(luta, l.posicao, g.raio_corpo, g.altura_corpo)
	if toque[1] != Vector3.ZERO:
		l.posicao = toque[0]
		_bater(luta, l, toque[1], toque[2])
	var teto := minf(m.altura_maxima, Mapa.teto(luta, l.posicao, g.altura_corpo) - g.altura_corpo)
	if l.posicao.y > teto:
		# Teto mais baixo que a cabeca nao enfia ninguem no chao.
		l.posicao.y = maxf(teto, minf(l.chao, l.posicao.y))
		l.velocidade.y = minf(l.velocidade.y, 0.0)
	# Quem desce depressa nao pode atravessar um chao fino entre um passo e outro.
	var veio_de := l.posicao.y + maxf(0.0, -l.velocidade.y) / Movimento.PASSOS_POR_SEGUNDO
	l.chao = Mapa.chao(luta, l.posicao, veio_de)
	if l.velocidade.y > 0.0:
		if l.posicao.y <= l.chao:
			l.posicao.y = l.chao + 0.01
	elif l.posicao.y <= l.chao:
		_pousar(luta, l, l.chao)
	elif pisando and l.posicao.y - l.chao <= Mapa.COLA:
		l.posicao.y = l.chao
	if l.posicao.y <= l.chao or absf(l.posicao.y - l.chao) < 0.0001:
		# O vetor guarda menos casas do que o numero: sem isto ele estaria um fio acima do proprio chao.
		l.chao = l.posicao.y
	if not l.no_ar():
		if l.passos_recuo == 0 and l.arrasto == 0 and not l.estado in FORA_DE_SI:
			l.derrubado_por = -1
		if (luta.passo + l.indice) % ENTRE_FIRMES == 0 and Mapa.firme(luta, l.posicao):
			l.seguro = l.posicao
	elif l.posicao.y < m.queda_altura:
		_voltar_do_vao(luta, l)
	elif l.estado == Lutador.Estado.ARREMESSADO and l.chao == Mapa.VAZIO and l.vida > 0.0 and l.posicao.y < l.seguro.y - ABAIXO_DA_BEIRA:
		_deixar_se_salvar(l)


## Jogado para fora do chao, ele recupera o controle: ainda da para voltar com o pulo e o dash.
static func _deixar_se_salvar(l: Lutador) -> void:
	l.mudar(Lutador.Estado.LIVRE)
	l.velocidade.x *= FREIO_NO_VAO
	l.velocidade.z *= FREIO_NO_VAO
	l.pulos_restantes = maxi(1, l.pulos_restantes)
	l.cargas_dash = maxi(1, l.cargas_dash)


## Cair custa um pouco, nunca o round.
static func _voltar_do_vao(luta: Luta, l: Lutador) -> void:
	luta.avisar(Evento.Tipo.CAIU, l.indice, l.posicao, luta.config.mapa.queda_dano)
	l.posicao = l.seguro
	l.velocidade = Vector3.ZERO
	l.passos_recuo = 0
	l.chao = Mapa.chao(luta, l.posicao, l.posicao.y)
	l.pulos_restantes = l.dados.pulos
	Corrente.renovar(l)
	if l.estado == Lutador.Estado.DERROTADO or l.vida <= 0.0:
		return
	if luta.partida.fase == Partida.Fase.LUTANDO:
		var antes := l.vida
		l.vida = minf(l.vida, maxf(1.0, l.vida - luta.config.mapa.queda_dano))
		if l.derrubado_por >= 0:
			Especial.por_queda(luta.lutadores[l.derrubado_por], antes - l.vida)
	l.derrubado_por = -1
	Provocacao.interromper(luta, l)
	l.mudar(Lutador.Estado.LEVANTANDO, luta.gerais.levantar)


static func _bater(luta: Luta, l: Lutador, normal: Vector3, em: BlocoMapa) -> void:
	var g := luta.gerais
	var vem := Mapa.velocidade_de(em, luta.passo).dot(normal) if em and em.periodo > 0 else 0.0
	if vem > ATROPELA and l.vulneravel(g) and l.estado != Lutador.Estado.ARREMESSADO:
		Provocacao.interromper(luta, l)
		_ferir(luta, l, g.muro_dano)
		l.mudar(Lutador.Estado.ARREMESSADO)
		l.bateu_no_muro = true
		l.velocidade = normal * ATROPELO.x + Vector3.UP * ATROPELO.y
		luta.avisar(Evento.Tipo.BATEU_NO_MURO, l.indice, l.posicao, vem)
		return
	_quicar(luta, l, -normal)


static func _muro(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	var fora := Vector3(l.posicao.x, 0, l.posicao.z)
	if fora.length() <= g.raio_arena - g.raio_corpo:
		return
	var normal := fora.normalized()
	_prender(g, l)
	_quicar(luta, l, normal)


## `normal` aponta para dentro da parede.
static func _quicar(luta: Luta, l: Lutador, normal: Vector3) -> void:
	var g := luta.gerais
	var contra := l.velocidade.dot(normal)
	if contra <= 0.0:
		return
	if l.estado == Lutador.Estado.ARREMESSADO and not l.bateu_no_muro:
		l.bateu_no_muro = true
		_ferir(luta, l, g.muro_dano * KitCampea.muro(l))
		var volta := Vector3(l.velocidade.x, 0, l.velocidade.z) - 2.0 * contra * normal
		l.velocidade = volta * g.muro_volta + Vector3.UP * g.muro_subida
		luta.avisar(Evento.Tipo.BATEU_NO_MURO, l.indice, l.posicao, contra)
	else:
		l.velocidade -= contra * normal


## Depois do nocaute a parede nao mata mais ninguem: quem venceu cairia zerado e de pe.
static func _ferir(luta: Luta, l: Lutador, quanto: float) -> void:
	if luta.partida.fase == Partida.Fase.LUTANDO:
		l.vida = maxf(0.0, l.vida - quanto)


static func _prender(g: DadosGerais, l: Lutador) -> void:
	var limite := g.raio_arena - g.raio_corpo
	var plano := Vector2(l.posicao.x, l.posicao.z).limit_length(limite)
	l.posicao.x = plano.x
	l.posicao.z = plano.y


const ATRAVESSA := [Lutador.Estado.DASH, Lutador.Estado.DERROTADO, Lutador.Estado.MERGULHADO, Lutador.Estado.PUXADO, Lutador.Estado.AGARRADO]


static func _separar(luta: Luta) -> void:
	for i in luta.lutadores.size():
		for j in range(i + 1, luta.lutadores.size()):
			_separar_par(luta, luta.lutadores[i], luta.lutadores[j])


static func _separar_par(luta: Luta, a: Lutador, b: Lutador) -> void:
	var g := luta.gerais
	if a.estado in ATRAVESSA or b.estado in ATRAVESSA or a.atravessando() or b.atravessando() or Assinatura.por_cima(a, b) or Assinatura.por_cima(b, a):
		return
	if absf(a.posicao.y - b.posicao.y) >= g.altura_corpo:
		return
	for i in VOLTAS_SEPARACAO:
		var entre := Vector3(b.posicao.x - a.posicao.x, 0, b.posicao.z - a.posicao.z)
		var falta := 2.0 * g.raio_corpo - entre.length()
		if falta <= 0.0001:
			return
		var eixo := entre.normalized() if entre.length() > 0.001 else a.direcao
		a.posicao -= eixo * falta / 2.0
		b.posicao += eixo * falta / 2.0
		_segurar(luta, a)
		_segurar(luta, b)


static func _segurar(luta: Luta, l: Lutador) -> void:
	if luta.config.mapa:
		l.posicao = Mapa.empurrar(luta, l.posicao, luta.gerais.raio_corpo, luta.gerais.altura_corpo)[0]
	else:
		_prender(luta.gerais, l)
