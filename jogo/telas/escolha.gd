class_name Escolha
extends Control
## Tela de escolha: primeiro o lutador do jogador, depois um por vaga do formato. Passar por um cartao ja
## mostra o lutador se mexendo; confirmar escolhe.

const LUTADORES: Array[String] = ["elementos", "tinta", "arsenal", "apostador", "invocadora", "dj", "ronin", "campea", "entregadora", "medica", "sucateiro", "capoeirista", "maldita", "motoqueira", "vocalista"]
const SURPRESA := "surpresa"
const PASSIVAS := {
	&"ar": ["PÉ DE VENTO", "Tem um terceiro pulo."],
	&"tinta_fresca": ["TINTA FRESCA", "Corre mais na própria tinta.\nO inimigo afunda nela."],
	&"corrente": ["CORRENTE", "Terceiro pulo puxa pra cima.\nJunto do dash, puxa pro lado."],
	&"troca_quente": ["TROCA QUENTE", "Acertou? Emende outra arma:\nsai mais rápida e mais forte."],
	&"no_ritmo": ["NO RITMO", "Acerto na batida machuca mais.\nO anel no chão marca o tempo."],
	&"fio": ["O FIO", "Aparou um golpe? A lâmina\nacende e o próximo bate mais."],
	&"plateia": ["PLATEIA", "Quem ela joga derruba quem\nestiver no caminho, e o muro dói mais."],
	&"diagnostico": ["DIAGNÓSTICO", "Bate mais forte em quem\njá está envenenado."],
	&"ferro_velho": ["FERRO-VELHO", "Apanhou forte? Cai sucata dele,\ne o ímã pode chamar de volta."],
	&"ginga": ["GINGA", "Cada golpe diferente que acerta\ndeixa o próximo mais forte."],
	&"embalo": ["EMBALO", "Correr sem parar enche o embalo:\no próximo golpe sai mais rápido e mais forte."],
	&"maldicao": ["MALDIÇÃO", "Bater e apanhar enche a raiva.\nCom raiva, ela vira a fera."],
	&"sangue_na_voz": ["SANGUE NA VOZ", "Paga os poderes com a própria vida.\nBatendo, ela volta."],
	&"gasolina": ["GASOLINA", "Bate mais em quem pega fogo,\ne o fogo não apaga."],
	&"coleira": ["COLEIRA", "Com uma fera solta,\ntudo recarrega mais rápido."],
}
const LUGARES := {
	2: [Vector3(-1.25, 0, 0), Vector3(1.25, 0, 0)],
	3: [Vector3(-1.4, 0, 0.2), Vector3(0, 0, -0.1), Vector3(1.4, 0, 0.2)],
	4: [Vector3(-1.75, 0, 0.3), Vector3(-0.6, 0, -0.1), Vector3(0.6, 0, -0.1), Vector3(1.75, 0, 0.3)],
}
## Mais do que isto, os cartoes viram duas fileiras.
const POR_FILEIRA := 5
## Quanto da largura da tela os cartoes podem ocupar.
const LARGO := 1840.0
## Quanto a tela mostra a escolha pronta antes da luta, em segundos.
const FESTA := 0.9

## 0: escolhendo o do jogador. Dai em diante, o de cada bot.
var vez := 0
var pronta := false
## Os lutadores ja foram; falta o lugar.
var no_mapa := false
var mostrados: Array[String] = []
## Ligado, a tela nunca troca de cena sozinha.
var manual := false
var _modelos: Array[Lutador] = []
var _times := Formatos.times(LutaVisao.formato)
var _bonecos: Array[LutadorVisao] = []
var _fichas: Array[FichaLutador] = []
var _cartoes := {}
var _titulo: Label
var _festa := 0.0
## Quantos iguais havia antes de cada vaga quando ela foi vestida.
var _repetido := {}
var _arena: ArenaVisao
var _fila: Control
var _lugares: Control
var _vista: TextureRect
var _botoes_de_mapa := {}


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_times = Formatos.times(LutaVisao.formato)
	mostrados.assign(LutaVisao.escolhidos.slice(0, _times.size()))
	while mostrados.size() < _times.size():
		mostrados.append(LUTADORES[mostrados.size() % LUTADORES.size()])
	_modelos.resize(_times.size())
	_bonecos.resize(_times.size())
	_arena = (load("res://jogo/visao/arena.tscn") as PackedScene).instantiate()
	add_child(_arena)
	_arena.alvos = [_lugar(0), _lugar(_times.size() - 1)]
	var camera := Camera3D.new()
	camera.fov = 38.0
	add_child(camera)
	camera.look_at_from_position(Vector3(0, 1.25, 6.6 if _times.size() == 2 else 7.6), Vector3(0, 0.72, 0))
	camera.make_current()
	var musica := Musica.new()
	add_child(musica)
	musica.tocar()
	_montar_tela()
	for lado in _times.size():
		_mostrar(lado, mostrados[lado])
	_mudar_vez(0)


