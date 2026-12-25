class_name TintaCombo
extends DesenhoCombo
## Golpes de combo da Tinta: a mao de tinta cresce, marca, agarra e carimba.

## Quanto a cor gira em cada mao do golpe de tres cores.
const GIROS := [0.0, 0.33, 0.62]

var _pintado := Color.TRANSPARENT
var _jorro := Jorro.new()


func _montar() -> void:
	for nome: String in ["aberta", "fechada", "gota"]:
		nova_peca(nome, null, Objetos.material())
	add_child(_jorro)


func limpar() -> void:
	super()
	_jorro.hide()


func _sempre() -> void:
	_jorro.hide()
	if cor != _pintado:
		_pintado = cor
		peca("aberta").mesh = tingir(Objetos.malha("mao_tinta"), cor)
		peca("fechada").mesh = tingir(Objetos.malha("mao_tinta_fechada"), cor)
		var bola := SphereMesh.new()
		bola.radial_segments = 24
		bola.rings = 12
		bola.radius = 1.0
		bola.height = 2.0
		peca("gota").mesh = tingir(bola, cor)


func _desenhar() -> void:
	var frente := l.direcao
	var lado := frente.cross(Vector3.UP)
	var passou := float(n - g.preparo) / 60.0
	var mao := boneco.mao(true)
	# Palma para a frente e dedos para cima.
	var palma := Basis.looking_at(frente)
	var fundo := cor.darkened(0.45)
	match curto:
		"tapas":
			if volta < 0.45:
				por("aberta", Transform3D(palma * Basis(Vector3.BACK, 0.5 * (1.0 - ida)), mao - Vector3.UP * (0.2 if n <= g.preparo else 0.4)), lerpf(0.4, 0.7, ida) if n <= g.preparo else 1.0, 16.0)
			if nova:
				arco(0.1, false, 1.35, 1.6, cor, 0.24)
				_respingar(26, alvo(), frente * 0.5)
		"mao":
			var longe := l.posicao + frente * (g.alcance - 0.65) + Vector3.UP * 0.55
			if n <= g.preparo:
				por("aberta", Transform3D(palma, mao.lerp(longe, smoothstep(0.55, 1.0, ida))), lerpf(0.4, 1.3, ida), 18.0)
			elif volta < 0.8:
				por("fechada", Transform3D(palma, longe + Vector3.UP * 0.05 * sin(n * 1.4)), 1.35, 30.0)
				_jorro.pintar(cor.lightened(0.35), cor, fundo)
				_jorro.ligar(mao, longe, 0.13, 0.12)
			if nova:
				sumir("aberta")
				ja("fechada", Transform3D(palma, longe), 1.3, 30.0)
				_respingar(18, longe + Vector3.UP * 0.5, Vector3.UP * 0.4)
		"pincel":
			if ida > 0.3 and n <= g.preparo:
				soltar(50.0, mao, 0.12, Vector3.DOWN, cor, fundo, 0.16, 0.35, 9.0)
			if nova:
				for i in 3:
					arco(0.03 * i, false, 0.2 + 0.24 * i, 2.5 - 0.22 * i, cor if i != 1 else cor.lightened(0.4), 0.45, 0.015 * i)
				for i in 9:
					var fora := frente.rotated(Vector3.UP, lerpf(-1.3, 1.3, i / 8.0))
					casa.baforadas.estourar(3, l.posicao + fora * 1.9 + Vector3.UP * 0.3, fora * 0.5 + Vector3.UP * 0.5, 0.6, 6.0, cor, fundo, 0.3, 0.55, 16.0)
			if volta < 0.3:
				por("aberta", Transform3D(palma * Basis(Vector3.BACK, 1.4 * (1.0 if n > g.preparo else -1.0)), mao), 0.75, 14.0)
		"carimbo":
			var onde := l.posicao + frente * g.alcance
			var desce := smoothstep(0.75, 1.0, ida) if n <= g.preparo else 1.0
			if volta < 0.75:
				# A mao gigante cai de palma para baixo, com os dedos para a frente.
				var deitada := Basis(lado, frente, Vector3.UP)
				var alto := Vector3.UP * lerpf(3.1, 0.3, desce)
				por("aberta", Transform3D(palma.slerp(deitada, smoothstep(0.35, 0.8, ida)).orthonormalized(), onde - frente * 0.75 + alto), 2.0 * smoothstep(0.1, 0.6, ida), 16.0)
			if ida > 0.3 and n <= g.preparo:
				soltar(50.0, onde + Vector3.UP * 3.0, 0.7, Vector3.DOWN, cor, fundo, 0.16, 0.5, 12.0)
			if nova:
				onda(onde, 2.0, cor)
				_respingar(46, onde + Vector3.UP * 0.2, Vector3.UP * 0.3)
		"jato":
			var onde := l.destino
			if n <= g.preparo:
				soltar(70.0, onde + Vector3.UP * 0.05, 0.5, Vector3.UP * 2.6, cor, cor.lightened(0.4), 0.22, 0.3, 6.0)
			elif volta < 0.6:
				_jorro.pintar(cor.lightened(0.45), cor, fundo)
				_jorro.ligar(onde, onde + Vector3.UP * lerpf(0.4, 3.4, smoothstep(0.0, 0.08, passou)), 0.42 * (1.0 - volta / 0.6), 0.22)
				estourar(2, onde + Vector3.UP * 3.2 * smoothstep(0.0, 0.08, passou), Vector3.UP * 0.3, 1.2, 4.0, cor, fundo, 0.3, 0.6, 14.0)
			if nova:
				onda(onde, 1.2, cor)
				_respingar(24, onde + Vector3.UP * 0.2, Vector3.UP * 1.0)
			if volta < 0.3:
				por("aberta", Transform3D(palma * Basis(Vector3.RIGHT, -PI / 2 if n <= g.preparo else 0.0), mao), 0.6, 16.0)
		"cores":
			if nova:
				var giro: float = [0.4, -0.4, PI / 2][batida]
				var tinta := Color.from_hsv(fposmod(cor.h + GIROS[batida], 1.0), maxf(cor.s, 0.75), 1.0)
				arco(giro, batida == 1, 1.15, 1.9, tinta, 0.4)
				arco(giro + 0.08, batida == 1, 1.0, 1.5, tinta.lightened(0.4), 0.3, 0.03)
				estourar(16, alvo(), frente * 0.7, 0.9, 8.0, tinta, tinta.darkened(0.45), 0.3, 0.5, 15.0)
		"gota":
			var caindo := n > g.preparo and l.no_ar()
			if not _caiu and (ida > 0.25 or caindo):
				# Estica na queda, com a ponta para cima.
				var estica := Vector3(0.42, 0.85, 0.42) if caindo else Vector3(0.52, 0.52, 0.52)
				por("gota", Transform3D(Basis.from_scale(estica * (1.0 + 0.05 * sin(n * 1.3))), pe() + Vector3.UP * (0.25 if caindo else 0.5)), 1.0, 9.0)
				soltar(60.0, pe() + Vector3.UP * 1.3, 0.25, Vector3.UP * 2.0, cor, fundo, 0.22, 0.35, 5.0)
			if pousou:
				sumir("gota")
				onda(l.posicao, 1.9, cor)
				for i in 12:
					var fora := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 12.0)
					casa.baforadas.estourar(4, l.posicao + fora * 0.5 + Vector3.UP * 0.1, fora * 0.6 + Vector3.UP, 0.25, 8.0, cor, fundo, 0.34, 0.65, 18.0)


func _respingar(quantas: int, onde: Vector3, rumo: Vector3) -> void:
	estourar(quantas, onde, rumo, 1.1, 8.0, cor, cor.darkened(0.45), 0.32, 0.55, 15.0)


## A mesma forma com a cor dela, para o desenho e a sombra serem os de todo o resto.
static func tingir(forma: Mesh, tinta: Color) -> ArrayMesh:
	var nova := ArrayMesh.new()
	for i in forma.get_surface_count():
		var partes := forma.surface_get_arrays(i)
		var cores := PackedColorArray()
		cores.resize((partes[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
		cores.fill(tinta.srgb_to_linear())
		partes[Mesh.ARRAY_COLOR] = cores
		nova.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, partes)
	return nova
