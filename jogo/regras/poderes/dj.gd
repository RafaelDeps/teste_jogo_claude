class_name KitDj
extends RefCounted
## Grave, scratch, caixa de som e o drop. Tudo dele gira em torno da batida.

## Passos entre uma batida e outra, e quantos para cada lado ainda contam como no tempo.
const BATIDA := 45
const FOLGA := 6
const NO_RITMO := 1.25
## Quantos passos o scratch volta.
const VOLTA := 120
## Largura da borda do anel que machuca.
const BORDA := 0.5
## A caixa bate a cada tantas batidas, e nunca logo que cai.
const DA_CAIXA := 2
const CAIXA_ESPERA := 30


static func no_tempo(passo: int) -> bool:
	var fase := passo % BATIDA
	return fase <= FOLGA or fase >= BATIDA - FOLGA


## Quanto vale o dano dele agora. O especial ja e a propria batida: nao ganha nada, e quem o rouba o tem igual.
static func ritmo(luta: Luta, l: Lutador, golpe: DadosGolpe) -> float:
	return NO_RITMO if l.dados.passiva == &"no_ritmo" and golpe != l.dados.especial and no_tempo(luta.passo) else 1.0


## Lugares por onde cada um passou, so se alguem puder voltar neles.
static func gravar(luta: Luta) -> void:
	if luta.rastro.is_empty():
		if not luta.lutadores.any(func(l: Lutador) -> bool: return l.dados.poderes.any(func(p: DadosPoder) -> bool: return p.nome == &"scratch")):
			return
		for l in luta.lutadores:
			luta.rastro.append(PackedVector3Array())
	for l in luta.lutadores:
		var linha := luta.rastro[l.indice]
		linha.append(l.posicao if l.chao != Mapa.VAZIO else l.seguro)
		if linha.size() > VOLTA:
			linha.remove_at(0)
		luta.rastro[l.indice] = linha


static func grave(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		soltar_anel(luta, l.indice, p, l.posicao)


static func soltar_anel(luta: Luta, dono: int, p: DadosPoder, onde: Vector3) -> Efeito:
	var chao := Mapa.apoio(luta, luta.lutadores[dono], onde, onde.y)
	var e := Efeito.new(Efeito.Tipo.ANEL, dono, p, chao, p.raio, ceili((p.distancia - p.raio) / p.velocidade_tiro * Movimento.PASSOS_POR_SEGUNDO))
	Efeitos.criar(luta, e)
	return e


## Cresce rente ao chao. Pega uma vez quem a borda encontra com os pes baixos.
static func anel(luta: Luta, e: Efeito) -> bool:
	e.raio += e.golpe.velocidade_tiro / Movimento.PASSOS_POR_SEGUNDO
	var dono := luta.lutadores[e.dono]
	for t in luta.efeitos:
		if t.quebravel() and luta.ameaca(t, dono) and absf(_longe(t.posicao, e.posicao) - e.raio) < BORDA + t.raio and absf(t.posicao.y - e.posicao.y) < 1.2:
			Efeitos.ferir_quebraveis(luta, dono, t.posicao, 0.1, e.golpe.dano / e.golpe.batidas, e)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		var alto := alvo.posicao.y - e.posicao.y
		if alvo.indice in e.feridos or not alvo.vulneravel(luta.gerais) or alto > e.golpe.altura or alto < -1.2:
			continue
		if absf(_longe(alvo.posicao, e.posicao) - e.raio) > BORDA + luta.gerais.raio_corpo:
			continue
		e.feridos.append(alvo.indice)
		var fora := Vector3(alvo.posicao.x - e.posicao.x, 0, alvo.posicao.z - e.posicao.z)
		var rumo := fora.normalized() if fora.length() > 0.05 else dono.direcao
		var r := Combate.atingir(luta, dono, alvo, e.golpe, alvo.posicao + Vector3.UP * 0.5, rumo, e.golpe.dano / e.golpe.batidas,
				e.numero == 0, e.numero >= e.golpe.batidas - 1)
		if r == Combate.Resultado.ACERTOU and dono.golpe_atual == e.golpe:
			dono.conectou = true
	return true


static func scratch(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p) or l.indice >= luta.rastro.size():
		return
	var alvo := luta.inimigo_de(l)
	if alvo.estado == Lutador.Estado.DERROTADO or l.posicao.distance_to(alvo.posicao) > p.distancia:
		return
	var e := Efeito.new(Efeito.Tipo.ECO, l.indice, p, luta.rastro[alvo.indice][0], p.raio, p.estopim)
	e.numero = alvo.indice
	e.direcao = alvo.direcao
	Efeitos.criar(luta, e)


## No fim do aviso, quem nao saiu nem se defendeu volta para a imagem dele.
static func eco(luta: Luta, e: Efeito) -> bool:
	if e.passos_restantes > 0:
		return true
	var dono := luta.lutadores[e.dono]
	var alvo := luta.lutadores[e.numero]
	if not alvo.vulneravel(luta.gerais):
		return false
	var volta := e.posicao - alvo.posicao
	var rumo := Vector3(volta.x, 0, volta.z).normalized()
	if Combate.atingir(luta, dono, alvo, e.golpe, alvo.posicao + Vector3.UP, rumo, e.golpe.dano) == Combate.Resultado.ACERTOU:
		alvo.recuo = Vector3(volta.x, 0, volta.z).limit_length(e.golpe.efeito_raio)
		alvo.passos_recuo = Movimento.PASSOS_RECUO
		if volta.y > 0.5:
			alvo.velocidade.y = sqrt(2.0 * luta.gerais.gravidade * (volta.y + 0.4))
	return false


static func plantar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	var e := Efeito.new(Efeito.Tipo.CAIXA, l.indice, p, Mapa.apoio(luta, l, l.posicao + l.direcao * p.alcance, l.posicao.y), p.efeito_raio, p.efeito_passos)
	e.vida = p.efeito_vida
	e.direcao = l.direcao
	Efeitos.criar(luta, e)


static func caixa(luta: Luta, e: Efeito) -> bool:
	if e.vida <= 0.0:
		return false
	if e.idade >= CAIXA_ESPERA and luta.passo % (BATIDA * DA_CAIXA) == 0:
		soltar_anel(luta, e.dono, e.golpe.filho, e.posicao)
	return true


static func dele(luta: Luta, dono: int) -> Efeito:
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.CAIXA and e.dono == dono:
			return e
	return null


## Antes do estouro tudo fica mudo e devagar para quem esta perto.
static func silencio(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	for alvo in luta.inimigos_de(l):
		if _longe(alvo.posicao, l.posicao) <= p.distancia:
			Condicoes.frear(alvo, p.lento_passos, p.lento_fator)


static func estourar(luta: Luta, l: Lutador, p: DadosPoder, vez: int) -> void:
	soltar_anel(luta, l.indice, p, l.posicao).numero = vez


static func _longe(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
