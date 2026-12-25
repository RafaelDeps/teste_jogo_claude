class_name SucateiroCombo
extends DesenhoCombo
## Golpes de combo do Sucateiro: o que o ima achar pela frente vira arma, e quase tudo termina quebrado.

const FAISCA := SucateiroVisao.FAISCA
const LARANJA := SucateiroVisao.LARANJA
const BRASA := SucateiroVisao.BRASA
const PO := SucateiroVisao.PO
const PO_FUNDO := SucateiroVisao.PO_FUNDO
const ONDAS := 4
const CACOS := 4

var _quebrou_em := Vector3.ZERO


func _montar() -> void:
	for i in ONDAS:
		nova_peca("onda%d" % i, aro(), aceso(Color(LARANJA, 0.85)))
	guardar("bloco", Objetos.peca("sucateiro", "prensa"))
	guardar("chapa", Objetos.peca("sucateiro", "chapa"))
	for i in CACOS:
		guardar("caco%d" % i, Objetos.peca("sucateiro", "chapa"))
	for nome: String in ["motor", "gancho", "calota"]:
		nova_peca(nome, Objetos.malha(nome), Objetos.material())


func _desenhar() -> void:
	var frente := l.direcao
	var passou := float(n - g.preparo) / 60.0
	var ima := boneco.mao(true)
	var reto := Basis.looking_at(frente)
	match curto:
		"fechado":
			# Sucata prensada em volta do ima: vira um martelo.
			if volta < 0.5:
				por("bloco", Transform3D(reto * Basis(Vector3.BACK, 0.3), ima + frente * 0.2), 0.42 * smoothstep(0.1, 0.7, ida), 10.0)
			if nova:
				_faiscas(22, ima + frente * 0.5, frente * 0.6)
				arco(0.05, false, 1.2, 1.5, LARANJA, 0.2)
		"cabecada":
			if not batendo and volta <= 0.0:
				_puxar(ima, frente, g.chama, 1.0)
			if nova:
				_faiscas(26, alvo() + Vector3.UP * 0.2, frente * 0.4 + Vector3.UP * 0.3)
				arco_por_cima(false, 1.1, 1.3, FAISCA, 0.26)
		"sucata":
			var maos := (boneco.mao(true) + boneco.mao(false)) / 2.0
			if not batendo and volta <= 0.0:
				por("chapa", Transform3D(reto * Basis(Vector3.RIGHT, -0.9 + 0.9 * ida), maos + Vector3.UP * 0.15), 1.15 * smoothstep(0.0, 0.4, ida), 12.0)
			if nova:
				_quebrou_em = alvo() + Vector3.UP * 0.2
				sumir("chapa")
				_faiscas(20, _quebrou_em, Vector3.UP * 0.4)
				estourar(10, _quebrou_em, Vector3.UP * 0.3, 1.1, 6.0, PO, PO_FUNDO, 0.28, 0.4)
			# Quebra em pedacos que voam para os lados e caem.
			if n > g.preparo and volta < 0.95:
				for i in CACOS:
					var fora := frente.rotated(Vector3.UP, -1.2 + 0.8 * i) * (2.6 + 0.6 * (i % 2)) + Vector3.UP * (2.6 + i * 0.5)
					var cai := _quebrou_em + fora * passou + Vector3.DOWN * 7.0 * passou * passou
					cai.y = maxf(cai.y, l.posicao.y + 0.1)
					ja("caco%d" % i, Transform3D(Basis(Vector3(1, i, 0.4).normalized(), passou * (9.0 + i)), cai), 0.42 + 0.08 * (i % 2), 6.0)
		"motor":
			var alto := (boneco.mao(true) + boneco.mao(false)) / 2.0 + Vector3.UP * 0.42
			var chao := l.posicao + frente * (g.alcance + 0.15) + Vector3.UP * 0.42
			if n <= g.preparo:
				por("motor", Transform3D(reto * Basis(Vector3.BACK, 0.12 * sin(n * 0.8)), alto.lerp(alto + Vector3.UP * 0.9, 1.0 - smoothstep(0.0, 0.5, ida))), 1.25 * smoothstep(0.05, 0.35, ida), 12.0)
				soltar(26.0, alto, 0.35, Vector3.DOWN, Color(0.2, 0.19, 0.24), Color(0.1, 0.1, 0.12), 0.08, 0.5, 9.0)
			elif volta < 0.75:
				var desce := clampf(passou / 0.05, 0.0, 1.0)
				ja("motor", Transform3D(reto * Basis(Vector3.RIGHT, -0.35) * Basis(Vector3.BACK, 0.2), alto.lerp(chao, desce)), 1.25, 9.0)
				soltar(34.0, chao + Vector3.UP * 0.4, 0.3, Vector3.UP * 1.6, Color(0.55, 0.52, 0.5), Color(0.2, 0.18, 0.18), 0.3, 0.6, -1.0)
			if nova:
				onda(l.posicao + frente * (g.alcance + 0.15), 1.9, LARANJA)
				_faiscas(30, chao, Vector3.UP * 0.5)
				estourar(18, chao, Vector3.UP * 0.2, 1.5, 9.0, PO, PO_FUNDO, 0.42, 0.55)
		"guindaste":
			var fundo := l.posicao + frente * g.alcance
			if n > g.preparo - 2 and volta < 0.8:
				var sobe := smoothstep(0.0, 0.13, passou + 0.03)
				ja("gancho", Transform3D(Basis.looking_at(frente.cross(Vector3.UP)), fundo + Vector3.UP * lerpf(-0.4, 2.35, sobe) * (1.0 - 0.4 * smoothstep(0.4, 0.8, volta))), 1.0, 7.0)
			if ida > 0.3 and not batendo and volta <= 0.0:
				soltar(40.0, fundo + Vector3.UP * 0.05, 0.4, Vector3.UP * 1.4, PO, PO_FUNDO, 0.22, 0.4)
			if nova:
				estourar(16, fundo + Vector3.UP * 0.1, Vector3.UP * 0.9, 0.8, 8.0, PO, PO_FUNDO, 0.34, 0.5)
				_faiscas(14, fundo + Vector3.UP * 1.3, Vector3.UP)
		"calota":
			var mao := osso("mao_e")
			if volta < 0.6:
				por("calota", Transform3D(base() * Basis(Vector3.UP, 0.5 if batida == 1 else -0.4), mao.origin + base() * Vector3(0, 0.05, -0.12)), 1.1, 16.0)
			if nova:
				arco(0.2 if batida == 0 else -0.15, batida == 0, 1.3, 1.45, Color(0.9, 0.95, 1.0), 0.2)
				_faiscas(10, alvo(), frente * 0.4)
		"queda":
			if n > g.preparo and l.no_ar():
				_puxar(ima, Vector3.DOWN, 2.4, 1.0)
				soltar(60.0, pe() + Vector3.UP, 0.4, Vector3.UP * 3.0, FAISCA, LARANJA, 0.08, 0.3)
			if pousou:
				onda(l.posicao, 2.2, LARANJA)
				_faiscas(30, l.posicao + Vector3.UP * 0.2, Vector3.UP * 0.7)
				_quebrou_em = l.posicao + Vector3.UP * 0.2
			# O ferro do chao pula em volta dele.
			if _caiu and volta < 0.95:
				for i in CACOS:
					var fora := frente.rotated(Vector3.UP, 0.7 + TAU * i / CACOS)
					var t := clampf(volta * g.recuperacao / 26.0, 0.0, 1.0)
					por("caco%d" % i, Transform3D(Basis(Vector3(1, i, 0.3).normalized(), t * 7.0 + i), _quebrou_em + fora * (0.9 + 0.7 * t) + Vector3.UP * 5.0 * t * (1.0 - t)), 0.5 if t < 0.9 else 0.0, 14.0)


## Aros que nascem longe e fecham no ima.
func _puxar(ima: Vector3, rumo: Vector3, longe: float, forca: float) -> void:
	var cima := Vector3.RIGHT if absf(rumo.y) > 0.9 else Vector3.UP
	for i in ONDAS:
		var t := fposmod(n / 60.0 * 4.5 + float(i) / ONDAS, 1.0)
		ja("onda%d" % i, Transform3D(Basis.looking_at(rumo, cima) * Basis(Vector3.RIGHT, PI / 2), ima + rumo * (0.3 + (1.0 - t) * longe)), forca * lerpf(1.1, 0.15, t) * minf(1.0, t * 5.0), 20.0)


func _faiscas(quantas: int, onde: Vector3, rumo: Vector3) -> void:
	estourar(quantas, onde, rumo, 1.0, 10.0, FAISCA, BRASA, 0.1, 0.42, 13.0)
