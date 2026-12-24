class_name KitArsenal
extends RefCounted
## Escopeta, marreta a jato, torreta e a troca quente entre elas.

## Passos depois de acertar em que a proxima arma sai quente.
const LADO_DA_TORRETA := 1.2
const QUENTE := 30
const ABERTURA := deg_to_rad(32.0)


## Se a arma anterior acabou de acertar, a proxima sai na versao quente.
static func escolher(luta: Luta, l: Lutador, p: DadosPoder) -> DadosPoder:
	if l.dados.passiva != &"troca_quente" or l.passos_arma <= 0 or l.ultima_arma == p.nome:
		return p
	luta.avisar(Evento.Tipo.TROCA_QUENTE, l.indice, l.posicao, p.dano, p.nome)
	return p.quente()


## O dano cheio vale ate `alcance` e cai ate `dano_minimo` em `distancia`.
static func escopeta(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	Efeitos.mirar(l, Alvo.ponto(luta, l) if l.solto else Efeitos.alvo_mais_perto(luta, l))
	l.recuo = l.direcao * p.impulso
	l.passos_recuo = Movimento.PASSOS_RECUO
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao + l.direcao * 0.9 + Vector3.UP * p.altura, p.distancia, p.nome)
	var cano := l.posicao + Vector3.UP * p.altura
	Efeitos.ferir_quebraveis(luta, l, l.posicao + l.direcao * p.distancia / 2.0, p.distancia / 2.0, p.dano)
	for alvo in luta.inimigos_de(l):
		var ate := alvo.posicao - l.posicao
		var longe := ate.length()
		if longe > p.distancia or not alvo.vulneravel(luta.gerais):
			continue
		if longe > luta.gerais.raio_corpo * 2.0 and ate.angle_to(l.mira) > ABERTURA:
			continue
		_chumbo(luta, l, alvo, p, cano, ate, longe)


static func _chumbo(luta: Luta, l: Lutador, alvo: Lutador, p: DadosPoder, cano: Vector3, ate: Vector3, longe: float) -> void:
	var dano := remap(clampf(longe, p.alcance, p.distancia), p.alcance, p.distancia, p.dano, p.dano_minimo)
	match Combate.atingir(luta, l, alvo, p, cano + ate, l.direcao, dano):
		Combate.Resultado.ACERTOU:
			l.conectou = true
			Combate.marcar_arma(l, p)
		Combate.Resultado.APARADO:
			Combate.expor(luta, l)


static func plantar(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if not Poder.na_hora(l, p):
		return
	# De lado, para o corpo dele nao esconder a torreta de quem joga.
	var onde := l.posicao + l.direcao * p.alcance + l.direcao.cross(Vector3.UP) * LADO_DA_TORRETA
	var e := Efeito.new(Efeito.Tipo.TORRETA, l.indice, p, Mapa.apoio(luta, l, onde, l.posicao.y), p.efeito_raio, p.efeito_passos)
	e.vida = p.efeito_vida
	Efeitos.criar(luta, e)


## Atira de tempo em tempo em quem estiver ao alcance.
static func torreta(luta: Luta, e: Efeito) -> void:
	if e.idade % e.golpe.intervalo != 0:
		return
	var tiro := e.golpe.filho
	var boca := e.posicao + Vector3.UP * tiro.altura
	var perto := luta.inimigos_perto(luta.lutadores[e.dono], e.posicao)
	if perto.is_empty():
		return
	var ate := perto[0].posicao + Vector3.UP * tiro.altura - boca
	if ate.length() <= tiro.distancia:
		Efeitos.disparar(luta, e.dono, tiro, Efeito.Tipo.RAJADA, boca, ate)
