class_name Painel
extends Control
## Vida, cargas de dash, tempo, rounds e avisos.

const ESCURO := Color(0.09, 0.06, 0.12)
const NOMES := ["VOCÊ", "BOT"]
const ALIADO := Color(0.25, 0.85, 1.0)
const INIMIGO := Color(1.0, 0.32, 0.25)
const ACOES := [&"poder_1", &"poder_2", &"poder_3"]
const BOTOES := { JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y", JOY_BUTTON_LEFT_SHOULDER: "LB",
		JOY_BUTTON_RIGHT_SHOULDER: "RB", JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3", JOY_BUTTON_DPAD_UP: "CIMA",
		JOY_BUTTON_DPAD_DOWN: "BAIXO", JOY_BUTTON_DPAD_LEFT: "ESQ", JOY_BUTTON_DPAD_RIGHT: "DIR", JOY_BUTTON_BACK: "SELECT" }
const DURA_ESPECIAL := 0.85
const LETRA_DAS_DICAS := 26
## Vida que passou pela defesa: fica na barra um instante e depois escorre.
const PASSOU := Color(1.0, 0.5, 0.08)
## Vida que ele gastou e ainda pode buscar de volta.
const DEVE := Color(0.56, 0.05, 0.14)
const ESPERA_PASSOU := 0.4
const RAIVA := Color(1.0, 0.3, 0.05)
const RAIVA_CLARA := Color(1.0, 0.72, 0.3)
## Antes da marca, a barra ainda nao serve para nada: cor apagada.
const RAIVA_FRIA := Color(0.55, 0.13, 0.12)

var luta: Luta
var cores: Array[Color] = [Color.WHITE, Color.WHITE]
var leitor: Leitor
## Com um menu aberto, os letreiros da luta somem.
var calado := false
## Vida que ainda escorre atras da barra, para o dano ficar visivel.
var _rastro: Array[float] = [1.0, 1.0, 1.0, 1.0]
var _passou: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _passou_espera: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _fonte: Font = Estilo.fonte()
var _inimigo := Vector2.ZERO
var _longe := false
## Onde cada um aparece na tela, e se aparece. So com mais de dois.
var _na_tela: Array[Vector2] = []
var _aparece: Array[bool] = []
var _travado := -1
## A mira e do jogador: mostra o ponto no meio enquanto estiver solta.
var mostra_ponto := false
var _mira := Vector2.ZERO
var _seguido := 0
var _especial := ""
var _especial_cor := Color.WHITE
var _especial_idade := 9.0
## Pedacos do painel, o que cada um mostrava, e em qual deles se desenha agora.
var _pedacos := {}
var _visto := {}
var _tela: CanvasItem = self
var _montado: Luta
var _tamanho := Vector2.ZERO
## Brilho de quando um poder fica pronto, por poder.
var _pronto: Array[float] = [0.0, 0.0, 0.0]


func _process(delta: float) -> void:
	if luta == null:
		return
	for i in luta.lutadores.size():
		var v := luta.lutadores[i].vida / luta.lutadores[i].vida_cheia(luta.gerais)
		_rastro[i] = v if v > _rastro[i] else move_toward(_rastro[i], v, delta * 0.35)
		_passou_espera[i] = maxf(0.0, _passou_espera[i] - delta)
		if _passou_espera[i] == 0.0:
			_passou[i] = move_toward(_passou[i], 0.0, delta * 0.35)
		_passou[i] = minf(_passou[i], 1.0 - v)
	_especial_idade += delta
	for i in 3:
		var falta := i < luta.lutadores[0].dados.poderes.size() and not tem_poder(luta.lutadores[0], i)
		_pronto[i] = 1.0 if falta else maxf(0.0, _pronto[i] - delta * 3.0)
	_conferir()


## Uma habilidade tirou `dano` de quem estava na defesa.
func passou_da_defesa(i: int, dano: float) -> void:
	_passou[i] += dano / luta.lutadores[i].vida_cheia(luta.gerais)
	_passou_espera[i] = ESPERA_PASSOU


## Quanto da barra ainda mostra o que passou pela defesa.
func na_defesa(i: int) -> float:
	return _passou[i]


