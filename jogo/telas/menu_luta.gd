class_name MenuLuta
extends Control
## Menu por cima da luta: pausa e fim de partida. So avisa o que foi escolhido.

signal escolheu(acao: StringName)

## Giro da camera com o mouse.
const RAPIDEZ: Array[float] = [0.5, 1.0, 1.7, 2.6]
const NOMES_DA_RAPIDEZ := ["LENTA", "NORMAL", "RÁPIDA", "MUITO RÁPIDA"]

var titulo: Label
var fundo := ColorRect.new()
var lista := ListaCombos.new()
var _centro := CenterContainer.new()
var _aviso: Label
var _botoes: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.color = Color(Estilo.TINTA, 0.55)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	_centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_centro)
	add_child(lista)
	lista.sair.pressed.connect(fechar_lista)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 14)
	_centro.add_child(coluna)
	titulo = Estilo.letreiro("", 130, Estilo.AMARELO)
	_aviso = Estilo.letreiro("", 30, Estilo.CLARO)
	for l: Label in [titulo, _aviso]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		coluna.add_child(l)
	_botoes = VBoxContainer.new()
	_botoes.add_theme_constant_override("separation", 20)
	_botoes.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coluna.add_child(_botoes)
	hide()


func mostrar_pausa(motivo := "") -> void:
	_montar("CONTROLE CAIU" if motivo == "controle" else "PAUSA", Estilo.AMARELO, [
		[&"continuar", "CONTINUAR"], [&"combos", "COMBOS"], [&"revanche", "RECOMEÇAR"], [&"camera", ""], [&"trocar", "TROCAR LUTADOR"], [&"inicio", "TELA INICIAL"]])
	_escrever_camera()
	_aviso.text = "Ligue o controle de novo ou continue no teclado." if motivo == "controle" else ""
	_aviso.visible = _aviso.text != ""
	fundo.color.a = 0.55


func mostrar_fim(ganhou: bool) -> void:
	_montar("VOCÊ VENCEU!" if ganhou else "VOCÊ PERDEU!", Estilo.AMARELO if ganhou else Estilo.ROSA, [
		[&"revanche", "REVANCHE"], [&"trocar", "TROCAR LUTADOR"], [&"dificuldade", ""], [&"inicio", "TELA INICIAL"]])
	_aviso.hide()
	mudar_dificuldade()
	# Mais claro, para a pose de quem ganhou aparecer.
	fundo.color.a = 0.2


func abrir_lista(l: Lutador, leitor: Leitor) -> void:
	_centro.hide()
	lista.abrir(l.humana if l.fera() else l.dados, leitor, l.fera())


func fechar_lista() -> void:
	lista.hide()
	_centro.show()
	for b: Button in _botoes.get_children():
		if b.name == &"combos":
			b.grab_focus()


func mudar_camera() -> void:
	var i := RAPIDEZ.find(Leitor.rapidez)
	Leitor.rapidez = RAPIDEZ[(i + 1) % RAPIDEZ.size()]
	_escrever_camera()


func _escrever_camera() -> void:
	for b: Button in _botoes.get_children():
		if b.name == &"camera":
			b.text = "CÂMERA: %s" % NOMES_DA_RAPIDEZ[RAPIDEZ.find(Leitor.rapidez)]


func mudar_dificuldade() -> void:
	for b: Button in _botoes.get_children():
		if b.name == &"dificuldade":
			b.text = "BOT: %s" % Estilo.ROTULOS[LutaVisao.dificuldade]


func _montar(texto: String, cor: Color, opcoes: Array) -> void:
	lista.hide()
	_centro.show()
	titulo.text = texto
	titulo.add_theme_color_override("font_color", cor)
	for b in _botoes.get_children():
		_botoes.remove_child(b)
		b.queue_free()
	for o: Array in opcoes:
		var b := Estilo.botao(o[1])
		b.name = o[0]
		b.pressed.connect(func() -> void: escolheu.emit(o[0]))
		_botoes.add_child(b)
	show()
	(_botoes.get_child(0) as Button).grab_focus()
