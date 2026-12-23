class_name FichaLutador
extends Control
## Ficha de um lutador na tela de escolha: nome, passiva, poderes e especial. Desenhada a mao, inclinada.

const LARGURA := 470.0
const TOPO := 235.0
const LINHA := 92.0

var lado := 0
var dados: DadosLutador
var cor := Color.WHITE
## Apagada enquanto nao chega a vez dela.
var viva := true


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if dados == null:
		return
	modulate.a = 1.0 if viva else 0.35
	var x := 70.0 if lado == 0 else size.x - LARGURA - 70.0
	_faixa(Rect2(x - 20, TOPO - 74, LARGURA + 40, 108), cor)
	_texto("TU" if lado == 0 else "BOT", Vector2(x + 6, TOPO - 84), 32, Estilo.CLARO)
	var nome := dados.nome.to_upper()
	var cabe := LARGURA / Estilo.fonte().get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 80).x
	_texto(nome, Vector2(x + 6, TOPO + 10), mini(80, int(80 * cabe)), Estilo.CLARO)
	if dados.em_teste:
		_texto("TESTE", Vector2(x + LARGURA - 104, TOPO - 84), 32, Estilo.AMARELO)
	var passiva: Array = Escolha.PASSIVAS.get(dados.passiva, ["", ""])
	var y := TOPO + 84.0
	_faixa(Rect2(x - 20, y - 36, LARGURA + 40, 470), Color(Estilo.TINTA, 0.82))
	_texto(passiva[0], Vector2(x + 6, y + 6), 34, Estilo.AMARELO)
	for frase: String in (passiva[1] as String).split("\n"):
		y += 34.0
		_texto(frase, Vector2(x + 6, y + 6), 25, Estilo.CLARO, 5)
	y = TOPO + 214.0
	for p in dados.poderes:
		var c := Vector2(x + 40, y)
		draw_circle(c, 37, Estilo.CLARO)
		draw_circle(c, 33, Icones.cor(p.nome))
		Icones.desenhar(self, p.nome, c, 20, Color.WHITE)
		_texto(p.titulo, c + Vector2(56, 12), 32, Estilo.CLARO)
		y += LINHA - 8.0
	_texto("ESPECIAL", Vector2(x + 6, y - 4), 24, Estilo.AMARELO, 5)
	_texto(dados.especial.titulo.trim_suffix("!"), Vector2(x + 6, y + 34), 35, Estilo.CLARO)


func _faixa(r: Rect2, c: Color) -> void:
	var i := 16.0
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(i, 0), Vector2(r.end.x + i, r.position.y),
		r.end - Vector2(i, 0), Vector2(r.position.x - i, r.end.y)]), c)


func _texto(texto: String, onde: Vector2, tamanho: int, c: Color, borda := 10) -> void:
	var f := Estilo.fonte()
	draw_string_outline(f, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, borda, Estilo.TINTA)
	draw_string(f, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, c)
