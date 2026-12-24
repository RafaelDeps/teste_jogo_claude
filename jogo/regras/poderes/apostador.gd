class_name KitApostador
extends RefCounted
## Dados com seis resultados, cartas em leque, corte de sombra e o roubo do especial.

## Entre uma carta e a do lado.
const ABERTURA := deg_to_rad(9.0)
## O dado sai com um pouco de erro para os lados, para tres seguidos nao cairem no mesmo lugar.
const DESVIO := deg_to_rad(14.0)
const SALTO_DO_DADO := 3.0
## Segundos de velocidade cheia que valem o caminho todo dele, quiques incluidos.
const TEMPO_ROLANDO := 0.62
const VELOCIDADE_PARADO := 0.6
const QUIQUE_MINIMO := 1.0
const SEM_FIM := 100000
## Sem especial para roubar caem seis dados, em volta do meio da arena.
const DADOS_DO_ROUBO := 6
const RODA_DOS_DADOS := 5.5
const ALTURA_DA_QUEDA := 6.0
## Passos entre o resultado de um dado e o do seguinte.
const ENTRE_RESULTADOS := 8
const SEM_PUXAO := [Lutador.Estado.DASH, Lutador.Estado.PUXADO, Lutador.Estado.LEVANTANDO, Lutador.Estado.MERGULHADO,
		Lutador.Estado.EM_ESPECIAL, Lutador.Estado.DERROTADO]
const SEM_AZAR := [Lutador.Estado.ATORDOADO, Lutador.Estado.ARREMESSADO, Lutador.Estado.LEVANTANDO, Lutador.Estado.EXPOSTO,
		Lutador.Estado.EM_ESPECIAL, Lutador.Estado.MERGULHADO, Lutador.Estado.DERROTADO]


