class_name ListaCombos
extends Control
## Pagina COMBOS da pausa. Le a mesma lista que as regras usam, entao nunca fica desatualizada.

const MOUSE_ESQUERDO := "mouse_esquerdo"
const MOUSE_DIREITO := "mouse_direito"
const ACOES := { Comando.Acao.LEVE: &"leve", Comando.Acao.PESADO: &"pesado" }
const PAPEIS := { DadosCombo.Papel.SOBE: "SOBE", DadosCombo.Papel.DESCE: "DESCE" }
const CORES_DAS_MARCAS := { "NO AR": Color(0.45, 0.78, 1.0), "SOBE": Color(0.55, 0.9, 0.45), "DESCE": Color(1.0, 0.55, 0.35) }
const X_TITULO := 250.0
const X_BOTOES := 720.0
const X_MARCAS := 1390.0
const FIM := 1690.0
const TOPO := 250.0
const LINHA := 84.0
const BOTAO := 62.0
const VAO := 18.0
const BARRA := 92.0
const LETRA := 34
## Metade da distancia entre os dois botoes de baixo.
const ABRE_BOTOES := 250.0

var sair: Button
## Mostra os golpes da outra forma. So aparece para quem tem duas.
var virar: Button
var _dados: DadosLutador
var _formas: Array[DadosLutador] = []
var _leitor: Leitor


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sair = Estilo.botao("VOLTAR")
	add_child(sair)
	virar = Estilo.botao("")
	add_child(virar)
	virar.pressed.connect(_virar)
	for b: Button in [sair, virar]:
		b.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 56)
	hide()


func abrir(dados: DadosLutador, leitor: Leitor, na_outra := false) -> void:
	_formas.assign([dados, dados.outra] if dados.outra else [dados])
	_leitor = leitor
	virar.visible = _formas.size() > 1
	var abre := ABRE_BOTOES if virar.visible else 0.0
	for par: Array in [[sair, abre], [virar, -abre]]:
		var b: Button = par[0]
		b.offset_left = par[1] - b.custom_minimum_size.x / 2
		b.offset_right = par[1] + b.custom_minimum_size.x / 2
	_mostrar(int(na_outra and virar.visible))
	show()
	sair.grab_focus()


func _virar() -> void:
	_mostrar(1 - _formas.find(_dados))


func _mostrar(qual: int) -> void:
	_dados = _formas[qual]
	if virar.visible:
		virar.text = "VER: %s" % _formas[1 - qual].nome.to_upper()
	queue_redraw()


## Uma linha por comando: titulo, toques (acao e se ha pausa antes) e marcas.
func linhas() -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for c in _dados.combos:
		var marcas: Array[String] = []
		if DadosCombo.no_ar(c.comando):
			marcas.append("NO AR")
		if PAPEIS.has(c.papel):
			marcas.append(PAPEIS[c.papel])
		saida.append({ "titulo": c.titulo, "toques": c.toques(), "marcas": marcas })
	if not saida.is_empty():
		return saida
	var leves := []
	for g in _dados.leves:
		leves.append([Comando.Acao.LEVE, false])
	saida.append({ "titulo": "SEQUÊNCIA", "toques": leves, "marcas": [] })
	saida.append({ "titulo": "GOLPE PESADO", "toques": [[Comando.Acao.PESADO, false]], "marcas": [] })
	saida.append({ "titulo": "GOLPE AÉREO", "toques": [[Comando.Acao.LEVE, false]], "marcas": ["NO AR"] })
	return saida


## Nome do botao da acao no aparelho em uso, ou o lado do mouse.
func botao(acao: Comando.Acao) -> String:
	for e in InputMap.action_get_events(ACOES[acao]):
		if _leitor.usando_controle and e is InputEventJoypadButton:
			return Painel.BOTOES.get((e as InputEventJoypadButton).button_index, "?")
		if not _leitor.usando_controle and e is InputEventKey:
			return OS.get_keycode_string((e as InputEventKey).physical_keycode)
		if not _leitor.usando_controle and e is InputEventMouseButton:
			return MOUSE_DIREITO if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT else MOUSE_ESQUERDO
	return "?"


func lugar(i: int) -> Rect2:
	return Rect2(X_TITULO - 30, TOPO + i * LINHA, FIM - X_TITULO + 30, LINHA - 8)


func fim_do_titulo(linha: Dictionary) -> float:
	return X_TITULO + _largo(linha.titulo, LETRA)


func largura_dos_toques(linha: Dictionary) -> float:
	var x := 0.0
	for t: Array in linha.toques:
		x += BOTAO + VAO + (BARRA + VAO if t[1] else 0.0)
	return x - VAO


