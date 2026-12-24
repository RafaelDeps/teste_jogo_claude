class_name KitRonin
extends RefCounted
## Saque, postura, crescente, o fio aceso pelo parry e os mil cortes.

## Quanto vale o proximo acerto com a lamina acesa, e por quantos passos ela fica assim.
const FIO := 1.45
const FIO_PASSOS := 300
## Metros que ele passa do alvo.
const PASSA := 1.6
## Perto assim da mao, a onda acabou de voltar.
const NA_MAO := 0.9
enum Onda { INDO, VOLTANDO }


## No fim do preparo escolhe onde vai parar; dali em diante corta quem estiver no caminho.
static func saque(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if l.passos_no_estado == p.preparo:
		_correr(luta, l, p, _ate_onde(luta, l, p))
		return
	if not l.golpe_ativo():
		return
	var ponto := l.posicao + Vector3.UP * p.altura
	Efeitos.ferir_quebraveis(luta, l, ponto, p.raio, p.dano)
	for alvo in luta.inimigos_de(l):
		if alvo.indice in l.feridos or not alvo.vulneravel(luta.gerais) or not Efeitos.toca(luta.gerais, ponto, p.raio, alvo):
			continue
		l.feridos.append(alvo.indice)
		match Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, l.direcao, p.dano, l.feridos.size() == 1):
			Combate.Resultado.ACERTOU:
				l.conectou = true
			Combate.Resultado.APARADO:
				l.passos_recuo = 0
				Combate.expor(luta, l)
				return


## Quem bate nele no meio da espera leva o corte de volta. Devolve verdadeiro se o golpe morreu ali.
static func segurou(luta: Luta, de: Lutador, em: Lutador, golpe: DadosGolpe) -> bool:
	var p := em.golpe_atual as DadosPoder
	if p == null or p.nome != &"postura" or not em.golpe_ativo() or de.estado == Lutador.Estado.EM_ESPECIAL or golpe == de.dados.especial:
		return false
	Combate.golpear(luta, em, p.filho)
	em.corte_em = de.indice
	Movimento.olhar_para(em, de.posicao)
	em.mira = em.direcao
	luta.avisar(Evento.Tipo.PODER_SAIU, em.indice, em.posicao, p.filho.dano, p.filho.nome)
	return true


