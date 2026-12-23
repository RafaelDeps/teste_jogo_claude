class_name BotPoderes
extends RefCounted
## Leitura dos poderes para o bot: qual usar agora e do que fugir. Nao guarda nada nem altera a luta.

const FOLGA := 0.25
const PERTO_DA_TINTA := 5.0


## Poder pronto que serve para essa distancia, ou NENHUMA. Se houver varios, sorteia.
static func servir(luta: Luta, eu: Lutador, distancia: float, em_combo: bool, rng: RandomNumberGenerator) -> Comando.Acao:
	var opcoes: Array[int] = []
	for i in eu.dados.poderes.size():
		var p := eu.dados.poderes[i]
		var acao := (Comando.Acao.PODER_1 + i) as Comando.Acao
		var alcanca := p.bot_combo if em_combo else _na_faixa(p, distancia)
		if alcanca and Poder.pode(luta, eu, acao):
			opcoes.append(acao)
	if opcoes.is_empty():
		return Comando.Acao.NENHUMA
	return opcoes[rng.randi_range(0, opcoes.size() - 1)] as Comando.Acao


static func especial_serve(luta: Luta, eu: Lutador, distancia: float) -> bool:
	if not Especial.pode(luta, eu):
		return false
	var na_tinta := eu.dados.especial.nome == &"explosao_tinta" and KitTinta.cobertura(luta, eu.indice, luta.inimigo_de(eu).posicao) > 0.4
	return na_tinta or _na_faixa(eu.dados.especial, distancia)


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


## Torreta do inimigo ja vista que esta mais perto do que ele.
static func torreta_no_caminho(luta: Luta, eu: Lutador, distancia: float, atraso: int) -> Efeito:
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.TORRETA and e.dono != eu.indice and e.idade >= atraso:
			if _plano(e.posicao - eu.posicao).length() < distancia + 0.5:
				return e
	return null


## Pedra que vai subir debaixo dele e que ja deu tempo de ver.
static func pedra_embaixo(luta: Luta, eu: Lutador, atraso: int) -> Efeito:
	for e in luta.efeitos:
		if e.tipo != Efeito.Tipo.PEDRA or e.dono == eu.indice or e.idade < atraso or e.acertou:
			continue
		if _plano(eu.posicao - e.posicao).length() < e.raio + luta.gerais.raio_corpo + FOLGA:
			return e
	return null


## Passos ate um tiro inimigo ja visto chegar, ou -1.
static func tiro_chega_em(luta: Luta, eu: Lutador, atraso: int) -> int:
	var menor := -1
	for e in luta.efeitos:
		if e.tipo != Efeito.Tipo.RAJADA or e.golpe.continuo or e.dono == eu.indice or e.idade < atraso:
			continue
		var ate := _plano(eu.posicao - e.posicao)
		var rumo := _plano(e.velocidade)
		var por_passo := rumo.length() / Movimento.PASSOS_POR_SEGUNDO
		var frente := ate.dot(rumo.normalized())
		var toque := e.raio + luta.gerais.raio_corpo
		if por_passo <= 0.0 or frente < 0.0 or absf(ate.cross(rumo.normalized()).y) > toque:
			continue
		var falta := maxi(0, int((frente - toque) / por_passo))
		if menor < 0 or falta < menor:
			menor = falta
	return menor


static func _na_faixa(p: DadosPoder, distancia: float) -> bool:
	return distancia >= p.bot_de and distancia <= p.bot_ate


static func _plano(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)


static func _direcao(de: Vector3, ate: Vector3) -> Vector2:
	return Vector2(ate.x - de.x, ate.z - de.z).normalized()