## Faixa com o nome do especial, atravessando a tela.
func anunciar_especial(texto: String, cor: Color) -> void:
	_especial = texto
	_especial_cor = cor
	_especial_idade = 0.0


## Atualiza a mira, as setas de quem esta fora da tela e os nomes em cima de cada um.
func marcar_inimigos(camera: Camera3D, onde: Array[Vector3], travado: int, seguido: int) -> void:
	_travado = travado
	_seguido = seguido
	var alvo := luta.inimigo_de(luta.lutadores[seguido]).indice if luta else 1
	marcar_inimigo(camera, onde[alvo], onde[seguido].distance_to(onde[alvo]))
	var tela := camera.get_viewport().get_visible_rect()
	_na_tela.resize(onde.size())
	_aparece.resize(onde.size())
	for i in onde.size():
		var ponto := onde[i] + Vector3.UP * 2.25
		var local := camera.global_transform.affine_inverse() * ponto
		if local.z < -0.3:
			_na_tela[i] = camera.unproject_position(ponto)
			_aparece[i] = tela.grow(-30.0).has_point(_na_tela[i])
		else:
			_aparece[i] = false
		if not _aparece[i]:
			_na_tela[i] = Vector2(local.x, -local.y * 0.35 if local.z < 0.0 else absf(local.z) * 0.6)
	if travado >= 0:
		_mira = camera.unproject_position(onde[travado] + Vector3.UP * 1.15) if (camera.global_transform.affine_inverse() * onde[travado]).z < -0.3 else Vector2(-100, -100)


## Seta sobre o inimigo quando ele esta longe e pequeno na tela.
func marcar_inimigo(camera: Camera3D, onde: Vector3, distancia: float) -> void:
	var cabeca := onde + Vector3.UP * 2.3
	_longe = false
	if distancia > 7.0 and not camera.is_position_behind(cabeca):
		_inimigo = camera.unproject_position(cabeca)
		_longe = camera.get_viewport().get_visible_rect().has_point(_inimigo)


## Um pedaco por coisa que muda sozinha: o que ficou igual nao e desenhado de novo.
func _montar_pedacos() -> void:
	for p: Control in _pedacos.values():
		p.queue_free()
	_pedacos.clear()
	_visto.clear()
	var duelo := luta.lutadores.size() == 2
	_novo_pedaco("faixa", _desenhar_especial)
	for i in 2 if duelo else 1:
		_novo_pedaco("vida %d" % i, _vida.bind(i))
		_novo_pedaco("especial %d" % i, _barra_especial.bind(i))
		if luta.lutadores[i].dados.passiva == &"maldicao":
			_novo_pedaco("raiva %d" % i, _barra_raiva.bind(i))
	if not duelo:
		for i in range(1, luta.lutadores.size()):
			_novo_pedaco("outro %d" % i, _outro.bind(i))
	_novo_pedaco("relogio", _relogio)
	for i in luta.lutadores[0].dados.poderes.size():
		_novo_pedaco("poder %d" % i, _poder.bind(i))
		_novo_pedaco("tecla %d" % i, _tecla_do_poder.bind(i))
	_novo_pedaco("solto", _solto)
	_novo_pedaco("avisos", _avisos)


func _novo_pedaco(nome: String, desenha: Callable) -> void:
	var p := Control.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.draw.connect(func() -> void:
		_tela = p
		desenha.call())
	add_child(p)
	_pedacos[nome] = p


func pedacos() -> Dictionary:
	return _pedacos


