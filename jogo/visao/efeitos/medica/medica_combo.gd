class_name MedicaCombo
extends DesenhoCombo
## Golpes de combo da Medica: instrumento certo na mao certa, e dose alta.

const REMEDIO := MedicaVisao.REMEDIO
const CLARO := MedicaVisao.CLARO
const FUNDO := MedicaVisao.FUNDO
const FIO := Color(0.86, 1.0, 0.97)
const CHOQUE := Color(1.0, 0.93, 0.45)


func _montar() -> void:
	for i in 3:
		nova_peca("bisturi%d" % i, Objetos.malha("bisturi"), Objetos.material())
		nova_peca("raio%d" % i, Objetos.malha("raio"), Objetos.material())
	guardar("seringa", Objetos.peca("medica", "seringa"))
	guardar("frasco", Objetos.peca("medica", "frasco"))
	nova_peca("gigante", Objetos.malha("seringa_grande"), Objetos.material())


func _desenhar() -> void:
	var frente := l.direcao
	var lado := frente.cross(Vector3.UP)
	var passou := float(n - g.preparo) / 60.0
	var mao := boneco.mao(true)
	var reto := Basis.looking_at(frente)
	match curto:
		"bisturi":
			if volta < 0.6:
				por("bisturi0", Transform3D(_da_mao(mao), mao), 1.1, 18.0)
			if nova:
				# Um fio so, comprido e fino.
				arco(0.07, true, 1.3, 2.1, FIO, 0.34)
				reta(alvo() - lado * 1.1 + Vector3.UP * 0.1, alvo() + lado * 1.1 + Vector3.UP * 0.25, 0.07, Color.WHITE, 0.3, 0.05)
				estourar(8, alvo(), lado * 0.6, 0.5, 8.0, Color.WHITE, REMEDIO, 0.1, 0.3)
		"injecao":
			if volta < 0.7:
				por("seringa", Transform3D(reto, mao + frente * 0.12), SeringaVisao.TAMANHO * 1.5, 14.0)
			if n > g.preparo and volta < 0.5:
				soltar(60.0, alvo(), 0.3, Vector3.UP * 1.5, CLARO, REMEDIO, 0.12, 0.45, -1.0)
			if nova:
				reta(mao, mao + frente * 1.1, 0.12, CLARO, 0.24)
				estourar(20, alvo(), Vector3.UP * 0.4, 0.9, 5.0, CLARO, REMEDIO, 0.16, 0.5)
		"gas":
			var onde := l.posicao + frente * g.alcance
			if n <= g.preparo:
				por("frasco", Transform3D(reto * Basis(Vector3.BACK, n * 0.25), mao + Vector3.UP * 0.12), FrascoVisao.TAMANHO * 1.3 * smoothstep(0.1, 0.5, ida), 16.0)
			if nova:
				sumir("frasco")
				onda(onde, 1.5, REMEDIO)
				estourar(12, onde + Vector3.UP * 0.4, Vector3.UP * 0.5, 1.0, 9.0, Color.WHITE, FIO, 0.09, 0.45, 12.0)
				# A nuvem abre baixa e gorda, e sobe devagar.
				for i in 26:
					var a := TAU * i / 26.0
					var fora := Vector3(cos(a), 0.15 + 0.5 * (i % 3), sin(a))
					casa.baforadas.soltar(onde + fora * 0.35 + Vector3.UP * 0.4, fora * randf_range(1.5, 4.2), CLARO, REMEDIO.lerp(FUNDO, randf() * 0.5), 0.42, 0.12, randf_range(0.4, 0.65), -1.0)
		"choque":
			var esquerda := boneco.mao(false)
			if ida > 0.3 and volta < 0.5:
				# O raio pula de uma mao para a outra, e no golpe entra nele.
				var vao := mao - esquerda
				if vao.length() > 0.05 and (n / 2) % 2 == 0:
					ja("raio0", Transform3D(Basis.looking_at(vao.normalized(), frente) * Basis(Vector3.BACK, n * 1.7), esquerda), maxf(0.3, vao.length()), 30.0)
				soltar(50.0, mao.lerp(esquerda, 0.5), 0.2, Vector3.ZERO, Color.WHITE, CHOQUE, 0.1, 0.18)
			if n > g.preparo and volta < 0.4 and (n / 2) % 2 == 0:
				for i in 2:
					var rumo := frente.rotated(Vector3.UP, sin(n * 2.3 + i * 2.0) * 0.5).rotated(lado, cos(n * 1.9 + i) * 0.5)
					ja("raio%d" % (i + 1), Transform3D(Basis.looking_at(rumo) * Basis(Vector3.BACK, n * 0.9 + i), mao.lerp(esquerda, i)), 1.35, 30.0)
			if nova:
				boneco.brilhar(0.5, CHOQUE)
				casa.bonecos[_mais_perto()].brilhar(0.8, CHOQUE)
				reta(mao, alvo() + frente * 1.0, 0.3, CHOQUE, 0.24)
				estourar(28, alvo(), frente * 0.3, 1.1, 12.0, Color.WHITE, CHOQUE, 0.14, 0.35)
		"seringa":
			var onde := l.posicao + frente * g.alcance
			if ida > 0.3 and n <= g.preparo:
				soltar(60.0, onde + Vector3.UP * 0.05, 0.4, Vector3.UP * 2.0, CLARO, REMEDIO, 0.18, 0.35)
			if n > g.preparo - 2 and volta < 0.75:
				var sobe := lerpf(-1.9, 0.15, smoothstep(0.0, 0.1, passou + 0.03)) - 2.2 * smoothstep(0.35, 0.75, volta)
				ja("gigante", Transform3D(Basis(Vector3.UP, 0.5), onde + Vector3.UP * sobe), 1.0, 9.0)
			if nova:
				onda(onde, 1.4, REMEDIO)
				estourar(24, onde + Vector3.UP * 0.2, Vector3.UP * 1.1, 0.7, 8.0, CLARO, REMEDIO, 0.28, 0.5, 6.0)
		"tres":
			if n <= g.preparo or batida < 2:
				for i in 3:
					por("bisturi%d" % i, Transform3D(_da_mao(mao) * Basis(Vector3.UP, 0.4 * (i - 1)), mao), 0.95 * smoothstep(0.1, 0.6, ida), 16.0)
			elif volta < 0.3:
				# No terceiro os tres saem voando em leque.
				var t := float(n - g.preparo - 2 * g.intervalo) / 60.0
				for i in 3:
					var rumo := frente.rotated(Vector3.UP, 0.28 * (i - 1))
					ja("bisturi%d" % i, Transform3D(Basis.looking_at(rumo), l.posicao + Vector3.UP * 1.3 + rumo * (0.8 + 13.0 * t)), 1.05, 14.0)
			if nova and batida < 2:
				for i in 3:
					arco(0.4 if batida == 0 else -0.4, batida == 1, 0.95 + 0.16 * i, 1.8, FIO if i != 1 else REMEDIO, 0.26, 0.01 * i)
			elif nova:
				for i in 3:
					var rumo := frente.rotated(Vector3.UP, 0.28 * (i - 1))
					reta(l.posicao + Vector3.UP * 1.3 + rumo * 0.7, l.posicao + Vector3.UP * 1.3 + rumo * 3.2, 0.09, FIO, 0.3)
				estourar(12, alvo(), frente * 0.6, 0.7, 8.0, Color.WHITE, REMEDIO, 0.1, 0.3)
		"agulha":
			var caindo := n > g.preparo and l.no_ar()
			if ida > 0.2 and volta < 0.6:
				# De ponta para baixo, com o embolo na mao dela.
				var maos := (mao + boneco.mao(false)) / 2.0
				por("gigante", Transform3D(Basis(Vector3.RIGHT, PI), maos + Vector3.UP * 0.35 + frente * 0.12), 0.85, 12.0)
			if caindo:
				soltar(70.0, pe() + Vector3.UP * 0.4, 0.25, Vector3.UP * 3.5, CLARO, REMEDIO, 0.14, 0.3)
			if pousou:
				onda(l.posicao + frente * 0.4, 1.7, REMEDIO)
				estourar(28, l.posicao + frente * 0.4 + Vector3.UP * 0.1, Vector3.UP * 0.6, 1.1, 8.0, CLARO, REMEDIO, 0.28, 0.5, 6.0)


## A lamina sai da mao para longe do corpo.
func _da_mao(mao: Vector3) -> Basis:
	var fora := mao - pe() - Vector3.UP * 1.3
	return Basis.looking_at((fora.normalized() + l.direcao * 0.6).normalized())


func _mais_perto() -> int:
	var qual := quem
	var perto := INF
	for i in casa.bonecos.size():
		var longe := casa.bonecos[i].global_position.distance_to(alvo())
		if i != quem and longe < perto:
			perto = longe
			qual = i
	return qual
