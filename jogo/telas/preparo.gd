class_name Preparo
extends RefCounted
## A placa de video prepara cada desenho na primeira vez que ele aparece no computador, e isso trava a imagem.
## Aqui fica a marca de que tudo ja apareceu uma vez, e o que precisa aparecer.

const ARQUIVO := "user://preparo.cfg"
const SECAO := "preparo"
const DESENHOS := "res://jogo/visao/shaders/"
const ACOES: Array[Comando.Acao] = [Comando.Acao.PODER_1, Comando.Acao.PODER_2, Comando.Acao.PODER_3, Comando.Acao.LEVE, Comando.Acao.PESADO, Comando.Acao.PROVOCAR, Comando.Acao.APARAR, Comando.Acao.ESPECIAL]
const PASSOS_DA_ACAO := 72
const PASSOS_DO_ESPECIAL := 160
## Passos da luta de mentira em cada quadro desenhado.
const POR_QUADRO := 8
const PASSOS_ENTRE_LEVES := 14
## Golpes proprios dos combos: curtos, entao poucos quadros bastam para mostrar o preparo, o golpe e a volta.
const PASSOS_DO_COMBO := 36
const POR_QUADRO_DO_COMBO := 12
const LONGE := 8.0
const NO_ALTO := 2.0
const DISTANCIA := 2.2
const MOMENTOS := [0.05, 0.4, 0.9, 1.4]
const GRITOS := { 110: ["PARRY!", "TROCA!"], 60: ["+ESPECIAL"], 70: ["CAIU!"] }

static var arquivo := ARQUIVO


## Verdadeiro num computador novo, ou se o jogo ou a placa mudou desde a ultima vez.
static func precisa() -> bool:
	var c := ConfigFile.new()
	if c.load(arquivo) != OK:
		return true
	return c.get_value(SECAO, "jogo", "") != _jogo() or c.get_value(SECAO, "placa", "") != _placa()


## So no fim: fechar no meio nao conta como feito.
static func anotar() -> void:
	var c := ConfigFile.new()
	c.set_value(SECAO, "jogo", _jogo())
	c.set_value(SECAO, "placa", _placa())
	c.save(arquivo)


## Mapa e lutadores de cada luta de mentira: todos os mapas e todos os lutadores, uma vez.
static func pares() -> Array:
	var todos := []
	for i in Mapas.ORDEM.size():
		var dois: Array[String] = []
		for k in 2:
			dois.append(Escolha.LUTADORES[(i * 2 + k) % Escolha.LUTADORES.size()])
		todos.append([Mapas.ORDEM[i], dois])
	return todos


static func _jogo() -> String:
	var tudo := Engine.get_version_info().string as String
	for nome in ResourceLoader.list_directory(DESENHOS):
		if nome.get_extension() == "gdshader":
			tudo += (load(DESENHOS + nome) as Shader).code
	return tudo.md5_text()


static func _placa() -> String:
	return "%s %s" % [RenderingServer.get_video_adapter_name(), " ".join(OS.get_video_adapter_driver_info())]


## Um desenho por quadro, em cima de um cubo. Juntos, os mais pesados parariam a barra por varios segundos.
static func mostrar_desenhos(casa: Node, andou: Callable) -> void:
	var palco := Node3D.new()
	casa.add_child(palco)
	casa.move_child(palco, 0)
	var camera := Camera3D.new()
	camera.position.z = 3.0
	palco.add_child(camera)
	camera.make_current()
	var sol := DirectionalLight3D.new()
	sol.shadow_enabled = true
	palco.add_child(sol)
	var cubo := MeshInstance3D.new()
	cubo.mesh = BoxMesh.new()
	palco.add_child(cubo)
	var nomes := ResourceLoader.list_directory(DESENHOS)
	for i in nomes.size():
		var desenho := load(DESENHOS + nomes[i]) as Shader
		if desenho and desenho.get_mode() == Shader.MODE_SPATIAL:
			var m := ShaderMaterial.new()
			m.shader = desenho
			cubo.material_override = m
			for k in 2:
				await casa.get_tree().process_frame
				if not is_instance_valid(palco):
					return
		andou.call((i + 1.0) / nomes.size())
	palco.queue_free()


## Por baixo da cortina, cada lutador da cena faz tudo que sabe uma vez, para nada ser novidade na luta.
static func ensaiar(cena: LutaVisao) -> void:
	AudioServer.set_bus_mute(0, true)
	await _ensaiar_cenas(cena)
	for l in cena.luta.lutadores:
		for acao in ACOES:
			await _ensaiar_acao(cena, l, acao)
			if not is_instance_valid(cena):
				AudioServer.set_bus_mute(0, false)
				return
	await ensaiar_combos(cena)
	AudioServer.set_bus_mute(0, false)