func _process(delta: float) -> void:
	for lado in _bonecos.size():
		_bonecos[lado].mostrar(_modelos[lado], _lugar(lado), lado < vez or pronta, delta)
	if pronta and not manual:
		_festa += delta
		if _festa > FESTA:
			Carregando.ir(get_tree(), Carregando.LUTA)
			set_process(false)


func _physics_process(_delta: float) -> void:
	for l in _modelos:
		l.passos_no_estado += 1
		if l.golpe_atual and l.passos_no_estado > l.golpe_atual.duracao():
			l.golpe_atual = null
			l.estado = Lutador.Estado.LIVRE


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if vez == 0 and not no_mapa:
			Troca.para(get_tree(), "res://jogo/telas/inicio.tscn")
		else:
			voltar()


## O cartao de `nome` esta em destaque.
func olhar(nome: String) -> void:
	if pronta or no_mapa or nome == SURPRESA or nome == mostrados[vez]:
		return
	_mostrar(vez, nome)


func confirmar(nome: String) -> void:
	if pronta or no_mapa:
		return
	_mostrar(vez, LUTADORES.pick_random() if nome == SURPRESA else nome)
	if vez < _times.size() - 1:
		_mudar_vez(vez + 1)
		return
	LutaVisao.escolhidos.assign(mostrados)
	_abrir_lugares(true)


func confirmar_mapa(nome: String) -> void:
	if pronta or not no_mapa:
		return
	LutaVisao.mapa = Mapas.ORDEM.pick_random() if nome == Mapas.SURPRESA else nome
	olhar_mapa(LutaVisao.mapa)
	pronta = true
	_titulo.text = "%s\n%s" % [_quem_contra_quem(), Mapas.rotulo(LutaVisao.mapa)]


func olhar_mapa(nome: String) -> void:
	if not pronta and nome != Mapas.SURPRESA:
		_vista.texture = load(Mapas.foto(nome))


## Mostra os lugares por cima dos lutadores, ou volta para eles.
func _abrir_lugares(sim: bool) -> void:
	no_mapa = sim
	_fila.visible = not sim
	_lugares.visible = sim
	_vista.visible = sim
	for f in _fichas:
		f.modulate.a = 0.0 if sim else 1.0
	if sim:
		_titulo.text = "ONDE VAI SER?"
		_titulo.add_theme_color_override("font_color", Estilo.AMARELO)
		(_botoes_de_mapa[LutaVisao.mapa] as Button).grab_focus()


func voltar() -> void:
	if no_mapa and not pronta:
		_abrir_lugares(false)
		_mudar_vez(vez)
	elif not pronta and vez > 0:
		_mudar_vez(vez - 1)


func _lugar(i: int) -> Vector3:
	return LUGARES[_times.size()][i]


func _quem_contra_quem() -> String:
	if _times.size() > 2:
		return Formatos.ROTULOS[LutaVisao.formato]
	return "%s  X  %s" % [_modelos[0].dados.nome.to_upper(), _modelos[1].dados.nome.to_upper()]


func _chamada() -> String:
	if vez == 0:
		return "ESCOLHA SEU LUTADOR"
	if _times[vez] == _times[0]:
		return "QUEM É SEU PARCEIRO?"
	var inimigos := Array(_times).filter(func(t: int) -> bool: return t != _times[0]).size()
	if inimigos == 1:
		return "CONTRA QUEM?"
	return "CONTRA QUEM?  %d DE %d" % [vez - (_times.size() - inimigos) + 1, inimigos]


func _mudar_vez(qual: int) -> void:
	vez = qual
	_titulo.text = _chamada()
	_titulo.add_theme_color_override("font_color", Estilo.AMARELO if vez == 0 else (Estilo.AZUL if _times[vez] == _times[0] else Estilo.ROSA))
	_encher_fichas()
	(_cartoes[mostrados[vez]] as Button).grab_focus()


func _mostrar(lado: int, nome: String) -> void:
	mostrados[lado] = nome
	var dados: DadosLutador = load(LutaVisao.LUTADORES % nome)
	var l := Lutador.new()
	l.indice = lado
	l.dados = dados
	# Os dois meio de frente para a camera, meio um para o outro.
	l.direcao = Vector3(-0.36 * _lugar(lado).x, 0, 1).normalized()
	l.estado = Lutador.Estado.ATACANDO
	l.golpe_atual = dados.poderes[0]
	l.passos_no_estado = 1
	_modelos[lado] = l
	_vestir(lado)
	# Quem repete um lutador de antes troca de cor.
	for outro in range(lado + 1, _times.size()):
		if _modelos[outro] and _repetido.get(outro, 0) != _quantos_antes(outro):
			_vestir(outro)


func _quantos_antes(lado: int) -> int:
	return mostrados.slice(0, lado).count(mostrados[lado])


