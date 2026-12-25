class_name LutaVisao
extends Node3D
## Liga a simulacao a tela: anda um passo por passo fisico, reage aos eventos e desenha a mistura
## entre o passo anterior e o atual.

const TELEPORTE := 3.0
## Quanto gira a cor do segundo quando os dois escolhem o mesmo lutador.
const GIRO_DO_IGUAL := 0.38
const LUTADORES := "res://dados/lutadores/%s.tres"
const COLISEU := "res://jogo/visao/arena.tscn"
## Passos entre o fim e o menu, para um golpe apertado no susto nao escolher nada.
const ESPERA_DO_FIM := 75

## Escolhida nas telas; vale para a proxima luta.
static var dificuldade := "medio"
static var escolhidos: Array[String] = ["elementos", "tinta"]
static var formato := Formatos.DUELO
## Vazio, o coliseu.
static var mapa := ""

var luta: Luta
var leitor := Leitor.new()
var trava := Trava.new()
## Um por lutador que nao e do jogador, na ordem deles.
var bots: Array[Bot] = []
var bot: Bot:
	get:
		return bots[0]
	set(b):
		bots[0] = b
var bonecos: Array[LutadorVisao] = []
var pausada := false
## Ferramentas trocam quem decide pelo jogador: func(luta: Luta) -> Comando.
var roteiro := Callable()
## Ligado, so `passo` avanca a luta.
var manual := false
## Luta sem fim entre bots, sem painel nem som, para o fundo da tela inicial.
var demonstracao := false
## Por baixo da cortina do carregamento: a luta espera, e quem manda e o ensaio.
var coberta := false
var _antes: Array[Vector3] = []
var _espera := 0
var _comemorando := 0.0
## Quem apanhou por ultimo, para a camera do golpe final.
var _ultimo_a_cair := 1
## A camera segue este; quando o jogador cai, passa para quem esta de pe.
var _seguido := 0

## ArenaVisao no coliseu, MapaVisao nos outros.
@onready var arena: Node3D = $Arena
@onready var camera: CameraLuta = $Camera
@onready var efeitos: EfeitosImpacto = $Efeitos
@onready var poderes: EfeitosPoder = $Poderes
@onready var som: SomLuta = $Som
@onready var painel: Painel = $Tela/Painel
@onready var musica: Musica = $Musica
@onready var menu: MenuLuta = $Tela/Menu
@onready var letreiros: Letreiros = $Tela/Letreiros
@onready var abertura: Abertura = $Abertura
@onready var golpe_final: GolpeFinal = $GolpeFinal


func _ready() -> void:
	Input.joy_connection_changed.connect(leitor.controle_mudou)
	leitor.controle_perdido.connect(func() -> void: pausar(true, "controle"))
	menu.escolheu.connect(_escolher)
	painel.leitor = leitor
	abertura.cena = self
	golpe_final.cena = self
	if demonstracao:
		var parceiro := Bot.new(load("res://dados/bot/medio.tres"), randi())
		roteiro = func(l: Luta) -> Comando: return parceiro.decidir(l, 0)
		painel.hide()
		set_process_input(false)
	comecar(int(Time.get_unix_time_from_system()))
	if not coberta:
		_abrir()


## A cortina saiu: esquece o ensaio e comeca de verdade.
func descobrir() -> void:
	coberta = false
	comecar(int(Time.get_unix_time_from_system()))
	_abrir()


func _abrir() -> void:
	musica.tocar()
	if roteiro.is_null() and not manual:
		abertura.comecar()


