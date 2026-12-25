class_name Efeitos
extends RefCounted
## Vida de tudo que os poderes deixam na arena.

const POCAS_MAXIMO := 40
## Passos ate a lata tocar o chao.
const VOO_DA_LATA := 22.0
## A que distancia uma torreta chama o golpe para ela.
const ALCANCE_DA_TORRETA := 2.4
## Cartas do mesmo leque tao perto assim de quem aparou voltam junto.
const PARRY_DO_LEQUE := 2.0


static func criar(luta: Luta, e: Efeito) -> void:
	luta.efeitos.append(e)
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, e.raio, e.golpe.nome)


## Vira para o alvo e aponta a mira para o corpo dele, na altura em que estiver.
static func mirar(l: Lutador, alvo: Vector3) -> void:
	Movimento.olhar_para(l, alvo)
	var ate := alvo - l.posicao
	l.mira = ate.normalized() if ate.length() > 0.1 else l.direcao


## Metros do cano ate o corpo do alvo, ao longo da mira. O segundo numero e quanto a mira passa longe dele.
static func na_mira(g: DadosGerais, l: Lutador, alvo: Lutador, p: DadosPoder) -> Vector2:
	var cano := l.posicao + Vector3.UP * p.altura
	var longe := (alvo.posicao + Vector3.UP * p.altura - cano).dot(l.mira)
	var ponto := cano + l.mira * maxf(0.0, longe)
	var baixo := alvo.posicao.y + g.raio_corpo
	var alto := alvo.posicao.y + g.altura_corpo - g.raio_corpo
	return Vector2(longe, ponto.distance_to(Vector3(alvo.posicao.x, clampf(ponto.y, baixo, alto), alvo.posicao.z)))


## Tiro mirado no corpo do inimigo.
static func atirar(luta: Luta, l: Lutador, p: DadosPoder, tipo: Efeito.Tipo) -> Efeito:
	var alvo := Alvo.ponto(luta, l)
	Movimento.olhar_para(l, alvo)
	var boca := l.posicao + l.direcao * p.alcance + Vector3.UP * p.altura
	var mira := alvo + Vector3.UP * p.altura - boca
	return disparar(luta, l.indice, p, tipo, boca, mira if mira.length() > 0.1 else l.direcao)


## Joga em arco ate o lugar do alvo, sem passar do alcance.
static func lancar(luta: Luta, l: Lutador, p: DadosPoder, tipo: Efeito.Tipo) -> void:
	var mao := l.posicao + l.direcao * p.alcance + Vector3.UP * p.altura
	var ate := Alvo.lugar(luta, l, p.distancia) - l.posicao
	var alvo := l.posicao + Vector3(ate.x, 0, ate.z).limit_length(p.distancia)
	var e := Efeito.new(tipo, l.indice, p, mao, p.raio, p.estopim)
	e.velocidade = Vector3(alvo.x - mao.x, 0, alvo.z - mao.z) * Movimento.PASSOS_POR_SEGUNDO / VOO_DA_LATA
	var tempo := VOO_DA_LATA / Movimento.PASSOS_POR_SEGUNDO
	var cai := 0.0
	if luta.config.mapa:
		cai = Mapa.apoio(luta, l, alvo, maxf(l.posicao.y, l.posicao.y + ate.y)).y
	e.velocidade.y = (luta.gerais.gravidade * tempo * tempo / 2.0 + cai - mao.y) / tempo
	criar(luta, e)


static func disparar(luta: Luta, dono: int, p: DadosPoder, tipo: Efeito.Tipo, boca: Vector3, mira: Vector3) -> Efeito:
	var e := Efeito.new(tipo, dono, p, boca, p.raio, _passos(p, p.distancia))
	e.velocidade = mira.normalized() * p.velocidade_tiro
	criar(luta, e)
	return e


