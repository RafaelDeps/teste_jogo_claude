class_name Corrente
extends RefCounted
## Terceiro pulo que puxa: para cima, ou para onde foi o dash dado depois do ultimo pulo.

const PARADO := 0.1


static func pode(l: Lutador) -> bool:
	return l.dados.corrente != null and l.no_ar() and l.pulos_restantes <= 0 and not l.corrente_usada


## Um dash comecou: se ja nao ha pulo, a corrente vai seguir ele.
static func mirar(l: Lutador) -> void:
	if pode(l):
		l.rumo_corrente = Vector3(l.velocidade.x, 0, l.velocidade.z).normalized()
		l.janela_corrente = l.dados.corrente.janela


## A janela so corre depois que o dash acaba. Quem bateu num limite solta antes da hora.
static func contar(luta: Luta, l: Lutador) -> void:
	if l.estado != Lutador.Estado.DASH:
		l.janela_corrente = maxi(0, l.janela_corrente - 1)
	if l.estado == Lutador.Estado.PUXADO and (l.passos_no_estado > l.duracao or l.velocidade.length() < PARADO):
		_soltar(luta, l)


## O dash apertado junto, mas um pouco depois do pulo: a corrente ainda muda para o lado dele.
static func pode_virar(l: Lutador) -> bool:
	return l.estado == Lutador.Estado.PUXADO and l.velocidade.y > 0.0 and l.passos_no_estado - 1 <= l.dados.corrente.troca


static func virar(luta: Luta, l: Lutador, c: Comando) -> void:
	Movimento.gastar_dash(luta.gerais, l)
	l.rumo_corrente = Movimento.rumo_do_dash(l, c)
	l.janela_corrente = 1
	puxar(luta, l)


static func puxar(luta: Luta, l: Lutador) -> void:
	var c := l.dados.corrente
	var de_lado := l.janela_corrente > 0
	l.corrente_usada = true
	l.janela_corrente = 0
	l.mudar(Lutador.Estado.PUXADO, c.passos_lado if de_lado else c.passos_cima)
	l.velocidade = l.rumo_corrente * c.velocidade_lado if de_lado else Vector3.UP * c.velocidade_cima
	luta.avisar(Evento.Tipo.CORRENTE, l.indice, l.posicao, 0.0, &"lado" if de_lado else &"cima")


## Tocou o chao ou comecou outro round.
static func renovar(l: Lutador) -> void:
	l.corrente_usada = false
	l.janela_corrente = 0


static func _soltar(luta: Luta, l: Lutador) -> void:
	var plano := Vector3(l.velocidade.x, 0, l.velocidade.z).limit_length(luta.gerais.velocidade)
	l.velocidade = plano + Vector3.UP * (l.dados.corrente.saida_cima if l.velocidade.y > 0.0 else 0.0)
	l.mudar(Lutador.Estado.LIVRE)