## Todas de uma vez, a do meio no corpo do inimigo. As tres contam como um acerto.
static func cartas(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	var alvo := Alvo.ponto(luta, l)
	Movimento.olhar_para(l, alvo)
	var boca := l.posicao + l.direcao * p.alcance + Vector3.UP * p.altura
	var mira := alvo + Vector3.UP * p.altura - boca
	if mira.length() < 0.1:
		mira = l.direcao
	l.salva = [false]
	for i in p.batidas:
		var giro := (i - (p.batidas - 1) / 2.0) * ABERTURA
		var e := Efeitos.disparar(luta, l.indice, p, Efeito.Tipo.RAJADA, boca, mira.rotated(Vector3.UP, giro))
		e.salva = l.salva
		e.leque = true


## Mira no inimigo quando sai e nao persegue: quem pula ou da dash depois escapa.
static func corte(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		Efeitos.atirar(luta, l, p, Efeito.Tipo.RAJADA)


static func dado(luta: Luta, l: Lutador, p: DadosDado) -> void:
	if Poder.na_hora(l, p):
		lancar_dado(luta, l, p)


static func lancar_dado(luta: Luta, l: Lutador, p: DadosDado) -> void:
	var mao := l.posicao + l.direcao * p.alcance + Vector3.UP * p.altura
	var ate := Alvo.lugar(luta, l, p.distancia) - mao
	var plano := Vector3(ate.x, 0, ate.z).limit_length(p.distancia).rotated(Vector3.UP, luta.rng.randf_range(-DESVIO, DESVIO))
	var velocidade := (plano / TEMPO_ROLANDO).limit_length(p.velocidade_tiro)
	rolar(luta, l.indice, p, mao, velocidade + Vector3.UP * SALTO_DO_DADO)


## Poe um dado no ar. Sem `numero`, sorteia.
static func rolar(luta: Luta, dono: int, p: DadosDado, onde: Vector3, velocidade: Vector3, numero := 0) -> Efeito:
	var e := Efeito.new(Efeito.Tipo.DADO, dono, p, onde, p.raio, SEM_FIM)
	e.velocidade = velocidade
	e.numero = numero if numero > 0 else luta.rng.randi_range(1, 6)
	Efeitos.criar(luta, e)
	return e


## Voa, quica e para. Depois mostra o numero e so entao age. Nao encosta em ninguem.
static func rolando(luta: Luta, e: Efeito) -> bool:
	var p := e.golpe as DadosDado
	if e.parado:
		if e.passos_restantes > 0:
			return true
		resolver(luta, e)
		return false
	_mover_dado(luta, p, e)
	if e.tocou and (e.velocidade.length() < VELOCIDADE_PARADO or e.passos_restantes <= 0):
		e.parado = true
		e.velocidade = Vector3.ZERO
		e.passos_restantes = p.passos_mostrando + e.espera
		luta.avisar(Evento.Tipo.DADO_PAROU, e.dono, e.posicao, e.numero, p.nome)
	return true


static func resolver(luta: Luta, e: Efeito) -> void:
	var p := e.golpe as DadosDado
	var l := luta.lutadores[e.dono]
	luta.avisar(Evento.Tipo.DADO_RESOLVEU, e.dono, e.posicao, e.numero, p.nome)
	match e.numero:
		1:
			_azar(luta, l, p)
		2:
			l.pressa = p.pressa_passos
			l.pressa_fator = p.pressa_fator
		3:
			if l.vida > 0.0:
				l.vida = minf(l.vida_maxima, l.vida + p.cura)
		4:
			_leque(luta, e.dono, p.leque, Vector3(e.posicao.x, e.posicao.y - e.raio if luta.config.mapa else 0.0, e.posicao.z))
		5:
			Efeitos.criar(luta, Efeito.new(Efeito.Tipo.EXPLOSAO, e.dono, p.explosao, _embaixo(luta, luta.inimigo_de(l)), p.explosao.raio, p.explosao.duracao()))
		6:
			abrir_buraco(luta, e.dono, p.buraco, e.posicao)


## Fim do gesto: metade da carga do outro some e o especial dele sai daqui.
static func roubar(luta: Luta, l: Lutador) -> void:
	var ele := luta.inimigo_de(l)
	ele.especial *= 0.5
	if ele.dados.especial.nome != &"roubo":
		Especial.comecar(luta, l, ele.dados.especial)
		return
	var p := _dado_de(l.dados)
	for i in DADOS_DO_ROUBO:
		var rumo := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / DADOS_DO_ROUBO)
		var e := rolar(luta, l.indice, p, (l.posicao if luta.config.mapa else Vector3.ZERO) + rumo * RODA_DOS_DADOS + Vector3.UP * ALTURA_DA_QUEDA, rumo.cross(Vector3.UP))
		e.espera = i * ENTRE_RESULTADOS


static func _dado_de(d: DadosLutador) -> DadosDado:
	for p in d.poderes:
		if p is DadosDado:
			return p
	return null


## Aviso no chao e depois um golpe so em quem ficou dentro.
static func explosao(luta: Luta, e: Efeito) -> bool:
	if e.idade <= e.golpe.preparo:
		return true
	Efeitos.ferir_quebraveis(luta, luta.lutadores[e.dono], e.posicao, e.raio, e.golpe.dano)
	for alvo in luta.inimigos_perto(luta.lutadores[e.dono], e.posicao):
		var fora := _plano(alvo.posicao - e.posicao)
		if fora.length() <= e.raio + luta.gerais.raio_corpo and absf(alvo.posicao.y - e.posicao.y) <= e.golpe.altura and alvo.vulneravel(luta.gerais):
			_jogar_para_fora(luta, e, alvo, fora)
	return false


static func abrir_buraco(luta: Luta, dono: int, p: DadosPoder, onde: Vector3) -> void:
	var chao := Mapa.chao(luta, onde, onde.y)
	var meio := Mapa.dentro(luta, Vector3(onde.x, (onde.y if chao == Mapa.VAZIO else chao) + p.altura, onde.z))
	Efeitos.criar(luta, Efeito.new(Efeito.Tipo.BURACO, dono, p, meio, p.raio, p.preparo + p.efeito_passos))


## Fecha no primeiro toque.
static func buraco(luta: Luta, e: Efeito) -> bool:
	if e.idade <= e.golpe.preparo:
		return true
	for alvo in luta.inimigos_perto(luta.lutadores[e.dono], e.posicao):
		if alvo.vulneravel(luta.gerais) and Efeitos.toca(luta.gerais, e.posicao, e.raio, alvo):
			_jogar_para_fora(luta, e, alvo, _plano(alvo.posicao - e.posicao))
			return false
	return true


## Velocidade com que o buraco inimigo mais perto arrasta alguem, em m/s.
static func puxao(luta: Luta, l: Lutador) -> Vector3:
	if l.estado in SEM_PUXAO:
		return Vector3.ZERO
	var e := buraco_perto(luta, l)
	if e == null:
		return Vector3.ZERO
	var ate := _plano(e.posicao - l.posicao)
	var forca := e.golpe.velocidade_tiro * maxf(0.0, 1.0 - ate.length() / e.golpe.distancia)
	return ate.normalized() * minf(forca, ate.length() * Movimento.PASSOS_POR_SEGUNDO)


## O buraco inimigo ja aberto mais perto dele, ou null.
static func buraco_perto(luta: Luta, l: Lutador) -> Efeito:
	var melhor: Efeito = null
	var perto := INF
	for e in luta.efeitos:
		if e.tipo != Efeito.Tipo.BURACO or not luta.ameaca(e, l) or e.idade < e.golpe.preparo:
			continue
		var longe := _plano(e.posicao - l.posicao).length()
		if longe < perto:
			perto = longe
			melhor = e
	return melhor


## Fim do round: o que ainda ia acontecer nao acontece mais.
static func recolher(luta: Luta) -> void:
	for e: Efeito in luta.efeitos.duplicate():
		if e.tipo in [Efeito.Tipo.DADO, Efeito.Tipo.EXPLOSAO, Efeito.Tipo.BURACO, Efeito.Tipo.PRENSA, Efeito.Tipo.RODA, Efeito.Tipo.CHUTE]:
			luta.efeitos.erase(e)


static func _mover_dado(luta: Luta, p: DadosDado, e: Efeito) -> void:
	var g := luta.gerais
	e.velocidade.y -= g.gravidade / Movimento.PASSOS_POR_SEGUNDO
	e.posicao += e.velocidade / Movimento.PASSOS_POR_SEGUNDO
	var chao := 0.0
	if luta.config.mapa:
		var toque := Mapa.empurrar(luta, e.posicao, e.raio, e.raio * 2.0)
		if toque[1] != Vector3.ZERO:
			e.posicao = toque[0]
			e.velocidade -= toque[1] * minf(0.0, e.velocidade.dot(toque[1])) * (1.0 + p.quique)
		chao = Mapa.chao(luta, e.posicao, e.posicao.y + maxf(0.0, -e.velocidade.y) / Movimento.PASSOS_POR_SEGUNDO)
		if e.posicao.y < luta.config.mapa.queda_altura:
			# Caiu no vao: volta para os pes do dono, ja parando.
			var dono := luta.lutadores[e.dono]
			e.posicao = Mapa.apoio(luta, dono, dono.posicao, dono.posicao.y) + Vector3.UP * e.raio
			e.velocidade = Vector3.ZERO
			e.tocou = true
			e.passos_restantes = 0
			return
	else:
		var fora := _plano(e.posicao)
		var limite := g.raio_arena - e.raio
		if fora.length() > limite:
			var normal := fora.normalized()
			e.posicao -= normal * (fora.length() - limite)
			e.velocidade -= normal * maxf(0.0, e.velocidade.dot(normal)) * (1.0 + p.quique)
	if e.posicao.y > chao + e.raio:
		return
	if not e.tocou:
		e.tocou = true
		e.passos_restantes = p.passos_rolando
	e.posicao.y = chao + e.raio
	var sobe := -e.velocidade.y * p.quique
	e.velocidade = _plano(e.velocidade) * p.atrito + Vector3.UP * (sobe if sobe > QUIQUE_MINIMO else 0.0)


## Quem ja esta preso, caido ou no meio de um especial nao sente o azar.
static func _azar(luta: Luta, l: Lutador, p: DadosDado) -> void:
	if l.estado in SEM_AZAR:
		return
	Provocacao.interromper(luta, l)
	var fora := _plano(l.posicao - luta.inimigo_de(l).posicao)
	l.mudar(Lutador.Estado.EXPOSTO, p.azar_passos)
	l.recuo = (fora.normalized() if fora.length() > 0.05 else -l.direcao) * p.azar_recuo
	l.passos_recuo = Movimento.PASSOS_RECUO
	l.velocidade.y = p.azar_salto


## O chao sob alguem. Sobre um vao, o ultimo lugar firme dele.
static func _embaixo(luta: Luta, l: Lutador) -> Vector3:
	if luta.config.mapa == null:
		return Vector3(l.posicao.x, 0, l.posicao.z)
	return Mapa.apoio(luta, l, l.posicao, l.posicao.y)


static func _leque(luta: Luta, dono: int, p: DadosPoder, meio: Vector3) -> void:
	var salva: Array[bool] = [false]
	for i in p.batidas:
		var rumo := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / p.batidas)
		var e := Efeitos.disparar(luta, dono, p, Efeito.Tipo.RAJADA, meio + Vector3.UP * p.altura, rumo)
		e.salva = salva
		e.leque = true


static func _jogar_para_fora(luta: Luta, e: Efeito, alvo: Lutador, fora: Vector3) -> void:
	var dono := luta.lutadores[e.dono]
	var rumo := fora.normalized() if fora.length() > 0.05 else dono.direcao
	Combate.atingir(luta, dono, alvo, e.golpe, alvo.posicao + Vector3.UP, rumo, e.golpe.dano)


static func _plano(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)