## Deixa uma poca no chao. Passando do limite, a mais antiga seca.
static func pintar(luta: Luta, dono: int, p: DadosPoder, onde: Vector3, raio: float) -> void:
	if luta.config.mapa and Mapa.chao(luta, onde, onde.y) == Mapa.VAZIO:
		return
	var chao := Mapa.apoio(luta, luta.lutadores[dono], onde, onde.y)
	criar(luta, Efeito.new(Efeito.Tipo.POCA, dono, p, chao, raio, p.efeito_passos))
	var pocas := luta.efeitos.filter(func(e: Efeito) -> bool: return e.tipo == Efeito.Tipo.POCA)
	if pocas.size() > POCAS_MAXIMO:
		luta.efeitos.erase(pocas[0])
		luta.avisar(Evento.Tipo.EFEITO_ACABOU, pocas[0].dono, pocas[0].posicao, pocas[0].raio, &"poca")


static func dentro(g: DadosGerais, onde: Vector3) -> Vector3:
	var plano := Vector2(onde.x, onde.z).limit_length(g.raio_arena - g.raio_corpo)
	return Vector3(plano.x, onde.y, plano.y)


## Para onde o golpe vira: a torreta do inimigo, se estiver colada e mais perto do que ele.
static func alvo_mais_perto(luta: Luta, l: Lutador) -> Vector3:
	var alvo := luta.inimigo_de(l).posicao
	var perto := minf(ALCANCE_DA_TORRETA, l.posicao.distance_to(alvo))
	# Uma fera colada nao rouba o golpe de quem ja alcanca o inimigo.
	var ao_alcance := l.posicao.distance_to(alvo) < ALCANCE_DA_TORRETA
	for e in luta.efeitos:
		if not e.quebravel() or (e.tipo == Efeito.Tipo.FERA and ao_alcance):
			continue
		if luta.ameaca(e, l) and l.posicao.distance_to(e.posicao) < perto:
			return e.posicao
	return alvo


## Fere as torretas e feras do inimigo que a area toca, uma vez por acao, ou uma vez por `com`, se o golpe vem de um efeito.
static func ferir_quebraveis(luta: Luta, de: Lutador, onde: Vector3, raio: float, dano: float, com: Efeito = null, batida := 0) -> void:
	dano *= de.dados.fator_dano
	var vez := (de.acao if batida == 0 else hash([de.acao, batida])) if com == null else hash([com.get_instance_id(), com.fase, com.idade - com.na_fase])
	for e: Efeito in luta.efeitos:
		if not e.quebravel() or not luta.ameaca(e, de) or e.golpeada_na == vez:
			continue
		if Vector2(onde.x - e.posicao.x, onde.z - e.posicao.z).length() > raio + e.raio or absf(onde.y - e.posicao.y) - raio > 1.2:
			continue
		e.golpeada_na = vez
		e.vida -= dano
		luta.avisar(Evento.Tipo.ACERTO, de.indice, e.posicao + Vector3.UP * 0.7, dano, &"na_torreta")


## Como `ferir_quebraveis`, para um corte de um ponto a outro.
static func ferir_na_linha(luta: Luta, l: Lutador, de: Vector3, ate: Vector3, raio: float, dano: float) -> void:
	for e: Efeito in luta.efeitos:
		if e.quebravel():
			ferir_quebraveis(luta, l, Geometry3D.get_closest_point_to_segment(e.posicao, de, ate), raio, dano)


static func na_linha(luta: Luta, de: Vector3, ate: Vector3, p: DadosPoder, alvo: Lutador) -> bool:
	var perto := Geometry3D.get_closest_point_to_segment(alvo.posicao, de, ate)
	return toca(luta.gerais, perto + Vector3.UP * p.altura, p.raio, alvo)


