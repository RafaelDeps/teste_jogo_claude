class_name KitVocalista
extends RefCounted
## A vida que ele deve, o gutural, o pedestal que vai e volta, a sangria e o muro da morte.

enum Mastro { VOANDO, FINCADO, VOLTANDO }

## Vida que sempre sobra: gastar nunca o derrota.
const RESTA := 30.0
## Parte do dano que volta como vida, e quanto da divida some por passo.
const VOLTA := 0.68
const ESCORRE := 0.3
## Dano a mais com a divida cheia, e quanto e cheia.
const FORCA := 0.22
const DIVIDA_CHEIA := 150.0
## Gutural: meia abertura do cone em graus, e quantos graus ele vira por passo.
const ABERTURA := 27.0
const VIRA := 1.6
const PEDACO := 0.5
## Passos para poder chamar o pedestal, altura em que voa, e a que distancia da mao ele chega.
const ENTRE := 18
const ALTO := 1.1
const NA_MAO := 1.0
## Muro: metros de onde cada parede de gente parte, passos ate o meio, meio comprimento, altura e grossura dela.
const LONGE := 8.0
const CORRE := 26
const METADE := 3.5
const ALTURA := 2.0
const GROSSURA := 1.5


static func do_sangue(l: Lutador) -> bool:
	return l.dados.passiva == &"sangue_na_voz"


## Paga o poder com vida, que fica devida.
static func pagar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if p.custo <= 0.0 or not do_sangue(l) or not Poder.na_hora(l, p):
		return
	var vale := clampf(l.vida - RESTA, 0.0, p.custo)
	l.vida -= vale
	l.fiado += vale
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, vale, &"sangrou")


## Dano que ele causou traz de volta parte do que deve.
static func cobrar(l: Lutador, dano: float) -> void:
	if l.fiado <= 0.0 or not l.de_pe():
		return
	var volta := minf(minf(l.fiado, dano * VOLTA), maxf(0.0, l.vida_maxima - l.vida))
	l.vida += volta
	l.curado += volta
	l.fiado -= volta


static func contar(luta: Luta, l: Lutador) -> void:
	if l.fiado > 0.0 and luta.partida.fase == Partida.Fase.LUTANDO:
		l.fiado = maxf(0.0, l.fiado - ESCORRE)


## Quanto vale o golpe dele agora. O especial fica de fora, para ser igual ao roubado.
static func forca(l: Lutador, golpe: DadosGolpe) -> float:
	if l.fiado <= 0.0 or golpe == l.dados.especial:
		return 1.0
	return 1.0 + FORCA * minf(1.0, l.fiado / DIVIDA_CHEIA)


## O grito sai enquanto dura, e ele vira devagar para onde o jogador pede, ou para o alvo.
static func gritar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var n := l.passos_no_estado - p.preparo - 1
	if n < 0 or n >= p.ativo:
		return
	_virar(luta, l)
	if n % p.intervalo != 0 or n / p.intervalo >= p.batidas:
		return
	var batida := n / p.intervalo
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, float(batida), p.nome)
	Efeitos.ferir_quebraveis(luta, l, l.posicao + l.direcao * p.distancia / 2.0, p.distancia / 2.0, p.dano / p.batidas, null, batida + 1)
	for alvo in luta.inimigos_de(l):
		if not alvo.vulneravel(luta.gerais) or not _ouve(luta, l, alvo, p):
			continue
		match Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, l.direcao, p.dano / p.batidas, not alvo.indice in l.feridos, batida == p.batidas - 1):
			Combate.Resultado.APARADO:
				Combate.expor(luta, l)
				return
			Combate.Resultado.ACERTOU:
				l.conectou = true
				if not alvo.indice in l.feridos:
					l.feridos.append(alvo.indice)


static func gritando(l: Lutador) -> bool:
	return l.golpe_ativo() and l.golpe_atual.nome == &"gutural"


static func _virar(luta: Luta, l: Lutador) -> void:
	var quer := Vector3(l.pedido.x, 0, l.pedido.y)
	if quer.length() < 0.1:
		if l.solto:
			return
		quer = Alvo.plano(luta.inimigo_de(l).posicao - l.posicao)
		if quer.length() < 0.1:
			return
	var limite := deg_to_rad(VIRA)
	l.direcao = l.direcao.rotated(Vector3.UP, clampf(l.direcao.signed_angle_to(quer.normalized(), Vector3.UP), -limite, limite)).normalized()


