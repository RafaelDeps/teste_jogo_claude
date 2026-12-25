class_name KitMotoqueira
extends RefCounted
## Arrancada com curva, cavalo de pau, laco, empinada, a gasolina e o globo da morte.

enum Globo { MARCA, FECHADO }

## Metros por segundo da moto e quantos graus ela vira por passo, no maximo.
const CORRE := 15.5
const CURVA := 3.5
## Metros a frente em que ela olha se ainda ha chao, e folga para a parede.
const OLHA := 1.3
const PERTO := 0.2
## Metros que escorrega ao frear no cavalo de pau.
const ESCORREGA := 1.4
## Quanto a mais quem pega fogo sofre com ela, e em quantas vezes o fogo volta a ficar.
const GASOLINA := 0.18
const REAVIVA := 2
## Laco: pedaco do caminho por vez, e a que distancia dela cai quem foi puxado.
const PEDACO := 0.4
const AOS_PES := 1.6
## Empinada: quanto a roda cobre da frente (cosseno do meio angulo).
const COBRE := 0.35
## Globo: raio da volta dela, graus que a volta gira de uma para outra, e metros que ela sai no fim.
const VOLTA := 2.1
const TORCE := deg_to_rad(137.0)
const SAI := 2.4
const SEPARA := 0.9


## Em cima da moto, ja correndo.
static func correndo(l: Lutador) -> bool:
	return l.estado == Lutador.Estado.ATACANDO and l.golpe_atual.nome == &"arrancada" and l.golpe_ativo() and not l.ja_acertou


## O mesmo botao, no meio da corrida, freia.
static func freia(l: Lutador, acao: Comando.Acao) -> bool:
	return acao == Comando.Acao.PODER_1 and correndo(l) and l.golpe_atual == l.dados.poderes[0]


static func escolher(l: Lutador, p: DadosPoder) -> DadosPoder:
	return p.filho if p.nome == &"arrancada" and correndo(l) else p


## Velocidade no plano enquanto corre. O jogador vira a moto aos poucos.
static func rodar(luta: Luta, l: Lutador) -> Vector3:
	if l.pedido.length() > 0.1:
		var quer := Vector3(l.pedido.x, 0, l.pedido.y).normalized()
		var falta := l.direcao.signed_angle_to(quer, Vector3.UP)
		var vira := deg_to_rad(CURVA)
		l.direcao = l.direcao.rotated(Vector3.UP, clampf(falta, -vira, vira)).normalized()
	if not _ha_chao(luta, l, OLHA) or _parede(luta, l):
		parar(l)
		return Vector3.ZERO
	return l.direcao * CORRE


static func _ha_chao(luta: Luta, l: Lutador, metros: float) -> bool:
	return Mapa.chao(luta, l.posicao + l.direcao * metros, l.posicao.y + Mapa.DEGRAU, 0.0) != Mapa.VAZIO


static func _parede(luta: Luta, l: Lutador) -> bool:
	var adiante := l.posicao + l.direcao * (luta.gerais.raio_corpo + PERTO)
	if luta.config.mapa == null:
		return Alvo.plano(adiante).length() >= luta.gerais.raio_arena and adiante.dot(l.direcao) > 0.0
	return Mapa.bate(luta, adiante + Vector3.UP * 0.9, 0.05)


static func parar(l: Lutador) -> void:
	l.ja_acertou = true
	l.passos_no_estado = l.golpe_atual.preparo + l.golpe_atual.ativo


static func atropelar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not correndo(l):
		return
	var roda := l.posicao + l.direcao * p.alcance + Vector3.UP * p.altura
	Efeitos.ferir_quebraveis(luta, l, roda, p.raio, p.dano)
	for alvo in luta.inimigos_de(l):
		if alvo.indice in l.feridos or not alvo.vulneravel(luta.gerais) or not Efeitos.toca(luta.gerais, roda, p.raio, alvo):
			continue
		l.feridos.append(alvo.indice)
		match Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, l.direcao, p.dano):
			Combate.Resultado.APARADO:
				Combate.expor(luta, l)
				return
			Combate.Resultado.DEFENDIDO:
				parar(l)
				return
			Combate.Resultado.ACERTOU:
				l.conectou = true


## Chamado quando o freio comeca: ela ainda escorrega no rumo em que vinha.
static func escorregar(luta: Luta, l: Lutador, rumo: Vector3) -> void:
	l.recuo = rumo * Mapa.ate_a_beira(luta, l, rumo, ESCORREGA)
	l.passos_recuo = Movimento.PASSOS_RECUO