func comecar(semente: int) -> void:
	abertura.pular()
	golpe_final.parar()
	letreiros.limpar()
	_comemorando = 0.0
	var c := ConfigLuta.new()
	c.gerais = load("res://dados/geral.tres")
	var nomes := escolhidos
	if demonstracao:
		# O fundo da tela inicial mostra um par diferente a cada luta.
		nomes = Escolha.LUTADORES.duplicate()
		nomes.shuffle()
	c.times = Formatos.times(Formatos.DUELO if demonstracao else formato)
	nomes = nomes.slice(0, c.times.size())
	while nomes.size() < c.times.size():
		nomes.append(Escolha.LUTADORES.pick_random())
	for nome in nomes:
		c.lutadores.append(load(LUTADORES % nome))
	c.mapa = Mapas.carregar(Mapas.COLISEU if demonstracao else mapa)
	_por_lugar(c.mapa)
	luta = Luta.new(c, semente)
	bots.clear()
	for i in range(1, nomes.size()):
		bots.append(Bot.new(load("res://dados/bot/%s.tres" % dificuldade), semente + (i - 1) * 101))
	for b in bonecos:
		b.queue_free()
	bonecos.clear()
	var cores: Array[Color] = []
	_antes.clear()
	for i in nomes.size():
		var repetido := nomes.slice(0, i).count(nomes[i])
		var cor := cor_de(c.lutadores[i], repetido)
		cores.append(cor)
		var b := LutadorVisao.new()
		add_child(b)
		b.montar(nomes[i], cor, fposmod(GIRO_DO_IGUAL * repetido, 1.0))
		bonecos.append(b)
		_antes.append(luta.lutadores[i].posicao)
	arena.alvos.assign(_antes.slice(0, 2))
	painel.luta = luta
	painel.cores = cores
	poderes.limpar()
	poderes.bonecos = bonecos
	poderes.cores = cores
	_seguido = 0
	trava.soltar()
	_enquadrar_comeco()
	_espera = 0
	pausada = false
	menu.hide()
	_mouse(false)


## Troca o cenario se o da luta for outro.
func _por_lugar(m: DadosMapa) -> void:
	var atual: DadosMapa = (arena as MapaVisao).dados if arena is MapaVisao else null
	if atual == m:
		return
	remove_child(arena)
	arena.queue_free()
	arena = (load(m.cena if m else COLISEU) as PackedScene).instantiate()
	if m:
		(arena as MapaVisao).dados = m
	add_child(arena)
	move_child(arena, 0)
	camera.contas.tapa = _tapado if m else Callable()


func _tapado(ponto: Vector3) -> bool:
	return Mapa.bate(luta, ponto, 0.2)


## Iguais trocam de cor: o segundo usa a alternativa, os outros giram mais.
static func cor_de(d: DadosLutador, repetido: int) -> Color:
	var cor := d.cor if repetido == 0 else d.cor_alternativa
	if repetido > 1:
		cor = Color.from_hsv(fposmod(d.cor.h + GIRO_DO_IGUAL * repetido, 1.0), maxf(0.6, d.cor.s), maxf(0.7, d.cor.v))
	return cor


## Atras do jogador, virada para o inimigo mais perto. Dai em diante, quem gira e ele.
func _enquadrar_comeco() -> void:
	camera.contas.piso = luta.lutadores[0].posicao.y
	camera.encaixar(luta.lutadores[0].posicao, luta.inimigo_de(luta.lutadores[0]).posicao)


## O jogador decide a mira; ferramentas e demonstracoes deixam a camera presa no alvo da luta.
func mira_do_jogador() -> bool:
	return roteiro.is_null() and not manual


func pausar(sim: bool, motivo := "") -> void:
	if luta.partida.fase == Partida.Fase.FIM_DE_PARTIDA:
		return
	pausada = sim
	if sim:
		menu.mostrar_pausa(motivo)
	else:
		menu.hide()
	_mouse(sim)


## O que a tela faz depois do fim, um passo por vez.
func avancar_tela() -> void:
	if luta.partida.fase != Partida.Fase.FIM_DE_PARTIDA or _espera > ESPERA_DO_FIM:
		return
	_espera += 1
	if _espera < ESPERA_DO_FIM:
		return
	_espera += 1
	if demonstracao:
		comecar(luta.passo)
	elif roteiro.is_null():
		menu.mostrar_fim(luta.partida.vencedor == luta.lutadores[0].time)
		_mouse(true)


