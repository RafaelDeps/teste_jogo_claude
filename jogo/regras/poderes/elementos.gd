class_name KitElementos
extends RefCounted
## Fogo, agua e terra. O ar e o terceiro pulo, que vem dos dados do lutador.

## Ate onde a agua puxa.
const PERTO := 1.5
const ALTURA_DA_PEDRA := 1.6
## A mira da agua para antes de ela sair: um dash nessa hora escapa.
const TRAVA_DA_AGUA := 5


static func fogo(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	if Poder.na_hora(l, p):
		Efeitos.atirar(luta, l, p, Efeito.Tipo.RAJADA)


static func agua(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var n := l.passos_no_estado - p.preparo
	if n == 1 - TRAVA_DA_AGUA:
		Efeitos.mirar(l, Alvo.ponto(luta, l))
	if n < 1 or n > p.ativo or l.ja_acertou:
		return
	for alvo in luta.inimigos_de(l):
		var linha := Efeitos.na_mira(luta.gerais, l, alvo, p)
		var corpo := luta.gerais.raio_corpo
		if linha.x >= 0.0 and linha.x <= p.distancia + corpo and linha.y <= p.raio + corpo and alvo.vulneravel(luta.gerais):
			_pegar(luta, l, alvo, p)
			return


## So o primeiro da linha vem.
static func _pegar(luta: Luta, l: Lutador, alvo: Lutador, p: DadosPoder) -> void:
	l.ja_acertou = true
	match Combate.atingir(luta, l, alvo, p, alvo.posicao + Vector3.UP * p.altura, l.direcao, p.dano):
		Combate.Resultado.APARADO:
			Combate.expor(luta, l)
		Combate.Resultado.ACERTOU:
			l.conectou = true
			alvo.recuo = -l.direcao * maxf(0.0, Vector2(alvo.posicao.x - l.posicao.x, alvo.posicao.z - l.posicao.z).length() - PERTO)
			alvo.passos_recuo = Movimento.PASSOS_RECUO


## A pedra fica onde o inimigo estava quando o poder saiu.
static func marcar_terra(luta: Luta, l: Lutador, p: DadosPoder) -> void:
	var ate := Alvo.lugar(luta, l, p.distancia) - l.posicao
	var plano := Vector3(ate.x, 0, ate.z).limit_length(p.distancia)
	var onde := Vector3(l.posicao.x, 0, l.posicao.z) + plano
	if luta.config.mapa:
		var pes := maxf(l.posicao.y, l.posicao.y + ate.y)
		onde = Mapa.apoio(luta, l, onde, pes)
	Efeitos.criar(luta, Efeito.new(Efeito.Tipo.PEDRA, l.indice, p, onde, p.raio, p.preparo + p.ativo))
