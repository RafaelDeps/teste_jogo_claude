class_name Condicoes
extends RefCounted
## O que fica no corpo por um tempo sem prender: lento, veneno e marca.

## Ninguem perde mais do que 45% da velocidade.
const LENTO_MINIMO := 0.55


## O freio mais forte vale, pelo maior dos tempos.
static func frear(l: Lutador, passos: int, fator: float) -> void:
	var novo := maxf(LENTO_MINIMO, fator)
	l.lento_fator = minf(l.lento_fator, novo) if l.lento > 0 else novo
	l.lento = maxi(l.lento, passos)


static func ritmo(l: Lutador) -> float:
	return l.lento_fator if l.lento > 0 else 1.0


static func envenenar(em: Lutador, de: Lutador, dano: float, vezes: int, intervalo: int) -> void:
	if em.veneno_vezes <= 0:
		em.veneno_falta = intervalo
	em.veneno_dano = maxf(em.veneno_dano, dano) if em.veneno_vezes > 0 else dano
	em.veneno_vezes = maxi(em.veneno_vezes, vezes)
	em.veneno_intervalo = intervalo
	em.veneno_de = de.indice


## Devolve vida, sem passar da que ele tinha no comeco do round. Diz quanto voltou.
static func curar(luta: Luta, de: Lutador, em: Lutador, quanto: float, nome: StringName) -> float:
	var real := minf(quanto, em.vida_maxima - em.vida)
	if real <= 0.0 or not em.de_pe():
		return 0.0
	em.vida += real
	luta.avisar(Evento.Tipo.CUROU, de.indice, em.posicao + Vector3.UP, real, nome, em.indice)
	return real


static func marcar(em: Lutador, de: Lutador, passos: int) -> void:
	em.marca = passos
	em.marca_de = de.indice


## `em` esta marcado pelo time de `por`?
static func marcado(luta: Luta, em: Lutador, por: Lutador) -> bool:
	return em.marca > 0 and em != por and luta.lutadores[em.marca_de].time == por.time


## O que o golpe deixa em quem ele acerta.
static func do_golpe(p: DadosPoder, de: Lutador, em: Lutador) -> void:
	if p.lento_passos > 0:
		frear(em, p.lento_passos, p.lento_fator)
	if p.veneno_vezes > 0:
		envenenar(em, de, p.veneno_dano, p.veneno_vezes, p.veneno_intervalo)
	if p.marca_passos > 0:
		marcar(em, de, p.marca_passos)
	if p.queima_vezes > 0:
		em.queima_vezes = maxi(em.queima_vezes, p.queima_vezes)
		em.queima_dano = p.queima_dano
		em.queima_de = de.indice
		em.queima_intervalo = p.queima_intervalo
		em.queima_falta = p.queima_intervalo


static func avancar(luta: Luta, l: Lutador) -> void:
	l.lento = maxi(0, l.lento - 1)
	l.marca = maxi(0, l.marca - 1)
	if l.veneno_vezes <= 0 or l.estado == Lutador.Estado.DERROTADO:
		return
	l.veneno_falta -= 1
	if l.veneno_falta > 0:
		return
	l.veneno_vezes -= 1
	l.veneno_falta = l.veneno_intervalo
	Combate.dano_continuo(luta, luta.lutadores[l.veneno_de], l, l.veneno_dano, &"veneno")


static func limpar(l: Lutador) -> void:
	l.lento = 0
	l.lento_fator = 1.0
	l.veneno_vezes = 0
	l.marca = 0
