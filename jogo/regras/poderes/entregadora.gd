class_name KitEntregadora
extends RefCounted
## Rastro, encomenda, atalho, o embalo de quem nao para de correr e a entrega expressa.

enum Pacote { VOANDO, GRUDADO, NO_CHAO }

## Passos correndo ate o embalo encher, quanto da corrida ja conta, e quantos passos ele perde por passo parada.
const EMBALO := 110
const CORRENDO := 0.6
const ESFRIA := 4
## Com o embalo cheio: quanto a mais corre, quanto a mais bate e que parte do preparo ela pula.
const MAIS_RAPIDA := 0.16
const MAIS_FORTE := 0.35
const PULA := 0.35
## Um golpe comum nunca avisa menos do que isto. Poder tem o aviso minimo dele.
const AVISO_COMUM := 4
## Metros entre um pedaco do rastro e outro, e altura dos pes em que ele ainda risca e ainda queima.
const ENTRE_RISCOS := 0.9
const RENTE := 0.7
## Depois de marcar o atalho, passos ate poder voltar.
const ENTRE := 20
const NUNCA := 100000
const NO_CORPO := 1.15
## Entrega expressa: metros que passa de cada um, passos da corrida e em qual deles corta.
const PASSA := 1.9
const CORRE := 7
const CORTA := 3
const FERIDA := [Lutador.Estado.ATORDOADO, Lutador.Estado.ARREMESSADO, Lutador.Estado.LEVANTANDO, Lutador.Estado.EXPOSTO,
	Lutador.Estado.AGARRADO, Lutador.Estado.DERROTADO]


## Embalo e rastro, uma vez por passo, depois que todos andaram.
static func avancar(luta: Luta) -> void:
	for l in luta.lutadores:
		if l.dados.passiva == &"embalo":
			_embalar(luta.gerais, l)
		if l.trilha > 0:
			l.trilha -= 1
			_deixar_rastro(luta, l)


static func _embalar(g: DadosGerais, l: Lutador) -> void:
	if l.estado in FERIDA:
		l.embalo = 0
	elif l.estado in [Lutador.Estado.LIVRE, Lutador.Estado.DASH]:
		var corre := Vector2(l.velocidade.x, l.velocidade.z).length() >= l.corrida(g) * CORRENDO
		l.embalo = mini(EMBALO, l.embalo + 1) if corre else maxi(0, l.embalo - ESFRIA)
	elif l.estado in [Lutador.Estado.DEFENDENDO, Lutador.Estado.APARANDO]:
		l.embalo = maxi(0, l.embalo - ESFRIA)


static func ritmo(l: Lutador) -> float:
	return 1.0 + MAIS_RAPIDA * l.embalo / EMBALO


## Quantos passos do preparo o embalo pula.
static func adianta(golpe: DadosGolpe, embalo: int) -> int:
	var minimo := DadosPoder.AVISO_MINIMO if golpe is DadosPoder else AVISO_COMUM
	return clampi(floori(golpe.preparo * PULA * embalo / EMBALO), 0, maxi(0, golpe.preparo - minimo))


## Quanto vale o golpe que acabou de pegar. Gasta o embalo; o que ela deixou para tras nao conta.
static func gastar(l: Lutador, golpe: DadosGolpe) -> float:
	if l.embalo <= 0 or golpe != l.golpe_atual or golpe == l.dados.especial:
		return 1.0
	var vale := 1.0 + MAIS_FORTE * l.embalo / EMBALO
	l.embalo = 0
	return vale


