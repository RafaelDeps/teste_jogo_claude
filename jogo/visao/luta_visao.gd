class_name LutaVisao
extends Node3D
## Liga a simulacao a tela: anda um passo por passo fisico, reage aos eventos e desenha a mistura
## entre o passo anterior e o atual.

const TELEPORTE := 3.0
## Quanto gira a cor do segundo quando os dois escolhem o mesmo lutador.
const GIRO_DO_IGUAL := 0.38
const LUTADORES := "res://dados/lutadores/%s.tres"
## Passos entre o fim e o menu, para um golpe apertado no susto nao escolher nada.
const ESPERA_DO_FIM := 75

## Escolhida nas telas; vale para a proxima luta.
static var dificuldade := "medio"
static var escolhidos: Array[String] = ["elementos", "tinta"]

var luta: Luta
var leitor := Leitor.new()
var bot: Bot
var bonecos: Array[LutadorVisao] = []
var pausada := false
## Ferramentas trocam quem decide pelo jogador: func(luta: Luta) -> Comando.
var roteiro := Callable()
## Ligado, so `passo` avanca a luta.
var manual := false
## Luta sem fim entre bots, sem painel nem som, para o fundo da tela inicial.
var demonstracao := false
var _antes: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _espera := 0
var _comemorando := 0.0

@onready var arena: ArenaVisao = $Arena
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
	c.lutadores = [load(LUTADORES % nomes[0]), load(LUTADORES % nomes[1])]
	luta = Luta.new(c, semente)
	bot = Bot.new(load("res://dados/bot/%s.tres" % dificuldade), semente)
	for b in bonecos:
		b.queue_free()
	bonecos.clear()
	var cores: Array[Color] = [c.lutadores[0].cor, c.lutadores[1].cor]
	var iguais := nomes[0] == nomes[1]
	if iguais:
		cores[1] = c.lutadores[1].cor_alternativa
	for i in 2:
		var b := LutadorVisao.new()
		add_child(b)
		b.montar(nomes[i], cores[i], GIRO_DO_IGUAL if iguais and i == 1 else 0.0)
		bonecos.append(b)
		_antes[i] = luta.lutadores[i].posicao
	arena.alvos = _antes.duplicate()
	painel.luta = luta
	painel.cores = cores
	poderes.limpar()
	poderes.bonecos = bonecos
	poderes.cores = cores
	camera.encaixar(luta.lutadores[0].posicao, luta.lutadores[1].posicao)
	_espera = 0
	pausada = false
	menu.hide()
	_mouse(false)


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
		menu.mostrar_fim(luta.partida.vencedor == 0)
		_mouse(true)


func _escolher(acao: StringName) -> void:
	match acao:
		&"continuar":
			pausar(false)
		&"revanche":
			comecar(luta.passo + 1)
		&"dificuldade":
			dificuldade = Estilo.proxima_dificuldade(dificuldade)
			menu.mudar_dificuldade()
		&"trocar":
			_mouse(true)
			get_tree().change_scene_to_file("res://jogo/telas/escolha.tscn")
		&"inicio":
			_mouse(true)
			get_tree().change_scene_to_file("res://jogo/telas/inicio.tscn")


func _mouse(livre: bool) -> void:
	if roteiro.is_null() and not manual:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if livre else Input.MOUSE_MODE_CAPTURED


func _input(e: InputEvent) -> void:
	if abertura.ativa and not pausada:
		if e.is_pressed() and not e.is_echo() and (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton):
			abertura.pular()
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


func _physics_process(_delta: float) -> void:
	if manual or pausada or abertura.ativa:
		return
	var meu: Comando = roteiro.call(luta) if roteiro.is_valid() else leitor.comando(camera.contas.giro)
	passo(meu, bot.decidir(luta, 1))
	avancar_tela()


func passo(a: Comando, b: Comando) -> void:
	for i in 2:
		_antes[i] = luta.lutadores[i].posicao
	luta.avancar(a, b)
	for i in 2:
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
	var parte := 1.0 if manual or pausada else Engine.get_physics_interpolation_fraction()
	if luta.pausa > 0:
		parte = 1.0
	var onde: Array[Vector3] = []
	for i in 2:
		onde.append(_antes[i].lerp(luta.lutadores[i].posicao, parte))
		var venceu := luta.partida.fase >= Partida.Fase.FIM_DE_ROUND and luta.lutadores[i].vida > luta.lutadores[1 - i].vida
		if abertura.ativa:
			onde[i] = abertura.lugar(i)
		else:
			_encenar(i, venceu, delta)
		bonecos[i].mostrar(luta.lutadores[i], onde[i], venceu, 0.0 if pausada else delta)
	poderes.acompanhar(luta, parte, 0.0 if pausada else delta)
	arena.alvos = onde
	if not pausada:
		camera.seguir(onde[0], onde[1], delta)
	painel.calado = menu.visible
	painel.marcar_inimigo(camera, onde[1], onde[0].distance_to(onde[1]))


func _reagir(e: Evento) -> void:
	var rumo := luta.lutadores[e.quem].direcao if e.quem >= 0 else Vector3.UP
	if e.tipo in [Evento.Tipo.DEFENDIDO, Evento.Tipo.DEFESA_PERFEITA]:
		rumo = -rumo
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
			var cor: Color = Color(0.1, 0.8, 0.75) if e.quem == 0 else Color(0.95, 0.2, 0.42)
			_gritar("PARRY!", cor, e.posicao + Vector3.UP * 1.3)
		Evento.Tipo.TROCA_QUENTE:
			_gritar("TROCA!", Color(1.0, 0.55, 0.05), e.posicao + Vector3.UP * 2.0)
		Evento.Tipo.PROVOCOU:
			_gritar("+ESPECIAL", painel.cores[e.quem], e.posicao + Vector3.UP * 2.2, 60)
		Evento.Tipo.ACERTO, Evento.Tipo.BATEU_NO_MURO:
			if not camera.is_position_behind(e.posicao) and not demonstracao:
				letreiros.barulho(e, Estilo.AMARELO, camera.unproject_position(e.posicao))
		Evento.Tipo.PARTIDA_ACABOU:
			if roteiro.is_null():
				golpe_final.comecar(e.quem)
				letreiros.acabar("K.O.!" if luta.lutadores[1 - e.quem].vida <= 0.0 else "TEMPO!")
		Evento.Tipo.ESPECIAL_SAIU:
			camera.destacar(luta.lutadores[e.quem].golpe_atual.preparo / 60.0)
			painel.anunciar_especial(luta.lutadores[e.quem].golpe_atual.titulo, painel.cores[e.quem])
	match e.tipo:
		Evento.Tipo.ACERTO:
			bonecos[1 - e.quem].brilhar(1.0)
		Evento.Tipo.BATEU_NO_MURO, Evento.Tipo.DEFESA_PERFEITA:
			bonecos[e.quem].brilhar(1.0)


## Letreiro preso a um ponto da arena, se esse ponto estiver na frente da camera.
func _gritar(texto: String, cor: Color, onde: Vector3, tamanho := 110) -> void:
	if not camera.is_position_behind(onde):
		letreiros.gritar(texto, cor, camera.unproject_position(onde), tamanho)
