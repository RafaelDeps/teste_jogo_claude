class_name Bot
extends RefCounted
## Decide comandos como um jogador: ve o inimigo com atraso e as vezes erra. Nunca altera a luta.

enum Plano { ESPERAR, APROXIMAR, RODEAR, RECUAR, ATACAR, PESADO, SALTAR, INVESTIR, GUARDAR, APARAR, DERRUBAR, ENGANCHAR }

const PERTO := 2.3
const MEDIO := 6.0
const PASSOS_GUARDA := 16
## De onde um golpe comum preocupa.
const ALCANCE_COMUM := 3.6
## Com quantos passos de antecedencia ele aperta o parry ou se protege de um tiro: cai no meio da janela.
const ANTES_DO_GOLPE := 8
## Quanto o bot arrisca um parry no palpite quando esta de perto.
const PESO_APARAR := 60.0
## Chance de sair da frente com um dash. O que nao da para aparar tira vida ate na defesa.
const CHANCE_DE_FUGIR := 0.35
const CHANCE_DE_FUGIR_DO_PIOR := 0.6
const CHANCE_DERRUBAR := 0.55
const CHANCE_PROVOCAR := 0.12
## De longe, ou com o inimigo caido um pouco mais perto, da tempo de provocar.
const LONGE_PARA_PROVOCAR := 9.5
const CAIDO_PARA_PROVOCAR := 8.0
## Quanto a mais ele aposta em emendar outra arma quando a troca esta quente.
const OUSADIA_QUENTE := 0.3
## Vontade de chegar pela corrente, so de longe (de perto ela o deixa aberto), e quando pular de novo.
const PESO_CORRENTE := 26
const SUBIDA_ACABANDO := 4.0
## Parte da vontade de usar poder que vai para um dado no meio do golpe.
const CHANCE_DO_DADO := 0.3
## Com varios inimigos: de quanto em quanto tempo repensa, e quantos metros vale cada um que ja esta nele.
const PASSOS_NO_ALVO := 90
const GENTE_EM_CIMA := 4.0
const SORTE_DO_ALVO := 3.0
## Com quantos passos de antecedencia ele pula um anel.
const PASSOS_ANEL := 8
const PASSOS_NO_RASTRO := 40
## De quanto em quanto tempo pensa em socorrer um aliado.
const PASSOS_SOCORRO := 30


class Vista:
	extends RefCounted
	var posicao := Vector3.ZERO
	var estado := Lutador.Estado.LIVRE
	var passos := 0
	var preparo := 0
	var alcance := 0.0
	var aparavel := true
	## O golpe em si fere: nao planta nada nem estoura depois.
	var fere := true
	## Metros por passo do tiro ou da investida, ou 0 se bate parado.
	var rapidez := 0.0
	var agarra := false
	## Parado no meio de um combo, com um golpe ainda por vir.
	var pausando := false
	## Passo da luta em que o estado comecou: diferencia um golpe do outro.
	var inicio := -1


var dados: DadosBot
var _rng := RandomNumberGenerator.new()
var _fotos: Array[Vista] = []
var _alvo := -1
var _passos_do_alvo := 0
var _plano := Plano.ESPERAR
var _passos_plano := 0
var _guardando := 0
## Passos ate apertar o parry, ou -1.
var _parry_em := -1
var _parry_visto := -1
var _lado := 1.0
var _ataque_respondido := -1
var _golpe_emendado := -1
var _golpe_com_dado := -1
var _sinal_lido := -1
var _perigo_lido := -1
var _area_lida := -1
var _area_ignorada := false
var _anel_lido := -1
var _pisao_lido := -100
var _rastro_lido := -100
var _socorrendo := -1
var _socorro_lido := -100
var _estouro_lido := -1
var _estouro_ignorado := false
var _guarda_lida := -1
var _guarda_ignorada := false
var _pausa_lida := -1
var _combos := BotCombos.new()


func _init(d: DadosBot, semente: int) -> void:
	dados = d
	_rng.seed = semente


## O inimigo como o bot o enxerga agora, ou seja, no passado.
func visto() -> Vista:
	return _fotos[0] if not _fotos.is_empty() else Vista.new()


