class_name BotPoderes
extends RefCounted
## Leitura dos poderes para o bot: qual usar agora e do que fugir. Nao guarda nada nem altera a luta.

const FOLGA := 0.25
const LONGE_PARA_JOGAR := 6.0
const PERTO_DA_TINTA := 5.0
## Parte do alcance do buraco em que vale fugir; mais para fora ele quase nao puxa.
const BEIRA_DO_BURACO := 0.8
## Raiva com que vale virar fera, e a que resta quando ja vale voltar sem ficar aberta.
const RAIVA_BOA := 55.0
const RAIVA_NO_FIM := 7.0
const PERTO_DO_BURACO := 2.8
## Parte da vida que o Vocalista nao gasta, e passos em que o pedestal esquecido ja volta sozinho.
const GUARDA_VIDA := 0.22
const PEDESTAL_VOLTANDO := 40
## Folga alem do raio do cavalo de pau em que ainda vale frear.
const ESCAPOU := 0.2
const PERTO_DO_RASTRO := 1.1
const MARCA_SUMINDO := 50
## Abaixo desta parte da vida um aliado merece remedio.
const FERIDO := 0.75
const ESTOUROS := [&"drop", &"cravada", &"expressa", &"overdose"]
## Em linha reta: sai para o lado.
const LINHAS := [&"mil_cortes", &"investida"]
## Defender nao adianta: so saindo de perto.
const AGARRA := [&"agarrao"]


## Poder pronto que serve para essa distancia, ou NENHUMA. Se houver varios, sorteia.
static func servir(luta: Luta, eu: Lutador, distancia: float, em_combo: bool, rng: RandomNumberGenerator) -> Comando.Acao:
	var opcoes: Array[int] = []
	for i in eu.dados.poderes.size():
		var p := eu.dados.poderes[i]
		var acao := (Comando.Acao.PODER_1 + i) as Comando.Acao
		var alcanca := p.bot_combo if em_combo else _na_faixa(p, distancia)
		if p.nome == &"atalho" and KitEntregadora.marca_de(luta, eu.indice):
			alcanca = vale_voltar(luta, eu)
		if p.nome == &"pedestal" and KitVocalista.mastro_de(luta, eu.indice):
			alcanca = vale_chamar(luta, eu)
		if p.custo > 0.0 and eu.vida - p.custo < eu.vida_maxima * GUARDA_VIDA:
			continue
		if p.nome == &"ima" and not em_combo:
			alcanca = alcanca or sucata_no_caminho(luta, eu)
		if p.nome == &"rasteira" and luta.inimigo_de(eu).no_ar():
			continue
		if p.nome == &"surto" and eu.furia < RAIVA_BOA:
			continue
		if p.nome == &"voltar" and eu.furia > RAIVA_NO_FIM:
			continue
		if alcanca and Poder.pode(luta, eu, acao):
			if p.nome in [&"surto", &"voltar"]:
				return acao
			if p.nome == &"meia_lua" and guarda_velha(luta, eu):
				return acao
			opcoes.append(acao)
	if opcoes.is_empty():
		return Comando.Acao.NENHUMA
	return opcoes[rng.randi_range(0, opcoes.size() - 1)] as Comando.Acao


## Tiro que cura pronto e um aliado ferido no alcance: quem e, e qual botao. Vazio se nao ha.
static func socorro(luta: Luta, eu: Lutador) -> Array[int]:
	for i in eu.dados.poderes.size():
		var p := eu.dados.poderes[i]
		if p.cura <= 0.0 or not Poder.pode(luta, eu, (Comando.Acao.PODER_1 + i) as Comando.Acao):
			continue
		for x in luta.lutadores:
			if x != eu and not luta.hostis(eu, x) and x.de_pe() and x.vida < x.vida_maxima * FERIDO and eu.posicao.distance_to(x.posicao) < p.distancia * 0.8:
				return [x.indice, Comando.Acao.PODER_1 + i]
	return []