func _vestir(lado: int) -> void:
	var antes := _quantos_antes(lado)
	_repetido[lado] = antes
	if _bonecos[lado]:
		_bonecos[lado].queue_free()
	var b := LutadorVisao.new()
	add_child(b)
	b.montar(mostrados[lado], _cor(lado), fposmod(LutaVisao.GIRO_DO_IGUAL * antes, 1.0))
	b.rotation.y = atan2(-_modelos[lado].direcao.x, -_modelos[lado].direcao.z)
	_bonecos[lado] = b
	_encher_fichas()


func _cor(lado: int) -> Color:
	return LutaVisao.cor_de(_modelos[lado].dados, _quantos_antes(lado))


## No duelo, uma ficha de cada lado. Com mais gente, so a de quem esta sendo escolhido, e a do jogador antes dele.
func _encher_fichas() -> void:
	if _fichas.is_empty():
		return
	for ficha in 2:
		var de := ficha
		if _times.size() > 2 and ficha == 1:
			de = maxi(1, vez)
		if _modelos[de] == null:
			continue
		_fichas[ficha].dados = _modelos[de].dados
		_fichas[ficha].cor = _cor(de)
		_fichas[ficha].dono = "VOCÊ" if de == 0 else ("PARCEIRO" if _times[de] == _times[0] else "BOT")
		_fichas[ficha].viva = de <= vez
		_fichas[ficha].visible = _times.size() == 2 or (ficha == 0) == (vez == 0)
		_fichas[ficha].queue_redraw()


func _montar_tela() -> void:
	_vista = TextureRect.new()
	_vista.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vista.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_vista.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vista.hide()
	add_child(_vista)
	for lado in 2:
		var f := FichaLutador.new()
		f.lado = lado
		f.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(f)
		_fichas.append(f)
	var tudo := MarginContainer.new()
	tudo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for lado: String in ["top", "bottom"]:
		tudo.add_theme_constant_override("margin_" + lado, 34)
	add_child(tudo)
	_titulo = Estilo.letreiro("", 62, Estilo.AMARELO)
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tudo.add_child(_titulo)
	var quantos := LUTADORES.size() + 1
	var fila := _grade(quantos)
	tudo.add_child(fila)
	_fila = fila
	_lugares = _montar_lugares()
	tudo.add_child(_lugares)
	for nome: String in LUTADORES + [SURPRESA]:
		var dados: DadosLutador = null if nome == SURPRESA else load(LutaVisao.LUTADORES % nome)
		var b := Estilo.botao((dados.nome if dados else nome).to_upper())
		b.custom_minimum_size = Vector2(336, 86) if quantos <= POR_FILEIRA else _cartao_baixo(fila)
		if quantos > POR_FILEIRA:
			b.add_theme_font_size_override("font_size", 26 if fila.columns <= 7 else 23)
		b.focus_entered.connect(olhar.bind(nome))
		b.pressed.connect(confirmar.bind(nome))
		fila.add_child(b)
		_cartoes[nome] = b
		if dados and dados.em_teste:
			_etiquetar(b)


## Uma fileira ate POR_FILEIRA cartoes; mais que isso, duas.
func _grade(quantos: int) -> GridContainer:
	var fila := GridContainer.new()
	fila.columns = quantos if quantos <= POR_FILEIRA else ceili(quantos / 2.0)
	fila.add_theme_constant_override("h_separation", _vao(fila.columns))
	fila.add_theme_constant_override("v_separation", 14)
	fila.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fila.size_flags_vertical = Control.SIZE_SHRINK_END
	return fila


## Muitos cartoes por fileira pedem vao menor e letra menor.
static func _vao(colunas: int) -> int:
	return 26 if colunas <= 7 else 14


func _cartao_baixo(fila: GridContainer) -> Vector2:
	return Vector2(minf(330.0, (LARGO - _vao(fila.columns) * (fila.columns - 1.0)) / fila.columns), 66)


func _montar_lugares() -> Control:
	var fila := _grade(Mapas.ORDEM.size() + 1)
	fila.hide()
	for nome: String in Mapas.ORDEM + [Mapas.SURPRESA]:
		var b := Estilo.botao(Mapas.rotulo(nome))
		b.custom_minimum_size = _cartao_baixo(fila)
		b.add_theme_font_size_override("font_size", 24)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.focus_entered.connect(olhar_mapa.bind(nome))
		b.pressed.connect(confirmar_mapa.bind(nome))
		fila.add_child(b)
		_botoes_de_mapa[nome] = b
	return fila


## Selo torto no canto do cartao.
func _etiquetar(b: Button) -> void:
	var baixo := b.custom_minimum_size.y < 70
	var selo := Estilo.letreiro("TESTE", 17 if baixo else 26, Estilo.ROSA)
	selo.name = "Teste"
	selo.rotation = 0.12
	selo.position = Vector2(b.custom_minimum_size.x - 62, -4) if baixo else Vector2(b.custom_minimum_size.x - 78, -20)
	selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(selo)
