class_name KitInvocadora
extends RefCounted
## Lanca de osso, lobo de raio, urso de gelo e a fera unica do especial.

## O que uma fera esta fazendo.
enum { ANDANDO, AVISO, BOTE, DESCANSO, SALTO }

## Quanto a mais o marcado leva das feras.
const NO_MARCADO := 1.3
## Com fera solta, a recarga ganha um passo a cada tantos.
const COLEIRA := 3
## Parte da vida que um parry tira da fera.
const PARRY_NA_FERA := 0.5
## O urso so sai do lado dela para bater em quem chegar a esta distancia dele.
const GUARDA_DO_URSO := 4.5
## Salto sobre um vao ou para cima de um muro: ate onde, quanto sobe, e quantos passos leva por metro.
const SALTO_LONGE := 9.0
const SALTO_ALTO := 2.6
const PASSOS_POR_METRO := 5
const ARCO := 1.3


static func lanca(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		Efeitos.atirar(luta, l, p, Efeito.Tipo.RAJADA)


static func chamar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	var e := Efeito.new(Efeito.Tipo.FERA, l.indice, p, Mapa.apoio(luta, l, l.posicao + l.direcao * p.alcance, l.posicao.y), p.efeito_raio, p.efeito_passos)
	e.vida = p.efeito_vida
	e.direcao = l.direcao
	Efeitos.criar(luta, e)


static func dela(luta: Luta, dono: int, nome := &"") -> Efeito:
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.FERA and e.dono == dono and (nome == &"" or e.golpe.nome == nome):
			return e
	return null


## Um passo da vida de uma fera. Falso quando ela acaba.
static func fera(luta: Luta, e: Efeito) -> bool:
	if e.vida <= 0.0:
		_quebrou(luta, e)
		return false
	e.na_fase += 1
	var bote := e.golpe.filho
	var presa := _presa(luta, e)
	match e.fase:
		SALTO:
			return _no_salto(luta, e)
		AVISO:
			if presa:
				_virar(e, presa.posicao)
			if e.na_fase > bote.preparo:
				_mudar(e, BOTE)
				e.acertou = false
				luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, bote.raio, bote.nome)
		BOTE:
			if bote.velocidade_tiro > 0.0:
				_andar(luta, e, e.direcao * bote.velocidade_tiro, false)
			_bater(luta, e, bote)
			if e.na_fase > bote.ativo:
				_mudar(e, DESCANSO)
		DESCANSO:
			if e.na_fase > bote.recuperacao:
				_mudar(e, ANDANDO)
		ANDANDO:
			if presa == null:
				return true
			var ate := _plano(presa.posicao - e.posicao)
			if ate.length() <= bote.distancia and absf(presa.posicao.y - e.posicao.y) < 1.2:
				_mudar(e, AVISO)
			else:
				_andar_ate(luta, e, _lugar(luta, e, presa), presa.posicao)
	return true


## O que ela e agora: marcado do time primeiro, depois quem a dona mira.
static func _presa(luta: Luta, e: Efeito) -> Lutador:
	var dona := luta.lutadores[e.dono]
	var perto := luta.inimigos_perto(dona, e.posicao)
	if perto.is_empty():
		return null
	for x in perto:
		if Condicoes.marcado(luta, x, dona):
			return x
	var mirado := luta.inimigo_de(dona)
	return mirado if mirado in perto else perto[0]


## O lobo vai em cima; o urso fica entre ela e o inimigo.
static func _lugar(luta: Luta, e: Efeito, presa: Lutador) -> Vector3:
	if e.golpe.nome != &"urso" or e.posicao.distance_to(presa.posicao) < GUARDA_DO_URSO:
		return presa.posicao
	var dona := luta.lutadores[e.dono]
	return dona.posicao + _plano(presa.posicao - dona.posicao).normalized() * e.golpe.distancia


static func _andar_ate(luta: Luta, e: Efeito, onde: Vector3, olhando: Vector3) -> void:
	var ate := _plano(onde - e.posicao)
	var por_passo := e.golpe.velocidade_tiro / Movimento.PASSOS_POR_SEGUNDO
	if ate.length() <= por_passo:
		_virar(e, olhando)
		return
	_virar(e, onde)
	_andar(luta, e, e.direcao * e.golpe.velocidade_tiro, true)


## Anda no chao. Diante de um vao ou muro, salta se houver onde pousar; senao, espera na beira.
static func _andar(luta: Luta, e: Efeito, velocidade: Vector3, salta: bool) -> void:
	var novo := e.posicao + velocidade / Movimento.PASSOS_POR_SEGUNDO
	if luta.config.mapa == null:
		e.posicao = Efeitos.dentro(luta.gerais, novo)
		return
	var pedido := novo.distance_to(e.posicao)
	novo = Mapa.empurrar(luta, novo, e.raio, 1.0)[0]
	var chao := Mapa.chao(luta, novo, e.posicao.y)
	var livre := chao != Mapa.VAZIO and chao > e.posicao.y - SALTO_ALTO
	if livre and novo.distance_to(e.posicao) > pedido * 0.35:
		e.posicao = Vector3(novo.x, chao, novo.z)
	elif salta:
		_saltar(luta, e, velocidade.normalized())