func decidir(luta: Luta, i: int) -> Comando:
	var eu := luta.lutadores[i]
	var alvo := _escolher_alvo(luta, eu)
	_fotografar(luta.inimigo_de(eu), luta.passo)
	var c := _escolher(luta, eu)
	c.alvo = alvo
	_pular_rastro(luta, eu, c)
	_socorrer(luta, eu, c)
	if eu.fera():
		_sem_defesa(luta, eu, c)
	Caminho.ajustar(luta, eu, c, _lado)
	return c


## Quem nao pode se defender anda de lado em vez de esperar, sai com um dash na hora em que apararia, e volta batendo.
func _sem_defesa(luta: Luta, eu: Lutador, c: Comando) -> void:
	var ate := luta.inimigo_de(eu).posicao - eu.posicao
	var lado := Vector2(ate.x, ate.z).orthogonal().normalized() * _lado
	if c.defender:
		c.defender = false
		c.mover = lado
	if c.acao != Comando.Acao.APARAR:
		return
	c.acao = Comando.Acao.NENHUMA
	c.mover = lado
	if eu.cargas_dash > 0:
		c.apertar(Comando.Acao.DASH)
		_mudar_plano(Plano.ATACAR, 30)


func _escolher(luta: Luta, eu: Lutador) -> Comando:
	var c := Comando.new()
	if luta.partida.fase != Partida.Fase.LUTANDO or luta.pausa > 0:
		return c
	var alvo := visto()
	var rumo := Vector2(alvo.posicao.x - eu.posicao.x, alvo.posicao.z - eu.posicao.z)
	if eu.segurando >= 0:
		c.mover = BotPoderes.rumo_do_arremesso(luta, eu)
		return c
	if KitMotoqueira.correndo(eu):
		if not _sorte(dados.erro):
			BotPoderes.dirigir(luta, eu, c)
		return c
	if eu.estado == Lutador.Estado.ATACANDO:
		if eu.golpe_atual.nome == &"laco":
			c.mover = BotPoderes.lado_do_laco(luta, eu)
		_emendar(luta, eu, rumo, c)
		if c.acao == Comando.Acao.NENHUMA:
			_jogar_junto(luta, eu, c)
		return c
	if _combos.pausando(eu):
		c.mover = rumo.normalized() * 0.4
		c.apertar(_combos.esperar(eu))
		return c
	if _fugir_de_efeito(luta, eu, c):
		return c
	if _parry_em >= 0:
		return _esperar_o_parry(eu, c)
	if _guardando > 0:
		_guardando -= 1
		c.defender = true
		return c
	if _respeitar_guarda(luta, eu, rumo, c):
		return c
	if _responder_ataque(luta, eu, alvo, rumo, c):
		return c
	if _no_meio_do_combo(luta, eu, alvo) or _ler_pausa(eu, alvo, rumo, c):
		return c
	if _punir_erro(luta, eu, alvo, rumo, c):
		return c
	_ler_sinal(eu, alvo, rumo.length())
	_passos_plano -= 1
	if _passos_plano <= 0:
		if _provocar(eu, alvo, rumo.length(), c):
			return c
		if _usar_poder(luta, eu, alvo, rumo.length(), c):
			return c
		_planejar(luta, eu, alvo, rumo.length())
	_seguir_plano(luta, eu, rumo, c)
	return c


## Com um inimigo so, nem pensa. Com varios, prefere quem esta perto e com menos gente em cima.
func _escolher_alvo(luta: Luta, eu: Lutador) -> int:
	if luta.lutadores.size() == 2:
		return Comando.SOZINHO
	_passos_do_alvo -= 1
	if _passos_do_alvo > 0 and Alvo.vale(luta, eu, _alvo):
		return _alvo
	_passos_do_alvo = PASSOS_NO_ALVO + _rng.randi_range(0, PASSOS_NO_ALVO)
	var menor := INF
	var antes := _alvo
	for x in luta.inimigos_de(eu):
		if not Alvo.vale(luta, eu, x.indice):
			continue
		var peso := eu.posicao.distance_to(x.posicao) + _rng.randf() * SORTE_DO_ALVO
		for outro in luta.lutadores:
			if outro != eu and outro.de_pe() and outro.alvo == x.indice and luta.hostis(outro, x):
				peso += GENTE_EM_CIMA
		if peso < menor:
			menor = peso
			_alvo = x.indice
	if _alvo != antes:
		_fotos.clear()
	return _alvo