static func girar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		KitCampea.onda(luta, l, p, p.dano)


## A corrente sai reta e pega o primeiro. O lado pedido e para onde ele voa; sem lado, cai aos pes dela.
static func lacar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	var de := l.posicao + Vector3.UP * p.altura
	var mira := Alvo.ponto(luta, l) + Vector3.UP * p.altura - de
	var rumo := mira.normalized() if mira.length() > 0.1 else l.direcao
	var metros := 0.0
	while metros < p.distancia and not Mapa.para_o_tiro(luta, de + rumo * (metros + PEDACO)):
		metros += PEDACO
	var ate := de + rumo * metros
	var pego: Lutador = null
	for alvo in luta.inimigos_de(l):
		if alvo.vulneravel(luta.gerais) and Efeitos.toca(luta.gerais, Geometry3D.get_closest_point_to_segment(alvo.posicao + Vector3.UP * p.altura, de, ate), p.raio, alvo):
			pego = alvo
			ate = alvo.posicao + Vector3.UP * p.altura
			break
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, ate, de.distance_to(ate), p.nome, pego.indice if pego else -1)
	Efeitos.ferir_na_linha(luta, l, de - Vector3.UP * p.altura, ate - Vector3.UP * p.altura, p.raio, p.dano)
	if pego == null:
		return
	var pediu := l.pedido.length() > 0.1
	var lado := Vector3(l.pedido.x, 0, l.pedido.y).normalized() if pediu else -l.direcao
	match Combate.atingir(luta, l, pego, p, ate, lado, p.dano):
		Combate.Resultado.APARADO:
			Combate.expor(luta, l)
		Combate.Resultado.ACERTOU:
			l.conectou = true
			if not pediu and pego.estado == Lutador.Estado.ARREMESSADO:
				var falta := Alvo.plano(pego.posicao - l.posicao).length() - AOS_PES
				var no_ar := 2.0 * p.arremesso.y / luta.gerais.gravidade
				var vai := falta / no_ar
				pego.velocidade = Vector3(lado.x * vai, pego.velocidade.y, lado.z * vai)


static func empinando(l: Lutador) -> bool:
	return l.estado == Lutador.Estado.ATACANDO and l.golpe_atual.nome == &"empinada" and l.passos_no_estado > 1 and l.passos_no_estado <= l.golpe_atual.preparo + l.golpe_atual.ativo


## Tiro que vem da frente quebra na roda levantada.
static func roda_segura(luta: Luta, e: Efeito, em: Lutador) -> bool:
	if not empinando(em) or Alvo.plano(-e.velocidade).normalized().dot(em.direcao) < COBRE:
		return false
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, em.indice, e.posicao, 0.0, &"roda_segurou")
	return true


## No fim do tempo ativo a frente da moto cai.
static func empinar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if l.passos_no_estado != p.preparo + p.ativo:
		return
	var onde := l.posicao + l.direcao * p.alcance
	luta.avisar(Evento.Tipo.EFEITO_ACABOU, l.indice, onde, p.raio, p.nome)
	Efeitos.ferir_quebraveis(luta, l, onde, p.raio, p.dano)
	for alvo in luta.inimigos_perto(l, onde):
		if not alvo.vulneravel(luta.gerais) or not Efeitos.toca(luta.gerais, onde + Vector3.UP * p.altura, p.raio, alvo):
			continue
		match Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, l.direcao, p.dano):
			Combate.Resultado.APARADO:
				Combate.expor(luta, l)
				return
			Combate.Resultado.ACERTOU:
				l.conectou = true


## Quanto vale o golpe em quem pega fogo. O especial fica de fora, para ser igual ao roubado.
static func gasolina(de: Lutador, em: Lutador, golpe: DadosGolpe) -> float:
	if de.dados.passiva != &"gasolina" or em.queima_vezes <= 0 or golpe == de.dados.especial:
		return 1.0
	em.queima_vezes = maxi(em.queima_vezes, REAVIVA)
	return 1.0 + GASOLINA