## Chamando agora, alguma peca dele passa por dentro do inimigo?
static func sucata_no_caminho(luta: Luta, eu: Lutador) -> bool:
	var ele := luta.inimigo_de(eu)
	var largo := luta.gerais.raio_corpo + FOLGA * 2.0
	for e in KitSucateiro.no_chao(luta, eu.indice):
		if _plano(Geometry3D.get_closest_point_to_segment(ele.posicao, eu.posicao, e.posicao) - ele.posicao).length() < largo:
			return true
	return false


## O inimigo esta atras da defesa ha tempo bastante para a meia-lua quebrar?
static func guarda_velha(luta: Luta, eu: Lutador) -> bool:
	var ele := luta.inimigo_de(eu)
	return ele.estado == Lutador.Estado.DEFENDENDO and ele.passos_no_estado > KitCapoeirista.SEGURADA


## Au pronto para um tiro que chega em `falta` passos passar por dentro, ou NENHUMA.
static func giro_pronto(luta: Luta, eu: Lutador, falta: int) -> Comando.Acao:
	for i in eu.dados.poderes.size():
		var p := eu.dados.poderes[i]
		var acao := (Comando.Acao.PODER_1 + i) as Comando.Acao
		if p.nome == &"au" and falta >= 2 and falta < p.preparo + p.ativo / 2.0 and Poder.pode(luta, eu, acao):
			return acao
	return Comando.Acao.NENHUMA


## Roda levantada a tempo de um tiro que chega em `falta` passos, ou NENHUMA.
static func roda_pronta(luta: Luta, eu: Lutador, falta: int) -> Comando.Acao:
	for i in eu.dados.poderes.size():
		var p := eu.dados.poderes[i]
		var acao := (Comando.Acao.PODER_1 + i) as Comando.Acao
		if p.nome == &"empinada" and falta >= 3 and falta < p.preparo + p.ativo / 2.0 and not eu.no_ar() and Poder.pode(luta, eu, acao):
			return acao
	return Comando.Acao.NENHUMA


## Na moto: vai atras dele, e freia se ele ficou do lado ou para tras.
static func dirigir(luta: Luta, eu: Lutador, c: Comando) -> void:
	var ate := _plano(luta.inimigo_de(eu).posicao - eu.posicao)
	c.mover = Vector2(ate.x, ate.z).normalized()
	var freio := (eu.golpe_atual as DadosPoder).filho
	if ate.length() < freio.raio + ESCAPOU and ate.normalized().dot(eu.direcao) < 0.5:
		c.apertar(Comando.Acao.PODER_1)


## Para onde o laco joga: em cima de outro inimigo ou numa parede perto; senao, para os pes dela.
static func lado_do_laco(luta: Luta, eu: Lutador) -> Vector2:
	var ele := luta.inimigo_de(eu)
	for x in luta.inimigos_de(eu):
		if x != ele and _plano(x.posicao - ele.posicao).length() < LONGE_PARA_JOGAR:
			return _direcao(ele.posicao, x.posicao)
	for i in 8:
		var rumo := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0)
		var onde := ele.posicao + rumo * 3.0
		if Mapa.bate(luta, onde + Vector3.UP, 0.1) if luta.config.mapa else onde.length() > luta.gerais.raio_arena:
			return Vector2(rumo.x, rumo.z)
	return Vector2.ZERO


## Para onde sair de uma area. Do chute da roda, de lado, para onde sobra roda; do resto, para longe do meio.
static func saida(luta: Luta, eu: Lutador, area: Efeito) -> Vector2:
	if area.tipo == Efeito.Tipo.MURO:
		var ponta := area.direcao if (eu.posicao - area.posicao).dot(area.direcao) >= 0.0 else -area.direcao
		return Vector2(ponta.x, ponta.z)
	if area.tipo != Efeito.Tipo.CHUTE:
		return Vector2(eu.posicao.x - area.posicao.x, eu.posicao.z - area.posicao.z)
	var lado := _direcao(luta.lutadores[area.dono].posicao, area.posicao).orthogonal()
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.RODA and e.dono == area.dono and lado.dot(_direcao(eu.posicao, e.posicao)) < 0.0:
			return -lado
	return lado