## Viu o golpe cedo: segura a defesa e aperta quando ele estiver chegando.
func _esperar_o_parry(eu: Lutador, c: Comando) -> Comando:
	if not eu.estado in [Lutador.Estado.LIVRE, Lutador.Estado.DEFENDENDO]:
		_parry_em = -1
		return c
	_parry_em -= 1
	c.defender = _parry_em >= 0
	if _parry_em < 0:
		c.apertar(Comando.Acao.APARAR)
	return c


## Parry errado deixa aberto: bate se o golpe chegar depois da janela e antes de ele se fechar. Uma leitura por parry.
func _punir_erro(luta: Luta, eu: Lutador, alvo: Vista, rumo: Vector2, c: Comando) -> bool:
	if _combos.fora_do_ritmo(luta, eu):
		return false
	if alvo.estado != Lutador.Estado.APARANDO or alvo.inicio == _parry_visto or eu.estado != Lutador.Estado.LIVRE or eu.no_ar():
		return false
	var g := luta.gerais
	var agora := alvo.passos + dados.atraso
	for par: Array in [[Comando.Acao.PESADO, eu.dados.pesado, PERTO + 0.3], [Comando.Acao.LEVE, eu.dados.leves[0], PERTO]]:
		var chega: int = agora + (par[1] as DadosGolpe).preparo + 1
		if rumo.length() < par[2] and chega > g.parry_janela and chega <= g.parry_janela + g.parry_erro:
			_parry_visto = alvo.inicio
			if _sorte(dados.erro):
				return false
			c.mover = rumo.normalized()
			_apertar_e_replanejar(c, par[0])
			return true
	return false


func _fotografar(inimigo: Lutador, passo: int) -> void:
	var v := Vista.new()
	v.posicao = inimigo.posicao
	v.estado = inimigo.estado
	v.passos = inimigo.passos_no_estado
	v.pausando = Combos.esperando(inimigo)
	if inimigo.golpe_atual:
		var poder := inimigo.golpe_atual as DadosPoder
		v.preparo = inimigo.golpe_atual.preparo
		v.aparavel = inimigo.golpe_atual.aparavel
		if poder:
			v.fere = poder.dano > 0.0 and (poder.velocidade_tiro > 0.0 or poder.estopim == 0)
			v.rapidez = 0.0 if poder.nome == &"gutural" else poder.velocidade_tiro / Movimento.PASSOS_POR_SEGUNDO if poder.velocidade_tiro > 0.0 else poder.distancia / poder.ativo
		v.agarra = inimigo.golpe_atual.nome in BotPoderes.AGARRA
		# O dado em si nao fere ninguem.
		var proprio := poder as DadosAssinatura
		if proprio:
			v.fere = true
			v.rapidez = 0.0
			v.alcance = maxf(ALCANCE_COMUM, proprio.distancia + proprio.alcance + proprio.avanco + proprio.raio)
			_guardar_foto(v, inimigo, passo)
			return
		v.alcance = 0.0 if poder is DadosDado else maxf(ALCANCE_COMUM, poder.distancia if poder else 0.0)
	_guardar_foto(v, inimigo, passo)


func _guardar_foto(v: Vista, inimigo: Lutador, passo: int) -> void:
	v.inicio = passo - inimigo.passos_no_estado
	_fotos.append(v)
	while _fotos.size() > dados.atraso + 1:
		_fotos.pop_front()


