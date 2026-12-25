class_name Especial
extends RefCounted
## Barra de especial e golpes de varias batidas que ela paga.

const CHEIO := 100.0
const POR_DANO_FEITO := 0.12
const POR_DANO_RECEBIDO := 0.08


static func ganhar(l: Lutador, quanto: float) -> void:
	l.especial = minf(CHEIO, l.especial + quanto)


static func por_dano(de: Lutador, em: Lutador, dano: float) -> void:
	if de.estado != Lutador.Estado.EM_ESPECIAL:
		ganhar(de, dano * POR_DANO_FEITO)
	ganhar(em, dano * POR_DANO_RECEBIDO)
	KitVocalista.cobrar(de, dano)


## Derrubar do mapa vale como dano feito. Quem caiu nao ganha nada pela queda.
static func por_queda(de: Lutador, dano: float) -> void:
	if de.estado != Lutador.Estado.EM_ESPECIAL:
		ganhar(de, dano * POR_DANO_FEITO)


static func pode(luta: Luta, l: Lutador) -> bool:
	var ele := luta.inimigo_de(l)
	if l.dados.especial == null or l.especial < CHEIO or ele.estado == Lutador.Estado.EM_ESPECIAL:
		return false
	return l.dados.especial.nome != &"roubo" or ele.dados.especial != null


static func usar(luta: Luta, l: Lutador) -> void:
	l.especial = 0.0
	comecar(luta, l, l.dados.especial)


## Entra no especial `p`, que pode ser o do outro.
static func comecar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	Movimento.olhar_para(l, luta.inimigo_de(l).posicao)
	l.mudar(Lutador.Estado.EM_ESPECIAL, p.duracao())
	l.golpe_atual = p
	l.prendeu = false
	l.passos_recuo = 0
	luta.avisar(Evento.Tipo.ESPECIAL_SAIU, l.indice, l.posicao, p.dano, p.nome)


static func agir(luta: Luta, l: Lutador) -> void:
	var p := l.golpe_atual as DadosPoder
	if p.nome == &"cravada":
		KitCampea.cravar(luta, l, p)
		return
	if p.nome == &"expressa":
		KitEntregadora.expressa(luta, l, p)
		return
	var n := l.passos_no_estado - p.preparo - 1
	if n < 0 and p.nome == &"drop":
		KitDj.silencio(luta, l, p)
	if n < 0 or n % maxi(1, p.intervalo) != 0:
		return
	var batida := n / maxi(1, p.intervalo)
	if batida >= p.batidas:
		return
	match p.nome:
		&"explosao_tinta":
			KitTinta.explodir(luta, l, p)
			return
		&"roubo":
			KitApostador.roubar(luta, l)
			return
		&"fera_unica":
			KitInvocadora.atravessar(luta, l, p, batida)
			return
		&"drop":
			KitDj.estourar(luta, l, p, batida)
			return
		&"overdose":
			KitMedica.overdose(luta, l, p, batida)
			return
		&"prensa":
			KitSucateiro.chamar_prensa(luta, l, p)
			return
		&"fome":
			KitMaldita.abrir_boca(luta, l, p)
			return
		&"globo":
			if batida == 0:
				KitMotoqueira.marcar_globo(luta, l, p)
			return
		&"muro":
			if batida == 0:
				KitVocalista.riscar_muro(luta, l, p)
			return
		&"roda":
			KitCapoeirista.roda(luta, l, p, batida)
			return
		&"mil_cortes":
			KitRonin.mil_cortes(luta, l, p, batida)
			return
	var alvo := luta.inimigo_de(l)
	if alvo.estado == Lutador.Estado.DERROTADO:
		return
	if batida == 0:
		# Quem escapa da primeira batida escapa de todas.
		l.prendeu = alvo.vulneravel(luta.gerais) and _alcanca(l, alvo, p)
	if not l.prendeu:
		return
	Movimento.olhar_para(l, alvo.posicao)
	var ponto := alvo.posicao + Vector3.UP
	Combate.atingir(luta, l, alvo, p, ponto, l.direcao, _dano(p), batida == 0, batida == p.batidas - 1)


static func _alcanca(l: Lutador, alvo: Lutador, p: DadosPoder) -> bool:
	return l.posicao.distance_to(alvo.posicao) <= p.distancia


static func _dano(p: DadosPoder) -> float:
	return p.dano / p.batidas
