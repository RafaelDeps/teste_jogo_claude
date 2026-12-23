class_name Painel
extends Control
## Vida, cargas de dash, tempo, rounds e avisos.

const ESCURO := Color(0.09, 0.06, 0.12)
const NOMES := ["TU", "BOT"]
const ACOES := [&"poder_1", &"poder_2", &"poder_3"]
const BOTOES := { JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB",
		JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_DPAD_UP: "CIMA",
		JOY_BUTTON_DPAD_DOWN: "BAIXO", JOY_BUTTON_DPAD_LEFT: "ESQ", JOY_BUTTON_DPAD_RIGHT: "DIR", JOY_BUTTON_BACK: "SELECT" }
const DURA_ESPECIAL := 0.85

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
var _especial := ""
var _especial_cor := Color.WHITE
var _especial_idade := 9.0
## Brilho de quando um poder fica pronto, por poder.
var _pronto: Array[float] = [0.0, 0.0, 0.0]


func _process(delta: float) -> void:
	if luta == null:
		return
	for i in 2:
		var v := luta.lutadores[i].vida / luta.gerais.vida
		_rastro[i] = v if v > _rastro[i] else move_toward(_rastro[i], v, delta * 0.35)
	_grito_idade = minf(1.0, _grito_idade + delta / 0.75)
	_especial_idade += delta
	for i in 3:
		var falta := luta.lutadores[0].recargas[i] > 0
		_pronto[i] = 1.0 if falta else maxf(0.0, _pronto[i] - delta * 3.0)
	queue_redraw()


## Letreiro curto que estoura num ponto da tela.
func gritar(texto: String, cor: Color, onde: Vector2) -> void:
	_grito = texto
	_grito_cor = cor
	_grito_onde = onde.clamp(Vector2(260, 220), size - Vector2(260, 160))
	_grito_idade = 0.0


## Faixa com o nome do especial, atravessando a tela.
func anunciar_especial(texto: String, cor: Color) -> void:
	_especial = texto
	_especial_cor = cor
	_especial_idade = 0.0


## Seta sobre o inimigo quando ele esta longe e pequeno na tela.
func marcar_inimigo(camera: Camera3D, onde: Vector3, distancia: float) -> void:
	_longe = distancia > 7.0 and not camera.is_position_behind(onde)
	if _longe:
		_inimigo = camera.unproject_position(onde + Vector3.UP * 2.3)


func _draw() -> void:
	if luta == null:
		return
	if _especial_idade < DURA_ESPECIAL and not calado:
		_desenhar_especial()
	for i in 2:
		_vida(i)
		_barra_especial(i)
	_relogio()
	if not luta.lutadores[0].dados.poderes.is_empty():
		_poderes()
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
		var baixo := y + (84.0 if l.dados.especial else 50.0)
		for d in luta.gerais.dash_cargas:
			_faixa(x + d * 74, baixo, 66, 14, Color(0.3, 1.0, 0.9) if l.cargas_dash > d else ESCURO)
		_texto("dash", Vector2(x + 158, baixo + 15), 20, Color(1, 1, 1, 0.75))


func _barra_especial(i: int) -> void:
	var l := luta.lutadores[i]
	if l.dados.especial == null:
		return
	var largura := size.x * 0.24
	var x := 60.0 if i == 0 else size.x - 60.0 - largura
	var y := 108.0
	var cheia := l.especial >= Especial.CHEIO
	var pulsa := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012)
	_faixa(x - 4, y - 4, largura + 8, 24, Color(1, 0.95, 0.5).lerp(Color(1, 0.4, 0.1), pulsa) if cheia else ESCURO)
	_faixa(x, y, largura, 16, Color(0.25, 0.2, 0.28))
	var w := largura * l.especial / Especial.CHEIO
	if w > 1.0:
		_faixa(x if i == 0 else x + largura - w, y, w, 16, Color(1.0, 0.82, 0.2) if cheia else Color(0.95, 0.5, 0.15))
	if cheia and i == 0:
		_texto("ESPECIAL  " + tecla(&"especial"), Vector2(x + largura + 22, y + 18), 26, Color(1, 0.9, 0.4))