## Compara o que cada pedaco mostra com o que mostrou da ultima vez.
func _conferir() -> void:
	if luta != _montado:
		_montado = luta
		_montar_pedacos()
	if size != _tamanho:
		_tamanho = size
		_visto.clear()
	var no_controle := leitor != null and leitor.usando_controle
	var pulsa := Time.get_ticks_msec()
	_ver("faixa", _especial_idade if _especial_idade < DURA_ESPECIAL and not calado else -1.0)
	for i in luta.lutadores.size():
		var l := luta.lutadores[i]
		if _pedacos.has("outro %d" % i):
			_ver("outro %d" % i, [l.vida, l.fiado, _rastro[i], _passou[i], l.especial, luta.partida.vitorias[l.time]])
			continue
		_ver("vida %d" % i, [l.vida, l.fiado, _rastro[i], _passou[i], l.cargas_dash, luta.partida.vitorias[i]])
		_ver("especial %d" % i, [l.especial, pulsa if l.especial >= Especial.CHEIO else 0, no_controle])
	for i in luta.lutadores.size():
		if _pedacos.has("raiva %d" % i):
			var dela := luta.lutadores[i]
			_ver("raiva %d" % i, [dela.furia, dela.fera(), pulsa if dela.fera() or dela.furia >= KitMaldita.MINIMO else 0])
	_ver("relogio", _segundos())
	var eu := luta.lutadores[0]
	for i in eu.dados.poderes.size():
		_ver("poder %d" % i, [eu.guardados[i], eu.recargas[i], _pronto[i], _nome_do_poder(i)])
		_ver("tecla %d" % i, [no_controle, _raio_do_poder(i)])
	_ver("solto", Engine.get_process_frames() if luta.partida.fase == Partida.Fase.LUTANDO and not calado else -1)
	_ver("avisos", [calado, luta.partida.fase, luta.partida.fase == Partida.Fase.LUTANDO and luta.partida.passos_na_fase < 40, no_controle])


func _ver(nome: String, mostra: Variant) -> void:
	if _visto.get(nome) != mostra or not _visto.has(nome):
		_visto[nome] = mostra
		(_pedacos[nome] as Control).queue_redraw()


## O que se mexe a cada quadro: mira, setas e a vida em cima de cada um.
func _solto() -> void:
	if luta.partida.fase != Partida.Fase.LUTANDO or calado:
		return
	if luta.lutadores.size() > 2:
		_em_cima_dos_outros()
	elif _longe:
		_seta()
	_desenhar_mira()


func _vida(i: int) -> void:
	var l := luta.lutadores[i]
	var largura := size.x * 0.38
	var x := 60.0 if i == 0 else size.x - 60.0 - largura
	var y := 56.0
	_faixa(x - 6, y - 6, largura + 12, 46, ESCURO)
	_barra(i, x, y, largura, _rastro[i], Color(0.95, 0.95, 0.9))
	var vida := l.vida / l.vida_cheia(luta.gerais)
	if l.fiado > 0.0:
		_barra(i, x, y, largura, vida + l.fiado / l.vida_cheia(luta.gerais), DEVE)
	if _passou[i] > 0.0:
		_barra(i, x, y, largura, vida + _passou[i], PASSOU)
	_barra(i, x, y, largura, vida, cores[i] if vida > 0.3 else Color(0.95, 0.18, 0.2))
	var texto_x := x if i == 0 else x + largura - 110.0
	_texto(NOMES[i], Vector2(texto_x + 8, y - 14), 30, Color.WHITE)
	for r in luta.gerais.rounds_para_vencer:
		var cx := x + largura - 24 - r * 40 if i == 0 else x + 24 + r * 40
		_tela.draw_circle(Vector2(cx, y - 24), 14, ESCURO)
		_tela.draw_circle(Vector2(cx, y - 24), 10, Color(1, 0.8, 0.15) if luta.partida.vitorias[i] > r else Color(0.35, 0.3, 0.38))
	if i == 0:
		var baixo := y + (84.0 if l.dados.especial else 50.0)
		for d in luta.gerais.dash_cargas:
			_faixa(x + d * 74, baixo, 66, 14, Color(0.3, 1.0, 0.9) if l.cargas_dash > d else ESCURO)
		_texto("dash", Vector2(x + 158, baixo + 15), 20, Color(1, 1, 1, 0.75))