## Dentro do cone e sem nada solido no meio. Colado nele, sempre.
static func _ouve(luta: Luta, l: Lutador, alvo: Lutador, p: DadosPoder) -> bool:
	var ate := alvo.posicao - l.posicao
	var longe := ate.length()
	if longe > p.distancia:
		return false
	if longe > luta.gerais.raio_corpo * 2.0:
		# A borda do corpo tambem ouve.
		var folga := rad_to_deg(asin(minf(1.0, luta.gerais.raio_corpo / longe)))
		if rad_to_deg(ate.angle_to(l.direcao)) > ABERTURA + folga:
			return false
	return _livre(luta, l.posicao + Vector3.UP * p.altura, alvo.posicao + Vector3.UP * p.altura)


static func _livre(luta: Luta, de: Vector3, ate: Vector3) -> bool:
	if luta.config.mapa == null:
		return true
	var metros := de.distance_to(ate)
	var rumo := (ate - de).normalized()
	var m := PEDACO
	while m < metros:
		if Mapa.bate(luta, de + rumo * m):
			return false
		m += PEDACO
	return true


## O mesmo botao, com o pedestal longe, chama ele de volta.
static func escolher(luta: Luta, l: Lutador, p: DadosPoder) -> DadosPoder:
	return p.filho if p.nome == &"pedestal" and mastro_de(luta, l.indice) else p


static func mastro_de(luta: Luta, dono: int) -> Efeito:
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.MASTRO and e.dono == dono:
			return e
	return null


static func lancar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		Efeitos.atirar(luta, l, p, Efeito.Tipo.MASTRO).fase = Mastro.VOANDO


static func chamar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	var m := mastro_de(luta, l.indice)
	if m:
		_soltar(luta, m, true)


## Golpe de combo com o pedestal: ele ja esta na mao.
static func empunhar(luta: Luta, l: Lutador, golpe: DadosGolpe) -> void:
	if not golpe is DadosAssinatura or golpe.arma != &"pedestal":
		return
	var m := mastro_de(luta, l.indice)
	if m:
		_descansar(luta, m)
		luta.efeitos.erase(m)
		luta.avisar(Evento.Tipo.EFEITO_ACABOU, l.indice, m.posicao, 0.0, &"pedestal")


## Comeca a volta. So fere se foi ele que chamou.
static func _soltar(luta: Luta, m: Efeito, fere: bool) -> void:
	m.fase = Mastro.VOLTANDO
	m.na_fase = m.idade
	m.acertou = not fere
	m.passos_restantes = 240
	m.feridos.clear()
	if m.posicao.y < ALTO:
		m.posicao.y += ALTO
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, m.dono, m.posicao, 1.0 if fere else 0.0, m.golpe.filho.nome)


static func _descansar(luta: Luta, m: Efeito) -> void:
	var dono := luta.lutadores[m.dono]
	var i := dono.dados.poderes.find(m.golpe)
	if i >= 0:
		dono.recargas[i] = m.golpe.filho.recarga


static func mastro(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	if dono.estado == Lutador.Estado.DERROTADO:
		return false
	match e.fase:
		Mastro.VOANDO:
			_voar(luta, e, dono)
		Mastro.FINCADO:
			_levar_com_o_chao(luta, e)
			if e.passos_restantes <= 0:
				_soltar(luta, e, false)
		Mastro.VOLTANDO:
			return _voltar(luta, e, dono)
	return true


static func _voar(luta: Luta, e: Efeito, dono: Lutador) -> void:
	e.posicao += e.velocidade / Movimento.PASSOS_POR_SEGUNDO
	if Mapa.para_o_tiro(luta, e.posicao):
		e.posicao -= e.velocidade / Movimento.PASSOS_POR_SEGUNDO * 2.0
		_fincar(luta, e)
		return
	Efeitos.ferir_quebraveis(luta, dono, e.posicao, e.raio, e.golpe.dano, e)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		if alvo.vulneravel(luta.gerais) and Efeitos.toca(luta.gerais, e.posicao, e.raio, alvo):
			Combate.atingir(luta, dono, alvo, e.golpe, e.posicao, Alvo.plano(e.velocidade).normalized(), e.golpe.dano)
			_fincar(luta, e)
			return
	if e.passos_restantes <= 0:
		_fincar(luta, e)


## Cai em pe ali mesmo. Sobre um vao, volta sozinho.
static func _fincar(luta: Luta, e: Efeito) -> void:
	e.velocidade = Vector3.ZERO
	var chao := Mapa.chao(luta, e.posicao, e.posicao.y)
	if chao == Mapa.VAZIO:
		_soltar(luta, e, false)
		return
	e.posicao.y = chao
	e.fase = Mastro.FINCADO
	e.na_fase = e.idade
	e.passos_restantes = e.golpe.efeito_passos
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, e.raio, &"pedestal_fincou")