## Sai de cima da pedra e se protege do tiro. Uma tentativa por ameaca.
func _fugir_de_efeito(luta: Luta, eu: Lutador, c: Comando) -> bool:
	if eu.estado != Lutador.Estado.LIVRE:
		return false
	if _sair_da_area(luta, eu, c) or _pular_anel(luta, eu, c) or _pular_pisao(luta, eu, c) or _fugir_do_estouro(luta, eu, c):
		return true
	var pedra := BotPoderes.pedra_embaixo(luta, eu, dados.atraso)
	if pedra:
		var nasceu := luta.passo - pedra.idade
		if nasceu == _perigo_lido:
			return false
		_perigo_lido = nasceu
		if _sorte(dados.erro):
			return false
		var fora := eu.posicao - pedra.posicao
		var saida := Vector2(fora.x, fora.z)
		c.mover = saida.normalized() if saida.length() > 0.1 else Vector2(_lado, 0)
		if eu.cargas_dash > 0:
			c.apertar(Comando.Acao.DASH)
		return true
	var tiro := BotPoderes.tiro_chegando(luta, eu, dados.atraso)
	var falta: int = tiro[0]
	var giro := BotPoderes.giro_pronto(luta, eu, falta)
	if giro != Comando.Acao.NENHUMA and luta.passo - _perigo_lido >= PASSOS_GUARDA:
		_perigo_lido = luta.passo
		if _sorte(dados.poder) and not _sorte(dados.erro):
			c.mover = Vector2(eu.direcao.x, eu.direcao.z)
			_apertar_e_replanejar(c, giro)
			return true
	var roda := BotPoderes.roda_pronta(luta, eu, falta)
	if roda != Comando.Acao.NENHUMA and luta.passo - _perigo_lido >= PASSOS_GUARDA:
		_perigo_lido = luta.passo
		if _sorte(dados.poder) and not _sorte(dados.erro):
			_apertar_e_replanejar(c, roda)
			return true
	if falta < 0 or falta > ANTES_DO_GOLPE or _guardando > 0 or eu.no_ar():
		return false
	if luta.passo - _perigo_lido < PASSOS_GUARDA:
		return false
	_perigo_lido = luta.passo
	if _sorte(dados.erro):
		return false
	if tiro[1] and _sorte(dados.parry):
		c.apertar(Comando.Acao.APARAR)
		return true
	_guardando = PASSOS_GUARDA
	c.defender = true
	return true


## Anda para fora de uma explosao ou de um buraco; se nao der tempo, usa o dash.
func _sair_da_area(luta: Luta, eu: Lutador, c: Comando) -> bool:
	var area := BotPoderes.area_perigosa(luta, eu, dados.atraso)
	if area == null:
		return false
	var nasceu := luta.passo - area.idade
	if nasceu != _area_lida:
		_area_lida = nasceu
		_area_ignorada = _sorte(dados.erro)
	if _area_ignorada:
		return false
	var fora := BotPoderes.saida(luta, eu, area)
	c.mover = fora.normalized() if fora.length() > 0.1 else Vector2(_lado, 0)
	if eu.cargas_dash > 0 and BotPoderes.pede_dash(luta, eu, area):
		c.apertar(Comando.Acao.DASH)
	return true


## O grave passa rente ao chao: pula na hora. Uma tentativa por anel.
func _pular_anel(luta: Luta, eu: Lutador, c: Comando) -> bool:
	if eu.no_ar() or eu.pulos_restantes <= 0:
		return false
	var anel := BotPoderes.anel_chegando(luta, eu, dados.atraso, PASSOS_ANEL)
	if anel == null or luta.passo - anel.idade == _anel_lido:
		return false
	_anel_lido = luta.passo - anel.idade
	if _sorte(dados.erro):
		return false
	c.apertar(Comando.Acao.PULO)
	return true


## Ela cai batendo o pe: pula um instante antes. Uma tentativa por pisao.
func _pular_pisao(luta: Luta, eu: Lutador, c: Comando) -> bool:
	if eu.no_ar() or eu.pulos_restantes <= 0:
		return false
	var falta := BotPoderes.pisao_chega_em(luta, eu, dados.atraso)
	if falta < 0 or falta > PASSOS_ANEL or luta.passo - _pisao_lido < 60:
		return false
	_pisao_lido = luta.passo
	if _sorte(dados.erro):
		return false
	c.apertar(Comando.Acao.PULO)
	return true


## Rastro no caminho: passa por cima com um pulo. Uma tentativa por travessia.
func _pular_rastro(luta: Luta, eu: Lutador, c: Comando) -> void:
	if eu.estado != Lutador.Estado.LIVRE or eu.no_ar() or c.acao != Comando.Acao.NENHUMA or luta.passo - _rastro_lido < PASSOS_NO_RASTRO:
		return
	if not BotPoderes.rastro_a_frente(luta, eu, c.mover, dados.atraso):
		return
	_rastro_lido = luta.passo
	if not _sorte(dados.erro):
		c.apertar(Comando.Acao.PULO)