## Aliados embaixo da barra do jogador; inimigos empilhados do outro lado.
func _outro(i: int) -> void:
	var l := luta.lutadores[i]
	var amigo := not luta.hostis(l, luta.lutadores[0])
	var largura := size.x * (0.2 if amigo else 0.27)
	var x := 60.0 if amigo else size.x - 60.0 - largura
	var na_frente := luta.lutadores.slice(1, i).filter(func(o: Lutador) -> bool: return luta.hostis(o, luta.lutadores[0]) == not amigo).size()
	var y := (204.0 if amigo else 62.0) + na_frente * 62.0
	_faixa(x - 4, y - 4, largura + 8, 30, ESCURO)
	var vida := l.vida / l.vida_cheia(luta.gerais)
	for par: Array in [[_rastro[i], Color(0.95, 0.95, 0.9)], [vida + l.fiado / l.vida_cheia(luta.gerais), DEVE], [vida + _passou[i], PASSOU], [vida, cores[i] if vida > 0.3 else Color(0.95, 0.18, 0.2)]]:
		var w := largura * clampf(par[0], 0.0, 1.0)
		if w > 1.0:
			_faixa(x if amigo else x + largura - w, y, w, 22, par[1])
	var cheio := l.especial / Especial.CHEIO
	if cheio > 0.01:
		_faixa(x, y + 25, largura * cheio, 6, Color(1.0, 0.82, 0.2) if cheio >= 1.0 else Color(0.95, 0.5, 0.15))
	var nome := l.dados.nome.to_upper()
	var texto_x := x if amigo else x + largura - _fonte.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	_texto(nome, Vector2(texto_x + 6, y - 6), 24, Color.WHITE if l.vida > 0.0 else Color(1, 1, 1, 0.4))
	if not amigo and _primeiro_do_time(i):
		for r in luta.gerais.rounds_para_vencer:
			var c := Vector2(x + 14 + r * 30, y - 14)
			_tela.draw_circle(c, 11, ESCURO)
			_tela.draw_circle(c, 7.5, Color(1, 0.8, 0.15) if luta.partida.vitorias[l.time] > r else Color(0.35, 0.3, 0.38))


func _primeiro_do_time(i: int) -> bool:
	for l in luta.lutadores:
		if l.time == luta.lutadores[i].time:
			return l.indice == i
	return false


## Triangulo e um fio de vida em cima de cada um; na beira da tela, uma seta para quem nao aparece.
func _em_cima_dos_outros() -> void:
	for i in _na_tela.size():
		var l := luta.lutadores[i]
		if i == _seguido or l.vida <= 0.0:
			continue
		var cor := ALIADO if not luta.hostis(l, luta.lutadores[0]) else INIMIGO
		if _aparece[i]:
			var p := _na_tela[i]
			_tela.draw_rect(Rect2(p + Vector2(-34, -22), Vector2(68, 9)), ESCURO)
			_tela.draw_rect(Rect2(p + Vector2(-32, -20), Vector2(64 * l.vida / l.vida_cheia(luta.gerais), 5)), cor)
			_ponta(p + Vector2(0, -4), Vector2.DOWN, 9.0, cor)
		else:
			var rumo := _na_tela[i].normalized() if _na_tela[i].length() > 0.01 else Vector2.DOWN
			var meio := size / 2.0
			var escala := minf((meio.x - 70.0) / maxf(0.01, absf(rumo.x)), (meio.y - 150.0) / maxf(0.01, absf(rumo.y)))
			var pulsa := 1.0 + (0.35 * sin(Time.get_ticks_msec() * 0.02) if l.golpe_atual else 0.0)
			_ponta(meio + rumo * escala, rumo, 22.0 * pulsa, cor)


func _ponta(onde: Vector2, rumo: Vector2, tamanho: float, cor: Color) -> void:
	for camada: Array in [[tamanho * 1.45, ESCURO], [tamanho, cor]]:
		var t: float = camada[0]
		var lado := rumo.orthogonal() * t
		_tela.draw_colored_polygon(PackedVector2Array([onde - rumo * t * 0.8 + lado, onde + rumo * t, onde - rumo * t * 0.8 - lado]), camada[1])


