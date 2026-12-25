class_name InvocadoraCombo
extends DesenhoCombo
## Golpes de combo da Invocadora: um pedaco de cada fera aparece no corpo dela, bate e vai embora.

const OSSO := LancaVisao.OSSO
const VENTO := LancaVisao.VENTO
const NEVOA := Color(0.62, 0.86, 1.0)
## A perna da fera desce em -Y; assim ela aponta para a frente.
const PARA_FRENTE := Basis(Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, -1, 0))


func _montar() -> void:
	guardar("lanca", LancaVisao.nova())
	for nome: String in ["lobo_cabeca", "lobo_queixo", "unica_cabeca", "unica_queixo"]:
		nova_peca(nome, Bicho.malha(nome), Objetos.material())
	nova_peca("pata_d", Bicho.malha("urso_canela_fd"), Objetos.material())
	nova_peca("pata_e", Bicho.malha("urso_canela_fe"), Objetos.material())
	nova_peca("garra_d", Bicho.malha("lobo_canela_fd"), Objetos.material())
	nova_peca("garra_e", Bicho.malha("lobo_canela_fe"), Objetos.material())


func _desenhar() -> void:
	var frente := l.direcao
	var passou := float(n - g.preparo) / 60.0
	var reto := Basis.looking_at(frente)
	match curto:
		"lanca":
			if boneco.corpo:
				boneco.corpo.guardar("lanca", 0.0)
			if volta < 0.7:
				var meio := boneco.mao(true)
				var rumo := frente if n > g.preparo else (boneco.mao(false) - boneco.mao(true) + frente * 0.6).normalized()
				por("lanca", Transform3D(Basis.looking_at(rumo) * Basis(Vector3.UP, PI), meio + rumo * 0.25), 1.05, 20.0)
			if nova:
				reta(l.posicao + Vector3.UP * 1.2 + frente * 0.7, l.posicao + Vector3.UP * 1.2 + frente * 3.2, 0.2, OSSO, 0.26)
				estourar(14, alvo() + frente * 0.5, frente, 0.5, 11.0, OSSO, VENTO, 0.16, 0.3)
		"mordida":
			# Abre no preparo, fecha no golpe.
			var abre := lerpf(0.2, 0.95, ida) if n <= g.preparo else 0.95 * (1.0 - smoothstep(0.0, 0.05, passou))
			if volta < 0.6:
				_boca("lobo", Transform3D(reto, boneco.mao(true) - frente * 0.05), abre, 1.25)
			if nova:
				arco(PI / 2, false, 1.25, 1.7, OSSO, 0.2)
				arco(-PI / 2, false, 1.2, 1.7, OSSO, 0.2)
				estourar(22, alvo(), frente * 0.3, 1.0, 10.0, Color(1.0, 0.98, 0.75), Color(1.0, 0.8, 0.2), 0.24, 0.3)
		"patada":
			var mao := boneco.mao(false)
			if volta < 0.6:
				var braco := (mao - pe() - Vector3.UP * 1.35).normalized()
				por("pata_e", Transform3D(Basis.looking_at(braco) * PARA_FRENTE, mao - braco * 0.45), 1.35 * smoothstep(0.0, 0.6, ida), 14.0)
			if nova:
				for i in 3:
					arco(0.18, true, 0.95 + 0.22 * i, 1.95, OSSO if i != 1 else NEVOA, 0.34, 0.012 * i)
				estourar(20, alvo(), frente * 0.4, 1.0, 9.0, Color.WHITE, NEVOA, 0.32, 0.45, 6.0)
		"patas":
			if volta < 0.7:
				for lado: String in ["d", "e"]:
					var mao := boneco.mao(lado == "d")
					var vira := reto * Basis(Vector3.RIGHT, lerpf(-0.5, 0.35, 1.0 if n > g.preparo else 0.0)) * PARA_FRENTE
					por("pata_" + lado, Transform3D(vira, mao - frente * 0.25 + Vector3.UP * 0.2), 1.6 * smoothstep(0.1, 0.6, ida), 14.0)
			if ida > 0.35 and n <= g.preparo:
				soltar(40.0, pe() + Vector3.UP * 1.6 - frente * 0.4, 0.7, Vector3.UP * 1.5, Color.WHITE, NEVOA, 0.24, 0.4)
			if nova:
				var onde := l.posicao + frente * g.alcance
				onda(onde, 1.9, OSSO)
				arco(PI / 2 - 0.25, false, 1.2, 2.2, OSSO, 0.3)
				arco(PI / 2 + 0.25, false, 1.2, 2.2, OSSO, 0.3)
				estourar(26, onde + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.4, 9.0, Color.WHITE, NEVOA, 0.4, 0.5)
		"chifres":
			if volta < 0.65:
				var sobe := lerpf(0.55, 0.85, ida) if n <= g.preparo else lerpf(0.85, 1.75, smoothstep(0.0, 0.1, passou))
				var gira := reto * Basis(Vector3.RIGHT, -0.75 if n <= g.preparo else lerpf(-0.75, 0.5, smoothstep(0.0, 0.1, passou)))
				_boca("unica", Transform3D(gira, pe() + frente * 0.45 + Vector3.UP * sobe), 0.15, 0.95 * smoothstep(0.15, 0.7, ida))
			if nova:
				arco(-1.25, false, 1.3, 2.0, OSSO, 0.36)
				arco(-1.85, false, 1.3, 2.0, OSSO, 0.36)
				estourar(18, alvo(), Vector3.UP, 0.6, 9.0, Color.WHITE, NEVOA, 0.28, 0.45)
		"garras":
			if volta < 0.45:
				for lado: String in ["d", "e"]:
					var mao := boneco.mao(lado == "d")
					var braco := (mao - pe() - Vector3.UP * 1.35).normalized()
					por("garra_" + lado, Transform3D(Basis.looking_at(braco) * PARA_FRENTE, mao - braco * 0.3), 1.45, 14.0)
			if nova:
				var giro: float = [0.75, -0.75, 0.0][batida]
				for i in 2:
					arco(giro, batida == 1, 1.0 + 0.24 * i, 1.75, OSSO if i else NEVOA, 0.3, 0.015 * i)
				estourar(8, alvo(), frente * 0.6, 0.8, 9.0, Color.WHITE, NEVOA, 0.18, 0.3)
		"perna":
			var caindo := n > g.preparo and l.no_ar()
			if not _caiu and (ida > 0.3 or caindo):
				var desce := Basis.looking_at((Vector3.DOWN + frente * 0.35).normalized(), frente)
				_boca("lobo", Transform3D(desce, pe() + frente * 0.55 + Vector3.UP * (0.55 if caindo else 0.8)), 0.8 if n <= g.preparo else 0.1, 1.5)
				soltar(70.0, pe() + Vector3.UP * 0.9, 0.4, Vector3.UP * 3.0, Color.WHITE, NEVOA, 0.22, 0.3)
			if pousou:
				onda(l.posicao + frente * 0.5, 1.9, OSSO)
				estourar(24, l.posicao + frente * 0.5 + Vector3.UP * 0.1, Vector3.UP * 0.3, 1.4, 8.0, Color.WHITE, NEVOA, 0.38, 0.5)


## Cabeca e queixo da fera, com a boca aberta `abre` radianos.
func _boca(qual: String, onde: Transform3D, abre: float, tamanho: float) -> void:
	var cabeca := onde * Transform3D(Basis(Vector3.RIGHT, abre * 0.35), Vector3.ZERO)
	por(qual + "_cabeca", cabeca, tamanho, 13.0)
	var fora: Vector3 = Bicho._lugares[qual + "_queixo"] - Bicho._lugares[qual + "_cabeca"]
	por(qual + "_queixo", cabeca * Transform3D(Basis(Vector3.RIGHT, -abre), fora * tamanho), tamanho, 13.0)
