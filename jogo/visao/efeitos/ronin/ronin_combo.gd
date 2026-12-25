class_name RoninCombo
extends DesenhoCombo
## Golpes de combo do Ronin: quem aparece e o corte. A lamina de luz cresce, risca e deixa a marca no ar.

const BRANCO := Color(0.96, 0.99, 1.0)
## Quanto a lamina cresce em cada golpe: largura e comprimento.
const CRESCE := { "luz": Vector2(2.6, 1.9), "relampago": Vector2(1.8, 1.7), "estocada": Vector2(1.6, 2.1), "silencio": Vector2(3.0, 2.2), "lua": Vector2(2.2, 1.7), "cruz": Vector2(1.7, 1.4), "ponta": Vector2(2.4, 1.5) }
const LADOS := 5


func _montar() -> void:
	var m := Objetos.peca("ronin", "lamina")
	guardar("lamina", m)
	m.material_override = RoninVisao._de_luz()


func _sempre() -> void:
	var luz := peca("lamina").material_override as ShaderMaterial
	luz.set_shader_parameter("cor", cor)
	luz.set_shader_parameter("forca", 1.9)
	(luz.next_pass as ShaderMaterial).set_shader_parameter("cor", cor.darkened(0.4))
	(luz.next_pass as ShaderMaterial).set_shader_parameter("espessura", 0.012)


func _desenhar() -> void:
	var espada := (casa._kits[&"ronin"] as RoninVisao).espada(quem)
	var ligada := batendo or (volta > 0.0 and volta < (0.12 if curto == "relampago" else 0.4))
	# So a do silencio e a da lua acendem antes: sao as que pedem para ele parar.
	var antes := curto in ["silencio", "luz"] and ida > 0.35 and not batendo and volta <= 0.0
	if ligada or antes:
		var k: Vector2 = CRESCE[curto]
		if antes:
			k = Vector2.ONE.lerp(k, 0.45 * ida)
			soltar(50.0, espada.global_transform * Vector3(0, 0, -randf_range(0.2, 1.1)), 0.12, Vector3.UP * 0.8, BRANCO, cor, 0.05, 0.3)
		ja("lamina", espada.global_transform.scaled_local(Vector3(k.x, k.x, k.y)), 1.0, 11.0)
	if nova:
		_cortar()
	if curto == "ponta":
		if not l.no_ar() and pousou:
			_cravar()
		elif n > g.preparo and l.no_ar():
			soltar(60.0, pe() + Vector3.UP * 0.4, 0.2, Vector3.UP * 3.0, BRANCO, cor, 0.07, 0.25)


func _cortar() -> void:
	var meio := pe() + Vector3.UP * 1.15
	var frente := l.direcao
	var lado := frente.cross(Vector3.UP)
	match curto:
		"luz":
			arco(-0.2, false, 1.15, 2.5, cor, 0.32)
			arco(-0.12, false, 1.2, 2.0, BRANCO, 0.2, 0.03)
			estourar(12, meio + frente * 1.6, frente * 0.7, 0.9, 9.0, BRANCO, cor, 0.1, 0.3)
		"relampago":
			reta(meio - lado * 0.2 - frente * 0.6, meio + frente * 3.4 + lado * 0.1, 0.34, BRANCO, 0.22)
			arco(0.16, true, 1.12, 2.7, cor, 0.3, 0.02)
			reta(meio + frente * 1.9 - lado * 1.5, meio + frente * 1.7 + lado * 1.5 + Vector3.UP * 0.3, 0.2, BRANCO, 0.34, 0.1)
			estourar(20, meio + frente * 1.3, frente, 0.6, 15.0, BRANCO, cor, 0.12, 0.3)
			boneco.brilhar(0.7)
		"estocada":
			reta(meio + frente * 0.6, meio + frente * 3.7, 0.26, cor, 0.28)
			reta(meio + frente * 1.0, meio + frente * 3.9, 0.1, BRANCO, 0.2, 0.03)
			estourar(10, meio + frente * 2.9, frente, 0.45, 12.0, BRANCO, cor, 0.1, 0.25)
		"silencio":
			arco(PI / 2, false, 1.25, 2.7, BRANCO, 0.45)
			arco(PI / 2 - 0.05, false, 1.2, 2.2, cor, 0.35, 0.04)
			onda(l.posicao + frente * 1.7, 1.2, cor)
			estourar(16, l.posicao + frente * 1.7 + Vector3.UP * 0.2, Vector3.UP * 0.6, 0.9, 8.0, BRANCO, cor, 0.12, 0.4)
		"lua":
			arco(-1.35, false, 1.35, 2.2, cor, 0.5)
			arco(-1.3, false, 1.45, 1.75, BRANCO, 0.34, 0.04)
			estourar(10, meio + frente + Vector3.UP * 0.6, Vector3.UP, 0.5, 8.0, BRANCO, cor, 0.1, 0.35)
		"cruz":
			arco(0.8 if batida == 0 else -0.8, batida == 1, 1.05, 2.0, cor if batida == 0 else BRANCO, 0.4)
			estourar(6, meio + frente * 1.3, frente, 0.7, 8.0, BRANCO, cor, 0.09, 0.25)


## A ponta entra no chao e a luz corre pelas rachaduras.
func _cravar() -> void:
	var chao := l.posicao + l.direcao * 0.5 + Vector3.UP * 0.06
	onda(chao, 1.5, cor)
	for i in LADOS:
		var rumo := l.direcao.rotated(Vector3.UP, TAU * i / LADOS + 0.3)
		reta(chao + rumo * 0.2, chao + rumo * 1.7 + Vector3.UP * 0.25, 0.14, BRANCO if i % 2 else cor, 0.4)
	estourar(18, chao, Vector3.UP * 0.8, 0.9, 9.0, BRANCO, cor, 0.1, 0.4)