## Marca no chao: vale voltar se o corte pega o inimigo, ou se ela esta para sumir.
static func vale_voltar(luta: Luta, eu: Lutador) -> bool:
	var m := KitEntregadora.marca_de(luta, eu.indice)
	return m != null and (m.passos_restantes < MARCA_SUMINDO or Efeitos.na_linha(luta, eu.posicao, m.posicao, m.golpe.filho, luta.inimigo_de(eu)))


## Pedestal fincado: vale chamar se ele vem por dentro do inimigo, ou se ja ia voltar.
static func vale_chamar(luta: Luta, eu: Lutador) -> bool:
	var m := KitVocalista.mastro_de(luta, eu.indice)
	if m == null or m.fase != KitVocalista.Mastro.FINCADO:
		return false
	return m.passos_restantes < PEDESTAL_VOLTANDO or Efeitos.na_linha(luta, eu.posicao, m.posicao, m.golpe.filho, luta.inimigo_de(eu))


## Dado que da para jogar no meio do golpe de agora, ou NENHUMA.
static func dado_junto(luta: Luta, eu: Lutador) -> Comando.Acao:
	for i in eu.dados.poderes.size():
		var acao := (Comando.Acao.PODER_1 + i) as Comando.Acao
		if Poder.em_paralelo(eu, acao) and Poder.pode(luta, eu, acao):
			return acao
	return Comando.Acao.NENHUMA


static func especial_serve(luta: Luta, eu: Lutador, distancia: float) -> bool:
	if not Especial.pode(luta, eu):
		return false
	var p := especial_que_sai(luta, eu)
	var dono := eu.indice if p == eu.dados.especial else KitTinta.QUALQUER
	var na_tinta := p.nome == &"explosao_tinta" and KitTinta.cobertura(luta, dono, luta.inimigo_de(eu).posicao) > 0.4
	return na_tinta or _na_faixa(p, distancia)


## A boca demora a fechar: quem joga bem aproveita para erguer o inimigo, que cai dentro dela.
static func boca_pronta(luta: Luta, eu: Lutador) -> bool:
	return eu.dados.especial != null and eu.dados.especial.nome == &"fome" and Especial.pode(luta, eu)


## O dele, ou o do outro se for roubo: e do alcance desse que o bot precisa saber.
static func especial_que_sai(luta: Luta, eu: Lutador) -> DadosPoder:
	var meu := eu.dados.especial
	return luta.inimigo_de(eu).dados.especial if meu.nome == &"roubo" else meu


## Sem atacar: para onde a tinta no chao manda ir. Zero se tanto faz.
static func rumo_pela_tinta(luta: Luta, eu: Lutador) -> Vector2:
	var ele := luta.inimigo_de(eu)
	if eu.dados.passiva == &"tinta_fresca" and not KitTinta.sobre(luta, eu.indice, eu.posicao):
		var minha := KitTinta.mais_perto(luta, eu.indice, eu.posicao)
		if minha and minha.posicao.distance_to(eu.posicao) < PERTO_DA_TINTA:
			return _direcao(eu.posicao, minha.posicao)
	if ele.dados.passiva == &"tinta_fresca" and KitTinta.sobre(luta, ele.indice, eu.posicao):
		var dele := KitTinta.mais_perto(luta, ele.indice, eu.posicao)
		var fora := _direcao(dele.posicao, eu.posicao)
		return fora if fora != Vector2.ZERO else Vector2.RIGHT
	return Vector2.ZERO


## Torreta ou fera do inimigo ja vista que esta mais perto do que ele.
static func torreta_no_caminho(luta: Luta, eu: Lutador, distancia: float, atraso: int) -> Efeito:
	for e in luta.efeitos:
		if e.quebravel() and luta.ameaca(e, eu) and e.idade >= atraso:
			if _plano(e.posicao - eu.posicao).length() < distancia + 0.5:
				return e
	return null


