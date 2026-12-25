class_name CampeaCombo
extends DesenhoCombo
## Golpes de combo da Campea: tudo e show. Estalo de luta livre, holofote, foto da plateia e chao tremendo.

const OURO := CampeaVisao.OURO
const CLARO := CampeaVisao.CLARO
const ALTO := 5.0


func _montar() -> void:
	for i in 2:
		nova_peca("estalo%d" % i, Objetos.malha("estalo"), Objetos.material())
	nova_peca("aro", aro(0.09), aceso(Color(OURO, 0.9)))
	var cone := CylinderMesh.new()
	cone.top_radius = 0.1
	cone.bottom_radius = 1.15
	cone.height = ALTO
	cone.radial_segments = 24
	cone.cap_top = false
	cone.cap_bottom = false
	var luz := ShaderMaterial.new()
	luz.shader = load("res://jogo/visao/shaders/holofote.gdshader")
	luz.set_shader_parameter("forca", 1.0)
	nova_peca("facho", cone, luz)


func _desenhar() -> void:
	var frente := l.direcao
	var onde := alvo()
	var passou := float(n - g.preparo) / 60.0
	match curto:
		"cotovelo":
			if batendo or volta > 0.0 and volta < 0.25:
				_estalo(0, onde + frente * 0.2 + Vector3.UP * 0.25, 0.62, 0.2)
			if nova:
				arco(0.1, true, 1.35, 1.5, OURO, 0.24)
				estourar(12, l.posicao + Vector3.UP * 0.1, -frente * 0.5 + Vector3.UP * 0.3, 1.0, 5.0, CampeaVisao.POEIRA, CampeaVisao.POEIRA_FIM, 0.3, 0.4)
		"tapao":
			if batendo or volta > 0.0 and volta < 0.4:
				_estalo(0, onde + frente * 0.1, 0.95, -0.15)
				# O aro do tapa abre em pe, e a plateia inteira bate foto.
				por("aro", Transform3D(Basis.looking_at(frente) * Basis(Vector3.RIGHT, PI / 2), onde), lerpf(0.6, 2.0, clampf(passou / 0.2, 0.0, 1.0)) if volta < 0.3 else 0.0, 16.0)
				_fotos(90.0)
			if nova:
				estourar(24, onde, Vector3.UP * 0.2, 1.3, 11.0, CLARO, OURO, 0.13, 0.4)
				boneco.brilhar(0.5, CLARO)
		"cabeca":
			if batendo or volta > 0.0 and volta < 0.3:
				_estalo(0, onde + Vector3.UP * 0.25, 0.8, 0.4)
			if nova:
				arco_por_cima(false, 1.1, 1.35, OURO, 0.3)
				for i in 5:
					casa.baforadas.soltar(onde + Vector3.UP * 0.4, Vector3(cos(i * 1.3), 1.1, sin(i * 1.3)) * 3.0, CLARO, OURO, 0.16, 0.05, 0.55, 5.0)
		"ombro":
			if volta < 0.7:
				por("facho", Transform3D(Basis(), pe() + Vector3.UP * ALTO * 0.5), 1.0 if ida > 0.4 else 0.0, 6.0)
			if nova:
				arco_por_cima(true, 1.0, 2.0, OURO, 0.42)
				arco_por_cima(true, 1.05, 1.6, CLARO, 0.3)
				estourar(16, pe() + Vector3.UP * 2.0, -frente + Vector3.UP * 0.4, 0.7, 9.0, CLARO, OURO, 0.12, 0.4)
			if batendo or volta < 0.5 and volta > 0.0:
				_fotos(50.0)
		"alto":
			if n > g.preparo and volta < 0.55:
				por("facho", Transform3D(Basis(Vector3.RIGHT, PI), onde + Vector3.UP * (ALTO * 0.5 - onde.y + l.posicao.y)), 1.0, 9.0)
				por("aro", Transform3D(Basis(), Vector3(onde.x, l.posicao.y + 0.1 + 6.0 * passou, onde.z)), 0.8, 12.0)
				soltar(70.0, onde, 0.5, Vector3.UP * 7.0, CLARO, OURO, 0.12, 0.35)
			if nova:
				arco(-PI / 2, false, 1.2, 1.7, OURO, 0.3)
		"tapas":
			if batida >= 0 and volta < 0.3:
				var lado := base().x * (-0.3 if batida == 0 else 0.3)
				_estalo(batida, onde + lado + Vector3.UP * 0.35, 0.5 if batida == 0 else 0.7, 0.5 if batida == 0 else -0.5)
			if nova:
				arco(0.25 if batida == 0 else -0.25, batida == 1, 1.35, 1.4, OURO, 0.2)
		"voador":
			if n > g.preparo and l.no_ar():
				soltar(90.0, pe() + Vector3.UP * 1.0, 0.35, Vector3.UP * 3.5, CLARO, OURO, 0.12, 0.3)
			if pousou:
				onda(l.posicao, 2.0, OURO)
				estourar(20, l.posicao + Vector3.UP * 0.1, Vector3.UP * 0.25, 1.4, 9.0, CampeaVisao.POEIRA, CampeaVisao.POEIRA_FIM, 0.4, 0.5)
			if _caiu and volta < 0.35:
				_estalo(0, l.posicao + Vector3.UP * 0.7 + frente * 0.4, 0.85, 0.2)


## Estrela virada para quem olha, para ler de qualquer lado.
func _estalo(qual: int, onde: Vector3, tamanho: float, torto: float) -> void:
	var olho := get_viewport().get_camera_3d()
	var para_ca := olho.global_position - onde if olho else -l.direcao
	if para_ca.length() < 0.2 or absf(para_ca.normalized().y) > 0.98:
		para_ca = -l.direcao
	por("estalo%d" % qual, Transform3D(Basis.looking_at(para_ca) * Basis(Vector3.BACK, torto), onde), tamanho, 13.0)


func _fotos(por_segundo: float) -> void:
	if EfeitosPoder.as_vezes(por_segundo, delta):
		(casa._kits[&"campea"] as CampeaVisao)._flash(l.posicao)