static func _ensaiar_acao(cena: LutaVisao, quem: Lutador, acao: Comando.Acao) -> void:
	_prontos(cena.luta, quem, DISTANCIA)
	var passos := PASSOS_DO_ESPECIAL if acao == Comando.Acao.ESPECIAL else PASSOS_DA_ACAO
	for passo in passos:
		var comandos: Array[Comando] = []
		for l in cena.luta.lutadores:
			var c := Comando.new()
			if l == quem and (passo == 0 or (acao == Comando.Acao.LEVE and passo % PASSOS_ENTRE_LEVES == 0)):
				c.acao = acao
			comandos.append(c)
		cena.passo_todos(comandos)
		if passo % POR_QUADRO == POR_QUADRO - 1:
			await cena.get_tree().process_frame
			if not is_instance_valid(cena):
				return


## Todos de pe, inteiros e com tudo pronto, em volta de `quem`.
static func _prontos(luta: Luta, quem: Lutador, distancia: float) -> void:
	luta.partida.fase = Partida.Fase.LUTANDO
	luta.pausa = 0
	for l in luta.lutadores:
		l.mudar(Lutador.Estado.LIVRE)
		l.vida = l.vida_cheia(luta.gerais)
		l.especial = 100.0
		l.recargas.fill(0)
		l.velocidade = Vector3.ZERO
		for i in l.dados.poderes.size():
			l.guardados[i] = l.dados.poderes[i].cargas
		if l != quem:
			l.posicao = quem.posicao + quem.direcao.rotated(Vector3.UP, 0.5 * l.indice) * distancia


## Cada golpe proprio uma vez, todos os lutadores juntos e longe um do outro, para ninguem cortar o golpe de ninguem.
static func ensaiar_combos(cena: LutaVisao) -> void:
	var luta := cena.luta
	var mais := 0
	for l in luta.lutadores:
		mais = maxi(mais, l.dados.combos.size())
	# Quem tem outra forma ensaia tambem os golpes dela, no corpo dela.
	if luta.lutadores.any(func(l: Lutador) -> bool: return l.dados.outra != null and not l.fera()):
		mais *= 2
	for i in mais:
		_prontos(luta, luta.lutadores[0], LONGE)
		for l in luta.lutadores:
			if i == l.dados.combos.size() and l.dados.outra:
				l.furia = KitMaldita.CHEIA
				KitMaldita._trocar(luta, l)
			var qual := i % l.dados.combos.size() if l.fera() else i
			if qual < l.dados.combos.size():
				if DadosCombo.no_ar(l.dados.combos[qual].comando):
					l.posicao.y += NO_ALTO
				Combate.golpear(luta, l, l.dados.combos[qual].golpe)
		for passo in PASSOS_DO_COMBO:
			var comandos: Array[Comando] = []
			for l in luta.lutadores:
				comandos.append(Comando.new())
			cena.passo_todos(comandos)
			if passo % POR_QUADRO_DO_COMBO == POR_QUADRO_DO_COMBO - 1:
				await cena.get_tree().process_frame
				if not is_instance_valid(cena):
					return


## Apresentacao, letreiros e o fim da partida.
static func _ensaiar_cenas(cena: LutaVisao) -> void:
	var arvore := cena.get_tree()
	cena.abertura.comecar()
	for i in cena.bonecos.size():
		for momento: float in MOMENTOS:
			cena.abertura.tempo = i * Abertura.CADA + momento
			await arvore.process_frame
	cena.abertura.pular()
	var meio := cena.get_viewport().get_visible_rect().size / 2.0
	for texto: String in Letreiros.BARULHOS.values() + [Letreiros.MURO]:
		cena.letreiros.gritar(texto, Estilo.AMARELO, meio, 74)
		if cena.letreiros._gritos.size() == Letreiros.CABEM:
			await arvore.process_frame
	for tamanho: int in GRITOS:
		for texto: String in GRITOS[tamanho]:
			cena.letreiros.gritar(texto, Estilo.AMARELO, meio, tamanho)
	await arvore.process_frame
	for texto: String in ["K.O.!", "TEMPO!"]:
		cena.letreiros.acabar(texto)
		await arvore.process_frame
	cena.golpe_final.comecar(0, 1)
	for i in 3:
		await arvore.process_frame
	cena.golpe_final.parar()
	cena.letreiros.limpar()