## Pedra que vai subir debaixo dele e que ja deu tempo de ver.
static func pedra_embaixo(luta: Luta, eu: Lutador, atraso: int) -> Efeito:
	for e in luta.efeitos:
		if e.tipo != Efeito.Tipo.PEDRA or not luta.ameaca(e, eu) or e.idade < atraso or e.acertou:
			continue
		if _plano(eu.posicao - e.posicao).length() < e.raio + luta.gerais.raio_corpo + FOLGA:
			return e
	return null


## Explosao que vai sair debaixo dele, ou buraco que ja o puxa, visto ha tempo de reagir.
static func area_perigosa(luta: Luta, eu: Lutador, atraso: int) -> Efeito:
	for e in luta.efeitos:
		if not luta.ameaca(e, eu) or e.idade < atraso:
			continue
		var longe := _plano(eu.posicao - e.posicao).length()
		if e.tipo == Efeito.Tipo.MURO and longe < KitVocalista.LONGE and KitVocalista.no_caminho(luta, e, eu.posicao, FOLGA):
			return e
		if e.tipo == Efeito.Tipo.PACOTE and e.fase == KitEntregadora.Pacote.NO_CHAO and longe < e.golpe.filho.raio + luta.gerais.raio_corpo + FOLGA:
			return e
		if e.tipo == Efeito.Tipo.PRENSA and e.idade > KitSucateiro.SEGUE and longe < e.raio + luta.gerais.raio_corpo + FOLGA:
			return e
		if (e.tipo in [Efeito.Tipo.CHUTE, Efeito.Tipo.BOCA] or e.tipo == Efeito.Tipo.GLOBO and e.fase == KitMotoqueira.Globo.MARCA) and longe < e.raio + luta.gerais.raio_corpo + FOLGA:
			return e
		if e.tipo == Efeito.Tipo.EXPLOSAO and longe < e.raio + luta.gerais.raio_corpo + FOLGA:
			return e
		if e.tipo == Efeito.Tipo.NUVEM and longe < e.raio + FOLGA and KitMedica.na_nuvem(luta, e, eu):
			return e
		if e.tipo == Efeito.Tipo.BURACO and longe < e.golpe.distancia * BEIRA_DO_BURACO:
			return e
	return null


## Da para sair dela andando, ou so com um dash?
static func pede_dash(luta: Luta, eu: Lutador, area: Efeito) -> bool:
	var longe := _plano(eu.posicao - area.posicao).length()
	if area.tipo == Efeito.Tipo.NUVEM:
		return false
	if area.tipo == Efeito.Tipo.MURO:
		var resta := KitVocalista.METADE + luta.gerais.raio_corpo + FOLGA - absf((eu.posicao - area.posicao).dot(area.direcao))
		return resta > (area.passos_restantes - KitVocalista.CORRE) * eu.corrida(luta.gerais) / Movimento.PASSOS_POR_SEGUNDO
	if area.tipo == Efeito.Tipo.BURACO:
		return longe < PERTO_DO_BURACO
	if area.tipo in [Efeito.Tipo.PRENSA, Efeito.Tipo.CHUTE, Efeito.Tipo.BOCA, Efeito.Tipo.GLOBO]:
		return area.raio + luta.gerais.raio_corpo + FOLGA - longe > area.passos_restantes * eu.corrida(luta.gerais) / Movimento.PASSOS_POR_SEGUNDO
	if area.tipo == Efeito.Tipo.PACOTE:
		return area.golpe.filho.raio + luta.gerais.raio_corpo + FOLGA - longe > area.passos_restantes * eu.corrida(luta.gerais) / Movimento.PASSOS_POR_SEGUNDO
	var falta := area.raio + luta.gerais.raio_corpo + FOLGA - longe
	return falta > (area.golpe.preparo - area.idade) * eu.corrida(luta.gerais) / Movimento.PASSOS_POR_SEGUNDO


