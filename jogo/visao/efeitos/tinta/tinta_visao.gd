class_name TintaVisao
extends KitVisao
## Mergulho, estouros e gotas do lutador Tinta.


func reagir(e: Evento, luta: Luta) -> void:
	if e.quem < 0:
		return
	var b := casa.baforadas
	var cor := casa.cores[e.quem]
	var escura := cor.darkened(0.45)
	match e.tipo:
		Evento.Tipo.EFEITO_NASCEU:
			if e.nome == &"mergulhou":
				b.estourar(24, e.posicao + Vector3.UP * 0.4, Vector3.UP * 1.3, 0.8, 7.0, cor, escura, 0.34, 0.6, 18.0)
		Evento.Tipo.EFEITO_ACABOU:
			match e.nome:
				&"lata":
					b.estourar(46, e.posicao + Vector3.UP * 0.3, Vector3.UP * 0.7, 1.2, 12.0, cor, escura, 0.5, 0.7, 18.0)
				&"rajada":
					b.estourar(7, e.posicao, Vector3.UP * 0.4, 1.0, 5.0, cor, escura, 0.22, 0.4, 16.0)
				&"explosao_tinta":
					b.estourar(14, e.posicao + Vector3.UP * 0.1, Vector3.UP * 2.2, 0.5 * e.forca, 7.0, cor, escura, 0.42, 0.75, 16.0)
		Evento.Tipo.PODER_SAIU:
			if e.nome == &"mergulho":
				b.estourar(8, luta.lutadores[e.quem].posicao, Vector3.UP, 0.8, 4.0, cor, escura, 0.2, 0.4, 14.0)


func acompanhar(l: Lutador, luta: Luta, _tempo: float, delta: float) -> void:
	if l.golpe_atual and l.golpe_atual.nome == &"explosao_tinta" and l.passos_no_estado <= l.golpe_atual.preparo:
		_ferver(l, luta, delta)
	if l.dados.passiva != &"tinta_fresca":
		return
	var b := casa.baforadas
	var cor := casa.cores[l.indice]
	var boneco := casa.bonecos[l.indice]
	var estava := boneco.visible
	boneco.visible = l.estado != Lutador.Estado.MERGULHADO and Cenas.aparece(boneco.kit, boneco.cena, boneco.tempo_cena)
	_encenar(l, boneco, cor, delta)
	if boneco.visible and not estava:
		b.estourar(26, l.posicao + Vector3.UP * 0.2, Vector3.UP * 1.6, 0.8, 8.0, cor, cor.darkened(0.45), 0.36, 0.6, 18.0)
	if l.estado == Lutador.Estado.MERGULHADO and l.passos_no_estado > KitTinta.SUBMERSO - KitTinta.BORBULHA and EfeitosPoder.as_vezes(90.0, delta):
		var a := randf() * TAU
		b.soltar(l.destino + Vector3(cos(a), 0.05, sin(a)) * randf() * 0.8, Vector3.UP * 3.0, cor, cor.lightened(0.4), 0.24, 0.05, 0.3, 6.0)
	if l.golpe_atual == null:
		if l.estado == Lutador.Estado.LIVRE and EfeitosPoder.as_vezes(5.0, delta):
			b.soltar(boneco.mao(true), Vector3.ZERO, cor, cor.darkened(0.3), 0.09, 0.05, 0.6, 12.0)
		if l.velocidade.length() > 2.0 and KitTinta.sobre(luta, l.indice, l.posicao) and not l.no_ar() and EfeitosPoder.as_vezes(25.0, delta):
			b.soltar(l.posicao + Vector3.UP * 0.1, -l.velocidade * 0.25 + Vector3.UP * 3.0, cor, cor.darkened(0.4), 0.18, 0.05, 0.4, 14.0)


## Toda tinta que vai explodir borbulha antes. Num especial roubado, a de todo mundo.
func _ferver(l: Lutador, luta: Luta, delta: float) -> void:
	var roubado := l.golpe_atual != l.dados.especial
	for e in luta.efeitos:
		if e.tipo == Efeito.Tipo.POCA and (roubado or e.dono == l.indice) and EfeitosPoder.as_vezes(9.0, delta):
			var cor := casa.cores[e.dono]
			var a := randf() * TAU
			casa.baforadas.soltar(e.posicao + Vector3(cos(a), 0.05, sin(a)) * e.raio * randf(), Vector3.UP * 3.5, cor, cor.lightened(0.5), 0.22, 0.05, 0.35, 5.0)


func _encenar(l: Lutador, boneco: LutadorVisao, cor: Color, delta: float) -> void:
	var b := casa.baforadas
	var claro := cor.lightened(0.45)
	match boneco.cena:
		Cenas.ENTRADA:
			if boneco.tempo_cena > 0.0 and not boneco.visible and EfeitosPoder.as_vezes(110.0, delta):
				var a := randf() * TAU
				b.soltar(l.posicao + Vector3(cos(a), 0.05, sin(a)) * randf() * 0.9, Vector3.UP * 3.0, cor, claro, 0.28, 0.05, 0.35, 6.0)
		Cenas.PROVOCACAO:
			# Risca a tinta no ar por onde a mao passa.
			if boneco.tempo_cena > 0.05 and boneco.tempo_cena < 0.62:
				b.soltar(boneco.mao(true), Vector3.ZERO, cor, cor.darkened(0.3), 0.11, 0.07, 0.6, 0.8)
		Cenas.VITORIA:
			if boneco.passou(Cenas.VITORIA, 0.15) or fmod(boneco.tempo_cena, Cenas.VOLTA) < delta:
				b.estourar(16, boneco.mao(true), Vector3.UP * 1.2, 0.7, 6.0, cor, cor.darkened(0.4), 0.26, 0.7, 12.0)
