class_name Combate
extends RefCounted
## Comandos guardados, inicio de acoes, acertos, defesa e limite de combo.


const ESPECIAL_CHEIO := 100.0


static func guardar(luta: Luta, l: Lutador, c: Comando) -> void:
	if c.acao != Comando.Acao.NENHUMA:
		l.comando_guardado = c.acao
		l.passos_guardado = luta.gerais.guarda_comando


## Contadores e fim dos estados que tem duracao.
static func contar(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	l.passos_no_estado += 1
	l.proximo_leve = 0
	if l.cargas_dash < g.dash_cargas:
		l.recarga_dash -= 1
		if l.recarga_dash <= 0:
			l.cargas_dash += 1
			l.recarga_dash = g.dash_recarga if l.cargas_dash < g.dash_cargas else 0
	for i in l.recargas.size():
		l.recargas[i] = maxi(0, l.recargas[i] - 1)
	l.preso_na_defesa = maxi(0, l.preso_na_defesa - 1)
	l.janela_parry = maxi(0, l.janela_parry - 1)
	l.passos_sem_defender += 1
	if l.acertos_recebidos > 0:
		l.passos_preso += 1
	_escapar_no_limite(luta, l)
	if l.duracao > 0 and l.passos_no_estado > l.duracao:
		if l.estado == Lutador.Estado.ATACANDO and _e_leve(l) and l.indice_leve < l.dados.leves.size() - 1:
			l.proximo_leve = l.indice_leve + 1
		if l.estado == Lutador.Estado.DASH:
			l.velocidade = l.velocidade.limit_length(g.velocidade)
		l.mudar(Lutador.Estado.LIVRE)


static func decidir(luta: Luta, l: Lutador, c: Comando) -> void:
	_ler_defesa(luta.gerais, l, c)
	if l.estado in [Lutador.Estado.LIVRE, Lutador.Estado.DEFENDENDO]:
		Movimento.olhar_para(l, luta.inimigo_de(l).posicao)
	if l.comando_guardado != Comando.Acao.NENHUMA:
		if _pode(l, l.comando_guardado, luta.gerais):
			var acao := l.comando_guardado
			l.comando_guardado = Comando.Acao.NENHUMA
			_executar(luta, l, acao, c)
			return
		l.passos_guardado -= 1
		if l.passos_guardado <= 0:
			l.comando_guardado = Comando.Acao.NENHUMA
	if l.estado == Lutador.Estado.LIVRE and c.defender and (l.janela_parry > 0 or not l.no_ar()):
		# No ar so existe o parry: a postura acaba junto com a janela.
		l.mudar(Lutador.Estado.DEFENDENDO, l.janela_parry if l.no_ar() else 0)
	elif l.estado == Lutador.Estado.DEFENDENDO and not c.defender and l.preso_na_defesa == 0:
		l.mudar(Lutador.Estado.LIVRE)


## A janela do parry conta do aperto: segurar o botao nunca da um parry de graca.
static func _ler_defesa(g: DadosGerais, l: Lutador, c: Comando) -> void:
	if c.defender:
		if not l.segurava_defesa:
			if l.parry_livre or l.passos_sem_defender >= g.defesa_espera:
				l.janela_parry = g.defesa_perfeita
			l.parry_livre = false
		l.passos_sem_defender = 0
	l.segurava_defesa = c.defender


## Acha todos os acertos do passo e so entao aplica, para a ordem nao dar vantagem.
static func acertar(luta: Luta) -> void:
	var acertos: Array[Lutador] = []
	for l in luta.lutadores:
		if l.golpe_ativo() and not l.ja_acertou:
			var alvo := luta.inimigo_de(l)
			if alvo.vulneravel(luta.gerais) and _alcanca(luta.gerais, l, alvo):
				acertos.append(l)
	var golpes: Array[DadosGolpe] = []
	for l in acertos:
		golpes.append(l.golpe_atual)
	for i in acertos.size():
		_aplicar(luta, acertos[i], luta.inimigo_de(acertos[i]), golpes[i])


## Quanto do dano vale no enesimo acerto do combo.
static func fator(g: DadosGerais, acertos: int) -> float:
	return maxf(g.combo_minimo, 1.0 - g.combo_queda * maxi(0, acertos - g.combo_livre))


## Tira vida. So a primeira batida de uma acao conta como acerto no combo.
static func ferir(luta: Luta, de: Lutador, em: Lutador, golpe: DadosGolpe, dano: float, primeira: bool) -> void:
	if primeira:
		em.acertos_recebidos += 1
	var real := dano * fator(luta.gerais, maxi(1, em.acertos_recebidos))
	em.vida = maxf(0.0, em.vida - real)
	luta.pausa = maxi(luta.pausa, golpe.pausa_impacto)
	luta.avisar(Evento.Tipo.ACERTO, de.indice, _ponto_de_impacto(de, em, golpe), real)


static func _pode(l: Lutador, acao: Comando.Acao, g: DadosGerais) -> bool:
	if acao >= Comando.Acao.PROVOCAR:
		return false
	if acao == Comando.Acao.PULO and l.pulos_restantes <= 0:
		return false
	if acao == Comando.Acao.DASH and l.cargas_dash <= 0:
		return false
	match l.estado:
		Lutador.Estado.LIVRE:
			return true
		Lutador.Estado.ATACANDO:
			if not l.conectou or not (l.golpe_atual.cancela_em & Comando.bit(acao)):
				return false
			return acao != Comando.Acao.LEVE or (_e_leve(l) and l.indice_leve < l.dados.leves.size() - 1)
		Lutador.Estado.DASH:
			return acao in [Comando.Acao.LEVE, Comando.Acao.PESADO] and l.passos_no_estado >= g.dash_cancela
		Lutador.Estado.DEFENDENDO:
			return acao == Comando.Acao.DASH and l.preso_na_defesa == 0
	return false


static func _executar(luta: Luta, l: Lutador, acao: Comando.Acao, c: Comando) -> void:
	match acao:
		Comando.Acao.PULO:
			Movimento.pular(luta, l)
		Comando.Acao.DASH:
			Movimento.dash(luta, l, c)
		Comando.Acao.PESADO:
			_golpear(luta, l, l.dados.pesado)
		Comando.Acao.LEVE:
			if l.no_ar():
				_golpear(luta, l, l.dados.aereo)
				return
			var continua := l.estado == Lutador.Estado.ATACANDO
			l.indice_leve = l.indice_leve + 1 if continua else l.proximo_leve
			_golpear(luta, l, l.dados.leves[l.indice_leve])


static func _golpear(luta: Luta, l: Lutador, golpe: DadosGolpe) -> void:
	Movimento.olhar_para(l, luta.inimigo_de(l).posicao)
	l.mudar(Lutador.Estado.ATACANDO, golpe.duracao())
	l.golpe_atual = golpe
	l.ja_acertou = false
	l.conectou = false
	luta.avisar(Evento.Tipo.GOLPE_INICIOU, l.indice, l.posicao, golpe.dano)


static func _e_leve(l: Lutador) -> bool:
	return l.golpe_atual != null and l.golpe_atual in l.dados.leves


static func _alcanca(g: DadosGerais, l: Lutador, alvo: Lutador) -> bool:
	var centro := l.posicao + l.direcao * l.golpe_atual.alcance + Vector3.UP * l.golpe_atual.altura
	var baixo := alvo.posicao.y + g.raio_corpo
	var alto := alvo.posicao.y + g.altura_corpo - g.raio_corpo
	var perto := Vector3(alvo.posicao.x, clampf(centro.y, baixo, alto), alvo.posicao.z)
	return centro.distance_to(perto) <= l.golpe_atual.raio + g.raio_corpo


static func _aplicar(luta: Luta, de: Lutador, em: Lutador, golpe: DadosGolpe) -> void:
	de.ja_acertou = true
	if em.estado == Lutador.Estado.DEFENDENDO and (not em.no_ar() or golpe.aparavel):
		_defender(luta, de, em, golpe)
		return
	de.conectou = true
	ferir(luta, de, em, golpe, golpe.dano, true)
	if golpe.arremessa():
		em.mudar(Lutador.Estado.ARREMESSADO)
		em.velocidade = de.direcao * golpe.arremesso.x + Vector3.UP * golpe.arremesso.y
		return
	em.mudar(Lutador.Estado.ATORDOADO, golpe.atordoamento)
	em.recuo = de.direcao * golpe.empurrao
	em.passos_recuo = Movimento.PASSOS_RECUO
	if em.posicao.y > 0.0:
		em.velocidade.y = golpe.levanta


static func _defender(luta: Luta, de: Lutador, em: Lutador, golpe: DadosGolpe) -> void:
	var g := luta.gerais
	luta.pausa = maxi(luta.pausa, golpe.pausa_impacto)
	var ponto := _ponto_de_impacto(de, em, golpe)
	if em.janela_parry > 0 and golpe.aparavel:
		de.mudar(Lutador.Estado.EXPOSTO, g.exposto)
		_premiar_parry(luta, em)
		luta.avisar(Evento.Tipo.DEFESA_PERFEITA, em.indice, ponto, golpe.dano)
		return
	var real := golpe.dano * (1.0 - g.defesa_reducao)
	em.vida = maxf(0.0, em.vida - real)
	em.preso_na_defesa = g.defesa_presa
	em.recuo = de.direcao * golpe.empurrao
	em.passos_recuo = Movimento.PASSOS_RECUO
	luta.avisar(Evento.Tipo.DEFENDIDO, em.indice, ponto, real)


static func _premiar_parry(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	l.mudar(Lutador.Estado.LIVRE)
	l.janela_parry = g.defesa_perfeita
	l.parry_livre = true
	l.especial = minf(ESPECIAL_CHEIO, l.especial + g.parry_especial)
	if l.cargas_dash < g.dash_cargas:
		l.cargas_dash += 1
		if l.cargas_dash == g.dash_cargas:
			l.recarga_dash = 0
	luta.pausa = maxi(luta.pausa, g.parry_pausa)


static func _escapar_no_limite(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	if l.imune or not (l.estado in [Lutador.Estado.ATORDOADO, Lutador.Estado.ARREMESSADO]):
		return
	if l.acertos_recebidos < g.combo_max_acertos and l.passos_preso < g.combo_max_passos:
		return
	l.imune = true
	if l.estado == Lutador.Estado.ATORDOADO:
		l.mudar(Lutador.Estado.ARREMESSADO)
		l.velocidade = Vector3.UP * g.muro_subida / 2.0
	luta.avisar(Evento.Tipo.ESCAPOU_DO_COMBO, l.indice, l.posicao)


static func _ponto_de_impacto(de: Lutador, em: Lutador, golpe: DadosGolpe) -> Vector3:
	var mao := de.posicao + de.direcao * golpe.alcance + Vector3.UP * golpe.altura
	return mao.lerp(em.posicao + Vector3.UP * golpe.altura, 0.5)
