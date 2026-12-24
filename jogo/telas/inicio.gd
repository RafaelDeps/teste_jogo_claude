extends Control
## Tela inicial: uma luta de verdade entre bots ao fundo, com a camera girando.

## A luta do fundo, guardada quando o jogador sai daqui: montar outra travaria a volta.
static var _guardada: LutaVisao

var _luta: LutaVisao
var _camera: Camera3D
var _dificuldade: Button
var _musica: Button
var _formato: Button
var _tempo := 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _guardada:
		_luta = _guardada
		_guardada = null
		add_child(_luta)
		(_luta.get_node(^"Tela") as CanvasLayer).show()
		_luta.comecar(randi())
		_luta.musica.tocar()
	else:
		_luta = (load("res://jogo/telas/luta.tscn") as PackedScene).instantiate()
		_luta.demonstracao = true
		add_child(_luta)
	_camera = Camera3D.new()
	_camera.fov = 50.0
	add_child(_camera)
	_camera.make_current()
	_girar(0.0)
	_montar()


func _process(delta: float) -> void:
	_girar(delta)


## Chamado ao trocar de tela, ja com esta parada.
func guardar() -> void:
	remove_child(_luta)
	_guardada = _luta
	if not get_tree().root.tree_exiting.is_connected(_jogar_fora):
		get_tree().root.tree_exiting.connect(_jogar_fora)


static func _jogar_fora() -> void:
	if _guardada:
		_guardada.free()
		_guardada = null


func _girar(delta: float) -> void:
	_tempo += delta
	var a := _tempo * 0.14 + 0.6
	var meio: Vector3 = (_luta.arena.alvos[0] + _luta.arena.alvos[1]) / 2.0 if _luta.arena.alvos.size() == 2 else Vector3.ZERO
	var de := Vector3(cos(a), 0, sin(a)) * 8.2 + Vector3.UP * 2.0
	# A luta fica na metade direita da tela, longe dos botoes.
	var alvo := meio * 0.6 + Vector3.UP * 1.9
	var direita := (alvo - de).cross(Vector3.UP).normalized()
	_camera.look_at_from_position(de, alvo - direita * 2.2)


func _montar() -> void:
	var margem := MarginContainer.new()
	margem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado: String in ["left", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, 90)
	add_child(margem)
	var coluna := VBoxContainer.new()
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 22)
	coluna.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	margem.add_child(coluna)
	var titulo := VBoxContainer.new()
	titulo.add_theme_constant_override("separation", -52)
	titulo.add_child(Estilo.letreiro("DUELO", 210, Estilo.AMARELO))
	titulo.add_child(Estilo.letreiro("  NA ARENA", 100, Estilo.ROSA))
	coluna.add_child(titulo)
	var folga := Control.new()
	folga.custom_minimum_size.y = 26
	coluna.add_child(folga)
	var jogar := _botao(coluna, "JOGAR", _jogar)
	_formato = _botao(coluna, "", _trocar_formato)
	_dificuldade = _botao(coluna, "", _trocar_dificuldade)
	_musica = _botao(coluna, "", _trocar_musica)
	_botao(coluna, "SAIR", func() -> void: get_tree().quit())
	_escrever_dificuldade()
	_escrever_musica()
	_escrever_formato()
	jogar.grab_focus()


func _botao(onde: Control, texto: String, acao: Callable) -> Button:
	var b := Estilo.botao(texto)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.pressed.connect(acao)
	onde.add_child(b)
	return b


func _jogar() -> void:
	Troca.para(get_tree(), "res://jogo/telas/escolha.tscn")


func _trocar_dificuldade() -> void:
	LutaVisao.dificuldade = Estilo.proxima_dificuldade(LutaVisao.dificuldade)
	_escrever_dificuldade()


func _escrever_dificuldade() -> void:
	_dificuldade.text = "BOT: %s" % Estilo.ROTULOS[LutaVisao.dificuldade]


func _trocar_formato() -> void:
	LutaVisao.formato = Formatos.proximo(LutaVisao.formato)
	_escrever_formato()


func _escrever_formato() -> void:
	_formato.text = Formatos.ROTULOS[LutaVisao.formato]


func _trocar_musica() -> void:
	Musica.proxima()
	_luta.musica.tocar()
	_escrever_musica()


func _escrever_musica() -> void:
	_musica.text = "MÚSICA: %s" % Musica.escolhida.to_upper()
