class_name Painel
extends Control
## Vida, cargas de dash, tempo, rounds e avisos.

const ESCURO := Color(0.09, 0.06, 0.12)
const NOMES := ["TU", "BOT"]

var luta: Luta
var cores: Array[Color] = [Color.WHITE, Color.WHITE]
var leitor: Leitor
## Com um menu aberto, os letreiros da luta somem.
var calado := false
## Vida que ainda escorre atras da barra, para o dano ficar visivel.
var _rastro := [1.0, 1.0]
var _fonte: Font = Estilo.fonte()
var _inimigo := Vector2.ZERO
var _longe := false
var _grito := ""
var _grito_cor := Color.WHITE
var _grito_onde := Vector2.ZERO
var _grito_idade := 1.0


func _process(delta: float) -> void:
	if luta == null:
		return
	for i in 2:
		var v := luta.lutadores[i].vida / luta.gerais.vida
		_rastro[i] = v if v > _rastro[i] else move_toward(_rastro[i], v, delta * 0.35)
	_grito_idade = minf(1.0, _grito_idade + delta / 0.75)
	queue_redraw()


## Letreiro curto que estoura num ponto da tela.
func gritar(texto: String, cor: Color, onde: Vector2) -> void:
	_grito = texto
	_grito_cor = cor
	_grito_onde = onde.clamp(Vector2(260, 220), size - Vector2(260, 160))
	_grito_idade = 0.0


## Seta sobre o inimigo quando ele esta longe e pequeno na tela.
func marcar_inimigo(camera: Camera3D, onde: Vector3, distancia: float) -> void:
	_longe = distancia > 7.0 and not camera.is_position_behind(onde)
	if _longe:
		_inimigo = camera.unproject_position(onde + Vector3.UP * 2.3)


func _draw() -> void:
	if luta == null:
		return
	for i in 2:
		_vida(i)
	_relogio()
	if calado:
		return
	if _longe and luta.partida.fase == Partida.Fase.LUTANDO:
		_seta()
	if _grito_idade < 1.0:
		_desenhar_grito()
	_avisos()


func _vida(i: int) -> void:
	var l := luta.lutadores[i]
	var largura := size.x * 0.38
	var x := 60.0 if i == 0 else size.x - 60.0 - largura
	var y := 56.0
	_faixa(x - 6, y - 6, largura + 12, 46, ESCURO)
	_barra(i, x, y, largura, _rastro[i], Color(0.95, 0.95, 0.9))
	var vida := l.vida / luta.gerais.vida
	_barra(i, x, y, largura, vida, cores[i] if vida > 0.3 else Color(0.95, 0.18, 0.2))
	var texto_x := x if i == 0 else x + largura - 110.0
	_texto(NOMES[i], Vector2(texto_x + 8, y - 14), 30, Color.WHITE)
	for r in luta.gerais.rounds_para_vencer:
		var cx := x + largura - 24 - r * 40 if i == 0 else x + 24 + r * 40
		draw_circle(Vector2(cx, y - 24), 14, ESCURO)
		draw_circle(Vector2(cx, y - 24), 10, Color(1, 0.8, 0.15) if luta.partida.vitorias[i] > r else Color(0.35, 0.3, 0.38))
	if i == 0:
		for d in luta.gerais.dash_cargas:
			_faixa(x + d * 74, y + 50, 66, 14, Color(0.3, 1.0, 0.9) if l.cargas_dash > d else ESCURO)
		_texto("dash", Vector2(x + 158, y + 65), 20, Color(1, 1, 1, 0.75))


func _barra(i: int, x: float, y: float, largura: float, parte: float, cor: Color) -> void:
	var w := largura * clampf(parte, 0, 1)
	if w > 1.0:
		_faixa(x + largura - w if i == 0 else x, y, w, 34, cor)


func _faixa(x: float, y: float, w: float, h: float, cor: Color) -> void:
	var s := h * 0.35
	draw_colored_polygon(PackedVector2Array([Vector2(x + s, y), Vector2(x + w + s, y), Vector2(x + w, y + h), Vector2(x, y + h)]), cor)


func _desenhar_grito() -> void:
	# Entra grande e assenta num instante; some no fim.
	var salto := 1.0 + 1.1 * pow(1.0 - minf(1.0, _grito_idade / 0.16), 2.0)
	var alfa := 1.0 - smoothstep(0.7, 1.0, _grito_idade)
	var w := _fonte.get_string_size(_grito, HORIZONTAL_ALIGNMENT_LEFT, -1, 110).x
	draw_set_transform(_grito_onde + Vector2(0, -60.0 * _grito_idade), -0.1, Vector2.ONE * salto)
	var pontas := PackedVector2Array()
	for i in 28:
		var raio := Vector2(w * 0.72, 120) if i % 2 == 0 else Vector2(w * 0.5, 70)
		pontas.append(Vector2(0, -36) + Vector2.from_angle(i * TAU / 28) * raio)
	draw_colored_polygon(pontas, Color(ESCURO, 0.85 * alfa))
	draw_string_outline(_fonte, Vector2(-w / 2, 0), _grito, HORIZONTAL_ALIGNMENT_LEFT, -1, 110, 22, Color(1, 1, 1, alfa))
	draw_string(_fonte, Vector2(-w / 2, 0), _grito, HORIZONTAL_ALIGNMENT_LEFT, -1, 110, Color(_grito_cor, alfa))
	draw_set_transform(Vector2.ZERO)


func _seta() -> void:
	for camada: Array in [[17.0, ESCURO], [11.0, cores[1].lightened(0.3)]]:
		var t: float = camada[0]
		draw_colored_polygon(PackedVector2Array([_inimigo + Vector2(-t, -t), _inimigo + Vector2(t, -t), _inimigo + Vector2(0, t * 0.8)]), camada[1])


func _relogio() -> void:
	var segundos := ceili(luta.partida.relogio / 60.0)
	_centro(str(segundos), 92, 72, Color.WHITE if segundos > 10 else Color(1, 0.3, 0.25))


func _avisos() -> void:
	var p := luta.partida
	var meio := size.y * 0.42
	match p.fase:
		Partida.Fase.ABERTURA:
			_centro("ROUND %d" % (p.vitorias[0] + p.vitorias[1] + 1), meio, 130, Color(1, 0.8, 0.15))
			_centro(_dicas(), size.y - 60, 30, Color.WHITE)
		Partida.Fase.LUTANDO:
			if p.passos_na_fase < 40:
				_centro("PORRADA!", meio, 170, Color(1, 0.35, 0.2))
		Partida.Fase.FIM_DE_ROUND:
			_centro(_fim_do_round(), meio, 160, Color(1, 0.35, 0.2))


func _dicas() -> String:
	if leitor and leitor.usando_controle:
		return "A pula   B dash   X leve   Y pesado   LT defende (na hora certa: parry)   Start pausa"
	return "WASD anda   Espaço pula   Shift dash   Mouse bate   Ctrl defende (na hora certa: parry)   Esc pausa"


func _fim_do_round() -> String:
	var a := luta.lutadores[0].vida
	var b := luta.lutadores[1].vida
	if a == b:
		return "EMPATE!"
	return "NOCAUTE!" if minf(a, b) <= 0.0 else "TEMPO!"


func _centro(texto: String, y: float, tamanho: int, cor: Color) -> void:
	var w := _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	_texto(texto, Vector2((size.x - w) / 2, y), tamanho, cor)


func _texto(texto: String, onde: Vector2, tamanho: int, cor: Color) -> void:
	draw_string_outline(_fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, maxi(6, tamanho / 6), ESCURO)
	draw_string(_fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