static func crescente(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	var e := Efeitos.atirar(luta, l, p, Efeito.Tipo.ONDA)
	e.passos_restantes = 100000
	e.de = e.posicao


## Vai ate o fim do alcance ou a parede e volta para a mao dele. Fere cada um uma vez em cada rumo.
static func onda(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	var passo := e.golpe.velocidade_tiro / Movimento.PASSOS_POR_SEGUNDO
	if e.fase == Onda.VOLTANDO:
		var mao := dono.posicao + Vector3.UP * e.golpe.altura
		if dono.estado == Lutador.Estado.DERROTADO or e.posicao.distance_to(mao) <= NA_MAO:
			return false
		e.velocidade = (mao - e.posicao).normalized() * e.golpe.velocidade_tiro
	e.posicao += e.velocidade / Movimento.PASSOS_POR_SEGUNDO
	if e.fase == Onda.INDO and (e.posicao.distance_to(e.de) >= e.golpe.distancia or Mapa.para_o_tiro(luta, e.posicao)):
		e.posicao -= e.velocidade.normalized() * passo
		e.fase = Onda.VOLTANDO
		e.feridos.clear()
		return true
	for t in luta.efeitos:
		if t.quebravel() and luta.ameaca(t, dono) and t.posicao.distance_to(Efeitos.ponto_do_tiro(e, t.posicao) - Vector3.UP * 0.7) < t.raio + e.raio:
			Efeitos.ferir_quebraveis(luta, dono, t.posicao, 0.1, e.golpe.dano, e)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		var ponto := Efeitos.ponto_do_tiro(e, alvo.posicao)
		if alvo.indice in e.feridos or not alvo.vulneravel(luta.gerais) or KitCapoeirista.escapa(alvo) or not Efeitos.toca(luta.gerais, ponto, e.raio, alvo):
			continue
		e.feridos.append(alvo.indice)
		var rumo := Vector3(e.velocidade.x, 0, e.velocidade.z).normalized()
		match Combate.atingir(luta, dono, alvo, e.golpe, ponto, rumo, e.golpe.dano):
			Combate.Resultado.APARADO:
				return false
			Combate.Resultado.ACERTOU:
				if dono.golpe_atual == e.golpe:
					dono.conectou = true
	return true


## Parry feito: a lamina acende.
static func acender(l: Lutador) -> void:
	if l.dados.passiva == &"fio":
		l.fio = FIO_PASSOS


## Quanto vale o golpe que acabou de pegar. Gasta o fio. O especial fica de fora, para ser igual ao roubado.
static func gastar_fio(l: Lutador, golpe: DadosGolpe) -> float:
	if l.fio <= 0 or golpe == l.dados.especial:
		return 1.0
	l.fio = 0
	return FIO


## Primeira vez: corta a linha toda e quem estava nela para. Segunda: guarda a espada e o dano vem.
static func mil_cortes(luta: Luta, l: Lutador, p: DadosPoder, vez: int) -> void:
	if vez == 0:
		l.feridos.clear()
		var de := l.posicao
		var ate := _livre(luta, l, l.direcao * p.distancia)
		for alvo in luta.inimigos_de(l):
			if not alvo.vulneravel(luta.gerais) or not Efeitos.na_linha(luta, de, ate, p, alvo):
				continue
			if alvo.estado == Lutador.Estado.DEFENDENDO and not alvo.no_ar():
				Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, l.direcao, p.dano)
				continue
			Provocacao.interromper(luta, alvo)
			alvo.preso_por = l.indice
			alvo.derrubado_por = l.indice
			alvo.velocidade = Vector3.ZERO
			alvo.passos_recuo = 0
			alvo.mudar(Lutador.Estado.ATORDOADO, p.intervalo + 6)
			l.feridos.append(alvo.indice)
		Efeitos.ferir_na_linha(luta, l, de, ate, p.raio, p.dano)
		_correr(luta, l, p, _na_beirada(luta, l, ate))
		return
	for i in l.feridos:
		var alvo := luta.lutadores[i]
		if alvo.estado == Lutador.Estado.ATORDOADO:
			Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, l.direcao, p.dano)
	l.feridos.clear()


static func _correr(luta: Luta, l: Lutador, p: DadosPoder, ate: Vector3) -> void:
	l.destino = ate
	l.recuo = Vector3(ate.x - l.posicao.x, 0, ate.z - l.posicao.z)
	l.passos_recuo = Movimento.PASSOS_RECUO
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, l.recuo.length(), p.nome)


## Ultimo lugar com chao ate ali: guardando a espada ele nao se mexe, e parado sobre um vao cairia sem defesa.
static func _na_beirada(luta: Luta, l: Lutador, ate: Vector3) -> Vector3:
	if luta.config.mapa == null:
		return ate
	var pedacos := ceili(l.posicao.distance_to(ate) / 0.3)
	for i in pedacos:
		var ponto := ate.lerp(l.posicao, float(i) / pedacos)
		if Mapa.chao(luta, ponto, ponto.y + Mapa.DEGRAU, -0.4) != Mapa.VAZIO:
			return ponto
	return ate if l.chao == Mapa.VAZIO else l.posicao


## Travado, para logo atras do alvo; solto ou longe demais, vai o passo inteiro.
static func _ate_onde(luta: Luta, l: Lutador, p: DadosPoder) -> Vector3:
	var metros := p.distancia
	if l.corte_em >= 0 or not l.solto:
		var alvo := luta.lutadores[l.corte_em] if l.corte_em >= 0 else luta.inimigo_de(l)
		Movimento.olhar_para(l, alvo.posicao)
		metros = minf(metros, Vector2(alvo.posicao.x - l.posicao.x, alvo.posicao.z - l.posicao.z).length() + PASSA)
	return _livre(luta, l, l.direcao * metros)


## Ate onde da para ir naquele rumo antes de uma parede.
static func _livre(luta: Luta, l: Lutador, rumo: Vector3) -> Vector3:
	if luta.config.mapa == null:
		return Efeitos.dentro(luta.gerais, l.posicao + rumo)
	var pedacos := ceili(rumo.length() / 0.3)
	var ate := l.posicao
	for i in pedacos:
		var ponto := l.posicao + rumo * (i + 1) / pedacos
		if Mapa.bate(luta, ponto + Vector3.UP * 1.0, 0.1):
			break
		ate = ponto
	return ate
