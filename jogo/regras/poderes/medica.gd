class_name KitMedica
extends RefCounted
## Seringa que fere ou cura, frasco de fumaca, adrenalina, diagnostico e overdose.

## Quanto a mais ela tira de quem ja esta envenenado.
const NO_DOENTE := 1.25
## Parte do que a overdose tira que volta como vida para cada um do time.
const VOLTA := 0.35
## A fumaca pega do chao ate esta altura.
const ALTO := 2.4


## A seringa encostou num aliado ferido: cura e acaba. Aliado inteiro nao a segura.
static func no_aliado(luta: Luta, e: Efeito) -> bool:
	var dono := luta.lutadores[e.dono]
	for x in luta.lutadores:
		if x == dono or luta.hostis(dono, x) or not x.de_pe() or x.vida >= x.vida_maxima:
			continue
		if Efeitos.toca(luta.gerais, e.posicao, e.raio, x):
			Condicoes.curar(luta, dono, x, e.golpe.cura, e.golpe.nome)
			return true
	return false


static func jogar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		Efeitos.lancar(luta, l, p, Efeito.Tipo.FRASCO)


static func frasco(luta: Luta, e: Efeito) -> bool:
	if not Efeitos.cair_em_arco(luta, e):
		return true
	quebrar(luta, e.dono, e.golpe, e.posicao)
	return false


static func quebrar(luta: Luta, dono: int, p: DadosPoder, onde: Vector3) -> void:
	var f := p.filho
	Efeitos.criar(luta, Efeito.new(Efeito.Tipo.NUVEM, dono, f, onde, f.raio, f.efeito_passos))


## De tempo em tempo envenena quem e de fora e cura quem e do time. Duas fumacas do mesmo time valem uma.
static func nuvem(luta: Luta, e: Efeito) -> bool:
	if e.idade % e.golpe.intervalo != 0:
		return true
	var dono := luta.lutadores[e.dono]
	for x in luta.lutadores:
		if not na_nuvem(luta, e, x) or _outra_ja_pegou(luta, e, x):
			continue
		if not luta.hostis(dono, x):
			Condicoes.curar(luta, dono, x, e.golpe.cura, e.golpe.nome)
		elif x.vulneravel(luta.gerais):
			Condicoes.envenenar(x, dono, e.golpe.veneno_dano, e.golpe.veneno_vezes, e.golpe.veneno_intervalo)
	return true


static func na_nuvem(luta: Luta, e: Efeito, x: Lutador) -> bool:
	var alto := x.posicao.y - e.posicao.y
	return x.de_pe() and alto > -luta.gerais.altura_corpo and alto < ALTO and Vector2(x.posicao.x - e.posicao.x, x.posicao.z - e.posicao.z).length() <= e.raio


static func _outra_ja_pegou(luta: Luta, e: Efeito, x: Lutador) -> bool:
	for outra in luta.efeitos:
		if outra == e:
			return false
		if outra.tipo == Efeito.Tipo.NUVEM and luta.lutadores[outra.dono].time == luta.lutadores[e.dono].time and na_nuvem(luta, outra, x):
			return true
	return false


static func injetar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	var quem := quem_recebe(luta, l, p)
	quem.pressa = p.efeito_passos
	quem.pressa_fator = p.pressa_fator
	quem.firme = p.efeito_passos
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, quem.posicao, 0.0, &"injetou", quem.indice)


## O aliado de pe mais perto, se houver um ao alcance; senao, ela mesma.
static func quem_recebe(luta: Luta, l: Lutador, p: DadosPoder) -> Lutador:
	var melhor := l
	var perto := p.distancia
	for x in luta.lutadores:
		if x != l and not luta.hostis(l, x) and x.de_pe() and l.posicao.distance_to(x.posicao) <= perto:
			perto = l.posicao.distance_to(x.posicao)
			melhor = x
	return melhor


## O golpe que comeca agora gasta a adrenalina: ate ele sair, nada o para.
static func blindar(l: Lutador, golpe: DadosGolpe) -> void:
	if l.firme > 0 and golpe.dano > 0.0:
		l.firme = 0
		l.blindado = l.acao


## Leva o dano e segue batendo. Especial sempre para.
static func aguenta(luta: Luta, de: Lutador, em: Lutador) -> bool:
	if em.estado != Lutador.Estado.ATACANDO or em.blindado != em.acao or de.estado == Lutador.Estado.EM_ESPECIAL or em.vida <= 0.0:
		return false
	if em.passos_no_estado > em.golpe_atual.preparo + em.golpe_atual.ativo:
		return false
	luta.avisar(Evento.Tipo.AGUENTOU, em.indice, em.posicao + Vector3.UP, 0.0, em.golpe_atual.nome, de.indice)
	return true


## O especial fica de fora, para ser igual ao roubado.
static func diagnostico(de: Lutador, em: Lutador, golpe: DadosGolpe) -> float:
	return NO_DOENTE if de.dados.passiva == &"diagnostico" and em.veneno_vezes > 0 and golpe != de.dados.especial else 1.0


## Primeiro o gas envenena quem esta perto; depois todo veneno da arena estoura de uma vez.
static func overdose(luta: Luta, l: Lutador, p: DadosPoder, batida: int) -> void:
	if batida == 0:
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao, p.distancia, &"gas")
		for alvo in luta.inimigos_de(l):
			if alvo.vulneravel(luta.gerais) and l.posicao.distance_to(alvo.posicao) <= p.distancia:
				Condicoes.do_golpe(p.filho, l, alvo)
		return
	var tirou := 0.0
	for alvo in luta.inimigos_de(l):
		if alvo.veneno_vezes <= 0 or not alvo.vulneravel(luta.gerais):
			continue
		var dano := p.dano + alvo.veneno_dano * alvo.veneno_vezes
		var antes := alvo.vida
		var fora := Vector3(alvo.posicao.x - l.posicao.x, 0, alvo.posicao.z - l.posicao.z)
		alvo.veneno_vezes = 0
		luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, alvo.posicao + Vector3.UP, 0.0, &"estourou", alvo.indice)
		Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP, fora.normalized() if fora.length() > 0.05 else l.direcao, dano)
		tirou += antes - alvo.vida
	if tirou <= 0.0:
		return
	for x in luta.lutadores:
		if not luta.hostis(l, x):
			Condicoes.curar(luta, l, x, tirou * VOLTA, p.nome)