static func acender(l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		l.trilha = p.estopim


static func _deixar_rastro(luta: Luta, l: Lutador) -> void:
	if l.altura() > RENTE or l.estado in FERIDA:
		return
	var ultimo := _ultimo_risco(luta, l.indice)
	if ultimo == null or _plano(ultimo.posicao, l.posicao) >= ENTRE_RISCOS:
		riscar(luta, l, _do_rastro(l), l.posicao)


## Um pedaco de rastro no chao. Nasce sem evento: sao muitos.
static func riscar(luta: Luta, l: Lutador, p: DadosPoder, onde: Vector3) -> void:
	if luta.config.mapa and Mapa.chao(luta, onde, onde.y) == Mapa.VAZIO:
		return
	luta.efeitos.append(Efeito.new(Efeito.Tipo.TRILHA, l.indice, p, Mapa.apoio(luta, l, onde, onde.y), p.raio, p.efeito_passos))


## Quem pisa pega fogo. Ficar em cima so faz durar mais.
static func trilha(luta: Luta, e: Efeito) -> bool:
	for alvo in luta.inimigos_perto(luta.lutadores[e.dono], e.posicao):
		var alto := alvo.posicao.y - e.posicao.y
		if absf(alto) > RENTE or not alvo.vulneravel(luta.gerais) or _plano(alvo.posicao, e.posicao) > e.raio + luta.gerais.raio_corpo / 2.0:
			continue
		if alvo.queima_vezes <= 0:
			alvo.queima_falta = 1
		alvo.queima_vezes = maxi(alvo.queima_vezes, e.golpe.queima_vezes)
		alvo.queima_dano = e.golpe.queima_dano
		alvo.queima_intervalo = e.golpe.queima_intervalo
		alvo.queima_de = e.dono
	return true


static func entregar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	_soltar(Efeitos.atirar(luta, l, p, Efeito.Tipo.PACOTE))


## Voa reto, gruda em quem acertar e explode no fim do estopim. Defendido, cai; aparado, volta para gruda em quem jogou.
static func pacote(luta: Luta, e: Efeito) -> bool:
	match e.fase:
		Pacote.VOANDO:
			_voar(luta, e)
			return true
		Pacote.GRUDADO:
			var alvo := luta.lutadores[e.numero]
			if alvo.estado == Lutador.Estado.DERROTADO:
				_largar(luta, e)
			else:
				e.posicao = alvo.posicao + Vector3.UP * NO_CORPO
	if e.passos_restantes > 0:
		return true
	_explodir(luta, e)
	return false


static func _voar(luta: Luta, e: Efeito) -> void:
	e.posicao += e.velocidade / Movimento.PASSOS_POR_SEGUNDO
	if e.posicao.distance_to(e.de) >= e.golpe.distancia or Mapa.para_o_tiro(luta, e.posicao):
		e.posicao -= e.velocidade / Movimento.PASSOS_POR_SEGUNDO
		_largar(luta, e)
		return
	var dono := luta.lutadores[e.dono]
	for t in luta.efeitos:
		if t.quebravel() and luta.ameaca(t, dono) and t.posicao.distance_to(e.posicao - Vector3.UP * 0.7) < t.raio + e.raio:
			_largar(luta, e)
			return
	for alvo in luta.inimigos_perto(dono, e.posicao):
		if not alvo.vulneravel(luta.gerais) or not Efeitos.toca(luta.gerais, e.posicao, e.raio, alvo):
			continue
		var rumo := Vector3(e.velocidade.x, 0, e.velocidade.z).normalized()
		match Combate.atingir(luta, dono, alvo, e.golpe, e.posicao, rumo, e.golpe.dano):
			Combate.Resultado.ACERTOU:
				if dono.golpe_atual == e.golpe:
					dono.conectou = true
				grudar(luta, e, alvo.indice)
			Combate.Resultado.DEFENDIDO:
				_largar(luta, e)
			Combate.Resultado.APARADO:
				Efeitos.devolver(luta, e, alvo, dono)
				_soltar(e)
		return


static func _soltar(e: Efeito) -> void:
	e.passos_restantes = NUNCA
	e.de = e.posicao


static func grudar(luta: Luta, e: Efeito, em: int) -> void:
	e.fase = Pacote.GRUDADO
	e.numero = em
	_armar(luta, e, &"grudou")


static func _largar(luta: Luta, e: Efeito) -> void:
	var nova := e.fase == Pacote.VOANDO
	e.fase = Pacote.NO_CHAO
	e.posicao = Mapa.apoio(luta, luta.lutadores[e.dono], e.posicao, e.posicao.y)
	if nova:
		_armar(luta, e, &"caiu")


static func _armar(luta: Luta, e: Efeito, como: StringName) -> void:
	e.velocidade = Vector3.ZERO
	e.passos_restantes = e.golpe.estopim
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, e.raio, como)


static func _explodir(luta: Luta, e: Efeito) -> void:
	var dono := luta.lutadores[e.dono]
	var p := e.golpe.filho
	Efeitos.ferir_quebraveis(luta, dono, e.posicao, p.raio, p.dano)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		if not alvo.vulneravel(luta.gerais) or not Efeitos.toca(luta.gerais, e.posicao, p.raio, alvo):
			continue
		var fora := Vector3(alvo.posicao.x - e.posicao.x, 0, alvo.posicao.z - e.posicao.z)
		var rumo := fora.normalized() if fora.length() > 0.05 else -alvo.direcao
		Combate.atingir(luta, dono, alvo, p, e.posicao + Vector3.UP * 0.5, rumo, p.dano)


## Com a marca no chao, o mesmo botao e a volta.
static func escolher(luta: Luta, l: Lutador, p: DadosPoder) -> DadosPoder:
	return p.filho if p.nome == &"atalho" and marca_de(luta, l.indice) else p


static func marca_de(luta: Luta, dono: int) -> Efeito:
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.ATALHO and e.dono == dono:
			return e
	return null


static func marcar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	Efeitos.criar(luta, Efeito.new(Efeito.Tipo.ATALHO, l.indice, p, Mapa.apoio(luta, l, l.posicao, l.posicao.y), p.raio, p.efeito_passos))