## Travada, um losango no peito do alvo. Solta, um ponto no meio da tela.
func _desenhar_mira() -> void:
	if not leitor or _seguido != 0:
		return
	if _travado >= 0:
		var t := 17.0 + 2.0 * sin(Time.get_ticks_msec() * 0.008)
		for camada: Array in [[t + 5.0, ESCURO], [t, Color.WHITE]]:
			var r: float = camada[0]
			for q in 4:
				var a := Vector2.from_angle(q * PI / 2.0)
				var b := Vector2.from_angle((q + 1) * PI / 2.0)
				_tela.draw_line(_mira + a.lerp(b, 0.12) * r, _mira + a.lerp(b, 0.42) * r, camada[1], 9.0 if camada[1] == ESCURO else 4.0)
				_tela.draw_line(_mira + a.lerp(b, 0.58) * r, _mira + a.lerp(b, 0.88) * r, camada[1], 9.0 if camada[1] == ESCURO else 4.0)
	elif mostra_ponto:
		_tela.draw_circle(size / 2.0, 6.0, ESCURO)
		_tela.draw_circle(size / 2.0, 3.5, Color.WHITE)
		if luta.partida.passos_na_fase < 420 and luta.partida.vitorias == PackedInt32Array(range(luta.partida.vitorias.size()).map(func(_x: int) -> int: return 0)):
			_no_meio("%s trava a mira" % ("R3" if leitor.usando_controle else "TAB"), Vector2(size.x / 2.0, size.y - 170), 28, Color(1, 1, 1, 0.9))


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


## A raiva dela: enche batendo e apanhando, com a marca de onde ja da para virar; na fera, escorre.
func _barra_raiva(i: int) -> void:
	var l := luta.lutadores[i]
	var largura := size.x * 0.17
	var x := 62.0 + size.x * 0.24 - largura if i == 0 else size.x - 60.0 - largura
	var y := 140.0
	var parte := l.furia / KitMaldita.CHEIA
	var pode := l.fera() or l.furia >= KitMaldita.MINIMO
	var pulsa := 0.5 + 0.5 * sin(Time.get_ticks_msec() * (0.018 if l.fera() else 0.009))
	_faixa(x - 4, y - 4, largura + 8, 22, RAIVA.lerp(RAIVA_CLARA, pulsa) if pode else ESCURO)
	_faixa(x, y, largura, 14, Color(0.2, 0.06, 0.09))
	var w := largura * parte
	if w > 1.0:
		_faixa(x if i == 0 else x + largura - w, y, w, 14, RAIVA.lerp(RAIVA_CLARA, 0.35 + 0.4 * pulsa) if pode else RAIVA_FRIA)
	if not l.fera():
		var marca := largura * KitMaldita.MINIMO / KitMaldita.CHEIA
		_tela.draw_rect(Rect2(x + marca if i == 0 else x + largura - marca, y - 6, 4, 26), Color.WHITE)
	var texto := "FERA" if l.fera() else "RAIVA"
	var onde := x + largura + 20 if i == 0 else x - 20 - _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	_texto(texto, Vector2(onde, y + 16), 22, RAIVA_CLARA if pode else Color(1, 1, 1, 0.75))


## Tres medalhas embaixo a esquerda, que enchem enquanto recarregam.
func _poder(i: int) -> void:
	var l := luta.lutadores[0]
	var p := l.dados.poderes[i]
	var c := _lugar_do_poder(i)
	var pronto := tem_poder(l, i)
	var raio := _raio_do_poder(i)
	var nome := _nome_do_poder(i)
	_tela.draw_circle(c, raio + 7, Color.WHITE if pronto else ESCURO)
	_tela.draw_circle(c, raio, ESCURO)
	_tela.draw_circle(c, raio - 4, Icones.cor(nome) if pronto else Icones.cor(nome).darkened(0.65))
	if not pronto:
		_pizza(c, raio - 4, 1.0 - float(l.recargas[i]) / maxf(1.0, p.recarga), Icones.cor(nome).darkened(0.25))
	Icones.desenhar(_tela, nome, c, raio * 0.62, Color.WHITE if pronto else Color(1, 1, 1, 0.45))
	if p.cargas > 1:
		_guardados(c, raio, l.guardados[i], p.cargas, 1.0 - float(l.recargas[i]) / maxf(1.0, p.recarga))
	if not pronto:
		_no_meio(str(ceili(l.recargas[i] / 60.0)), c + Vector2(0, 15), 44, Color.WHITE)


