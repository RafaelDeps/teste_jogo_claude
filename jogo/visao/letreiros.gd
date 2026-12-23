class_name Letreiros
extends Control
## Palavras de quadrinho por cima da luta: onomatopeias, gritos, apresentacao e o nocaute.

const CABEM := 5
const ESCURO := Estilo.TINTA
## Barulho de cada golpe que merece um.
const BARULHOS := { &"pesado": "POW!", &"leve_4": "BAM!", &"fogo": "FUUSH!", &"agua": "SPLASH!", &"terra": "CRAACK!", &"lata": "KABUM!",
		&"mergulho": "SPLOSH!", &"escopeta": "BLAM!", &"marreta": "KLONK!" }
const MURO := "TUUUM!"
## Tempo minimo entre dois barulhos, para nao virar poluicao.
const FOLGA := 0.45


class Grito:
	extends RefCounted
	var texto := ""
	var cor := Color.WHITE
	var onde := Vector2.ZERO
	var tamanho := 110
	var idade := 0.0
	var dura := 0.75
	var torto := -0.1


var _gritos: Array[Grito] = []
var _espera := 0.0
var _fonte: Font = Estilo.fonte()
var _nome := ""
var _frase := ""
var _cor := Color.WHITE
var _lado := 0
var _idade_nome := 0.0
## Palavra do fim da partida.
var final := ""
var _nocaute := 9.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	delta /= Engine.time_scale
	_espera = maxf(0.0, _espera - delta)
	_idade_nome += delta
	_nocaute += delta
	for g: Grito in _gritos.duplicate():
		g.idade += delta / g.dura
		if g.idade >= 1.0:
			_gritos.erase(g)
	queue_redraw()


func limpar() -> void:
	_gritos.clear()
	_nome = ""
	_nocaute = 9.0


## Letreiro curto que estoura num ponto da tela.
func gritar(texto: String, cor: Color, onde: Vector2, tamanho := 110) -> void:
	var g := Grito.new()
	g.texto = texto
	g.cor = cor
	g.onde = onde.clamp(Vector2(260, 220), size - Vector2(260, 160))
	g.tamanho = tamanho
	g.torto = randf_range(-0.2, 0.08)
	_gritos.append(g)
	while _gritos.size() > CABEM:
		_gritos.pop_front()


## Barulho do evento, se ele merecer um. `onde` ja na tela.
func barulho(e: Evento, cor: Color, onde: Vector2) -> void:
	var texto: String = MURO if e.tipo == Evento.Tipo.BATEU_NO_MURO else BARULHOS.get(e.nome, "")
	if texto.is_empty() or _espera > 0.0:
		return
	_espera = FOLGA
	gritar(texto, cor, onde + Vector2(randf_range(-150, 150), randf_range(-130, -60)), 74)


## Nome do lutador na abertura. Vazio esconde.
func apresentar(nome: String, frase: String, cor: Color, lado: int) -> void:
	if nome != _nome:
		_idade_nome = 0.0
	_nome = nome
	_frase = frase
	_cor = cor
	_lado = lado


func acabar(texto: String) -> void:
	final = texto
	_gritos.clear()
	_nocaute = 0.0


func _draw() -> void:
	for g in _gritos:
		_desenhar_grito(g)
	if not _nome.is_empty():
		_desenhar_nome()
	if _nocaute < GolpeFinal.LENTO:
		_desenhar_nocaute()


func _desenhar_grito(g: Grito) -> void:
	# Entra grande e assenta num instante; some no fim.
	var salto := 1.0 + 1.1 * pow(1.0 - minf(1.0, g.idade / 0.16), 2.0)
	var alfa := 1.0 - smoothstep(0.7, 1.0, g.idade)
	var k := g.tamanho / 110.0
	var w := _largura(g.texto, g.tamanho)
	draw_set_transform(g.onde + Vector2(0, -60.0 * g.idade), g.torto, Vector2.ONE * salto)
	var pontas := PackedVector2Array()
	for i in 28:
		var raio := Vector2(w * 0.72, 120 * k) if i % 2 == 0 else Vector2(w * 0.5, 70 * k)
		pontas.append(Vector2(0, -36 * k) + Vector2.from_angle(i * TAU / 28) * raio)
	draw_colored_polygon(pontas, Color(ESCURO, 0.85 * alfa))
	_escrever(g.texto, Vector2(-w / 2, 0), g.tamanho, Color(g.cor, alfa), Color(1, 1, 1, alfa), int(22 * k))
	draw_set_transform(Vector2.ZERO)


func _desenhar_nome() -> void:
	var entra := 1.0 - pow(1.0 - clampf((_idade_nome - 0.3) / 0.22, 0.0, 1.0), 3.0)
	if entra <= 0.0:
		return
	var sai := smoothstep(Abertura.CADA - 0.18, Abertura.CADA, _idade_nome)
	var w := _largura(_nome, 170)
	var faixa := w + 220.0
	var fora := (1.0 - entra + sai) * (faixa + 100.0)
	var x := -40.0 - fora if _lado == 0 else size.x - faixa + 40.0 + fora
	var y := size.y - 250.0
	draw_colored_polygon(_inclinada(x + 24, y + 26, faixa, 150), ESCURO)
	draw_colored_polygon(_inclinada(x, y, faixa, 150), _cor)
	_escrever(_nome, Vector2(x + 120, y + 134), 170, Color.WHITE, ESCURO, 30)
	_escrever(_frase, Vector2(x + 130, y + 206), 46, Estilo.AMARELO, ESCURO, 16)


func _desenhar_nocaute() -> void:
	var entra := pow(1.0 - minf(1.0, _nocaute / 0.12), 2.0)
	var alfa := 1.0 - smoothstep(GolpeFinal.LENTO - 0.3, GolpeFinal.LENTO, _nocaute)
	var w := _largura(final, 340)
	draw_set_transform(Vector2(size.x / 2, size.y * 0.32), -0.09, Vector2.ONE * (1.0 + 1.6 * entra + 0.05 * _nocaute))
	_escrever(final, Vector2(-w / 2 + 14, 134), 340, Color(ESCURO, alfa), Color(ESCURO, alfa), 40)
	_escrever(final, Vector2(-w / 2, 120), 340, Color(Estilo.AMARELO, alfa), Color(Estilo.ROSA, alfa), 44)
	draw_set_transform(Vector2.ZERO)


func _inclinada(x: float, y: float, w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x + 30, y), Vector2(x + w + 30, y), Vector2(x + w - 30, y + h), Vector2(x - 30, y + h)])


func _largura(texto: String, tamanho: int) -> float:
	return _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x


func _escrever(texto: String, onde: Vector2, tamanho: int, cor: Color, borda: Color, grossa: int) -> void:
	draw_string_outline(_fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, grossa, borda)
	draw_string(_fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