## A marca anda com o chao dela. Esquecida, gasta o poder do mesmo jeito.
static func marca(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	var i := dono.dados.poderes.find(e.golpe)
	var voltando := dono.golpe_atual == e.golpe.filho
	if luta.config.mapa and luta.config.mapa.tem_moveis:
		var embaixo := Mapa.bloco_do_chao(luta, e.posicao, e.posicao.y)
		if embaixo and embaixo.mexe():
			e.posicao = Mapa.levar(embaixo, luta.passo, e.posicao)
	if voltando:
		e.passos_restantes = maxi(1, e.passos_restantes)
	elif dono.recargas[i] > ENTRE:
		# Levou um golpe antes de voltar: perdeu a vez.
		return false
	elif e.passos_restantes <= 0:
		dono.recargas[i] = e.golpe.recarga
	return true


## Num piscar ela esta na marca, e quem estava no caminho foi cortado.
static func voltar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	var m := marca_de(luta, l.indice)
	if m == null:
		return
	var de := l.posicao
	var ate := m.posicao
	luta.efeitos.erase(m)
	luta.avisar(Evento.Tipo.EFEITO_ACABOU, l.indice, ate, m.raio, m.golpe.nome)
	l.destino = ate
	l.posicao = ate
	l.velocidade = Vector3.ZERO
	l.chao = Mapa.chao(luta, ate, ate.y + 0.05) if luta.config.mapa else 0.0
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, de, de.distance_to(ate), p.nome)
	if l.trilha > 0:
		_riscar_linha(luta, l, de, ate)
	Efeitos.ferir_na_linha(luta, l, de, ate, p.raio, p.dano)
	for alvo in luta.inimigos_de(l):
		if not alvo.vulneravel(luta.gerais) or not Efeitos.na_linha(luta, de, ate, p, alvo):
			continue
		var rumo := Vector3(ate.x - de.x, 0, ate.z - de.z).normalized()
		match Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, rumo, p.dano):
			Combate.Resultado.ACERTOU:
				l.conectou = true
			Combate.Resultado.APARADO:
				Combate.expor(luta, l)
				break
	Movimento.olhar_para(l, luta.inimigo_de(l).posicao)


static func _riscar_linha(luta: Luta, l: Lutador, de: Vector3, ate: Vector3) -> void:
	var pedacos := floori(_plano(de, ate) / ENTRE_RISCOS)
	for i in pedacos:
		riscar(luta, l, _do_rastro(l), de.lerp(ate, float(i + 1) / pedacos))


## Vai de um em um por quem estava perto no fim do aviso, cortando ao passar. Cada um leva o dano inteiro, em partes.
static func expressa(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var n := l.passos_no_estado - p.preparo - 1
	if n == 0:
		l.feridos.clear()
		for alvo in luta.inimigos_de(l):
			if alvo.vulneravel(luta.gerais) and l.posicao.distance_to(alvo.posicao) <= p.distancia:
				l.feridos.append(alvo.indice)
	if n < 0 or n >= p.batidas * p.intervalo or l.feridos.is_empty():
		return
	var vez := n / p.intervalo
	var quantos := l.feridos.size()
	var alvo := luta.lutadores[l.feridos[vez % quantos]]
	var k := n % p.intervalo
	if k == 0:
		var rumo := Vector3(alvo.posicao.x - l.posicao.x, 0, alvo.posicao.z - l.posicao.z)
		l.direcao = rumo.normalized() if rumo.length() > 0.05 else l.direcao
		# Aqui o recuo guarda de onde ela saiu.
		l.recuo = l.posicao
		l.destino = _do_outro_lado(luta, l, alvo)
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, l.posicao.distance_to(l.destino), p.nome)
	if k < CORRE:
		l.posicao = l.recuo.lerp(l.destino, float(k + 1) / CORRE)
		l.velocidade = Vector3.ZERO
	if k != CORTA or alvo.estado == Lutador.Estado.DERROTADO or (vez < quantos and not alvo.vulneravel(luta.gerais)):
		return
	var passadas := p.batidas / quantos + (1 if vez % quantos < p.batidas % quantos else 0)
	Efeitos.ferir_quebraveis(luta, l, l.posicao + Vector3.UP, p.raio, p.dano / passadas)
	Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, l.direcao, p.dano / passadas, vez < quantos, vez + quantos >= p.batidas)


## Logo depois do alvo, ou o mais longe que couber antes de uma parede: ela nunca para dentro de um bloco.
static func _do_outro_lado(luta: Luta, l: Lutador, alvo: Lutador) -> Vector3:
	if luta.config.mapa == null:
		return Mapa.apoio(luta, l, alvo.posicao + l.direcao * PASSA, alvo.posicao.y)
	for parte: float in [1.0, 0.75, 0.5, 0.25]:
		var ate := Mapa.apoio(luta, l, alvo.posicao + l.direcao * PASSA * parte, alvo.posicao.y)
		if _plano(ate, alvo.posicao) <= PASSA + 0.1 and Mapa.empurrar(luta, ate, luta.gerais.raio_corpo * 0.9, luta.gerais.altura_corpo)[1] == Vector3.ZERO:
			return ate
	return Mapa.apoio(luta, l, alvo.posicao, alvo.posicao.y)


static func _do_rastro(l: Lutador) -> DadosPoder:
	for p in l.dados.poderes:
		if p.nome == &"rastro":
			return p
	return null


static func _ultimo_risco(luta: Luta, dono: int) -> Efeito:
	for i in range(luta.efeitos.size() - 1, -1, -1):
		if luta.efeitos[i].tipo == Efeito.Tipo.TRILHA and luta.efeitos[i].dono == dono:
			return luta.efeitos[i]
	return null


static func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
