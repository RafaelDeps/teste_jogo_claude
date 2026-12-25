class_name DjCombo
extends DesenhoCombo
## Golpes de combo do DJ: som que se ve. Barras de volume, disco que vai e volta, caixa na cabeca.

const ROSA := DjVisao.ROSA
const AGUA := DjVisao.AGUA
const ROXO := Color(0.6, 0.3, 1.0)
const PO := Color(0.9, 0.85, 0.8)
const PO_FUNDO := Color(0.5, 0.45, 0.45)
const BARRAS := 5
const GOMOS := 6

var _som := ShaderMaterial.new()


func _montar() -> void:
	_som.shader = load("res://jogo/visao/shaders/anel_som.gdshader")
	for i in 2:
		nova_peca("parede%d" % i, AnelSom._fazer_parede(), _som)
	for i in 3:
		nova_peca("aro%d" % i, aro(0.05), aceso(Color([ROSA, AGUA, ROXO][i], 0.9)))
	nova_peca("disco", Objetos.malha("disco"), Objetos.material())
	guardar("caixa", Objetos.peca("dj", "caixa"))
	var gomo := BoxMesh.new()
	gomo.size = Vector3(0.24, 0.24, 0.1)
	for i in BARRAS:
		for k in GOMOS:
			nova_peca("gomo%d_%d" % [i, k], gomo, aceso(AGUA.lerp(ROSA, float(k) / (GOMOS - 1))))


