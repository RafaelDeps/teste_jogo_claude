class_name KitCapoeirista
extends RefCounted
## Rasteira, au, meia-lua, a ginga que faz cada golpe diferente doer mais, e a roda.

## Defesa segurada ha tantos passos quebra na meia-lua.
const SEGURADA := 32
## Quanto cada golpe diferente soma ao proximo, ate quantos, e por quantos passos ele guarda o embalo.
const POR_GINGA := 0.16
const TETO := 4
const DURA := 200
## Metros antes da marca em que ele para para chutar.
const ANTES := 1.0


## No fim do preparo escolhe o lado: o pedido, ou o do inimigo. No fim do giro, chuta.
static func au(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if l.passos_no_estado == p.preparo:
		if l.pedido.length() > 0.1:
			l.direcao = Vector3(l.pedido.x, 0, l.pedido.y).normalized()
		else:
			Movimento.olhar_para(l, Alvo.ponto(luta, l))
	elif l.passos_no_estado == p.preparo + p.ativo + 1:
		Combate.golpear(luta, l, p.filho)
		luta.avisar(Evento.Tipo.PODER_SAIU, l.indice, l.posicao, p.filho.dano, p.filho.nome)


## De cabeca para baixo, no meio do au: tiro nenhum encosta.
static func escapa(l: Lutador) -> bool:
	return l.estado == Lutador.Estado.ATACANDO and l.golpe_atual.nome == &"au" and l.passos_no_estado > 1 and l.passos_no_estado <= l.golpe_atual.preparo + l.golpe_atual.ativo


## A rasteira varre o chao: quem esta no ar nem sente.
static func por_baixo(golpe: DadosGolpe, alvo: Lutador) -> bool:
	return golpe.nome == &"rasteira" and alvo.no_ar()


## A meia-lua cai por cima da guarda de quem esta ha muito tempo atras dela.
static func quebra(luta: Luta, em: Lutador, golpe: DadosGolpe, ponto: Vector3) -> bool:
	if golpe.nome != &"meia_lua" or em.passos_no_estado < SEGURADA:
		return false
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, em.indice, ponto, golpe.dano, &"quebrou")
	return true


## Quanto vale o golpe que acabou de pegar. O especial fica de fora, para ser igual ao roubado.
static func gingar(luta: Luta, l: Lutador, golpe: DadosGolpe) -> float:
	if l.dados.passiva != &"ginga" or golpe == l.dados.especial:
		return 1.0
	if l.acao != l.ginga_acao:
		var nome := _tipo(l.dados, golpe)
		l.ginga_vale = 0 if nome == l.ginga_golpe else l.ginga
		l.ginga = mini(TETO, l.ginga_vale + 1)
		l.ginga_golpe = nome
		l.ginga_acao = l.acao
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, l.ginga, &"ginga")
	l.ginga_passos = DURA
	return 1.0 + POR_GINGA * l.ginga_vale


## Os golpes comuns do mesmo botao contam como um golpe so.
static func _tipo(d: DadosLutador, golpe: DadosGolpe) -> StringName:
	if golpe in d.leves or golpe == d.leve_ritmo:
		return &"leve"
	if golpe in [d.pesado, d.pesado_abre, d.pesado_meio]:
		return &"pesado"
	return &"aereo" if golpe in [d.aereo, d.aereo_2, d.aereo_3] else golpe.nome


static func contar(l: Lutador) -> void:
	if l.ginga_passos > 0:
		l.ginga_passos -= 1
		if l.ginga_passos == 0:
			parar(l)


static func parar(l: Lutador) -> void:
	l.ginga = 0
	l.ginga_vale = 0
	l.ginga_passos = 0
	l.ginga_golpe = &""


## Primeira batida fecha a roda. Cada batida marca o chao onde o inimigo esta; o chute vem no fim da marca.
static func roda(luta: Luta, l: Lutador, p: DadosPoder, vez: int) -> void:
	if vez == 0:
		_fechar(luta, l, p)
	var alvo := _quem(luta, l)
	if alvo == null:
		return
	var e := Efeito.new(Efeito.Tipo.CHUTE, l.indice, p, Mapa.apoio(luta, alvo, alvo.posicao, alvo.posicao.y), p.raio, p.estopim)
	e.numero = vez
	Efeitos.criar(luta, e)


static func _fechar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var meio := l.posicao
	var ate := Alvo.plano(luta.inimigo_de(l).posicao - l.posicao)
	if ate.length() <= p.distancia:
		meio += ate / 2.0
	var e := Efeito.new(Efeito.Tipo.RODA, l.indice, p, meio, p.efeito_raio, (p.batidas - 1) * p.intervalo + p.estopim + 1)
	for x in luta.lutadores:
		if x.estado != Lutador.Estado.DERROTADO and Alvo.plano(x.posicao - meio).length() < e.raio:
			e.feridos.append(x.indice)
	Efeitos.criar(luta, e)


## Em quem vai o proximo chute: o alvo, se estiver na roda; senao o preso mais perto.
static func _quem(luta: Luta, l: Lutador) -> Lutador:
	var minha := _dele(luta, l.indice)
	if minha == null:
		return null
	var alvo := luta.inimigo_de(l)
	if alvo.indice in minha.feridos and alvo.estado != Lutador.Estado.DERROTADO:
		return alvo
	for x in luta.inimigos_de(l):
		if x.indice in minha.feridos:
			return x
	return null


static func _dele(luta: Luta, dono: int) -> Efeito:
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.RODA and e.dono == dono:
			return e
	return null


## Um passo da marca: ele chega um instante antes, e o chute pega quem ainda estiver ali.
static func chute(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	if dono.golpe_atual != e.golpe:
		return false
	var ate := Alvo.plano(e.posicao - dono.posicao)
	if e.passos_restantes == Movimento.PASSOS_RECUO + 1:
		Movimento.olhar_para(dono, e.posicao)
		dono.recuo = ate - ate.limit_length(ANTES)
		dono.passos_recuo = Movimento.PASSOS_RECUO
	if e.passos_restantes > 0:
		return true
	Efeitos.ferir_quebraveis(luta, dono, e.posicao, e.raio, e.golpe.dano / e.golpe.batidas, e)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		if not alvo.vulneravel(luta.gerais) or not Efeitos.toca(luta.gerais, e.posicao + Vector3.UP * e.golpe.altura, e.raio, alvo):
			continue
		Combate.atingir(luta, dono, alvo, e.golpe, alvo.posicao + Vector3.UP, dono.direcao, e.golpe.dano / e.golpe.batidas, true, e.numero == e.golpe.batidas - 1)
	return false


## Quem estava dentro quando a roda fechou nao passa da borda. Sem chao na borda, ela o solta.
static func prender(luta: Luta) -> void:
	for e in luta.efeitos:
		if e.tipo != Efeito.Tipo.RODA:
			continue
		for i in e.feridos.duplicate():
			var l := luta.lutadores[i]
			var fora := Alvo.plano(l.posicao - e.posicao)
			var limite := e.raio - luta.gerais.raio_corpo
			if fora.length() <= limite:
				continue
			var borda := fora.normalized()
			var ponto := Vector3(e.posicao.x, l.posicao.y, e.posicao.z) + borda * limite
			if luta.config.mapa and Mapa.chao(luta, ponto, ponto.y + Mapa.DEGRAU) == Mapa.VAZIO:
				e.feridos.remove_at(e.feridos.find(i))
				continue
			l.posicao = ponto
			var saindo := l.velocidade.dot(borda)
			if saindo > 0.0:
				l.velocidade -= borda * saindo
