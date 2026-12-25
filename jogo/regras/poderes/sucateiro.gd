class_name KitSucateiro
extends RefCounted
## Porta que fica no chao, ima que chama tudo de volta, blindagem de sucata, o ferro-velho e a prensa.

enum Sucata { VOANDO, NO_CHAO, VOLTANDO }

## Pecas de cada um no chao ao mesmo tempo.
const MAXIMO := 4
const DURA := 1500
## Chapas em volta dele, e quantos passos a mesma acao inimiga ainda bate na chapa que quebrou.
const CHAPAS := 3
const MESMA_ACAO := 30
## Passos a menos na recarga da porta por peca que volta.
const ADIANTA := 40
const NA_MAO := 1.1
const ALTO := 0.9
## O ima puxa quem esta neste cone, e nunca traz mais perto do que isto.
const CONE := 0.35
const ENCOSTA := 1.4
const PASSOS_ARRASTO := 12
## Golpe a partir deste dano solta uma peca, mesmo sem derrubar.
const FORTE := 100.0
## A sombra da prensa anda com o alvo por tantos passos; depois para.
const SEGUE := 20
const DA_PRENSA := 3


static func jogar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		Efeitos.atirar(luta, l, p, Efeito.Tipo.SUCATA)


## Um passo de uma peca: voando ela fere e cai; no chao espera; chamada, volta por cima de quem estiver no caminho.
static func sucata(luta: Luta, e: Efeito) -> bool:
	match e.fase:
		Sucata.VOANDO:
			return _voar(luta, e)
		Sucata.VOLTANDO:
			return _voltar(luta, e)
	return true


static func _voar(luta: Luta, e: Efeito) -> bool:
	var antes := e.posicao
	e.posicao += e.velocidade / Movimento.PASSOS_POR_SEGUNDO
	if Mapa.para_o_tiro(luta, e.posicao):
		e.posicao = antes
		return _pousar(luta, e)
	var dono := luta.lutadores[e.dono]
	Efeitos.ferir_quebraveis(luta, dono, e.posicao, e.raio, e.golpe.dano, e)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		if not alvo.vulneravel(luta.gerais) or KitCapoeirista.escapa(alvo) or not Efeitos.toca(luta.gerais, e.posicao, e.raio, alvo):
			continue
		var rumo := Alvo.plano(e.velocidade).normalized()
		if Combate.atingir(luta, dono, alvo, e.golpe, e.posicao, rumo, e.golpe.dano) == Combate.Resultado.APARADO:
			Efeitos.devolver(luta, e, alvo, dono)
			return true
		return _pousar(luta, e)
	return e.passos_restantes > 1 or _pousar(luta, e)


## So quem tem ima deixa peca no chao. Sem chao embaixo, ela se perde.
static func _pousar(luta: Luta, e: Efeito) -> bool:
	largar(luta, e.dono, e.posicao)
	return false


static func largar(luta: Luta, dono: int, onde: Vector3) -> void:
	var p := _porta(luta.lutadores[dono])
	if p == null:
		return
	onde = Mapa.dentro(luta, onde)
	if luta.config.mapa and Mapa.chao(luta, onde, onde.y) == Mapa.VAZIO:
		return
	onde.y = Mapa.apoio(luta, luta.lutadores[dono], onde, onde.y).y
	var e := Efeito.new(Efeito.Tipo.SUCATA, dono, p, onde, p.raio, DURA)
	e.fase = Sucata.NO_CHAO
	Efeitos.criar(luta, e)
	var minhas := no_chao(luta, dono)
	if minhas.size() > MAXIMO:
		_sumir(luta, minhas[0])


static func no_chao(luta: Luta, dono: int) -> Array[Efeito]:
	return luta.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.SUCATA and e.dono == dono and e.fase == Sucata.NO_CHAO)


static func _porta(l: Lutador) -> DadosPoder:
	for p in l.dados.poderes:
		if p.nome == &"porta":
			return p
	return null


static func _sumir(luta: Luta, e: Efeito) -> void:
	luta.efeitos.erase(e)
	luta.avisar(Evento.Tipo.EFEITO_ACABOU, e.dono, e.posicao, e.raio, e.golpe.nome)


static func puxar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	for e in no_chao(luta, l.indice):
		e.fase = Sucata.VOLTANDO
		e.golpe = p.filho
		e.idade = 0
		e.passos_restantes = 180
		e.posicao.y += ALTO
		e.feridos.clear()
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, e.posicao, e.raio, p.filho.nome)
	for alvo in chamar(luta, l, p.distancia, p.efeito_raio):
		Combate.dano_continuo(luta, l, alvo, p.dano, p.nome)


## Puxa quem esta na frente dele, ate `alcance`, por no maximo `metros`. Diz quem veio.
static func chamar(luta: Luta, l: Lutador, alcance: float, metros: float) -> Array[Lutador]:
	var vieram: Array[Lutador] = []
	for alvo in luta.inimigos_de(l):
		var ate := Alvo.plano(l.posicao - alvo.posicao)
		if ate.length() > alcance or ate.length() <= ENCOSTA or not alvo.vulneravel(luta.gerais) or -ate.normalized().dot(l.direcao) < CONE:
			continue
		if alvo.estado == Lutador.Estado.DEFENDENDO or alvo.aparando():
			continue
		alvo.arrasto = PASSOS_ARRASTO
		alvo.derrubado_por = l.indice
		alvo.arrasto_por_passo = ate.normalized() * minf(metros, ate.length() - ENCOSTA) / PASSOS_ARRASTO
		vieram.append(alvo)
	return vieram