## Solta a mira do inimigo e atira o remedio no aliado, ate ele sair da mao.
func _socorrer(luta: Luta, eu: Lutador, c: Comando) -> void:
	if luta.lutadores.size() == 2:
		return
	if _socorrendo >= 0 and eu.estado != Lutador.Estado.ATACANDO:
		_socorrendo = -1
	if _socorrendo < 0:
		if eu.estado != Lutador.Estado.LIVRE or c.defender or luta.passo - _socorro_lido < PASSOS_SOCORRO:
			return
		_socorro_lido = luta.passo
		var quem := BotPoderes.socorro(luta, eu)
		if quem.is_empty() or _sorte(dados.erro):
			return
		_socorrendo = quem[0]
		c.apertar(quem[1] as Comando.Acao)
	c.alvo = Comando.SOLTO
	c.olhar = luta.lutadores[_socorrendo].posicao - eu.posicao


func _fugir_do_estouro(luta: Luta, eu: Lutador, c: Comando) -> bool:
	var ele := BotPoderes.estouro_perto(luta, eu, dados.atraso)
	if ele == null:
		return false
	var nasceu := luta.passo - ele.passos_no_estado
	if nasceu != _estouro_lido:
		_estouro_lido = nasceu
		_estouro_ignorado = _sorte(dados.erro)
	if _estouro_ignorado:
		return false
	var fora := Vector2(eu.posicao.x - ele.posicao.x, eu.posicao.z - ele.posicao.z)
	c.mover = fora.normalized() if fora.length() > 0.1 else Vector2(_lado, 0)
	if (ele.golpe_atual as DadosPoder).nome in BotPoderes.LINHAS:
		var lado := Vector2(-ele.direcao.z, ele.direcao.x)
		c.mover = lado if lado.dot(fora) >= 0.0 else -lado
	if eu.cargas_dash > 0 and not eu.no_ar():
		c.apertar(Comando.Acao.DASH)
	return true


func _provocar(eu: Lutador, alvo: Vista, distancia: float, c: Comando) -> bool:
	var caido := alvo.estado in [Lutador.Estado.ARREMESSADO, Lutador.Estado.LEVANTANDO]
	if not Provocacao.pode(eu) or eu.especial >= Especial.CHEIO:
		return false
	if distancia < (CAIDO_PARA_PROVOCAR if caido else LONGE_PARA_PROVOCAR) or not _sorte(CHANCE_PROVOCAR):
		return false
	_apertar_e_replanejar(c, Comando.Acao.PROVOCAR)
	return true


func _usar_poder(luta: Luta, eu: Lutador, alvo: Vista, distancia: float, c: Comando) -> bool:
	if eu.estado != Lutador.Estado.LIVRE or alvo.estado in [Lutador.Estado.LEVANTANDO, Lutador.Estado.DERROTADO]:
		return false
	if BotPoderes.especial_serve(luta, eu, distancia) and _sorte(dados.poder):
		_apertar_e_replanejar(c, Comando.Acao.ESPECIAL)
		return true
	if not _sorte(dados.poder):
		return false
	var acao := BotPoderes.servir(luta, eu, distancia, false, _rng)
	if acao == Comando.Acao.NENHUMA:
		return false
	_apertar_e_replanejar(c, acao)
	return true


## Uma chance por golpe de jogar um dado junto. So quem tem dado sorteia.
func _jogar_junto(luta: Luta, eu: Lutador, c: Comando) -> void:
	var acao := BotPoderes.dado_junto(luta, eu)
	if acao == Comando.Acao.NENHUMA or _golpe_com_dado == eu.acao:
		return
	_golpe_com_dado = eu.acao
	if _sorte(dados.poder * CHANCE_DO_DADO):
		c.apertar(acao)