## O tiro inimigo ja visto que chega primeiro: em quantos passos (-1 se nenhum), e se da para aparar.
static func tiro_chegando(luta: Luta, eu: Lutador, atraso: int) -> Array:
	var menor := -1
	var aparavel := true
	for e in luta.efeitos:
		var bote := _bote_chega_em(luta, eu, e, atraso)
		if bote >= 0 and (menor < 0 or bote < menor):
			menor = bote
			aparavel = e.golpe.filho.aparavel
		if e.tipo == Efeito.Tipo.ECO and e.numero == eu.indice and luta.ameaca(e, eu) and e.idade >= atraso and (menor < 0 or e.passos_restantes < menor):
			menor = e.passos_restantes
			aparavel = e.golpe.aparavel
		if e.tipo == Efeito.Tipo.PACOTE and e.fase != KitEntregadora.Pacote.VOANDO:
			if e.fase == KitEntregadora.Pacote.GRUDADO and e.numero == eu.indice and luta.ameaca(e, eu) and (menor < 0 or e.passos_restantes < menor):
				menor = e.passos_restantes
				aparavel = e.golpe.filho.aparavel
			continue
		if not e.tipo in [Efeito.Tipo.RAJADA, Efeito.Tipo.ONDA, Efeito.Tipo.PACOTE, Efeito.Tipo.SUCATA, Efeito.Tipo.MASTRO] or e.golpe.continuo or not luta.ameaca(e, eu) or e.idade < atraso or eu.indice in e.feridos:
			continue
		var ate := _plano(eu.posicao - e.posicao)
		var rumo := _plano(e.velocidade)
		var por_passo := rumo.length() / Movimento.PASSOS_POR_SEGUNDO
		var frente := ate.dot(rumo.normalized())
		var toque := e.raio + luta.gerais.raio_corpo
		var largura := maxf(e.raio, e.golpe.meia_largura) + luta.gerais.raio_corpo
		if por_passo <= 0.0 or frente < 0.0 or absf(ate.cross(rumo.normalized()).y) > largura:
			continue
		var falta := maxi(0, int((frente - toque) / por_passo))
		if menor < 0 or falta < menor:
			menor = falta
			aparavel = e.golpe.aparavel
	return [menor, aparavel]


## Rastro queimando logo a frente de quem anda para `rumo`, ja visto.
static func rastro_a_frente(luta: Luta, eu: Lutador, rumo: Vector2, atraso: int) -> bool:
	if rumo.length() < 0.1:
		return false
	var para := Vector3(rumo.x, 0, rumo.y).normalized()
	for e in luta.efeitos:
		if e.tipo != Efeito.Tipo.TRILHA or e.idade < atraso or not luta.ameaca(e, eu) or absf(e.posicao.y - eu.posicao.y) > 1.0:
			continue
		var ate := _plano(e.posicao - eu.posicao)
		var beira := ate.dot(para) - e.raio
		if beira > 0.0 and beira < PERTO_DO_RASTRO and absf(ate.cross(para).y) < e.raio:
			return true
	return false


## Anel no chao que vai passar por ele em poucos passos, ja visto. So os que da para pular.
static func anel_chegando(luta: Luta, eu: Lutador, atraso: int, passos: int) -> Efeito:
	for e in luta.efeitos:
		if e.tipo != Efeito.Tipo.ANEL or e.idade < atraso or not luta.ameaca(e, eu) or eu.indice in e.feridos or e.golpe.altura > 1.5:
			continue
		var falta := _plano(eu.posicao - e.posicao).length() - e.raio - KitDj.BORDA - luta.gerais.raio_corpo
		if falta < -KitDj.BORDA or absf(eu.posicao.y - e.posicao.y) > 1.2:
			continue
		if falta <= passos * e.golpe.velocidade_tiro / Movimento.PASSOS_POR_SEGUNDO and e.raio + falta < e.golpe.distancia:
			return e
	return null


## Inimiga caindo de um pulo com o chao dela perto deste bot: em quantos passos bate, ou -1.
static func pisao_chega_em(luta: Luta, eu: Lutador, atraso: int) -> int:
	for x in luta.inimigos_de(eu):
		if not KitCampea.pisando(x) or not x.no_ar() or x.velocidade.y > 0.0 or x.passos_no_estado < atraso:
			continue
		var falta := KitCampea.passos_ate_o_chao(luta, x)
		var onde := x.posicao + _plano(x.velocidade) * falta / Movimento.PASSOS_POR_SEGUNDO
		if _plano(eu.posicao - onde).length() < x.golpe_atual.raio + luta.gerais.raio_corpo + FOLGA:
			return falta
	return -1