static func marcar_globo(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var onde := KitSucateiro.debaixo(luta, luta.inimigo_de(l))
	var ate := Alvo.plano(onde - l.posicao)
	if ate.length() > p.distancia:
		onde = Mapa.apoio(luta, l, l.posicao + ate.normalized() * Mapa.ate_a_beira(luta, l, ate.normalized(), p.distancia), l.posicao.y)
	Efeitos.criar(luta, Efeito.new(Efeito.Tipo.GLOBO, l.indice, p, _com_espaco(luta, l, onde), p.raio, p.estopim))


## Na beira ou junto da parede o globo chega para dentro, senao ela daria a volta do lado de fora.
static func _com_espaco(luta: Luta, l: Lutador, onde: Vector3) -> Vector3:
	var folga := VOLTA + luta.gerais.raio_corpo
	if luta.config.mapa == null:
		return onde.limit_length(luta.gerais.raio_arena - folga)
	var livre: Vector3 = Mapa.empurrar(luta, onde, folga, luta.gerais.altura_corpo)[0]
	# Entre duas paredes o empurrao de uma pode jogar na outra, ou para cima de um vao.
	if Mapa.chao(luta, livre, onde.y, 0.0) == Mapa.VAZIO:
		return onde
	return Mapa.apoio(luta, l, livre, onde.y)


## Primeiro a marca, de onde da para sair. Depois ele fecha e ela da voltas por dentro, atropelando quem ficou.
static func globo(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	if dono.golpe_atual != e.golpe or dono.estado != Lutador.Estado.EM_ESPECIAL:
		return false
	if e.fase == Globo.MARCA:
		return e.passos_restantes > 0 or _fechar(luta, e, dono)
	_segurar(luta, e)
	var p := e.golpe
	var n := e.idade - e.na_fase
	var volta := (n - 1) / p.intervalo
	var t := float((n - 1) % p.intervalo + 1) / p.intervalo
	_por_na_volta(e, dono, volta, t, luta.config.mapa)
	if t < 1.0:
		return true
	# Fundo do globo: e onde eles estao.
	for i in e.feridos:
		var alvo := luta.lutadores[i]
		if alvo.estado == Lutador.Estado.DERROTADO:
			continue
		Combate.atingir(luta, dono, alvo, p, alvo.posicao + Vector3.UP, dono.direcao, p.dano / p.batidas, volta == 0, volta == p.batidas - 1)
	if volta < p.batidas - 1:
		return true
	dono.posicao = e.posicao
	dono.recuo = dono.direcao * Mapa.ate_a_beira(luta, dono, dono.direcao, SAI)
	dono.passos_recuo = Movimento.PASSOS_RECUO
	return false


## Fecha se ainda ha alguem dentro. Vazio, ela so freia.
static func _fechar(luta: Luta, e: Efeito, dono: Lutador) -> bool:
	for alvo in luta.inimigos_perto(dono, e.posicao):
		var alto := alvo.posicao.y - e.posicao.y
		if alvo.vulneravel(luta.gerais) and Alvo.plano(alvo.posicao - e.posicao).length() <= e.raio and alto > -1.0 and alto < VOLTA * 2.0:
			e.feridos.append(alvo.indice)
			Provocacao.interromper(luta, alvo)
			alvo.mudar(Lutador.Estado.ATORDOADO, e.golpe.atordoamento)
			alvo.janela_parry = 0
			alvo.passos_recuo = 0
	if e.feridos.is_empty():
		dono.passos_no_estado = maxi(dono.passos_no_estado, e.golpe.preparo + e.golpe.ativo)
		return false
	e.fase = Globo.FECHADO
	e.na_fase = e.idade
	e.passos_restantes = e.golpe.batidas * e.golpe.intervalo + 2
	e.direcao = dono.direcao
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, e.raio, &"globo_fechou")
	return true


## Quem ficou dentro e levado para o fundo do globo e nao sai.
static func _segurar(luta: Luta, e: Efeito) -> void:
	for k in e.feridos.size():
		var alvo := luta.lutadores[e.feridos[k]]
		if alvo.estado == Lutador.Estado.DERROTADO:
			continue
		var lugar := e.posicao
		if e.feridos.size() > 1:
			lugar += Vector3.RIGHT.rotated(Vector3.UP, TAU * k / e.feridos.size()) * SEPARA
		alvo.posicao = alvo.posicao.move_toward(lugar, 0.35)
		alvo.velocidade = Vector3.ZERO


## `t` vai de 0 a 1 na volta: comeca e acaba no fundo.
static func _por_na_volta(e: Efeito, dono: Lutador, volta: int, t: float, m: DadosMapa) -> void:
	dono.direcao = e.direcao.rotated(Vector3.UP, TORCE * volta).normalized()
	dono.posicao = e.posicao + dono.direcao * sin(TAU * t) * VOLTA + Vector3.UP * (1.0 - cos(TAU * t)) * VOLTA
	if m:
		dono.posicao = dono.posicao.clamp(Vector3(-m.limite.x, -INF, -m.limite.y), Vector3(m.limite.x, INF, m.limite.y))
	dono.velocidade = Vector3.ZERO