## Decide uma vez por golpe que acertou se continua a sequencia.
func _emendar(luta: Luta, eu: Lutador, rumo: Vector2, c: Comando) -> void:
	var golpe := luta.passo - eu.passos_no_estado
	if not eu.conectou or golpe == _golpe_emendado:
		return
	var proprio := eu.golpe_atual as DadosAssinatura
	if proprio and eu.batida < proprio.batidas - 1:
		return
	_golpe_emendado = golpe
	if _sorte(dados.erro):
		return
	var tem_lista := not eu.dados.combos.is_empty()
	if tem_lista and BotCombos.sobe(eu, eu.combo_no):
		if dados.le_pausa and BotPoderes.boca_pronta(luta, eu):
			c.apertar(Comando.Acao.ESPECIAL)
			return
		_pular_atras(eu, rumo, c)
		return
	var fim := eu.golpe_atual.arremessa() or eu.dados.arvore().nos[eu.combo_no].toques >= dados.combo
	var quente := OUSADIA_QUENTE if eu.passos_arma > 0 else 0.0
	if fim and _sorte(dados.poder + quente):
		var acao := BotPoderes.servir(luta, eu, rumo.length(), true, _rng)
		if acao != Comando.Acao.NENHUMA:
			c.apertar(acao)
			return
	if eu.golpe_atual.arremessa():
		if eu.cargas_dash > 0 and _sorte(0.45):
			c.mover = rumo.normalized()
			c.apertar(Comando.Acao.DASH)
			_mudar_plano(Plano.ATACAR, 30)
		return
	if tem_lista and eu.combo_no > 0:
		c.apertar(_combos.seguir(luta, eu, dados, _rng))
		return
	if eu.no_ar():
		return
	if eu.dados.arvore().nos[eu.combo_no].toques < dados.combo:
		c.apertar(Comando.Acao.PESADO if _sorte(0.15) else Comando.Acao.LEVE)
	elif _sorte(0.3):
		c.apertar(Comando.Acao.PESADO)


## Ergueu: sobe junto e bate no alto.
func _pular_atras(eu: Lutador, rumo: Vector2, c: Comando) -> void:
	if eu.pulos_restantes <= 0:
		return
	c.mover = rumo.normalized()
	c.apertar(Comando.Acao.PULO)
	_mudar_plano(Plano.SALTAR, 45)


## Preso no combo de quem tem lista, nao aperta golpe no escuro: espera se soltar para ler a pausa.
func _no_meio_do_combo(luta: Luta, eu: Lutador, alvo: Vista) -> bool:
	return dados.le_pausa and eu.estado == Lutador.Estado.ATORDOADO and not luta.inimigo_de(eu).dados.combos.is_empty() \
			and (alvo.pausando or alvo.estado == Lutador.Estado.ATACANDO)


## Parado depois de bater, ele ainda tem um golpe guardado. Uma leitura por pausa.
func _ler_pausa(eu: Lutador, alvo: Vista, rumo: Vector2, c: Comando) -> bool:
	if not dados.le_pausa or not alvo.pausando or alvo.inicio == _pausa_lida or eu.estado != Lutador.Estado.LIVRE or eu.no_ar():
		return false
	if rumo.length() > ALCANCE_COMUM:
		return false
	_pausa_lida = alvo.inicio
	if not _sorte(dados.parry):
		return false
	if _sorte(dados.parry * 0.5):
		_parry_em = ANTES_DO_GOLPE
		_esperar_o_parry(eu, c)
		return true
	_guardando = PASSOS_GUARDA + ANTES_DO_GOLPE
	c.defender = true
	return true


## Inimigo esperando o golpe para devolver: anda em volta ate a postura acabar. Uma chance de cair nela por postura.
func _respeitar_guarda(luta: Luta, eu: Lutador, rumo: Vector2, c: Comando) -> bool:
	if not BotPoderes.em_guarda(luta, eu, dados.atraso) or rumo.length() > MEDIO:
		return false
	var nasceu := luta.passo - luta.inimigo_de(eu).passos_no_estado
	if nasceu != _guarda_lida:
		_guarda_lida = nasceu
		_guarda_ignorada = _sorte(dados.erro)
	if _guarda_ignorada:
		return false
	c.mover = rumo.normalized().orthogonal() * _lado
	return true