static func _saltar(luta: Luta, e: Efeito, rumo: Vector3) -> void:
	# Tenta reto e, se nao der, um pouco para cada lado.
	for giro: float in [0.0, 0.4, -0.4, 0.8, -0.8, 1.3, -1.3]:
		var para := rumo.rotated(Vector3.UP, giro)
		var longe := 1.5
		while longe <= SALTO_LONGE:
			var onde := e.posicao + para * longe
			var chao := Mapa.chao(luta, onde, e.posicao.y + SALTO_ALTO, -0.3)
			if chao != Mapa.VAZIO and (absf(chao - e.posicao.y) > Mapa.DEGRAU or longe > 2.0) and not Mapa.bate(luta, Vector3(onde.x, chao + 0.6, onde.z), 0.3):
				e.de = e.posicao
				e.destino = Vector3(onde.x, chao, onde.z)
				_virar(e, e.destino)
				_mudar(e, SALTO)
				return
			longe += 0.75


static func _no_salto(luta: Luta, e: Efeito) -> bool:
	var passos := maxi(12, int(e.de.distance_to(e.destino) * PASSOS_POR_METRO))
	var parte := minf(1.0, float(e.na_fase) / passos)
	e.posicao = e.de.lerp(e.destino, parte) + Vector3.UP * sin(PI * parte) * ARCO
	if parte < 1.0:
		return true
	# O chao pode ter andado durante o salto.
	var chao := Mapa.chao(luta, e.destino, e.destino.y + Mapa.DEGRAU)
	if chao == Mapa.VAZIO:
		e.destino = e.de
		e.de = e.posicao
		_mudar(e, SALTO)
		return true
	e.posicao.y = chao
	_mudar(e, ANDANDO)
	return true


static func _bater(luta: Luta, e: Efeito, p: DadosPoder) -> void:
	if e.acertou:
		return
	var dona := luta.lutadores[e.dono]
	var onde := e.posicao + e.direcao * p.alcance + Vector3.UP * p.altura
	Efeitos.ferir_quebraveis(luta, dona, onde, p.raio, p.dano, e)
	for alvo in luta.inimigos_perto(dona, e.posicao):
		if not alvo.vulneravel(luta.gerais) or not Efeitos.toca(luta.gerais, onde, p.raio, alvo):
			continue
		e.acertou = true
		var dano := p.dano * (NO_MARCADO if Condicoes.marcado(luta, alvo, dona) else 1.0)
		if Combate.atingir(luta, dona, alvo, p, alvo.posicao + Vector3.UP, e.direcao, dano) == Combate.Resultado.APARADO:
			e.vida -= e.golpe.efeito_vida * PARRY_NA_FERA
			_mudar(e, DESCANSO)
			return


## Quebrada antes da hora, o poder comeca a recarregar de novo.
static func _quebrou(luta: Luta, e: Efeito) -> void:
	var dona := luta.lutadores[e.dono]
	var i := dona.dados.poderes.find(e.golpe)
	if i >= 0:
		dona.recargas[i] = e.golpe.recarga


## As feras soltas viram uma so, que cruza o lugar por cima do inimigo.
static func atravessar(luta: Luta, l: Lutador, p: DadosPoder, vez: int) -> void:
	if vez == 0:
		for e: Efeito in luta.efeitos.duplicate():
			if e.tipo == Efeito.Tipo.FERA and e.dono == l.indice:
				luta.efeitos.erase(e)
				luta.avisar(Evento.Tipo.EFEITO_ACABOU, e.dono, e.posicao, e.raio, e.golpe.nome)
	var alvo := Alvo.lugar(luta, l, p.distancia)
	var rumo := _plano(alvo - l.posicao)
	rumo = rumo.normalized() if rumo.length() > 0.1 else l.direcao
	# Vem de tras dela, e depois de um lado e do outro.
	rumo = rumo.rotated(Vector3.UP, [0.0, 2.2, -2.2][vez % 3])
	var e := Efeito.new(Efeito.Tipo.TRAVESSIA, l.indice, p, alvo - rumo * p.distancia / 2.0, p.raio, ceili(p.distancia / p.velocidade_tiro * Movimento.PASSOS_POR_SEGUNDO))
	e.velocidade = rumo * p.velocidade_tiro
	e.direcao = rumo
	e.numero = vez
	Efeitos.criar(luta, e)


static func travessia(luta: Luta, e: Efeito) -> bool:
	e.posicao += e.velocidade / Movimento.PASSOS_POR_SEGUNDO
	var dona := luta.lutadores[e.dono]
	var onde := e.posicao + Vector3.UP * e.golpe.altura
	Efeitos.ferir_quebraveis(luta, dona, onde, e.raio, e.golpe.dano / e.golpe.batidas, e)
	for alvo in luta.inimigos_perto(dona, e.posicao):
		if alvo.indice in e.feridos or not alvo.vulneravel(luta.gerais) or not Efeitos.toca(luta.gerais, onde, e.raio, alvo):
			continue
		e.feridos.append(alvo.indice)
		Combate.atingir(luta, dona, alvo, e.golpe, alvo.posicao + Vector3.UP, e.direcao, e.golpe.dano / e.golpe.batidas, e.numero == 0, e.numero == e.golpe.batidas - 1)
	return true


static func _mudar(e: Efeito, fase: int) -> void:
	e.fase = fase
	e.na_fase = 0


static func _virar(e: Efeito, para: Vector3) -> void:
	var rumo := _plano(para - e.posicao)
	if rumo.length() > 0.05:
		e.direcao = rumo.normalized()


static func _plano(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)