## Metros que o ima leva alguem neste passo. Dash e defesa soltam.
static func arrastar(l: Lutador) -> Vector3:
	if l.arrasto <= 0:
		return Vector3.ZERO
	if l.aparando() or l.estado in [Lutador.Estado.DASH, Lutador.Estado.DEFENDENDO, Lutador.Estado.DERROTADO, Lutador.Estado.AGARRADO, Lutador.Estado.EM_ESPECIAL]:
		l.arrasto = 0
		return Vector3.ZERO
	l.arrasto -= 1
	return l.arrasto_por_passo


static func _voltar(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	var ate := dono.posicao + Vector3.UP * ALTO - e.posicao
	if ate.length() < NA_MAO:
		dono.recargas[0] = maxi(0, dono.recargas[0] - ADIANTA)
		return false
	var antes := e.posicao
	e.velocidade = ate.normalized() * e.golpe.velocidade_tiro
	e.posicao += e.velocidade / Movimento.PASSOS_POR_SEGUNDO
	if Mapa.para_o_tiro(luta, e.posicao):
		e.posicao = antes
		return _pousar(luta, e)
	Efeitos.ferir_quebraveis(luta, dono, e.posicao, e.raio, e.golpe.dano, e)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		if alvo.indice in e.feridos or not alvo.vulneravel(luta.gerais) or KitCapoeirista.escapa(alvo) or not Efeitos.toca(luta.gerais, e.posicao, e.raio, alvo):
			continue
		e.feridos.append(alvo.indice)
		if Combate.atingir(luta, dono, alvo, e.golpe, e.posicao, Alvo.plano(e.velocidade).normalized(), e.golpe.dano) == Combate.Resultado.APARADO:
			return _pousar(luta, e)
	return true


static func blindar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	var pecas := no_chao(luta, l.indice)
	pecas.sort_custom(func(a: Efeito, b: Efeito) -> bool: return a.posicao.distance_squared_to(l.posicao) < b.posicao.distance_squared_to(l.posicao))
	for e in pecas.slice(0, CHAPAS):
		_sumir(luta, e)
	l.chapas = clampi(pecas.size(), 1, CHAPAS)
	l.chapas_passos = p.efeito_passos
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, l.chapas, &"chapas")


static func contar(l: Lutador) -> void:
	if l.chapas <= 0:
		return
	l.chapas_passos -= 1
	if l.chapas_passos <= 0:
		l.chapas = 0


## Uma chapa leva o golpe no lugar dele. O resto da mesma acao bate na mesma chapa.
static func segurou(luta: Luta, de: Lutador, em: Lutador, golpe: DadosGolpe, ponto: Vector3) -> bool:
	if de.estado == Lutador.Estado.EM_ESPECIAL or golpe == de.dados.especial:
		return false
	var vez := hash([de.indice, de.acao, golpe.nome])
	if em.chapa_vez == vez and luta.passo - em.chapa_passo <= MESMA_ACAO:
		return true
	if em.chapas <= 0:
		return false
	em.chapas -= 1
	em.chapa_vez = vez
	em.chapa_passo = luta.passo
	luta.avisar(Evento.Tipo.AGUENTOU, em.indice, ponto, em.chapas, &"chapa", de.indice)
	return true


## Pancada forte faz cair uma peca atras dele.
static func ferro_velho(luta: Luta, em: Lutador, golpe: DadosGolpe, dano: float, rumo: Vector3) -> void:
	if em.dados.passiva != &"ferro_velho" or (not golpe.arremessa() and dano < FORTE) or no_chao(luta, em.indice).size() >= MAXIMO:
		return
	largar(luta, em.indice, em.posicao + rumo * 0.8)


static func chamar_prensa(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var onde := _debaixo(luta, luta.inimigo_de(l))
	Efeitos.criar(luta, Efeito.new(Efeito.Tipo.PRENSA, l.indice, p, onde, p.raio, p.estopim))


## A sombra segue o alvo por um instante, para, e o carro cai nela.
static func prensa(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	if e.idade <= SEGUE:
		e.posicao = _debaixo(luta, luta.inimigo_de(dono))
	if e.passos_restantes > 0:
		return true
	Efeitos.ferir_quebraveis(luta, dono, e.posicao, e.raio, e.golpe.dano, e)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		var fora := Alvo.plano(alvo.posicao - e.posicao)
		if not alvo.vulneravel(luta.gerais) or fora.length() > e.raio + luta.gerais.raio_corpo or absf(alvo.posicao.y - e.posicao.y) > e.golpe.altura:
			continue
		var rumo := fora.normalized() if fora.length() > 0.05 else dono.direcao
		Combate.atingir(luta, dono, alvo, e.golpe, alvo.posicao + Vector3.UP, rumo, e.golpe.dano)
	for i in DA_PRENSA:
		largar(luta, e.dono, e.posicao + Vector3.FORWARD.rotated(Vector3.UP, TAU * i / DA_PRENSA) * (e.raio + 0.4))
	return false


## Chao firme embaixo dele; em cima de um vao, o ultimo lugar em que pisou.
static func _debaixo(luta: Luta, x: Lutador) -> Vector3:
	if luta.config.mapa == null:
		return Vector3(x.posicao.x, 0, x.posicao.z)
	return Mapa.apoio(luta, x, x.posicao, x.posicao.y)