func _draw() -> void:
	if _dados == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(Estilo.TINTA, 0.72))
	# Desenhada para 1920 de largura; numa tela mais larga, fica no meio.
	draw_set_transform(Vector2((size.x - 1920.0) / 2.0, 0))
	_texto("COMBOS", Vector2(X_TITULO, 130), 92, Estilo.AMARELO)
	_texto(_dados.nome.to_upper(), Vector2(X_BOTOES, 104), 46, Estilo.CLARO)
	_texto(_dados.jeito, Vector2(X_BOTOES, 146), 28, Estilo.CLARO)
	var todas := linhas()
	for i in todas.size():
		_linha(lugar(i), todas[i])
	if todas.any(func(l: Dictionary) -> bool: return l.toques.any(func(t: Array) -> bool: return t[1])):
		_barra(Vector2(X_BOTOES, 200))
		_texto("espere o brilho na mão e aperte", Vector2(X_BOTOES + BARRA + VAO, 210), 27, LutadorVisao.RITMO)


func _linha(r: Rect2, linha: Dictionary) -> void:
	var i := 14.0
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(i, 0), Vector2(r.end.x + i, r.position.y),
			r.end - Vector2(i, 0), Vector2(r.position.x - i, r.end.y)]), Color(Estilo.TINTA, 0.88))
	var meio := r.get_center().y
	_texto(linha.titulo, Vector2(X_TITULO, meio + 12), LETRA, Estilo.CLARO)
	var x := X_BOTOES
	for t: Array in linha.toques:
		if t[1]:
			_barra(Vector2(x, meio))
			x += BARRA + VAO
		_botao(botao(t[0]), Vector2(x + BOTAO / 2, meio), t[0] == Comando.Acao.PESADO)
		x += BOTAO + VAO
	x = X_MARCAS
	for marca: String in linha.marcas:
		_texto(marca, Vector2(x, meio + 10), 28, CORES_DAS_MARCAS[marca])
		x += _largo(marca, 28) + 26


## A pausa: uma barra curta com o fim aceso, que e a hora de apertar.
func _barra(onde: Vector2) -> void:
	draw_rect(Rect2(onde.x, onde.y - 7, BARRA, 14), Color(1, 1, 1, 0.18))
	draw_rect(Rect2(onde.x + BARRA * 0.25, onde.y - 7, BARRA * 0.75, 14), LutadorVisao.RITMO)


func _botao(nome: String, c: Vector2, pesado: bool) -> void:
	var cor := Estilo.ROSA if pesado else Estilo.AMARELO
	if nome in [MOUSE_ESQUERDO, MOUSE_DIREITO]:
		_mouse(c, nome == MOUSE_DIREITO, cor)
		return
	draw_circle(c, BOTAO / 2, Estilo.CLARO)
	draw_circle(c, BOTAO / 2 - 4, cor)
	var f := ThemeDB.fallback_font
	var w := f.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 34)
	draw_string_outline(f, c + Vector2(-w.x / 2, 12), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, 4, Estilo.TINTA)
	draw_string(f, c + Vector2(-w.x / 2, 12), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Estilo.TINTA)


## O lado que se aperta fica aceso.
func _mouse(c: Vector2, direito: bool, cor: Color) -> void:
	var r := Rect2(c - Vector2(21, 30), Vector2(42, 60))
	var corpo := StyleBoxFlat.new()
	corpo.bg_color = Estilo.TINTA
	corpo.border_color = Estilo.CLARO
	corpo.set_border_width_all(4)
	corpo.set_corner_radius_all(20)
	draw_style_box(corpo, r)
	var lado := StyleBoxFlat.new()
	lado.bg_color = cor
	lado.corner_radius_top_right = 16 if direito else 0
	lado.corner_radius_top_left = 0 if direito else 16
	draw_style_box(lado, Rect2(c.x + 1 if direito else r.position.x + 4, r.position.y + 4, 16, 24))
	draw_line(Vector2(c.x, r.position.y + 2), Vector2(c.x, r.position.y + 28), Estilo.CLARO, 3)
	draw_line(Vector2(r.position.x + 3, r.position.y + 29), Vector2(r.end.x - 3, r.position.y + 29), Estilo.CLARO, 3)


func _largo(texto: String, tamanho: int) -> float:
	return Estilo.fonte().get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x


func _texto(texto: String, onde: Vector2, tamanho: int, c: Color) -> void:
	draw_string_outline(Estilo.fonte(), onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, maxi(5, tamanho / 6), Estilo.TINTA)
	draw_string(Estilo.fonte(), onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, c)