static func avancar(luta: Luta) -> void:
	# Copia: um efeito pode acabar ou deixar outro no meio da volta.
	for e: Efeito in luta.efeitos.duplicate():
		if not e in luta.efeitos:
			continue
		e.idade += 1
		e.passos_restantes -= 1
		var continua := true
		match e.tipo:
			Efeito.Tipo.RAJADA:
				continua = _tiro(luta, e)
			Efeito.Tipo.PEDRA:
				continua = _pedra(luta, e)
			Efeito.Tipo.LATA:
				_lata(luta, e)
			Efeito.Tipo.TORRETA:
				KitArsenal.torreta(luta, e)
				continua = e.vida > 0.0
			Efeito.Tipo.DADO:
				continua = KitApostador.rolando(luta, e)
			Efeito.Tipo.EXPLOSAO:
				continua = KitApostador.explosao(luta, e)
			Efeito.Tipo.BURACO:
				continua = KitApostador.buraco(luta, e)
			Efeito.Tipo.FERA:
				continua = KitInvocadora.fera(luta, e)
			Efeito.Tipo.TRAVESSIA:
				continua = KitInvocadora.travessia(luta, e)
			Efeito.Tipo.ANEL:
				continua = KitDj.anel(luta, e)
			Efeito.Tipo.ECO:
				continua = KitDj.eco(luta, e)
			Efeito.Tipo.CAIXA:
				continua = KitDj.caixa(luta, e)
			Efeito.Tipo.ONDA:
				continua = KitRonin.onda(luta, e)
			Efeito.Tipo.TRILHA:
				continua = KitEntregadora.trilha(luta, e)
			Efeito.Tipo.PACOTE:
				continua = KitEntregadora.pacote(luta, e)
			Efeito.Tipo.ATALHO:
				continua = KitEntregadora.marca(luta, e)
			Efeito.Tipo.FRASCO:
				continua = KitMedica.frasco(luta, e)
			Efeito.Tipo.NUVEM:
				continua = KitMedica.nuvem(luta, e)
			Efeito.Tipo.SUCATA:
				continua = KitSucateiro.sucata(luta, e)
			Efeito.Tipo.PRENSA:
				continua = KitSucateiro.prensa(luta, e)
			Efeito.Tipo.CHUTE:
				continua = KitCapoeirista.chute(luta, e)
			Efeito.Tipo.BOCA:
				continua = KitMaldita.boca(luta, e)
			Efeito.Tipo.GLOBO:
				continua = KitMotoqueira.globo(luta, e)
			Efeito.Tipo.MASTRO:
				continua = KitVocalista.mastro(luta, e)
			Efeito.Tipo.MURO:
				continua = KitVocalista.muro(luta, e)
		if not continua or e.passos_restantes <= 0:
			luta.efeitos.erase(e)
			luta.avisar(Evento.Tipo.EFEITO_ACABOU, e.dono, e.posicao, e.raio, &"poca" if e.tipo == Efeito.Tipo.POCA else e.golpe.nome)
			if e.tipo == Efeito.Tipo.RAJADA and e.golpe.efeito_raio > 0.0 and not e.devolvido:
				pintar(luta, e.dono, e.golpe, e.posicao, e.golpe.efeito_raio)


