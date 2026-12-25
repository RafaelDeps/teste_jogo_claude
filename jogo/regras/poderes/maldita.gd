class_name KitMaldita
extends RefCounted
## A raiva dela, a troca de corpo e os poderes das duas formas. A fera e outra ficha inteira: trocar `dados` troca tudo.

const CHEIA := 100.0
## Raiva para poder virar, e quantos passos a barra cheia dura.
const MINIMO := 34.0
const DURA := 720
const POR_DANO_FEITO := 0.055
const POR_DANO_RECEBIDO := 0.04
## Quanto cada acerto da fera segura a raiva.
const POR_ACERTO := 4.0
## O especial enche a raiva dela; a da fera, so uma parte.
const DA_FOME := 40.0
## Parte do dano que passa pelo couro da fera, que nao tem defesa nem parry.
const COURO := 0.86
## Parte do tempo aberta que ela cumpre quando aparam um golpe dela.
const SE_SOLTA := 0.5
## Passos aberta quando a raiva acaba sozinha.
const ABERTA := 22
## O bote para a esta distancia do alvo.
const ANTES_DO_ALVO := 0.9
const SOBE_NO_MAXIMO := 12.0


static func por_dano(de: Lutador, em: Lutador, dano: float, primeira: bool) -> void:
	if de.dados.passiva == &"maldicao":
		if not de.fera():
			de.furia = minf(CHEIA, de.furia + dano * POR_DANO_FEITO)
		elif primeira:
			de.furia = minf(CHEIA, de.furia + POR_ACERTO)
	if em.dados.passiva == &"maldicao" and not em.fera():
		em.furia = minf(CHEIA, em.furia + dano * POR_DANO_RECEBIDO)


## A recarga da outra forma tambem anda. A raiva da fera escorre, e quando acaba ela termina o que faz e volta aberta.
static func contar(luta: Luta, l: Lutador) -> void:
	for i in l.recargas_outra.size():
		l.recargas_outra[i] = maxi(0, l.recargas_outra[i] - 1)
	if not l.fera() or luta.partida.fase != Partida.Fase.LUTANDO:
		return
	l.furia = maxf(0.0, l.furia - CHEIA / DURA)
	if l.furia <= 0.0 and l.estado == Lutador.Estado.LIVRE and not l.no_ar() and l.combo_no == 0:
		_trocar(luta, l)
		l.mudar(Lutador.Estado.EXPOSTO, ABERTA)


static func zerar(l: Lutador) -> void:
	if l.fera():
		l.dados = l.humana
		l.humana = null
	l.furia = 0.0
	l.recargas_outra.fill(0)


static func surtar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		_trocar(luta, l)
		KitCampea.onda(luta, l, p, p.dano)


static func voltar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		_trocar(luta, l)


static func _trocar(luta: Luta, l: Lutador) -> void:
	if l.fera():
		l.dados = l.humana
		l.humana = null
	else:
		l.humana = l.dados
		l.dados = l.dados.outra
	var delas := l.recargas
	l.recargas = l.recargas_outra
	l.recargas_outra = delas
	# Trocar de novo espera: senao daria para bater so com a pancada da troca.
	l.recargas[2] = l.dados.poderes[2].recarga
	l.comando_guardado = Comando.Acao.NENHUMA
	Combos.largar(l)
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, l.furia, &"virou_fera" if l.fera() else &"voltou_a_si")


## O chute sai e o recuo leva ela para tras, sem passar da beirada.
static func coice(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		l.recuo = -l.direcao * _com_chao(luta, l, -l.direcao, absf(p.impulso))
		l.passos_recuo = Movimento.PASSOS_RECUO


## Salto rasante que cai em cima do alvo no fim do tempo ativo.
static func bote(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		var alvo := Alvo.lugar(luta, l, p.distancia)
		var ate := Alvo.plano(alvo - l.posicao)
		var rumo := ate.normalized() if ate.length() > 0.05 else l.direcao
		var metros := _com_chao(luta, l, rumo, clampf(ate.length() - ANTES_DO_ALVO, 0.0, p.distancia))
		var tempo := p.ativo / Movimento.PASSOS_POR_SEGUNDO
		var sobe := maxf(0.0, alvo.y - l.posicao.y) / tempo + luta.gerais.gravidade * luta.gerais.gravidade_golpeando * tempo / 2.0
		l.direcao = rumo
		l.velocidade = rumo * metros / tempo + Vector3.UP * minf(sobe, SOBE_NO_MAXIMO)
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, metros, p.nome)
	elif l.ja_acertou or l.passos_no_estado > p.preparo + p.ativo:
		l.velocidade.x = 0.0
		l.velocidade.z = 0.0


static func saltando(l: Lutador) -> bool:
	return l.estado == Lutador.Estado.ATACANDO and l.golpe_atual.nome == &"bote" and l.passos_no_estado > l.golpe_atual.preparo


## Ate onde da para ir naquele rumo sem ficar sobre um vao.
static func _com_chao(luta: Luta, l: Lutador, rumo: Vector3, metros: float) -> float:
	while metros > 0.0 and Mapa.chao(luta, l.posicao + rumo * metros, l.posicao.y, 0.0) == Mapa.VAZIO:
		metros -= 0.25
	return maxf(0.0, metros)


## A boca nasce embaixo do alvo e fica ali: quem anda, sai.
static func abrir_boca(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var onde := KitSucateiro.debaixo(luta, luta.inimigo_de(l))
	var ate := Alvo.plano(onde - l.posicao)
	if ate.length() > p.distancia:
		onde = Mapa.apoio(luta, l, l.posicao + ate.normalized() * _com_chao(luta, l, ate.normalized(), p.distancia), l.posicao.y)
	Efeitos.criar(luta, Efeito.new(Efeito.Tipo.BOCA, l.indice, p, onde, p.raio, p.estopim))


static func boca(luta: Luta, e: Efeito) -> bool:
	if e.passos_restantes > 0:
		return true
	var dono := luta.lutadores[e.dono]
	if Efeitos.esmagar(luta, e) and dono.dados.passiva == &"maldicao":
		dono.furia = minf(CHEIA, dono.furia + (DA_FOME if dono.fera() else CHEIA))
	return false