func _desenhar() -> void:
	var frente := l.direcao
	var passou := float(n - g.preparo) / 60.0
	var reto := Basis.looking_at(frente)
	_som.set_shader_parameter("momento", n / 60.0)
	_som.set_shader_parameter("forca", 1.0 - volta * 0.6)
	match curto:
		"tapas":
			if n > g.preparo and volta < 0.55:
				var abre := smoothstep(0.0, 0.16, passou)
				ja("parede0", Transform3D(Basis.from_scale(Vector3(lerpf(0.5, g.raio, abre), 1.1 * (1.0 - volta), lerpf(0.5, g.raio, abre))), l.posicao + Vector3.UP * 0.05), 1.0, 9.0)
				ja("aro0", Transform3D(Basis(), l.posicao + Vector3.UP * (0.9 + 0.4 * abre)), lerpf(0.4, g.raio * 0.9, abre), 14.0)
				ja("aro1", Transform3D(Basis(Vector3.RIGHT, 0.12), l.posicao + Vector3.UP * 1.0), lerpf(0.3, g.raio * 0.7, abre), 14.0)
			if nova:
				estourar(20, l.posicao + Vector3.UP, Vector3.UP * 0.1, 1.5, 10.0, Color.WHITE, ROSA, 0.2, 0.35)
		"disco":
			var longe := l.posicao + frente * (g.alcance + 0.9) + Vector3.UP * 1.25
			var mao := boneco.mao(true)
			var gira := Basis(Vector3.UP, n * 0.9) * Basis(Vector3.RIGHT, PI / 2)
			if n <= g.preparo:
				por("disco", Transform3D(base() * Basis(Vector3.RIGHT, PI / 2), mao), 0.95 * smoothstep(0.1, 0.6, ida), 16.0)
			elif volta < 0.35:
				# Vai rapido e volta para a mao, por fora.
				var t := clampf(float(n - g.preparo) / (g.ativo + 5), 0.0, 1.0)
				var vai := sin(PI * t)
				var fora := frente.cross(Vector3.UP) * 0.55 * sin(TAU * t)
				ja("disco", Transform3D(gira, mao.lerp(longe, vai) + fora), 1.25, 16.0)
				soltar(70.0, mao.lerp(longe, vai) + fora, 0.12, Vector3.ZERO, AGUA if n % 2 else ROSA, ROXO, 0.1, 0.25)
			if nova:
				arco(0.05, batida == 1, 1.2, 2.5, ROSA if batida == 0 else AGUA, 0.3)
				estourar(12, alvo(), frente * (0.6 if batida == 0 else -0.6), 0.9, 9.0, Color.WHITE, ROSA if batida == 0 else AGUA, 0.18, 0.3)
		"grave":
			var onde := l.posicao + frente * g.alcance * 0.6 + Vector3.UP * 0.05
			if n > g.preparo and volta < 0.7:
				var abre := smoothstep(0.0, 0.22, passou)
				ja("parede0", Transform3D(Basis.from_scale(Vector3(lerpf(0.4, 2.3, abre), 0.55 * (1.0 - volta), lerpf(0.4, 2.3, abre))), onde), 1.0, 9.0)
				for i in 3:
					var t := clampf(passou / 0.24 - 0.22 * i, 0.0, 1.0)
					ja("aro%d" % i, Transform3D(Basis(), onde + Vector3.UP * (0.03 + 0.05 * i)), lerpf(0.2, 2.5, t) if t < 1.0 else 0.0, 14.0)
			if nova:
				onda(onde, 2.1, ROXO)
				estourar(20, onde, Vector3.UP * 0.25, 1.5, 9.0, PO, PO_FUNDO, 0.32, 0.45)
				boneco.pulsar(1.0)
		"caixa":
			var maos := (boneco.mao(true) + boneco.mao(false)) / 2.0
			if volta < 0.7:
				# A caixa tem o pe na origem: segura pelos lados.
				var vira := reto * Basis(Vector3.RIGHT, -0.9 if n > g.preparo else 0.25 * ida)
				var treme := 1.0 + (0.12 * sin(n * 2.2) if batendo else 0.0)
				por("caixa", Transform3D(vira, maos + vira * Vector3(0, -0.35, -0.2)), 1.05 * smoothstep(0.05, 0.45, ida) * treme, 14.0)
			if n > g.preparo and volta < 0.4:
				var abre := smoothstep(0.0, 0.2, passou)
				for i in 2:
					ja("aro%d" % i, Transform3D(reto * Basis(Vector3.RIGHT, PI / 2), alvo() + frente * (0.3 + 0.7 * abre * (i + 1))), lerpf(0.4, 1.5 - 0.4 * i, abre), 14.0)
			if nova:
				onda(l.posicao + frente * g.alcance, 1.5, ROSA)
				_faiscar(26, alvo())
		"volume":
			# Um medidor de volume sobe do chao na frente dele e estoura no vermelho.
			if n > g.preparo - 2 and volta < 0.7:
				var chao := l.posicao + frente * g.alcance
				var lado := frente.cross(Vector3.UP)
				for i in BARRAS:
					var cheio := smoothstep(0.0, 0.1, passou + 0.03 - 0.008 * absf(i - 2)) * (GOMOS - 0.7 * absf(i - 2) + 0.8 * sin(n * 0.9 + i * 2.0)) * (1.0 - smoothstep(0.3, 0.7, volta))
					for k in GOMOS:
						if k < cheio:
							por("gomo%d_%d" % [i, k], Transform3D(reto, chao + lado * (i - 2) * 0.29 + Vector3.UP * (0.2 + 0.36 * k)), 1.0, 24.0)
			if nova:
				arco(-1.3, false, 1.3, 1.9, ROSA, 0.3)
				_faiscar(16, alvo() + Vector3.UP * 0.8)
		"notas":
			if volta < 0.4:
				por("disco", Transform3D(base() * Basis(Vector3.UP, n * 0.7) * Basis(Vector3.RIGHT, PI / 2), boneco.mao(batida != 1)), 0.75, 16.0)
			if nova:
				var tinta: Color = [ROSA, AGUA, ROXO][batida]
				arco([0.5, -0.5, 0.0][batida], batida == 1, 1.15, 1.8, tinta, 0.3)
				_faiscar(10, alvo())
			if batida >= 0 and volta < 0.3:
				por("aro%d" % batida, Transform3D(reto * Basis(Vector3.RIGHT, PI / 2), alvo()), 0.5 + 0.12 * ((n - g.preparo) % 5), 12.0)
		"voador":
			var caindo := n > g.preparo and l.no_ar()
			if not _caiu or volta < 0.5:
				por("disco", Transform3D(Basis(Vector3.UP, n * 0.5) * Basis(Vector3.RIGHT, PI / 2), pe() + Vector3.UP * 0.04), 2.1 * smoothstep(0.1, 0.6, ida), 14.0)
			if caindo:
				soltar(80.0, pe(), 0.7, Vector3.UP * 3.0, AGUA if n % 2 else ROSA, ROXO, 0.12, 0.3)
			if pousou:
				onda(l.posicao, 2.2, ROSA)
				estourar(24, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.2, 1.5, 10.0, PO, PO_FUNDO, 0.34, 0.45)
			if _caiu and volta < 0.6:
				ja("parede0", Transform3D(Basis.from_scale(Vector3(lerpf(0.6, 2.2, volta / 0.6), 0.7 * (1.0 - volta), lerpf(0.6, 2.2, volta / 0.6))), l.posicao + Vector3.UP * 0.04), 1.0, 9.0)


func _faiscar(quantas: int, onde: Vector3) -> void:
	estourar(quantas, onde, Vector3.UP * 0.2, 1.2, 9.0, Color.WHITE, ROSA, 0.16, 0.35)
	estourar(quantas / 2, onde, Vector3.UP * 0.2, 1.2, 11.0, Color.WHITE, AGUA, 0.14, 0.35)
