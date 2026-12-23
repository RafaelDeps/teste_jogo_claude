class_name Escolha
extends Control
## Tela de escolha: primeiro o lutador do jogador, depois o do bot. Passar por um cartao ja mostra o
## lutador se mexendo; confirmar escolhe.

const LUTADORES: Array[String] = ["elementos", "tinta", "arsenal", "apostador"]
const SURPRESA := "surpresa"
const PASSIVAS := {
	&"ar": ["PÉ DE VENTO", "Tem um terceiro pulo."],
	&"tinta_fresca": ["TINTA FRESCA", "Corre mais na própria tinta.\nO inimigo afunda nela."],
	&"corrente": ["CORRENTE", "Terceiro pulo puxa pra cima.\nJunto do dash, puxa pro lado."],
	&"troca_quente": ["TROCA QUENTE", "Acertou? Emenda outra arma:\nsai mais rápida e mais forte."],
}
const LUGARES: Array[Vector3] = [Vector3(-1.25, 0, 0), Vector3(1.25, 0, 0)]
## Quanto a tela mostra a escolha pronta antes da luta, em segundos.
const FESTA := 0.9

## 0: escolhendo o do jogador. 1: escolhendo o do bot.
var vez := 0
var pronta := false
var mostrados: Array[String] = []
## Ligado, a tela nunca troca de cena sozinha.
var manual := false
var _modelos: Array[Lutador] = []
var _bonecos: Array[LutadorVisao] = [null, null]
var _fichas: Array[FichaLutador] = []
var _cartoes := {}
var _titulo: Label
var _festa := 0.0
var _arena: ArenaVisao


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mostrados.assign(LutaVisao.escolhidos)
	_arena = (load("res://jogo/visao/arena.tscn") as PackedScene).instantiate()
	add_child(_arena)
	_arena.alvos = LUGARES.duplicate()
	var camera := Camera3D.new()
	camera.fov = 38.0
	add_child(camera)
	camera.look_at_from_position(Vector3(0, 1.25, 6.6), Vector3(0, 0.72, 0))
	camera.make_current()
	var musica := Musica.new()
	add_child(musica)
	musica.tocar()
	_montar_tela()
	_modelos.assign([null, null])
	for lado in 2:
		_mostrar(lado, mostrados[lado])
	_mudar_vez(0)


func _process(delta: float) -> void:
	for lado in 2:
		_bonecos[lado].mostrar(_modelos[lado], LUGARES[lado], lado < vez or pronta, delta)
	if pronta and not manual:
		_festa += delta
		if _festa > FESTA:
			get_tree().change_scene_to_file("res://jogo/telas/luta.tscn")


func _physics_process(_delta: float) -> void:
	for l in _modelos:
		l.passos_no_estado += 1
		if l.golpe_atual and l.passos_no_estado > l.golpe_atual.duracao():
			l.golpe_atual = null
			l.estado = Lutador.Estado.LIVRE


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if vez == 0:
			get_tree().change_scene_to_file("res://jogo/telas/inicio.tscn")
		else:
			voltar()


## O cartao de `nome` esta em destaque.
func olhar(nome: String) -> void:
	if pronta or nome == SURPRESA or nome == mostrados[vez]:
		return
	_mostrar(vez, nome)


func confirmar(nome: String) -> void:
	if pronta:
		return
	_mostrar(vez, LUTADORES.pick_random() if nome == SURPRESA else nome)
	if vez == 0:
		_mudar_vez(1)
		return
	pronta = true
	LutaVisao.escolhidos.assign(mostrados)
	_titulo.text = "%s  X  %s" % [_modelos[0].dados.nome.to_upper(), _modelos[1].dados.nome.to_upper()]


func voltar() -> void:
	if not pronta and vez == 1:
		_mudar_vez(0)


func _mudar_vez(qual: int) -> void:
	vez = qual
	_titulo.text = "ESCOLHE O TEU LUTADOR" if vez == 0 else "CONTRA QUEM?"
	_titulo.add_theme_color_override("font_color", Estilo.AMARELO if vez == 0 else Estilo.ROSA)
	for lado in 2:
		_fichas[lado].viva = lado <= vez
		_fichas[lado].queue_redraw()
	(_cartoes[mostrados[vez]] as Button).grab_focus()


func _mostrar(lado: int, nome: String) -> void:
	mostrados[lado] = nome
	var dados: DadosLutador = load(LutaVisao.LUTADORES % nome)
	var l := Lutador.new()
	l.indice = lado
	l.dados = dados
	# Os dois meio de frente para a camera, meio um para o outro.
	l.direcao = Vector3(0.45 if lado == 0 else -0.45, 0, 1).normalized()
	l.estado = Lutador.Estado.ATACANDO
	l.golpe_atual = dados.poderes[0]
	l.passos_no_estado = 1
	_modelos[lado] = l
	_vestir(lado)
	# O segundo troca de cor quando os dois escolhem o mesmo lutador.
	if lado == 0 and _modelos[1]:
		_vestir(1)


func _vestir(lado: int) -> void:
	var iguais := lado == 1 and mostrados[0] == mostrados[1]
	var dados := _modelos[lado].dados
	var cor := dados.cor_alternativa if iguais else dados.cor
	if _bonecos[lado]:
		_bonecos[lado].queue_free()
	var b := LutadorVisao.new()
	add_child(b)
	b.montar(mostrados[lado], cor, LutaVisao.GIRO_DO_IGUAL if iguais else 0.0)
	b.rotation.y = atan2(-_modelos[lado].direcao.x, -_modelos[lado].direcao.z)
	_bonecos[lado] = b
	_fichas[lado].dados = dados
	_fichas[lado].cor = cor
	_fichas[lado].queue_redraw()


func _montar_tela() -> void:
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
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 34)
	fila.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fila.size_flags_vertical = Control.SIZE_SHRINK_END
	tudo.add_child(fila)
	for nome: String in LUTADORES + [SURPRESA]:
		var b := Estilo.botao(nome.to_upper())
		b.custom_minimum_size = Vector2(320, 86)
		b.focus_entered.connect(olhar.bind(nome))
		b.pressed.connect(confirmar.bind(nome))
		fila.add_child(b)
		_cartoes[nome] = b
		if nome != SURPRESA and (load(LutaVisao.LUTADORES % nome) as DadosLutador).em_teste:
			_etiquetar(b)


## Selo torto no canto do cartao.
func _etiquetar(b: Button) -> void:
	var selo := Estilo.letreiro("TESTE", 26, Estilo.ROSA)
	selo.name = "Teste"
	selo.rotation = 0.12
	selo.position = Vector2(b.custom_minimum_size.x - 78, -20)
	selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(selo)
