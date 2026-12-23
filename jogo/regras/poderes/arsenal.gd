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
	l.recuo = l.direcao * p.impulso
	l.passos_recuo = Movimento.PASSOS_RECUO
	luta.avisar(Evento.Tipo.EFEITO_NASCEU, l.indice, l.posicao + l.direcao * 0.9 + Vector3.UP * p.altura, p.distancia, p.nome)
	var cano := l.posicao + Vector3.UP * p.altura
	Efeitos.ferir_torretas(luta, l, l.posicao + l.direcao * p.distancia / 2.0, p.distancia / 2.0, p.dano)
	var alvo := luta.inimigo_de(l)
	var ate := alvo.posicao - l.posicao
	var plano := Vector3(ate.x, 0, ate.z)
	var longe := plano.length()
	if longe > p.distancia or absf(ate.y) > luta.gerais.altura_corpo or not alvo.vulneravel(luta.gerais):
		return
	if longe > luta.gerais.raio_corpo * 2.0 and plano.angle_to(l.direcao) > ABERTURA:
		return
	var dano := remap(clampf(longe, p.alcance, p.distancia), p.alcance, p.distancia, p.dano, p.dano_minimo)
	match Combate.atingir(luta, l, alvo, p, cano + plano, l.direcao, dano):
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
	onde.y = 0.0
	var e := Efeito.new(Efeito.Tipo.TORRETA, l.indice, p, Efeitos.dentro(luta.gerais, onde), p.efeito_raio, p.efeito_passos)
	e.vida = p.efeito_vida
	Efeitos.criar(luta, e)


## Atira de tempo em tempo em quem estiver ao alcance.
static func torreta(luta: Luta, e: Efeito) -> void:
	if e.idade % e.golpe.intervalo != 0:
		return
	var tiro := e.golpe.filho
	var boca := e.posicao + Vector3.UP * tiro.altura
	var ate := luta.inimigo_de(luta.lutadores[e.dono]).posicao + Vector3.UP * tiro.altura - boca
	if ate.length() <= tiro.distancia:
		Efeitos.disparar(luta, e.dono, tiro, Efeito.Tipo.RAJADA, boca, ate)