## Tres medalhas embaixo a esquerda, que enchem enquanto recarregam.
func _poderes() -> void:
	var l := luta.lutadores[0]
	for i in l.dados.poderes.size():
		var p := l.dados.poderes[i]
		var c := Vector2(110 + i * 122, size.y - 104)
		var pronto := l.recargas[i] == 0
		var raio := 46.0 + 14.0 * _pronto[i] * float(pronto)
		draw_circle(c, raio + 7, Color.WHITE if pronto else ESCURO)
		draw_circle(c, raio, ESCURO)
		draw_circle(c, raio - 4, Icones.cor(p.nome) if pronto else Icones.cor(p.nome).darkened(0.65))
		if not pronto:
			_pizza(c, raio - 4, 1.0 - float(l.recargas[i]) / maxf(1.0, p.recarga), Icones.cor(p.nome).darkened(0.25))
		Icones.desenhar(self, p.nome, c, raio * 0.62, Color.WHITE if pronto else Color(1, 1, 1, 0.45))
		if not pronto:
			_no_meio(str(ceili(l.recargas[i] / 60.0)), c + Vector2(0, 15), 44, Color.WHITE)
		_no_meio(tecla(ACOES[i]), c + Vector2(0, raio + 34), 26, Color(1, 1, 1, 0.9))


func _pizza(c: Vector2, raio: float, parte: float, cor: Color) -> void:
	if parte <= 0.01:
		return
	var pontos := PackedVector2Array([c])
	var n := maxi(2, int(32 * parte))
	for i in n + 1:
		pontos.append(c + Vector2.from_angle(-PI / 2 + TAU * parte * i / n) * raio)
	draw_colored_polygon(pontos, cor)


## Nome do botao para uma acao, no aparelho que esta em uso.
func tecla(acao: StringName) -> String:
	var no_controle := leitor != null and leitor.usando_controle
	for e in InputMap.action_get_events(acao):
		if no_controle and e is InputEventJoypadButton:
			return BOTOES.get((e as InputEventJoypadButton).button_index, "?")
		if no_controle and e is InputEventJoypadMotion:
			return "LT" if (e as InputEventJoypadMotion).axis == JOY_AXIS_TRIGGER_LEFT else "RT"
		if not no_controle and e is InputEventKey:
			return OS.get_keycode_string((e as InputEventKey).physical_keycode)
	return ""


func _desenhar_especial() -> void:
	var t := _especial_idade / DURA_ESPECIAL
	var alfa := 1.0 - smoothstep(0.7, 1.0, t)
	# Riscos de velocidade vindos das bordas.
	var meio := size / 2.0
	var sorte := RandomNumberGenerator.new()
	sorte.seed = int(_especial_idade * 24.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.0, 0.1, 0.35 * alfa))
	for i in 46:
		var rumo := Vector2.from_angle(sorte.randf() * TAU)
		var dentro := meio + rumo * size.x * sorte.randf_range(0.33, 0.48)
		var fora := meio + rumo * size.x * 0.75
		var lado := rumo.orthogonal() * sorte.randf_range(4, 16)
		draw_colored_polygon(PackedVector2Array([dentro, fora + lado, fora - lado]), Color(1, 1, 1, 0.55 * alfa))
	var entra := 1.0 - pow(1.0 - minf(1.0, t / 0.18), 3.0)
	var y := size.y * 0.2
	var alto := 50.0 * entra
	var torto := size.y * 0.06
	draw_colored_polygon(PackedVector2Array([Vector2(0, y - alto + torto), Vector2(size.x, y - alto - torto),
			Vector2(size.x, y + alto - torto), Vector2(0, y + alto + torto)]), Color(ESCURO, 0.92 * alfa))
	draw_colored_polygon(PackedVector2Array([Vector2(0, y + alto + torto), Vector2(size.x, y + alto - torto),
			Vector2(size.x, y + alto - torto + 14), Vector2(0, y + alto + torto + 14)]), Color(_especial_cor, alfa))
	var w := _fonte.get_string_size(_especial, HORIZONTAL_ALIGNMENT_LEFT, -1, 96).x
	var x := lerpf(-w, (size.x - w) / 2.0, entra) + t * 60.0
	draw_set_transform(Vector2(x, y + 32), -atan2(torto * 2.0, size.x))
	draw_string_outline(_fonte, Vector2.ZERO, _especial, HORIZONTAL_ALIGNMENT_LEFT, -1, 96, 20, Color(_especial_cor, alfa))
	draw_string(_fonte, Vector2.ZERO, _especial, HORIZONTAL_ALIGNMENT_LEFT, -1, 96, Color(1, 1, 1, alfa))
	draw_set_transform(Vector2.ZERO)


func _no_meio(texto: String, onde: Vector2, tamanho: int, cor: Color) -> void:
	var w := _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	_texto(texto, onde - Vector2(w / 2, 0), tamanho, cor)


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
