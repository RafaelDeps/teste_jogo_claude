class_name DjVisao
extends KitVisao
## O que sai do corpo do DJ: a batida no aro do chao, o disco riscando e o ar puxado antes do drop.

const ROSA := Color(1.0, 0.2, 0.58)
const AGUA := Color(0.16, 0.92, 0.84)
## Quanto o aro cresce na batida.
const CRESCE := 0.45
const PUXA_DE := 7.5


## De 0 a 1: forte na batida, e some antes da proxima. `cada` conta so uma a cada tantas.
static func pulso(passo: int, cada := 1) -> float:
	var volta := KitDj.BATIDA * cada
	var fase := passo % volta
	var falta := volta - fase
	return maxf(exp(-fase * 0.16), clampf(1.0 - float(falta) / KitDj.FOLGA, 0.0, 1.0))


func reagir(e: Evento, luta: Luta) -> void:
	if e.tipo == Evento.Tipo.ACERTO and e.quem >= 0:
		var dono := luta.lutadores[e.quem]
		if dono.golpe_atual and KitDj.ritmo(luta, dono, dono.golpe_atual) > 1.0:
			casa.baforadas.estourar(14, e.posicao, Vector3.UP * 0.3, 1.3, 10.0, Color.WHITE, AGUA, 0.22, 0.35)
			casa.baforadas.estourar(8, e.posicao, Vector3.UP * 0.3, 1.3, 7.0, Color.WHITE, ROSA, 0.3, 0.3)


func acompanhar(l: Lutador, luta: Luta, tempo: float, _delta: float) -> void:
	if l.dados.passiva == &"no_ritmo":
		casa.bonecos[l.indice].pulsar(pulso(luta.passo) * CRESCE)
	var p := l.golpe_atual as DadosPoder
	var boneco := casa.bonecos[l.indice]
	if p and p.nome == &"drop" and l.passos_no_estado <= p.preparo:
		# Todo o som em volta corre para dentro dele.
		for i in 3:
			var a := randf() * TAU
			var fora := Vector3(cos(a), 0, sin(a)) * PUXA_DE * randf_range(0.6, 1.0)
			casa.baforadas.soltar(l.posicao + fora + Vector3.UP * randf_range(0.1, 1.4), -fora * 2.4, AGUA if i else ROSA, Color(0.1, 0.05, 0.15), 0.05, 0.12, 0.38)
	elif p and p.nome == &"scratch" and l.passos_no_estado < p.preparo + 14:
		casa.baforadas.soltar(boneco.mao(true) + Vector3(randf() - 0.5, randf() - 0.3, randf() - 0.5) * 0.3, Vector3.UP.rotated(Vector3.FORWARD, sin(tempo * 40.0)) * 3.0, AGUA, ROSA, 0.08, 0.02, 0.2)
	if boneco.kit == "dj" and boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		boneco.amassar(0.3)
		casa.baforadas.estourar(26, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.4, 9.0, Color.WHITE, ROSA, 0.4, 0.5)
		casa.baforadas.estourar(16, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.2, 1.5, 12.0, Color.WHITE, AGUA, 0.22, 0.5)
