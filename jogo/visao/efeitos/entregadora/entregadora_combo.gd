class_name EntregadoraCombo
extends DesenhoCombo
## Golpes de combo da Entregadora: rodas que riscam neon, a mochila de porrete e a rampa que ela leva junto.

const NEON := EntregadoraVisao.NEON
const LARANJA := EntregadoraVisao.LARANJA
const PAPELAO := EntregadoraVisao.PAPELAO


func _montar() -> void:
	nova_peca("mochila", Objetos.malha("mochila"), Objetos.material())
	nova_peca("rampa", Objetos.malha("rampa"), Objetos.material())
	for i in 2:
		nova_peca("roda%d" % i, aro(0.12), aceso(Color(NEON if i == 0 else LARANJA, 0.95)))
		nova_peca("aro%d" % i, aro(0.035), aceso(Color(NEON if i == 0 else LARANJA, 0.9)))


func _desenhar() -> void:
	var frente := l.direcao
	var passou := float(n - g.preparo) / 60.0
	var reto := Basis.looking_at(frente)
	var em_pe := reto * Basis(Vector3.BACK, PI / 2)
	match curto:
		"rodas":
			if batida >= 0 and volta < 0.3:
				_roda(batida, osso("pe_d" if batida == 0 else "pe_e").origin, em_pe, 0.32)
			if nova:
				arco(-0.35 if batida == 0 else 0.35, batida == 1, 1.15, 1.7, NEON if batida == 0 else LARANJA, 0.28)
				_faiscas(12, alvo(), frente * 0.6)
		"piao":
			var pe_d := osso("pe_d").origin
			if n > g.preparo and volta < 0.35:
				por("aro0", Transform3D(Basis(Vector3.RIGHT, 0.06), l.posicao + Vector3.UP * 0.35), g.raio * smoothstep(0.0, 0.08, passou) * 0.95, 14.0)
				por("aro1", Transform3D(Basis(Vector3.RIGHT, -0.08), l.posicao + Vector3.UP * 0.6), g.raio * smoothstep(0.03, 0.12, passou) * 0.7, 14.0)
				soltar(120.0, pe_d, 0.1, (pe_d - l.posicao) * 3.0, Color.WHITE, NEON, 0.08, 0.3, 4.0)
			if batendo and (n - g.preparo) % 3 == 1:
				riscar(Transform3D(Basis(Vector3.UP, n * 1.3).scaled_local(Vector3.ONE * g.raio), l.posicao + Vector3.UP * 0.5), true, NEON, 0.24)
			if nova:
				_faiscas(24, l.posicao + Vector3.UP * 0.3, Vector3.UP * 0.2)
		"mochila":
			var mao := boneco.mao(true)
			if volta < 0.6:
				# A caixa fica do outro lado da alca, puxada para fora pelo giro.
				var fora := (mao - pe() - Vector3.UP * 1.3).normalized()
				var lado := fora.cross(Vector3.UP).normalized()
				por("mochila", Transform3D(Basis(lado, -fora, lado.cross(-fora)), mao), 1.15 * smoothstep(0.0, 0.5, ida), 14.0)
			if nova:
				arco(0.1, false, 1.2, 1.9, PAPELAO, 0.28)
				estourar(18, alvo(), frente * 0.5, 1.0, 9.0, PAPELAO, LARANJA, 0.14, 0.45, 9.0)
		"atropelo":
			if n <= g.preparo:
				# Arranca no lugar: as rodas giram e queimam o chao.
				for lado: String in ["pe_d", "pe_e"]:
					soltar(70.0 * ida, osso(lado).origin + Vector3.DOWN * 0.1, 0.05, -frente * 5.0 + Vector3.UP * 1.5, Color.WHITE, LARANJA, 0.09, 0.3, 6.0)
				_roda(0, pe() + Vector3.UP * 0.1, Basis(), 0.75 * ida)
			if nova:
				var de := l.posicao + Vector3.UP * 1.0
				for i in 3:
					reta(de - frente * 0.6 + Vector3.UP * (0.35 * i - 0.45), de + frente * 4.2 + Vector3.UP * (0.35 * i - 0.45), 0.2, NEON if i != 1 else LARANJA, 0.4, 0.015 * i)
				onda(l.posicao, 1.3, NEON)
				_faiscas(26, l.posicao + Vector3.UP * 0.2, -frente * 0.9)
				boneco.brilhar(0.5)
			if n > g.preparo and volta < 0.5:
				soltar(90.0, pe() + Vector3.UP * 0.8, 0.45, -frente * 2.0, Color.WHITE, NEON, 0.09, 0.3)
		"rampa":
			if ida > 0.3 and volta < 0.75:
				por("rampa", Transform3D(reto, l.posicao + frente * 0.15), 0.9 * smoothstep(0.3, 0.8, ida), 12.0)
			if n > g.preparo and volta < 0.4:
				_roda(0, osso("pe_d").origin, em_pe, 0.34)
				_roda(1, osso("pe_e").origin, em_pe, 0.3)
			if nova:
				arco(-1.35, false, 1.2, 1.8, NEON, 0.38)
				arco(-1.45, false, 1.15, 1.45, LARANJA, 0.32, 0.03)
				_faiscas(18, l.posicao + frente * 0.9 + Vector3.UP * 0.5, Vector3.UP)
		"pedalada":
			if volta < 0.35:
				# As duas rodas pedalam uma em volta da outra.
				var meio := l.posicao + frente * 0.95 + Vector3.UP * 1.0
				for i in 2:
					var a := n * 0.75 + PI * i
					_roda(i, meio + (Vector3.UP * sin(a) + frente * cos(a)) * 0.38, em_pe, 0.36 * smoothstep(0.3, 1.0, ida))
			if nova:
				arco(PI / 2 + (0.2 if batida % 2 else -0.2), batida % 2 == 1, 1.05, 1.5, NEON if batida % 2 == 0 else LARANJA, 0.24)
				_faiscas(8, alvo(), frente * 0.5)
		"patins":
			var caindo := n > g.preparo and l.no_ar()
			if not _caiu and (ida > 0.4 or caindo):
				_roda(0, osso("pe_d").origin, em_pe, 0.42)
				_roda(1, osso("pe_d").origin, em_pe, 0.26)
			if caindo:
				soltar(110.0, osso("pe_d").origin, 0.1, Vector3.UP * 5.0, Color.WHITE, NEON, 0.09, 0.3)
			if pousou:
				onda(l.posicao, 1.8, NEON)
				_faiscas(30, l.posicao + Vector3.UP * 0.1, frente * 0.7 + Vector3.UP * 0.3)
				reta(l.posicao + Vector3.UP * 0.08 - frente * 0.2, l.posicao + Vector3.UP * 0.08 + frente * 2.4, 0.16, LARANJA, 0.45)


func _roda(qual: int, onde: Vector3, gira: Basis, tamanho: float) -> void:
	por("roda%d" % qual, Transform3D(gira, onde), tamanho, 16.0)


func _faiscas(quantas: int, onde: Vector3, rumo: Vector3) -> void:
	estourar(quantas, onde, rumo, 1.0, 9.0, Color.WHITE, NEON, 0.1, 0.35, 5.0)