func _tecla_do_poder(i: int) -> void:
	_no_meio(tecla(ACOES[i]), _lugar_do_poder(i) + Vector2(0, _raio_do_poder(i) + 34), 26, Color(1, 1, 1, 0.9))


func _lugar_do_poder(i: int) -> Vector2:
	return Vector2(110 + i * 122, size.y - 104)


func _raio_do_poder(i: int) -> float:
	return 46.0 + 14.0 * _pronto[i] * float(tem_poder(luta.lutadores[0], i))


## Com o lugar marcado, o botao do atalho e o da volta.
func _nome_do_poder(i: int) -> StringName:
	var nome := luta.lutadores[0].dados.poderes[i].nome
	if i == 0 and KitMotoqueira.correndo(luta.lutadores[0]):
		return &"cavalo_de_pau"
	if nome == &"pedestal" and KitVocalista.mastro_de(luta, 0):
		return &"volta_pedestal"
	return &"retorno" if nome == &"atalho" and KitEntregadora.marca_de(luta, 0) else nome


static func tem_poder(l: Lutador, i: int) -> bool:
	return l.guardados[i] > 0 if l.dados.poderes[i].cargas > 1 else l.recargas[i] == 0


## Uma conta por uso guardado, em arco por cima da medalha. A proxima vai enchendo.
func _guardados(c: Vector2, raio: float, tem: int, cabem: int, parte: float) -> void:
	for j in cabem:
		var onde := c + Vector2.from_angle(-PI / 2 + (j - (cabem - 1) / 2.0) * 0.5) * (raio + 24)
		_tela.draw_circle(onde, 13, ESCURO)
		if j < tem:
			_tela.draw_circle(onde, 9, Color.WHITE)
		elif j == tem:
			_pizza(onde, 9, parte, Color(0.75, 0.55, 1.0))


func _pizza(c: Vector2, raio: float, parte: float, cor: Color) -> void:
	if parte <= 0.01:
		return
	var pontos := PackedVector2Array([c])
	var n := maxi(2, int(32 * parte))
	for i in n + 1:
		pontos.append(c + Vector2.from_angle(-PI / 2 + TAU * parte * i / n) * raio)
	_tela.draw_colored_polygon(pontos, cor)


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
	if _especial_idade >= DURA_ESPECIAL or calado:
		return
	var t := _especial_idade / DURA_ESPECIAL
	var alfa := 1.0 - smoothstep(0.7, 1.0, t)
	# Riscos de velocidade vindos das bordas.
	var meio := size / 2.0
	var sorte := RandomNumberGenerator.new()
	sorte.seed = int(_especial_idade * 24.0)
	_tela.draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.0, 0.1, 0.35 * alfa))
	for i in 46:
		var rumo := Vector2.from_angle(sorte.randf() * TAU)
		var dentro := meio + rumo * size.x * sorte.randf_range(0.33, 0.48)
		var fora := meio + rumo * size.x * 0.75
		var lado := rumo.orthogonal() * sorte.randf_range(4, 16)
		_tela.draw_colored_polygon(PackedVector2Array([dentro, fora + lado, fora - lado]), Color(1, 1, 1, 0.55 * alfa))
	var entra := 1.0 - pow(1.0 - minf(1.0, t / 0.18), 3.0)
	var y := size.y * 0.2
	var alto := 50.0 * entra
	var torto := size.y * 0.06
	_tela.draw_colored_polygon(PackedVector2Array([Vector2(0, y - alto + torto), Vector2(size.x, y - alto - torto),
			Vector2(size.x, y + alto - torto), Vector2(0, y + alto + torto)]), Color(ESCURO, 0.92 * alfa))
	_tela.draw_colored_polygon(PackedVector2Array([Vector2(0, y + alto + torto), Vector2(size.x, y + alto - torto),
			Vector2(size.x, y + alto - torto + 14), Vector2(0, y + alto + torto + 14)]), Color(_especial_cor, alfa))
	var w := _fonte.get_string_size(_especial, HORIZONTAL_ALIGNMENT_LEFT, -1, 96).x
	var x := lerpf(-w, (size.x - w) / 2.0, entra) + t * 60.0
	_tela.draw_set_transform(Vector2(x, y + 32), -atan2(torto * 2.0, size.x))
	_tela.draw_string_outline(_fonte, Vector2.ZERO, _especial, HORIZONTAL_ALIGNMENT_LEFT, -1, 96, 20, Color(_especial_cor, alfa))
	_tela.draw_string(_fonte, Vector2.ZERO, _especial, HORIZONTAL_ALIGNMENT_LEFT, -1, 96, Color(1, 1, 1, alfa))
	_tela.draw_set_transform(Vector2.ZERO)