func _escolher(acao: StringName) -> void:
	match acao:
		&"continuar":
			pausar(false)
		&"combos":
			menu.abrir_lista(luta.lutadores[0], leitor)
		&"revanche":
			comecar(luta.passo + 1)
		&"dificuldade":
			dificuldade = Estilo.proxima_dificuldade(dificuldade)
			menu.mudar_dificuldade()
		&"camera":
			menu.mudar_camera()
		&"trocar":
			_mouse(true)
			Troca.para(get_tree(), "res://jogo/telas/escolha.tscn")
		&"inicio":
			_mouse(true)
			Troca.para(get_tree(), "res://jogo/telas/inicio.tscn")


func _mouse(livre: bool) -> void:
	if roteiro.is_null() and not manual:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if livre else Input.MOUSE_MODE_CAPTURED


func _input(e: InputEvent) -> void:
	if coberta:
		return
	if abertura.ativa and not pausada:
		if e.is_pressed() and not e.is_echo() and (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton):
			abertura.pular()
			get_viewport().set_input_as_handled()
		return
	if menu.visible and menu.lista.visible:
		leitor.notar_aparelho(e)
		menu.lista.queue_redraw()
		if e.is_action_pressed(&"pausar") or e.is_action_pressed(&"ui_cancel"):
			menu.fechar_lista()
			get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed(&"pausar"):
		pausar(not pausada)
		get_viewport().set_input_as_handled()
	elif menu.visible and e.is_action_pressed(&"revanche") and e is InputEventJoypadButton and not pausada:
		comecar(luta.passo + 1)
		get_viewport().set_input_as_handled()
	elif not menu.visible:
		leitor.receber(e)
		trava.receber(e)


func _physics_process(_delta: float) -> void:
	if manual or pausada or coberta or abertura.ativa:
		return
	var comandos: Array[Comando] = [roteiro.call(luta) if roteiro.is_valid() else _comando_do_jogador()]
	for i in range(1, luta.lutadores.size()):
		comandos.append(bots[i - 1].decidir(luta, i))
	passo_todos(comandos)
	avancar_tela()


func _comando_do_jogador() -> Comando:
	trava.passar(luta, 0, camera.contas.posicao, camera.contas.giro)
	var c := leitor.comando(camera.contas.giro)
	c.alvo = trava.alvo
	if trava.alvo == Comando.SOLTO:
		var eu := luta.lutadores[0]
		var onde: Array[Vector3] = []
		for x in luta.inimigos_de(eu):
			onde.append(x.posicao)
		c.olhar = (camera.contas.mirado(eu.posicao, onde) - eu.posicao - Vector3.UP).normalized()
	return c


## Atalho do duelo.
func passo(a: Comando, b: Comando) -> void:
	passo_todos([a, b])


func passo_todos(comandos: Array[Comando]) -> void:
	for i in _antes.size():
		_antes[i] = luta.lutadores[i].posicao
	var fase := luta.partida.fase
	luta.avancar_todos(comandos)
	if fase == Partida.Fase.FIM_DE_ROUND and luta.partida.fase != fase and mira_do_jogador():
		_seguido = 0
		for i in _antes.size():
			_antes[i] = luta.lutadores[i].posicao
		_enquadrar_comeco()
	for i in _antes.size():
		if _antes[i].distance_to(luta.lutadores[i].posicao) > TELEPORTE:
			_antes[i] = luta.lutadores[i].posicao
	for e in luta.eventos:
		_reagir(e)


## Provocacao e vitoria saem do estado da luta.
func _encenar(i: int, venceu: bool, delta: float) -> void:
	var l := luta.lutadores[i]
	if l.estado == Lutador.Estado.PROVOCANDO:
		bonecos[i].encenar(Cenas.PROVOCACAO, l.passos_no_estado / 60.0)
	elif venceu and l.estado == Lutador.Estado.LIVRE and not l.no_ar():
		_comemorando += delta
		bonecos[i].encenar(Cenas.VITORIA, _comemorando)
	else:
		if venceu:
			_comemorando = 0.0
		bonecos[i].encenar(&"", 0.0)