## Pancada que cai de uma vez numa area redonda do chao. Diz se feriu alguem.
static func esmagar(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	var feriu := false
	ferir_quebraveis(luta, dono, e.posicao, e.raio, e.golpe.dano, e)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		var fora := Alvo.plano(alvo.posicao - e.posicao)
		if not alvo.vulneravel(luta.gerais) or fora.length() > e.raio + luta.gerais.raio_corpo or absf(alvo.posicao.y - e.posicao.y) > e.golpe.altura:
			continue
		var rumo := fora.normalized() if fora.length() > 0.05 else dono.direcao
		if Combate.atingir(luta, dono, alvo, e.golpe, alvo.posicao + Vector3.UP, rumo, e.golpe.dano) == Combate.Resultado.ACERTOU:
			feriu = true
	return feriu


static func toca(g: DadosGerais, onde: Vector3, raio: float, alvo: Lutador) -> bool:
	var baixo := alvo.posicao.y + g.raio_corpo
	var alto := alvo.posicao.y + g.altura_corpo - g.raio_corpo
	var perto := Vector3(alvo.posicao.x, clampf(onde.y, baixo, alto), alvo.posicao.z)
	return onde.distance_to(perto) <= raio + g.raio_corpo


static func _tiro(luta: Luta, e: Efeito) -> bool:
	e.posicao += e.velocidade / Movimento.PASSOS_POR_SEGUNDO
	var g := luta.gerais
	if Mapa.para_o_tiro(luta, e.posicao):
		return false
	var dono := luta.lutadores[e.dono]
	for t in luta.efeitos:
		if t.quebravel() and luta.ameaca(t, dono) and t.posicao.distance_to(ponto_do_tiro(e, t.posicao) - Vector3.UP * 0.7) < t.raio + e.raio:
			var dano := e.golpe.dano / e.golpe.batidas * dono.dados.fator_dano
			t.vida -= dano
			luta.avisar(Evento.Tipo.ACERTO, e.dono, e.posicao, dano, &"na_torreta")
			return false
	if e.golpe.cura > 0.0 and KitMedica.no_aliado(luta, e):
		return false
	for alvo in luta.inimigos_perto(dono, e.posicao):
		if alvo.vulneravel(g) and not KitCapoeirista.escapa(alvo) and toca(g, ponto_do_tiro(e, alvo.posicao), e.raio, alvo):
			return _chegou(luta, e, dono, alvo)
	return true


## O tiro encostou em `alvo`. Falso se ele acaba aqui.
static func _chegou(luta: Luta, e: Efeito, dono: Lutador, alvo: Lutador) -> bool:
	var ponto := ponto_do_tiro(e, alvo.posicao)
	if e.golpe.limite > 0 and e.salva.size() > e.golpe.limite:
		return true
	if KitMotoqueira.roda_segura(luta, e, alvo):
		return false
	if e.golpe.continuo and alvo.estado != Lutador.Estado.DEFENDENDO and not alvo.aparando():
		Combate.dano_continuo(luta, dono, alvo, e.golpe.dano, e.golpe.nome)
		return false
	var rumo := Vector3(e.velocidade.x, 0, e.velocidade.z).normalized()
	match Combate.atingir(luta, dono, alvo, e.golpe, ponto, rumo, e.golpe.dano / e.golpe.batidas, not e.salva[0]):
		Combate.Resultado.APARADO:
			# As cartas que chegam juntas voltam num parry so, e continuam sendo um acerto.
			var salva := e.salva
			devolver(luta, e, alvo, dono)
			for x in luta.efeitos:
				if x.leque and is_same(x.salva, salva) and x.posicao.distance_to(ponto) < PARRY_DO_LEQUE:
					devolver(luta, x, alvo, dono)
					x.salva = e.salva
			return true
		Combate.Resultado.ACERTOU:
			e.salva[0] = true
			if e.golpe.limite > 0:
				e.salva.append(true)
			if dono.golpe_atual == e.golpe:
				dono.conectou = true
	return false


## Um tiro largo pega em qualquer ponto da lamina: o mais perto do alvo.
static func ponto_do_tiro(e: Efeito, alvo: Vector3) -> Vector3:
	if e.golpe.meia_largura <= 0.0:
		return e.posicao
	var lado := Vector3(-e.velocidade.z, 0, e.velocidade.x).normalized()
	return e.posicao + lado * clampf((alvo - e.posicao).dot(lado), -e.golpe.meia_largura, e.golpe.meia_largura)


## O tiro aparado troca de dono e volta com alcance para chegar.
static func devolver(luta: Luta, e: Efeito, novo: Lutador, atirou: Lutador) -> void:
	e.dono = novo.indice
	e.salva = [false]
	e.devolvido = true
	e.idade = 0
	var mira := atirou.posicao + Vector3.UP * e.golpe.altura - e.posicao
	e.velocidade = mira.normalized() * e.golpe.velocidade_tiro
	e.passos_restantes = _passos(e.golpe, mira.length() + 3.0)
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, e.raio, e.golpe.nome)