func _responder_ataque(luta: Luta, eu: Lutador, alvo: Vista, rumo: Vector2, c: Comando) -> bool:
	if alvo.estado != Lutador.Estado.ATACANDO or alvo.inicio == _ataque_respondido:
		return false
	if rumo.length() > alvo.alcance or eu.estado != Lutador.Estado.LIVRE:
		return false
	_ataque_respondido = alvo.inicio
	if _sorte(dados.erro):
		return false
	if alvo.agarra:
		_soltar_se(eu, rumo, c)
		return true
	var falta := alvo.preparo + 1 - alvo.passos - dados.atraso
	var guarda := BotPoderes.guarda_pronta(luta, eu, falta)
	if guarda != Comando.Acao.NENHUMA and _sorte(dados.poder):
		c.apertar(guarda)
		return true
	if falta > 0 and alvo.aparavel and alvo.fere and not eu.no_ar() and _sorte(dados.parry):
		var voo := int(rumo.length() / alvo.rapidez) if alvo.rapidez > 0.0 else 0
		_parry_em = maxi(0, falta + voo - ANTES_DO_GOLPE)
		_esperar_o_parry(eu, c)
		return true
	if eu.cargas_dash > 0 and _sorte(CHANCE_DE_FUGIR if alvo.aparavel else CHANCE_DE_FUGIR_DO_PIOR):
		c.mover = rumo.orthogonal().normalized() * _lado
		c.apertar(Comando.Acao.DASH)
		_mudar_plano(Plano.ATACAR, 25)
		return true
	if not eu.no_ar() and _sorte(0.6):
		_guardando = PASSOS_GUARDA
		c.defender = true
		return true
	return false


## Defender nao segura um agarrao: dash para longe, ou pula se nao tiver.
func _soltar_se(eu: Lutador, rumo: Vector2, c: Comando) -> void:
	c.mover = -rumo.normalized()
	if eu.cargas_dash > 0 and not eu.no_ar():
		c.apertar(Comando.Acao.DASH)
	elif eu.pulos_restantes > 0:
		c.apertar(Comando.Acao.PULO)


## Um dash ou um pulo para cima dele entrega o golpe que vem depois: da para aparar no palpite.
func _ler_sinal(eu: Lutador, alvo: Vista, distancia: float) -> void:
	var investida := alvo.estado == Lutador.Estado.DASH and distancia < 6.5
	var pelo_ar := alvo.estado == Lutador.Estado.LIVRE and alvo.posicao.y > 0.4 and distancia < 2.8
	if alvo.inicio == _sinal_lido or not (investida or pelo_ar) or eu.estado != Lutador.Estado.LIVRE:
		return
	_sinal_lido = alvo.inicio
	if _sorte(dados.parry):
		_mudar_plano(Plano.APARAR, 1)


func _planejar(luta: Luta, eu: Lutador, alvo: Vista, distancia: float) -> void:
	_lado = 1.0 if _sorte(0.5) else -1.0
	if _sorte(dados.erro):
		_mudar_plano(Plano.RODEAR if _sorte(0.5) else Plano.ESPERAR, dados.ritmo)
		return
	if alvo.estado in [Lutador.Estado.LEVANTANDO, Lutador.Estado.DERROTADO]:
		_mudar_plano(Plano.RODEAR, dados.ritmo)
		return
	if alvo.estado == Lutador.Estado.EXPOSTO:
		_mudar_plano(Plano.PESADO if distancia < 3.0 else Plano.INVESTIR, 25)
		return
	var torreta := BotPoderes.torreta_no_caminho(luta, eu, distancia, dados.atraso)
	if torreta and _sorte(CHANCE_DERRUBAR):
		_mudar_plano(Plano.DERRUBAR, 45)
		return
	if alvo.posicao.y > 1.5 and distancia < 3.0 and eu.pulos_restantes > 0:
		_mudar_plano(Plano.SALTAR, 35)
		return
	var pesos: Dictionary
	if distancia < PERTO:
		pesos = { Plano.ATACAR: 55, Plano.PESADO: 14, Plano.GUARDAR: 13, Plano.RECUAR: 6, Plano.SALTAR: 7, Plano.RODEAR: 5,
				Plano.APARAR: int(dados.parry * PESO_APARAR) }
		if eu.fera():
			pesos.erase(Plano.GUARDAR)
			pesos.erase(Plano.APARAR)
	elif distancia < MEDIO:
		pesos = { Plano.ATACAR: 38, Plano.INVESTIR: 26, Plano.SALTAR: 16, Plano.RODEAR: 14, Plano.PESADO: 6 }
	else:
		pesos = { Plano.APROXIMAR: 55, Plano.INVESTIR: 30, Plano.SALTAR: 15 }
	if eu.dados.corrente and distancia >= MEDIO:
		pesos[Plano.ENGANCHAR] = PESO_CORRENTE
	var escolhido := _pesar(pesos)
	var passos := dados.ritmo + _rng.randi_range(0, dados.ritmo)
	if escolhido == Plano.ENGANCHAR:
		passos = 70
	_mudar_plano(escolhido, 40 if escolhido in [Plano.ATACAR, Plano.PESADO, Plano.SALTAR] else passos)