func _process(delta: float) -> void:
	if abertura.ativa and not pausada:
		abertura.passar(delta)
	golpe_final.passar(delta)
	musica.seguir(0.0 if demonstracao else Intensidade.da_luta(luta), delta / Engine.time_scale)
	var parte := 1.0 if manual or pausada or coberta else Engine.get_physics_interpolation_fraction()
	if luta.pausa > 0:
		parte = 1.0
	var onde: Array[Vector3] = []
	for i in bonecos.size():
		onde.append(_antes[i].lerp(luta.lutadores[i].posicao, parte))
		var venceu := luta.partida.fase >= Partida.Fase.FIM_DE_ROUND and luta.lutadores[i].time == luta.partida.levou_o_round and luta.lutadores[i].vida > 0.0
		if abertura.ativa:
			onde[i] = abertura.lugar(i)
		else:
			_encenar(i, venceu, delta)
		bonecos[i].mostrar(luta.lutadores[i], onde[i], venceu, 0.0 if pausada else delta)
	poderes.acompanhar(luta, parte, 0.0 if pausada else delta)
	_escolher_seguido()
	if arena is MapaVisao:
		(arena as MapaVisao).acompanhar(luta.passo - 1.0 + parte)
		if luta.lutadores[_seguido].chao != Mapa.VAZIO:
			camera.contas.piso = luta.lutadores[_seguido].chao
	else:
		camera.contas.piso = 0.0
	var visto := luta.inimigo_de(luta.lutadores[_seguido]).indice
	arena.alvos.assign([onde[_seguido], onde[visto]])
	var solta := mira_do_jogador() and (_seguido != 0 or trava.alvo == Comando.SOLTO)
	if not pausada:
		if solta:
			camera.contas.girar(leitor.olhada(delta))
			camera.seguir_solta(poderes.foco(_seguido, onde[_seguido]), delta)
		else:
			leitor.olhada(delta)
			camera.seguir(poderes.foco(_seguido, onde[_seguido]), poderes.foco(visto, onde[visto]), delta)
	painel.calado = menu.visible
	painel.mostra_ponto = solta and _seguido == 0 and not abertura.ativa
	painel.marcar_inimigos(camera, onde, -1 if solta or not mira_do_jogador() else visto, _seguido)


func _escolher_seguido() -> void:
	if luta.lutadores[_seguido].de_pe() or luta.partida.fase != Partida.Fase.LUTANDO:
		return
	for l in luta.lutadores:
		if l.de_pe() and (l.time == luta.lutadores[0].time or not luta.lutadores[_seguido].de_pe()):
			_seguido = l.indice
			if l.time == luta.lutadores[0].time:
				return


