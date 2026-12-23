class_name Estilo
extends RefCounted
## Letras, cores e botoes do jogo num lugar so.

const TINTA := Color(0.09, 0.06, 0.12)
const AMARELO := Color(1.0, 0.76, 0.12)
const ROSA := Color(0.95, 0.2, 0.42)
const AZUL := Color(0.1, 0.72, 0.68)
const CLARO := Color(0.98, 0.95, 0.88)
const ROTULOS := { "facil": "FÁCIL", "medio": "MÉDIO", "dificil": "DIFÍCIL" }
const ORDEM := ["facil", "medio", "dificil"]

static var _fonte: FontVariation


## Letra grossa e inclinada, feita a partir da letra da engine.
static func fonte() -> FontVariation:
	if _fonte == null:
		_fonte = FontVariation.new()
		_fonte.base_font = ThemeDB.fallback_font
		_fonte.variation_embolden = 1.1
		_fonte.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.22, 1), Vector2.ZERO)
	return _fonte


static func proxima_dificuldade(atual: String) -> String:
	return ORDEM[(ORDEM.find(atual) + 1) % ORDEM.size()]


static func botao(texto: String) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(460, 74)
	b.add_theme_font_override("font", fonte())
	b.add_theme_font_size_override("font_size", 38)
	for estado: String in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(estado, _caixa(estado))
	b.add_theme_color_override("font_color", CLARO)
	for estado: String in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(estado, TINTA)
	# Mouse e teclado mostram a mesma escolha.
	b.mouse_entered.connect(b.grab_focus)
	return b


static func letreiro(texto: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_override("font", fonte())
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", TINTA)
	l.add_theme_constant_override("outline_size", maxi(8, tamanho / 5))
	return l


static func _caixa(estado: String) -> StyleBoxFlat:
	var c := StyleBoxFlat.new()
	c.bg_color = TINTA if estado == "normal" else (ROSA if estado == "pressed" else AMARELO)
	c.skew = Vector2(0.25, 0)
	c.border_color = CLARO if estado == "normal" else TINTA
	c.set_border_width_all(4)
	c.shadow_color = Color(ROSA, 0.9) if estado == "focus" else Color(0, 0, 0, 0.35)
	c.shadow_size = 1
	c.shadow_offset = Vector2(9, 9)
	return c
