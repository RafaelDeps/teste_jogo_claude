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
		Efeitos.mirar(l, luta.inimigo_de(l).posicao)
	if n < 1 or n > p.ativo or l.ja_acertou:
		return
	var alvo := luta.inimigo_de(l)
	var linha := Efeitos.na_mira(luta.gerais, l, alvo, p)
	var corpo := luta.gerais.raio_corpo
	if linha.x < 0.0 or linha.x > p.distancia + corpo or linha.y > p.raio + corpo or not alvo.vulneravel(luta.gerais):
		return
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
	var ate := luta.inimigo_de(l).posicao - l.posicao
	var plano := Vector3(ate.x, 0, ate.z).limit_length(p.distancia)
	var onde := Vector3(l.posicao.x, 0, l.posicao.z) + plano
	Efeitos.criar(luta, Efeito.new(Efeito.Tipo.PEDRA, l.indice, p, onde, p.raio, p.preparo + p.ativo))