func _reagir(e: Evento) -> void:
	var do_time := e.tipo in [Evento.Tipo.ROUND_ACABOU, Evento.Tipo.PARTIDA_ACABOU]
	var rumo := luta.lutadores[e.quem].direcao if e.quem >= 0 and not do_time else Vector3.UP
	if e.tipo in [Evento.Tipo.DEFENDIDO, Evento.Tipo.DEFESA_PERFEITA]:
		rumo = -rumo
	elif e.tipo == Evento.Tipo.BATEU_NO_MURO:
		rumo = Vector3(luta.lutadores[e.quem].velocidade.x, 0, luta.lutadores[e.quem].velocidade.z).normalized()
	if e.quem >= 0 and not do_time:
		var chao := luta.lutadores[e.quem if e.em < 0 else e.em].chao
		efeitos.chao = chao if chao != Mapa.VAZIO else -100.0
	efeitos.reagir(e, rumo)
	poderes.reagir(e, luta)
	if not demonstracao:
		som.reagir(e, camera)
	match e.tipo:
		Evento.Tipo.PODER_SAIU:
			if e.nome == &"dado" and not luta.lutadores[e.quem].golpe_atual is DadosDado:
				bonecos[e.quem].jogar_de_esquerda()
		Evento.Tipo.DEFESA_PERFEITA:
			bonecos[e.quem].aparar()
			var cor: Color = Color(0.1, 0.8, 0.75) if not luta.hostis(luta.lutadores[e.quem], luta.lutadores[0]) else Color(0.95, 0.2, 0.42)
			_gritar("PARRY!", cor, e.posicao + Vector3.UP * 1.3)
		Evento.Tipo.TROCA_QUENTE:
			_gritar("TROCA!", Color(1.0, 0.55, 0.05), e.posicao + Vector3.UP * 2.0)
		Evento.Tipo.PROVOCOU:
			_gritar("+ESPECIAL", painel.cores[e.quem], e.posicao + Vector3.UP * 2.2, 60)
		Evento.Tipo.ACERTO, Evento.Tipo.BATEU_NO_MURO:
			if not camera.is_position_behind(e.posicao) and not demonstracao:
				letreiros.barulho(e, Estilo.AMARELO, camera.unproject_position(e.posicao))
		Evento.Tipo.CAIU:
			_gritar("CAIU!", painel.cores[e.quem], luta.lutadores[e.quem].posicao + Vector3.UP * 2.0, 70)
		Evento.Tipo.ROUND_COMECOU:
			_seguido = 0
		Evento.Tipo.PARTIDA_ACABOU:
			if roteiro.is_null():
				var caido := _quem_caiu(e.quem)
				golpe_final.comecar(quem_venceu(e.quem), caido)
				letreiros.acabar("K.O.!" if luta.lutadores[caido].vida <= 0.0 else "TEMPO!")
		Evento.Tipo.ESPECIAL_SAIU:
			var p := luta.lutadores[e.quem].golpe_atual as DadosPoder
			if p:
				camera.destacar(p.preparo / 60.0)
				painel.anunciar_especial(p.titulo, painel.cores[e.quem])
	match e.tipo:
		Evento.Tipo.ACERTO:
			if e.em >= 0:
				_ultimo_a_cair = e.em
				bonecos[e.em].brilhar(1.0)
		Evento.Tipo.RITMO_ABRIU when e.quem == 0 and not demonstracao:
			bonecos[0].brilhar(0.85, LutadorVisao.RITMO)
		Evento.Tipo.BATEU_NO_MURO, Evento.Tipo.DEFESA_PERFEITA:
			bonecos[e.quem].brilhar(1.0)
		Evento.Tipo.DEFENDIDO when e.forca > 0.0:
			bonecos[e.quem].brilhar(0.7, LutadorVisao.DOEU)
			painel.passou_da_defesa(e.quem, e.forca)


## Quem aparece comemorando pelo time: o jogador, se for dele e estiver de pe.
func quem_venceu(time: int) -> int:
	for l in luta.lutadores:
		if l.time == time and l.vida > 0.0:
			return l.indice
	return 0


## Do outro time, quem levou o ultimo golpe; se ele ainda esta de pe, alguem que caiu de outro jeito.
func _quem_caiu(vencedor: int) -> int:
	var melhor := _ultimo_a_cair
	if luta.lutadores[melhor].time == vencedor or luta.lutadores[melhor].vida > 0.0:
		for l in luta.lutadores:
			if l.time != vencedor and (l.vida <= 0.0 or luta.lutadores[melhor].time == vencedor):
				melhor = l.indice
	return melhor


## Letreiro preso a um ponto da arena, se esse ponto estiver na frente da camera.
func _gritar(texto: String, cor: Color, onde: Vector3, tamanho := 110) -> void:
	if not camera.is_position_behind(onde):
		letreiros.gritar(texto, cor, camera.unproject_position(onde), tamanho)