static func _levar_com_o_chao(luta: Luta, e: Efeito) -> void:
	if luta.config.mapa and luta.config.mapa.tem_moveis:
		var embaixo := Mapa.bloco_do_chao(luta, e.posicao, e.posicao.y)
		if embaixo and embaixo.mexe():
			e.posicao = Mapa.levar(embaixo, luta.passo, e.posicao)


static func _voltar(luta: Luta, e: Efeito, dono: Lutador) -> bool:
	var p := e.golpe.filho
	var ate := dono.posicao + Vector3.UP * ALTO - e.posicao
	var anda := p.velocidade_tiro / Movimento.PASSOS_POR_SEGUNDO
	if ate.length() <= NA_MAO + anda or e.passos_restantes <= 0:
		_descansar(luta, e)
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, dono.posicao, 0.0, &"pedestal_na_mao")
		return false
	e.velocidade = ate.normalized() * p.velocidade_tiro
	e.posicao += e.velocidade / Movimento.PASSOS_POR_SEGUNDO
	if e.acertou:
		return true
	Efeitos.ferir_quebraveis(luta, dono, e.posicao, p.raio, p.dano, e)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		if alvo.indice in e.feridos or not alvo.vulneravel(luta.gerais) or not Efeitos.toca(luta.gerais, e.posicao, p.raio, alvo):
			continue
		e.feridos.append(alvo.indice)
		var rumo := Alvo.plano(ate).normalized()
		if Combate.atingir(luta, dono, alvo, p, e.posicao, rumo, p.dano) == Combate.Resultado.APARADO:
			# Quem apara desvia o ferro: ele so chega, sem pegar mais ninguem.
			e.acertou = true
			return true
	return true


static func sangrar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		KitCampea.onda(luta, l, p, p.dano)


## Risca o chao embaixo do alvo. As paredes vem dos dois lados do risco.
static func riscar_muro(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var onde := KitSucateiro.debaixo(luta, luta.inimigo_de(l))
	var ate := Alvo.plano(onde - l.posicao)
	if ate.length() > p.distancia:
		onde = Mapa.apoio(luta, l, l.posicao + ate.normalized() * Mapa.ate_a_beira(luta, l, ate.normalized(), p.distancia), l.posicao.y)
	var e := Efeito.new(Efeito.Tipo.MURO, l.indice, p, onde, p.raio, p.estopim + CORRE)
	e.direcao = l.direcao
	Efeitos.criar(luta, e)


## Metros do meio ate a frente de cada parede, `n` passos depois de sairem.
static func frente(n: int) -> float:
	return LONGE * (1.0 - float(n) / CORRE)


static func muro(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	if dono.estado == Lutador.Estado.DERROTADO:
		return false
	var n := e.idade - e.golpe.estopim
	if n <= 0:
		return true
	if n == 1:
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, LONGE, &"muro_corre")
	var eixo := e.direcao.cross(Vector3.UP)
	var ali := frente(n)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		if not no_caminho(luta, e, alvo.posicao):
			continue
		var lado := (alvo.posicao - e.posicao).dot(eixo)
		if n < CORRE and absf(lado) >= ali - luta.gerais.raio_corpo and absf(lado) <= ali + GROSSURA:
			_levar(luta, e, dono, alvo, -signf(lado) * eixo)
		elif n == CORRE and absf(lado) <= e.raio + luta.gerais.raio_corpo and alvo.vulneravel(luta.gerais):
			Combate.atingir(luta, dono, alvo, e.golpe, alvo.posicao + Vector3.UP, e.direcao, e.golpe.dano, not alvo.indice in e.feridos)
	if n < CORRE:
		return true
	Efeitos.ferir_quebraveis(luta, dono, e.posicao, METADE, e.golpe.dano, e)
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, e.raio, &"muro_bateu")
	return false


## Entre as pontas do risco e na altura da gente?
static func no_caminho(luta: Luta, e: Efeito, onde: Vector3, folga := 0.0) -> bool:
	var ate := onde - e.posicao
	return absf(ate.dot(e.direcao)) <= METADE + luta.gerais.raio_corpo + folga and ate.y > -1.5 and ate.y < ALTURA


static func _levar(luta: Luta, e: Efeito, dono: Lutador, alvo: Lutador, rumo: Vector3) -> void:
	if not alvo.indice in e.feridos:
		if not alvo.vulneravel(luta.gerais):
			return
		e.feridos.append(alvo.indice)
		Combate.atingir(luta, dono, alvo, e.golpe, alvo.posicao + Vector3.UP, rumo, e.golpe.dano_minimo, true, false)
	alvo.arrasto = 1
	alvo.arrasto_por_passo = rumo * LONGE / CORRE
	alvo.derrubado_por = e.dono
