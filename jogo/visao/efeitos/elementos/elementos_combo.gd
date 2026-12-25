class_name ElementosCombo
extends DesenhoCombo
## Golpes de combo do Elementalista: cada comando chama um elemento.

const FOGO := ElementosVisao.FOGO
const BRASA := ElementosVisao.BRASA
const AGUA := ElementosVisao.AGUA
const FUNDO := ElementosVisao.FUNDO
const VENTO := ElementosVisao.VENTO
const CEU := ElementosVisao.CEU
const TERRA := Color(0.93, 0.8, 0.6)
const TERRA_FUNDO := Color(0.42, 0.3, 0.2)

var _jorro := Jorro.new()


func _montar() -> void:
	for nome: String in ["fogo_d", "fogo_e", "cometa"]:
		nova_peca(nome, Objetos.malha("labareda"), Objetos.material())
	for i in 3:
		nova_peca("pedra%d" % i, Objetos.malha("pedra"), Objetos.material())
	nova_peca("punho", Objetos.malha("punho_pedra"), Objetos.material())
	nova_peca("coluna", Objetos.malha("redemoinho"), Objetos.material())
	add_child(_jorro)


func limpar() -> void:
	super()
	_jorro.hide()


func _sempre() -> void:
	_jorro.hide()


func _desenhar() -> void:
	var frente := l.direcao
	var passou := float(n - g.preparo) / 60.0
	var reto := Basis.looking_at(frente)
	match curto:
		"fogo":
			for lado: String in ["d", "e"]:
				var mao := boneco.mao(lado == "d")
				if volta < 0.4:
					var treme := 1.0 + 0.14 * sin(n * 1.9 + (2.0 if lado == "e" else 0.0))
					por("fogo_" + lado, Transform3D(reto, mao), (lerpf(0.35, 0.7, ida) if not batendo and volta <= 0.0 else 1.05) * treme, 16.0)
				soltar(26.0 * (1.0 - volta), mao, 0.12, Vector3.UP * 1.6, FOGO, BRASA, 0.18, 0.3, -5.0)
			if nova:
				estourar(26, alvo(), frente * 0.9, 0.7, 10.0, FOGO, BRASA, 0.36, 0.42, -4.0)
		"agua":
			# A onda da a volta pela frente, da esquerda para a direita.
			if n > g.preparo - 4 and volta < 0.35:
				var t := clampf((n - g.preparo + 4) / float(g.ativo + 6), 0.0, 1.0)
				var ponta := l.posicao + frente.rotated(Vector3.UP, lerpf(1.7, -1.5, t)) * 2.7 + Vector3.UP * (0.75 + 0.7 * sin(PI * t))
				_jorro.ligar(boneco.mao(false).lerp(boneco.mao(true), 0.5), ponta, 0.27 * (1.0 - volta / 0.35), 0.4)
				estourar(2, ponta, frente * 0.2 + Vector3.UP * 0.4, 0.9, 4.0, AGUA, FUNDO, 0.24, 0.45, 13.0)
			if nova:
				arco(0.12, true, 1.0, 2.6, AGUA, 0.34)
				arco(0.2, true, 0.8, 2.1, Color(0.3, 0.6, 0.95), 0.3, 0.03)
		"pedra":
			if n > g.preparo - 1 and volta < 0.85:
				for i in 3:
					var sai := smoothstep(0.0, 0.09, passou - 0.035 * i)
					var some := 1.0 - smoothstep(0.55, 0.85, volta)
					var onde := l.posicao + frente * (0.85 + 0.55 * i)
					var tamanho := (0.55 + 0.25 * i) * sai * some
					if tamanho > 0.03:
						ja("pedra%d" % i, Transform3D(Basis(Vector3.UP, i * 2.1) * Basis(Vector3.RIGHT, -0.3), onde + Vector3.DOWN * 0.1), tamanho, 10.0)
			if nova:
				onda(l.posicao + frente * g.alcance, 1.4, TERRA)
				estourar(26, l.posicao + frente * g.alcance + Vector3.UP * 0.1, Vector3.UP * 0.8, 0.9, 8.0, TERRA, TERRA_FUNDO, 0.32, 0.5, 9.0)
		"punho":
			var mao := boneco.mao(true)
			if volta < 0.7:
				por("punho", Transform3D(reto if n > g.preparo else base() * Basis(Vector3.UP, 0.4 * (1.0 - ida)), mao), 1.55 * smoothstep(0.2, 0.75, ida), 11.0)
			if not batendo and volta <= 0.0:
				soltar(60.0, mao, 0.5, (mao - pe() - Vector3.UP * 0.4) * 1.2, TERRA, TERRA_FUNDO, 0.16, 0.25)
			if nova:
				estourar(30, alvo(), frente * 0.8 + Vector3.UP * 0.2, 0.9, 11.0, TERRA, TERRA_FUNDO, 0.32, 0.5, 9.0)
				reta(mao - frente * 1.2, mao + frente * 1.6, 0.42, TERRA, 0.2)
		"coluna":
			var chao := l.posicao + frente * g.alcance
			if n > g.preparo - 3 and volta < 0.7:
				por("coluna", Transform3D(Basis(Vector3.UP, -n * 0.55), chao), 1.15, 9.0)
				soltar(60.0, chao + Vector3.UP * randf_range(0.2, 2.2), 0.6, Vector3.UP * 4.5, VENTO, CEU, 0.18, 0.32)
			if nova:
				onda(chao, 1.3, VENTO)
				arco(-1.3, false, 1.3, 1.8, VENTO, 0.3)
		"vento":
			if nova:
				var giro: float = [0.35, -0.35, 0.0][batida]
				arco(giro, batida == 1, 1.15, 1.9, VENTO, 0.28)
				arco(giro + 0.1, batida == 1, 1.05, 1.5, CEU, 0.24, 0.03)
				if batida == 2:
					arco(PI / 2, false, 1.2, 1.9, VENTO, 0.3)
				estourar(8, alvo(), frente * 1.2, 0.6, 10.0, VENTO, CEU, 0.22, 0.3)
		"cometa":
			var caindo := n > g.preparo and l.no_ar()
			if not _caiu and (ida > 0.3 or caindo):
				# A cauda do fogo sobe: ele e a cabeca do cometa.
				por("cometa", Transform3D(Basis.looking_at(Vector3.DOWN, frente), pe() + Vector3.UP * (0.35 if caindo else 0.75)), 1.9 if caindo else 0.9, 14.0)
				soltar(90.0, pe() + Vector3.UP * 0.6, 0.35, Vector3.UP * 4.0, FOGO, BRASA, 0.32, 0.35, -4.0)
			if pousou:
				onda(l.posicao, 2.1, FOGO)
				estourar(40, l.posicao + Vector3.UP * 0.15, Vector3.UP * 0.35, 1.4, 10.0, FOGO, BRASA, 0.42, 0.5, -3.0)