## Segurando alguem: para onde jogar. No meio de outro inimigo se houver um perto, senao no muro mais proximo.
static func rumo_do_arremesso(luta: Luta, eu: Lutador) -> Vector2:
	for x in luta.inimigos_de(eu):
		var longe := _plano(x.posicao - eu.posicao).length()
		if x.indice != eu.segurando and longe < LONGE_PARA_JOGAR:
			return _direcao(eu.posicao, x.posicao)
	if luta.config.mapa == null:
		return _direcao(Vector3.ZERO, eu.posicao)
	for metros: float in [2.0, 4.0, 6.0]:
		for i in 8:
			var rumo := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0)
			if Mapa.bate(luta, eu.posicao + rumo * metros + Vector3.UP, 0.1):
				return Vector2(rumo.x, rumo.z)
	return Vector2.ZERO


## Inimigo preparando um estouro em volta dele, com este bot dentro.
static func estouro_perto(luta: Luta, eu: Lutador, atraso: int) -> Lutador:
	for x in luta.inimigos_de(eu):
		if not x.golpe_atual is DadosPoder or x.passos_no_estado < atraso or not x.golpe_atual.nome in ESTOUROS + LINHAS:
			continue
		var p := x.golpe_atual as DadosPoder
		if p.nome in LINHAS:
			if x.passos_no_estado <= p.preparo and perto_da_linha(eu, x, p.raio + luta.gerais.raio_corpo + FOLGA):
				return x
			continue
		if x.passos_no_estado <= p.preparo + p.batidas * p.intervalo and _plano(eu.posicao - x.posicao).length() < p.distancia + 1.0:
			return x
	return null


static func perto_da_linha(eu: Lutador, x: Lutador, largo: float) -> bool:
	return absf(_plano(eu.posicao - x.posicao).cross(x.direcao).y) < largo


## Inimigo ja visto numa postura que devolve golpes: melhor nao bater.
static func em_guarda(luta: Luta, eu: Lutador, atraso: int) -> bool:
	var x := luta.inimigo_de(eu)
	return x.golpe_atual != null and x.golpe_atual.nome == &"postura" and x.passos_no_estado >= atraso and x.passos_no_estado <= x.golpe_atual.preparo + x.golpe_atual.ativo


## Postura propria pronta para receber um golpe que ainda demora `falta` passos, ou NENHUMA.
static func guarda_pronta(luta: Luta, eu: Lutador, falta: int) -> Comando.Acao:
	for i in eu.dados.poderes.size():
		var p := eu.dados.poderes[i]
		var acao := (Comando.Acao.PODER_1 + i) as Comando.Acao
		if p.nome == &"postura" and falta >= p.preparo - 2 and Poder.pode(luta, eu, acao):
			return acao
	return Comando.Acao.NENHUMA


## Passos ate a fera que ja avisou morder, ou -1. O atraso conta do aviso.
static func _bote_chega_em(luta: Luta, eu: Lutador, e: Efeito, atraso: int) -> int:
	if e.tipo != Efeito.Tipo.FERA or e.fase != KitInvocadora.AVISO or e.na_fase < atraso or not luta.ameaca(e, eu):
		return -1
	var bote := e.golpe.filho
	if _plano(eu.posicao - e.posicao).length() > bote.distancia + bote.raio + luta.gerais.raio_corpo:
		return -1
	return bote.preparo - e.na_fase


static func _na_faixa(p: DadosPoder, distancia: float) -> bool:
	return distancia >= p.bot_de and distancia <= p.bot_ate


static func _plano(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)


static func _direcao(de: Vector3, ate: Vector3) -> Vector2:
	return Vector2(ate.x - de.x, ate.z - de.z).normalized()
