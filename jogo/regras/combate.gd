class_name Combate
extends RefCounted
## Comandos guardados, inicio de acoes, acertos, defesa e limite de combo.


enum Resultado { ACERTOU, DEFENDIDO, APARADO }


static func guardar(luta: Luta, l: Lutador, c: Comando) -> void:
	if Poder.em_paralelo(l, c.acao):
		l.dado_guardado = c.acao
		l.passos_dado = luta.gerais.guarda_comando
	elif c.acao == Comando.Acao.APARAR and l.fera():
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, 0.0, &"rosnou")
	elif c.acao != Comando.Acao.NENHUMA:
		l.comando_guardado = c.acao
		l.passos_guardado = luta.gerais.guarda_comando


## Contadores e fim dos estados que tem duracao.
static func contar(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	l.passos_no_estado += 1
	if l.cargas_dash < g.dash_cargas:
		l.recarga_dash -= 1
		if l.recarga_dash <= 0:
			l.cargas_dash += 1
			l.recarga_dash = l.recarga_do_dash(g) if l.cargas_dash < g.dash_cargas else 0
	Poder.recarregar(l)
	if l.dados.passiva == &"coleira" and luta.passo % KitInvocadora.COLEIRA == 0 and KitInvocadora.dela(luta, l.indice):
		Poder.recarregar(l)
	l.pressa = maxi(0, l.pressa - 1)
	l.fio = maxi(0, l.fio - 1)
	l.firme = maxi(0, l.firme - 1)
	KitSucateiro.contar(l)
	KitCapoeirista.contar(l)
	KitMaldita.contar(luta, l)
	KitVocalista.contar(luta, l)
	l.preso_na_defesa = maxi(0, l.preso_na_defesa - 1)
	l.passos_arma = maxi(0, l.passos_arma - 1)
	if l.janela_parry > 0:
		l.janela_parry -= 1
		if l.janela_parry == 0 and l.estado == Lutador.Estado.APARANDO:
			luta.avisar(Evento.Tipo.PARRY_ERROU, l.indice, l.posicao)
	if l.acertos_recebidos > 0:
		l.passos_preso += 1
	_escapar_no_limite(luta, l)
	Corrente.contar(luta, l)
	KitCampea.conferir(luta, l)
	Combos.contar(luta, l)
	if l.duracao > 0 and l.passos_no_estado > l.duracao:
		var atacava := l.estado == Lutador.Estado.ATACANDO
		var pegou := l.conectou
		if l.estado == Lutador.Estado.DASH:
			l.velocidade = l.velocidade.limit_length(l.corrida(g))
		if l.estado == Lutador.Estado.PROVOCANDO:
			Provocacao.completar(luta, l)
		l.mudar(Lutador.Estado.LIVRE)
		if atacava:
			Combos.acabou(l, pegou)


static func decidir(luta: Luta, l: Lutador, c: Comando) -> void:
	l.pedido = c.mover
	if l.estado in [Lutador.Estado.LIVRE, Lutador.Estado.DEFENDENDO, Lutador.Estado.APARANDO]:
		if not l.solto:
			Movimento.olhar_para(l, luta.inimigo_de(l).posicao)
		elif c.mover.length() > 0.1:
			l.direcao = Vector3(c.mover.x, 0, c.mover.y).normalized()
	if l.dado_guardado != Comando.Acao.NENHUMA:
		_soltar_dado(luta, l)
	if l.comando_guardado != Comando.Acao.NENHUMA:
		if _pode(luta, l, l.comando_guardado):
			var acao := l.comando_guardado
			l.comando_guardado = Comando.Acao.NENHUMA
			_executar(luta, l, acao, c)
			return
		# Golpe apertado no meio de um combo espera a vez dele: quem aperta depressa nunca perde o toque.
		if not (l.combo_no > 0 and l.estado == Lutador.Estado.ATACANDO and Comando.e_golpe(l.comando_guardado)):
			l.passos_guardado -= 1
		if l.passos_guardado <= 0:
			if (Comando.e_poder(l.comando_guardado) or l.comando_guardado == Comando.Acao.ESPECIAL) and not l.dados.poderes.is_empty():
				luta.avisar(Evento.Tipo.PODER_NEGADO, l.indice, l.posicao)
			l.comando_guardado = Comando.Acao.NENHUMA
	if l.estado == Lutador.Estado.LIVRE and c.defender and not l.no_ar() and not l.fera():
		l.mudar(Lutador.Estado.DEFENDENDO)
	elif l.estado == Lutador.Estado.DEFENDENDO and not c.defender and l.preso_na_defesa == 0:
		l.mudar(Lutador.Estado.LIVRE)


## O dado sai sem mexer no golpe em andamento. Se o golpe acabou antes, vira um pedido comum.
static func _soltar_dado(luta: Luta, l: Lutador) -> void:
	var acao := l.dado_guardado
	l.passos_dado -= 1
	if not Poder.em_paralelo(l, acao):
		l.dado_guardado = Comando.Acao.NENHUMA
		if l.estado == Lutador.Estado.LIVRE and l.comando_guardado == Comando.Acao.NENHUMA:
			l.comando_guardado = acao
			l.passos_guardado = luta.gerais.guarda_comando
	elif Poder.pode(luta, l, acao):
		l.dado_guardado = Comando.Acao.NENHUMA
		Poder.jogar_junto(luta, l, acao)
	elif l.passos_dado <= 0:
		l.dado_guardado = Comando.Acao.NENHUMA
		luta.avisar(Evento.Tipo.PODER_NEGADO, l.indice, l.posicao)


## Acha todos os acertos do passo e so entao aplica, para a ordem nao dar vantagem.
static func acertar(luta: Luta) -> void:
	var acertos: Array = []
	for l in luta.lutadores:
		if not l.golpe_ativo() or not _pela_area(l.golpe_atual):
			continue
		var p := l.golpe_atual as DadosAssinatura
		var batida := Assinatura.batida(l, p) if p else 0
		Efeitos.ferir_quebraveis(luta, l, _centro(l), l.golpe_atual.raio, p.da_batida(batida) if p else l.golpe_atual.dano, null, batida)
		if l.batida < batida if p else not l.ja_acertou:
			for alvo in luta.inimigos_de(l):
				if alvo.vulneravel(luta.gerais) and _alcanca(luta.gerais, l, alvo):
					acertos.append([l, alvo, l.golpe_atual])
	for a: Array in acertos:
		_aplicar(luta, a[0], a[1], a[2])


## Quanto do dano vale no enesimo acerto do combo.
static func fator(g: DadosGerais, acertos: int) -> float:
	return maxf(g.combo_minimo, 1.0 - g.combo_queda * maxi(0, acertos - g.combo_livre))


## Um golpe chega no alvo, que pode aparar, defender ou tomar. Quem chama ja conferiu o alcance.
static func atingir(luta: Luta, de: Lutador, em: Lutador, golpe: DadosGolpe, ponto: Vector3, rumo: Vector3,
		dano: float, primeira := true, ultima := true) -> Resultado:
	luta.pausa = maxi(luta.pausa, golpe.pausa_impacto)
	if KitRonin.segurou(luta, de, em, golpe):
		return Resultado.DEFENDIDO
	dano *= de.dados.fator_dano * KitDj.ritmo(luta, de, golpe)
	if em.aparando() and golpe.aparavel:
		_premiar_parry(luta, em)
		luta.avisar(Evento.Tipo.DEFESA_PERFEITA, em.indice, ponto, dano, golpe.nome, de.indice)
		return Resultado.APARADO
	if em.estado == Lutador.Estado.DEFENDENDO and not em.no_ar() and not KitCapoeirista.quebra(luta, em, golpe, ponto):
		_defender(luta, de, em, golpe, ponto, rumo, dano)
		return Resultado.DEFENDIDO
	if KitSucateiro.segurou(luta, de, em, golpe, ponto):
		return Resultado.DEFENDIDO
	dano *= KitRonin.gastar_fio(de, golpe) * KitEntregadora.gastar(de, golpe) * KitMedica.diagnostico(de, em, golpe) * KitCapoeirista.gingar(luta, de, golpe) * KitMotoqueira.gasolina(de, em, golpe) * KitVocalista.forca(de, golpe)
	if em.fera():
		dano *= KitMaldita.COURO
	em.janela_parry = 0
	em.preso_por = de.indice
	em.derrubado_por = de.indice
	if primeira:
		em.acertos_recebidos += 1
	var real := dano * fator(luta.gerais, maxi(1, em.acertos_recebidos))
	em.vida = maxf(0.0, em.vida - real)
	Especial.por_dano(de, em, real)
	KitMaldita.por_dano(de, em, real, primeira)
	luta.avisar(Evento.Tipo.ACERTO, de.indice, ponto, real, golpe.nome, em.indice)
	KitSucateiro.ferro_velho(luta, em, golpe, real, rumo)
	Provocacao.interromper(luta, em)
	if golpe is DadosPoder:
		Condicoes.do_golpe(golpe, de, em)
	if KitCampea.aguenta(luta, de, em) or KitMedica.aguenta(luta, de, em):
		return Resultado.ACERTOU
	if golpe.arremessa() and ultima:
		em.mudar(Lutador.Estado.ARREMESSADO)
		KitCampea.jogou(de, em, golpe)
		em.velocidade = rumo * golpe.arremesso.x + Vector3.UP * golpe.arremesso.y
		return Resultado.ACERTOU
	em.mudar(Lutador.Estado.ATORDOADO, golpe.atordoamento)
	em.recuo = rumo * golpe.empurrao
	em.passos_recuo = Movimento.PASSOS_RECUO
	if em.no_ar():
		em.velocidade.y = golpe.levanta
	return Resultado.ACERTOU


static func expor(luta: Luta, l: Lutador) -> void:
	l.mudar(Lutador.Estado.EXPOSTO, int(luta.gerais.exposto * (KitMaldita.SE_SOLTA if l.fera() else 1.0)))


## Dano que nao prende, nao pausa e nao conta no combo.
static func dano_continuo(luta: Luta, de: Lutador, em: Lutador, dano: float, nome: StringName) -> void:
	dano *= de.dados.fator_dano
	em.vida = maxf(0.0, em.vida - dano)
	Especial.por_dano(de, em, dano)
	luta.avisar(Evento.Tipo.DANO_CONTINUO, em.indice, em.posicao + Vector3.UP, dano, nome)


static func queimar(luta: Luta, l: Lutador) -> void:
	if l.queima_vezes <= 0 or l.estado == Lutador.Estado.DERROTADO:
		return
	l.queima_falta -= 1
	if l.queima_falta > 0:
		return
	l.queima_vezes -= 1
	l.queima_falta = l.queima_intervalo
	dano_continuo(luta, luta.lutadores[l.queima_de], l, l.queima_dano, &"fogo")


static func _pode(luta: Luta, l: Lutador, acao: Comando.Acao) -> bool:
	if acao == Comando.Acao.PROVOCAR:
		return Provocacao.pode(l)
	if acao == Comando.Acao.ESPECIAL:
		if not Especial.pode(luta, l):
			return false
	elif Comando.e_poder(acao) and not Poder.pode(luta, l, acao):
		return false
	if acao == Comando.Acao.PULO and l.pulos_restantes <= 0 and not Corrente.pode(l):
		return false
	if acao == Comando.Acao.DASH and l.cargas_dash <= 0:
		return false
	if acao == Comando.Acao.APARAR:
		# Vale ate preso num golpe defendido: e a saida de quem esta sendo pressionado.
		return l.estado in [Lutador.Estado.LIVRE, Lutador.Estado.DEFENDENDO]
	match l.estado:
		Lutador.Estado.LIVRE:
			return true
		Lutador.Estado.ATACANDO:
			if Poder.repete(l, acao):
				return true
			if Comando.e_golpe(acao):
				return Combos.pedir(luta, l, acao) >= 0
			return l.conectou and l.golpe_atual.cancela_em & Comando.bit(acao) != 0
		Lutador.Estado.DASH:
			if acao == Comando.Acao.PULO:
				return Corrente.pode(l)
			return not acao in [Comando.Acao.PULO, Comando.Acao.DASH] and l.passos_no_estado >= luta.gerais.dash_cancela
		Lutador.Estado.DEFENDENDO:
			return acao == Comando.Acao.DASH and l.preso_na_defesa == 0
		Lutador.Estado.PUXADO:
			return acao == Comando.Acao.DASH and Corrente.pode_virar(l)
	return false


static func _executar(luta: Luta, l: Lutador, acao: Comando.Acao, c: Comando) -> void:
	l.janela_parry = 0
	match acao:
		Comando.Acao.APARAR:
			_aparar(luta, l)
		Comando.Acao.PODER_1, Comando.Acao.PODER_2, Comando.Acao.PODER_3:
			Poder.usar(luta, l, acao)
		Comando.Acao.ESPECIAL:
			Especial.usar(luta, l)
		Comando.Acao.PROVOCAR:
			Provocacao.comecar(luta, l)
		Comando.Acao.PULO:
			if l.pulos_restantes > 0:
				Movimento.pular(luta, l)
			else:
				Corrente.puxar(luta, l)
		Comando.Acao.DASH:
			if l.estado == Lutador.Estado.PUXADO:
				Corrente.virar(luta, l, c)
			else:
				Movimento.dash(luta, l, c)
		Comando.Acao.LEVE, Comando.Acao.PESADO:
			Combos.comecar(luta, l, Combos.pedir(luta, l, acao))


## Primeiro o tempo em que o parry vale, depois o tempo aberto de quem errou.
static func _aparar(luta: Luta, l: Lutador) -> void:
	l.mudar(Lutador.Estado.APARANDO, luta.gerais.parry_janela + luta.gerais.parry_erro)
	l.janela_parry = luta.gerais.parry_janela
	l.passos_recuo = 0
	luta.avisar(Evento.Tipo.PARRY_ABRIU, l.indice, l.posicao)


static func golpear(luta: Luta, l: Lutador, golpe: DadosGolpe) -> void:
	Movimento.olhar_para(l, Alvo.do_golpe(luta, l) if not golpe is DadosPoder or (golpe as DadosPoder).corpo_a_corpo or not l.solto else Alvo.ponto(luta, l))
	l.mudar(Lutador.Estado.ATACANDO, golpe.duracao())
	l.passos_no_estado += KitEntregadora.adianta(golpe, l.embalo)
	KitMedica.blindar(l, golpe)
	l.passos_recuo = 0
	l.emergiu = false
	l.mira = l.direcao
	l.golpe_atual = golpe
	Combos.largar(l)
	l.ja_acertou = false
	l.batida = -1
	l.conectou = false
	l.feridos.clear()
	l.corte_em = -1
	KitVocalista.empunhar(luta, l, golpe)
	if golpe is DadosAssinatura:
		Assinatura.comecar(luta, l, golpe)
	luta.avisar(Evento.Tipo.GOLPE_INICIOU, l.indice, l.posicao, golpe.dano, golpe.nome)


static func _centro(l: Lutador) -> Vector3:
	if l.golpe_atual is DadosAssinatura:
		return Assinatura.centro(l, l.golpe_atual)
	return l.posicao + l.direcao * l.golpe_atual.alcance + Vector3.UP * l.golpe_atual.altura


## A proxima arma, se for outra, sai quente.
static func marcar_arma(l: Lutador, golpe: DadosGolpe) -> void:
	var arma: StringName = golpe.arma if golpe is DadosAssinatura else golpe.nome if golpe is DadosPoder else &""
	if arma != &"" and l.dados.passiva == &"troca_quente":
		l.ultima_arma = arma
		l.passos_arma = KitArsenal.QUENTE


static func _alcanca(g: DadosGerais, l: Lutador, alvo: Lutador) -> bool:
	if KitCapoeirista.por_baixo(l.golpe_atual, alvo):
		return false
	var centro := _centro(l)
	var baixo := alvo.posicao.y + g.raio_corpo
	var alto := alvo.posicao.y + g.altura_corpo - g.raio_corpo
	var perto := Vector3(alvo.posicao.x, clampf(centro.y, baixo, alto), alvo.posicao.z)
	return centro.distance_to(perto) <= l.golpe_atual.raio + g.raio_corpo


static func _aplicar(luta: Luta, de: Lutador, em: Lutador, golpe: DadosGolpe) -> void:
	var p := golpe as DadosAssinatura
	var primeira := true
	var ultima := true
	if p:
		de.batida = Assinatura.batida(de, p)
		primeira = not em.indice in de.feridos
		ultima = de.batida == p.batidas - 1
	de.ja_acertou = true
	match atingir(luta, de, em, golpe, _ponto_de_impacto(de, em, golpe), Assinatura.rumo(de, em, p) if p else de.direcao,
			p.da_batida(de.batida) if p else golpe.dano, primeira, ultima):
		Resultado.ACERTOU:
			de.conectou = de.golpe_atual == golpe
			if p and primeira:
				de.feridos.append(em.indice)
			Combos.acertou(luta, de, em, golpe)
			marcar_arma(de, golpe)
		Resultado.APARADO:
			expor(luta, de)


static func _pela_area(golpe: DadosGolpe) -> bool:
	return not golpe is DadosPoder or (golpe as DadosPoder).corpo_a_corpo


static func _defender(luta: Luta, de: Lutador, em: Lutador, golpe: DadosGolpe, ponto: Vector3, rumo: Vector3, dano: float) -> void:
	var g := luta.gerais
	var real := dano * (g.defesa_passa_poder if golpe is DadosPoder else g.defesa_passa_comum)
	em.vida = maxf(0.0, em.vida - real)
	Especial.por_dano(de, em, real)
	em.preso_na_defesa = g.defesa_presa
	em.derrubado_por = de.indice
	em.recuo = rumo * golpe.empurrao
	em.passos_recuo = Movimento.PASSOS_RECUO
	luta.avisar(Evento.Tipo.DEFENDIDO, em.indice, ponto, real, golpe.nome)


static func _premiar_parry(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	l.mudar(Lutador.Estado.LIVRE)
	l.janela_parry = g.parry_janela
	Especial.ganhar(l, g.parry_especial)
	KitRonin.acender(l)
	if l.cargas_dash < g.dash_cargas:
		l.cargas_dash += 1
		if l.cargas_dash == g.dash_cargas:
			l.recarga_dash = 0
	luta.pausa = maxi(luta.pausa, g.parry_pausa)


static func _escapar_no_limite(luta: Luta, l: Lutador) -> void:
	var g := luta.gerais
	if l.imune or not (l.estado in [Lutador.Estado.ATORDOADO, Lutador.Estado.ARREMESSADO]):
		return
	var golpe := luta.lutadores[l.preso_por].golpe_atual
	if golpe is DadosPoder and not golpe is DadosAssinatura:
		# Nunca corta um poder ou especial no meio.
		return
	if l.acertos_recebidos < g.combo_max_acertos and l.passos_preso < g.combo_max_passos:
		return
	l.imune = true
	if l.estado == Lutador.Estado.ATORDOADO:
		l.mudar(Lutador.Estado.ARREMESSADO)
		l.velocidade = Vector3.UP * g.muro_subida / 2.0
	luta.avisar(Evento.Tipo.ESCAPOU_DO_COMBO, l.indice, l.posicao)


static func _ponto_de_impacto(de: Lutador, em: Lutador, golpe: DadosGolpe) -> Vector3:
	if golpe is DadosAssinatura and golpe.lugar != DadosAssinatura.Lugar.FRENTE:
		return em.posicao + Vector3.UP * maxf(golpe.altura, 0.5)
	var mao := de.posicao + de.direcao * golpe.alcance + Vector3.UP * golpe.altura
	return mao.lerp(em.posicao + Vector3.UP * golpe.altura, 0.5)