func _no_meio(texto: String, onde: Vector2, tamanho: int, cor: Color) -> void:
	var w := _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	_texto(texto, onde - Vector2(w / 2, 0), tamanho, cor)


func _barra(i: int, x: float, y: float, largura: float, parte: float, cor: Color) -> void:
	var w := largura * clampf(parte, 0, 1)
	if w > 1.0:
		_faixa(x + largura - w if i == 0 else x, y, w, 34, cor)


func _faixa(x: float, y: float, w: float, h: float, cor: Color) -> void:
	var s := h * 0.35
	_tela.draw_colored_polygon(PackedVector2Array([Vector2(x + s, y), Vector2(x + w + s, y), Vector2(x + w, y + h), Vector2(x, y + h)]), cor)


func _seta() -> void:
	for camada: Array in [[17.0, ESCURO], [11.0, cores[1].lightened(0.3)]]:
		var t: float = camada[0]
		_tela.draw_colored_polygon(PackedVector2Array([_inimigo + Vector2(-t, -t), _inimigo + Vector2(t, -t), _inimigo + Vector2(0, t * 0.8)]), camada[1])


func _segundos() -> int:
	return ceili(luta.partida.relogio / 60.0)


func _relogio() -> void:
	var segundos := _segundos()
	_centro(str(segundos), 92, 72, Color.WHITE if segundos > 10 else Color(1, 0.3, 0.25))


func _avisos() -> void:
	if calado:
		return
	var p := luta.partida
	var meio := size.y * 0.42
	match p.fase:
		Partida.Fase.ABERTURA:
			_centro(_nome_do_round(p), meio, 130, Color(1, 0.8, 0.15))
			for i in 2:
				_centro(_dicas()[i], size.y - 82 + i * 38, LETRA_DAS_DICAS, Color.WHITE)
		Partida.Fase.LUTANDO:
			if p.passos_na_fase < 40:
				_centro("PORRADA!", meio, 170, Color(1, 0.35, 0.2))
		Partida.Fase.FIM_DE_ROUND:
			_centro(_fim_do_round(), meio, 160, Color(1, 0.35, 0.2))


func _nome_do_round(p: Partida) -> String:
	var ultimo := luta.gerais.rounds_para_vencer - 1
	var soma := 1
	var todos_no_ultimo := true
	for v in p.vitorias:
		soma += v
		todos_no_ultimo = todos_no_ultimo and v == ultimo
	return "ROUND FINAL" if todos_no_ultimo else "ROUND %d" % soma


## Duas linhas: cabem entre os botoes dos poderes e a outra ponta da tela.
func _dicas() -> PackedStringArray:
	if leitor and leitor.usando_controle:
		return ["A pula   B dash   X leve   Y pesado   LT defende   Baixo parry", "L3 especial   Cima provoca   R3 trava a mira   Start pausa e combos"]
	return ["WASD anda   Espaço pula   Shift dash   Mouse bate   Ctrl defende   G parry", "F especial   T provoca   Tab trava a mira   C troca   Esc pausa e combos"]


func _fim_do_round() -> String:
	if luta.partida.levou_o_round < 0:
		return "EMPATE!"
	return "NOCAUTE!" if luta.partida.relogio > 0 else "TEMPO!"


func _centro(texto: String, y: float, tamanho: int, cor: Color) -> void:
	var w := _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	_texto(texto, Vector2((size.x - w) / 2, y), tamanho, cor)


func _texto(texto: String, onde: Vector2, tamanho: int, cor: Color) -> void:
	_tela.draw_string_outline(_fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, maxi(6, tamanho / 6), ESCURO)
	_tela.draw_string(_fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