func _seguir_plano(luta: Luta, eu: Lutador, rumo: Vector2, c: Comando) -> void:
	var frente := rumo.normalized()
	var distancia := rumo.length()
	if _plano in [Plano.ESPERAR, Plano.RODEAR, Plano.RECUAR]:
		var pela_tinta := BotPoderes.rumo_pela_tinta(luta, eu)
		if pela_tinta != Vector2.ZERO:
			c.mover = pela_tinta
			return
	if _plano in [Plano.ATACAR, Plano.PESADO, Plano.SALTAR] and _combos.fora_do_ritmo(luta, eu):
		c.mover = frente
		return
	match _plano:
		Plano.APROXIMAR:
			c.mover = frente
			if distancia < PERTO:
				_passos_plano = 0
		Plano.RODEAR:
			c.mover = frente.orthogonal() * _lado + frente * (0.3 if distancia > 3.0 else 0.0)
		Plano.RECUAR:
			c.mover = -frente
		Plano.ATACAR:
			c.mover = frente
			if distancia < PERTO:
				_apertar_e_replanejar(c, _combos.abrir(eu, dados, _rng))
		Plano.PESADO:
			c.mover = frente
			if distancia < PERTO + 0.3:
				_apertar_e_replanejar(c, Comando.Acao.PESADO)
		Plano.SALTAR:
			c.mover = frente
			if not eu.no_ar():
				c.apertar(Comando.Acao.PULO)
			elif distancia < PERTO:
				_apertar_e_replanejar(c, _combos.abrir(eu, dados, _rng))
		Plano.INVESTIR:
			c.mover = frente
			if eu.cargas_dash > 0 and distancia > PERTO:
				c.apertar(Comando.Acao.DASH)
			_mudar_plano(Plano.ATACAR, 30)
		Plano.DERRUBAR:
			var torreta := BotPoderes.torreta_no_caminho(luta, eu, distancia, 0)
			if torreta == null:
				_passos_plano = 0
				return
			var ate := Vector2(torreta.posicao.x - eu.posicao.x, torreta.posicao.z - eu.posicao.z)
			c.mover = ate.normalized()
			if ate.length() < PERTO - 0.5:
				c.apertar(Comando.Acao.LEVE)
		Plano.ENGANCHAR:
			_enganchar(eu, frente, c)
		Plano.GUARDAR:
			c.defender = true
		Plano.APARAR:
			_apertar_e_replanejar(c, Comando.Acao.APARAR)


## Dois pulos, um dash para cima dele e a corrente atras. Sem dash, ela puxa para cima e ele cai batendo.
func _enganchar(eu: Lutador, frente: Vector2, c: Comando) -> void:
	c.mover = frente
	if not eu.no_ar():
		c.apertar(Comando.Acao.PULO)
	elif eu.pulos_restantes > 0:
		if eu.velocidade.y < SUBIDA_ACABANDO:
			c.apertar(Comando.Acao.PULO)
	elif Corrente.pode(eu) and eu.janela_corrente == 0 and eu.cargas_dash > 0:
		if eu.velocidade.y < SUBIDA_ACABANDO:
			c.apertar(Comando.Acao.DASH)
	elif Corrente.pode(eu):
		c.apertar(Comando.Acao.PULO)
	else:
		_mudar_plano(Plano.ATACAR, 40)


func _apertar_e_replanejar(c: Comando, acao: Comando.Acao) -> void:
	c.apertar(acao)
	_mudar_plano(Plano.RODEAR, dados.ritmo)


func _mudar_plano(novo: Plano, passos: int) -> void:
	_plano = novo
	_passos_plano = passos


func _sorte(chance: float) -> bool:
	return _rng.randf() < chance


func _pesar(pesos: Dictionary) -> Plano:
	var soma := 0
	for p: int in pesos.values():
		soma += p
	var n := _rng.randi_range(1, soma)
	for plano: int in pesos:
		n -= pesos[plano]
		if n <= 0:
			return plano as Plano
	return Plano.ATACAR