## Um passo do voo em arco. Verdadeiro se ja esta no chao.
static func cair_em_arco(luta: Luta, e: Efeito) -> bool:
	var chao := Mapa.chao(luta, e.posicao, e.posicao.y + maxf(0.0, -e.velocidade.y) / Movimento.PASSOS_POR_SEGUNDO)
	if e.posicao.y > chao or e.velocidade.y > 0.0:
		e.velocidade.y -= luta.gerais.gravidade / Movimento.PASSOS_POR_SEGUNDO
		e.posicao = Mapa.dentro(luta, e.posicao + e.velocidade / Movimento.PASSOS_POR_SEGUNDO)
	if e.posicao.y <= chao:
		e.posicao.y = chao
		e.velocidade = Vector3.ZERO
		return true
	return false


## Voa em arco, para no chao e explode no fim do estopim.
static func _lata(luta: Luta, e: Efeito) -> void:
	cair_em_arco(luta, e)
	if e.passos_restantes > 0:
		return
	var dono := luta.lutadores[e.dono]
	pintar(luta, e.dono, e.golpe, e.posicao, e.golpe.efeito_raio)
	ferir_quebraveis(luta, dono, e.posicao, e.raio, e.golpe.dano)
	for alvo in luta.inimigos_perto(dono, e.posicao):
		if not alvo.vulneravel(luta.gerais) or not toca(luta.gerais, e.posicao, e.raio, alvo):
			continue
		var fora := Vector3(alvo.posicao.x - e.posicao.x, 0, alvo.posicao.z - e.posicao.z)
		var rumo := fora.normalized() if fora.length() > 0.05 else dono.direcao
		Combate.atingir(luta, dono, alvo, e.golpe, e.posicao + Vector3.UP * 0.7, rumo, e.golpe.dano)


static func _pedra(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	if e.idade <= e.golpe.preparo:
		# Quem leva um golpe durante o aviso perde a pedra.
		return dono.golpe_atual == e.golpe
	if e.idade == e.golpe.preparo + 1:
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, e.dono, e.posicao, e.raio, &"terra_subiu")
	if e.acertou:
		return true
	var g := luta.gerais
	for alvo in luta.inimigos_perto(dono, e.posicao):
		var plano := Vector2(alvo.posicao.x - e.posicao.x, alvo.posicao.z - e.posicao.z)
		if plano.length() > e.raio + g.raio_corpo or absf(alvo.posicao.y - e.posicao.y) > KitElementos.ALTURA_DA_PEDRA or not alvo.vulneravel(g):
			continue
		e.acertou = true
		var r := Combate.atingir(luta, dono, alvo, e.golpe, e.posicao + Vector3.UP * 0.6, dono.direcao, e.golpe.dano)
		if r == Combate.Resultado.ACERTOU and dono.golpe_atual == e.golpe:
			dono.conectou = true
	if e.acertou:
		ferir_quebraveis(luta, dono, e.posicao, e.raio, e.golpe.dano)
	return true


## Quem caiu com a luta em andamento leva o que deixou na arena.
static func levar_embora(luta: Luta, l: Lutador) -> void:
	for e: Efeito in luta.efeitos.duplicate():
		if e.dono == l.indice:
			luta.efeitos.erase(e)
			luta.avisar(Evento.Tipo.EFEITO_ACABOU, e.dono, e.posicao, e.raio, &"poca" if e.tipo == Efeito.Tipo.POCA else e.golpe.nome)


static func _passos(p: DadosPoder, metros: float) -> int:
	return ceili(metros / p.velocidade_tiro * Movimento.PASSOS_POR_SEGUNDO)
