class_name FichaLutador
extends Control
## Ficha de um lutador na tela de escolha: nome, passiva, poderes e especial. Desenhada a mao, inclinada.

const LARGURA := 470.0
const TOPO := 235.0
const LINHA := 92.0
const LETRA_DO_JEITO := 24
const STATUS := ["VIDA", "PRESSA", "DANO", "DASH"]

var lado := 0
var dados: DadosLutador
var cor := Color.WHITE
## Apagada enquanto nao chega a vez dela.
var viva := true
var dono := "VOCÊ"


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if dados == null:
		return
	modulate.a = 1.0 if viva else 0.35
	var x := 70.0 if lado == 0 else size.x - LARGURA - 70.0
	_faixa(Rect2(x - 20, TOPO - 74, LARGURA + 40, 108), cor)
	_texto(dono, Vector2(x + 6, TOPO - 84), 32, Estilo.CLARO)
	var nome := dados.nome.to_upper()
	var cabe := LARGURA / Estilo.fonte().get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 80).x
	_texto(nome, Vector2(x + 6, TOPO + 10), mini(80, int(80 * cabe)), Estilo.CLARO)
	if dados.em_teste:
		_texto("TESTE", Vector2(x + LARGURA - 104, TOPO - 84), 32, Estilo.AMARELO)
	var passiva: Array = Escolha.PASSIVAS.get(dados.passiva, ["", ""])
	var y := TOPO + 84.0
	var desce := 0.0 if dados.jeito.is_empty() else 38.0
	_faixa(Rect2(x - 20, y - 36, LARGURA + 40, 560 + desce), Color(Estilo.TINTA, 0.82))
	_texto(dados.jeito, Vector2(x + 6, y), LETRA_DO_JEITO, Estilo.CLARO, 5)
	y += desce
	_texto(passiva[0], Vector2(x + 6, y + 6), 34, Estilo.AMARELO)
	for frase: String in (passiva[1] as String).split("\n"):
		y += 34.0
		_texto(frase, Vector2(x + 6, y + 6), 25, Estilo.CLARO, 5)
	y = TOPO + 214.0 + desce
	for p in dados.poderes:
		var c := Vector2(x + 40, y)
		draw_circle(c, 37, Estilo.CLARO)
		draw_circle(c, 33, Icones.cor(p.nome))
		Icones.desenhar(self, p.nome, c, 20, Color.WHITE)
		_texto(p.titulo, c + Vector2(56, 12), 32, Estilo.CLARO)
		y += LINHA - 8.0
	_texto("ESPECIAL", Vector2(x + 6, y - 4), 24, Estilo.AMARELO, 5)
	_texto(dados.especial.titulo.trim_suffix("!"), Vector2(x + 6, y + 34), 35, Estilo.CLARO)
	_status(Vector2(x + 6, y + 80))


## Duas colunas com o nome do status e cinco marcas.
func _status(onde: Vector2) -> void:
	var marcas := dados.marcas()
	for i in 4:
		var p := onde + Vector2(i % 2 * 236, i / 2 * 38)
		_texto(STATUS[i], p, 22, Estilo.CLARO, 5)
		for k in 5:
			_faixa(Rect2(p + Vector2(112 + k * 21, -16), Vector2(15, 17)), Estilo.AMARELO if k < marcas[i] else Color(1, 1, 1, 0.16), 4.0)


func _faixa(r: Rect2, c: Color, i := 16.0) -> void:
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(i, 0), Vector2(r.end.x + i, r.position.y),
		r.end - Vector2(i, 0), Vector2(r.position.x - i, r.end.y)]), c)


func _texto(texto: String, onde: Vector2, tamanho: int, c: Color, borda := 10) -> void:
	var f := Estilo.fonte()
	draw_string_outline(f, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, borda, Estilo.TINTA)
	draw_string(f, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, c)
