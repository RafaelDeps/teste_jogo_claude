class_name Carregando
extends CanvasLayer
## A cortina que cobre o carregamento, ao abrir o jogo e antes da luta. A proxima cena e montada e desenhada
## por baixo dela; so depois a cortina sai.

signal chegou(cena: Node)

const CENA := "res://jogo/telas/carregando.tscn"
const INICIO := "res://jogo/telas/inicio.tscn"
const ESCOLHA := "res://jogo/telas/escolha.tscn"
const LUTA := "res://jogo/telas/luta.tscn"
## Segundos que a cortina leva para sair.
const SAIDA := 0.28
## Menos que isto, a cortina seria so um pisca.
const MINIMO := 0.7
## Quadros desenhados por baixo antes de a cortina sair.
const ASSENTAR := 4
## Quanto da barra e a leitura dos arquivos; o resto e a montagem.
const PARTE_DA_LEITURA := 0.6
## Na primeira vez a leitura e o de menos: ate onde a barra vai nela e nos desenhos soltos.
const LEITURA_NA_PRIMEIRA := 0.08
const DESENHOS_NA_PRIMEIRA := 0.5
const VELOCIDADE_DAS_FAIXAS := 90.0

static var destino := INICIO

## Ligado, nao troca a cena do jogo: so avisa.
var manual := false
var tempo := 0.0
var aviso: Label
var _cortina := Control.new()
var _foto: Texture2D
var _barra := 0.0
var _feito := 0.0
var _saindo := -1.0


## Cobre a tela atual e vai para `cena`.
static func ir(arvore: SceneTree, cena: String) -> void:
	destino = cena
	arvore.change_scene_to_file(CENA)


func _ready() -> void:
	_cortina.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cortina.draw.connect(_desenhar)
	add_child(_cortina)
	var titulo := Estilo.letreiro("DUELO\n  NA ARENA", 150, Estilo.AMARELO)
	if destino == LUTA:
		_foto = load(Mapas.foto(LutaVisao.mapa))
		var nomes := LutaVisao.escolhidos.map(func(n: String) -> String: return (load(LutaVisao.LUTADORES % n) as DadosLutador).nome.to_upper())
		titulo.text = "  X  ".join(nomes)
		titulo.add_theme_font_size_override("font_size", 92 if nomes.size() == 2 else 52)
	titulo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	titulo.offset_bottom = -140
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cortina.add_child(titulo)
	aviso = Estilo.letreiro("", 34, Estilo.CLARO)
	aviso.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	aviso.offset_top = -290
	aviso.offset_bottom = -210
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cortina.add_child(aviso)
	if destino == INICIO and Preparo.precisa():
		aviso.text = "PRIMEIRA VEZ NESTE COMPUTADOR, OU JOGO ATUALIZADO:\npreparando todos os efeitos. Depois abre bem mais rápido."
	_correr()


## Nada do que for apertado aqui chega a cena de baixo.
func _input(_e: InputEvent) -> void:
	if _saindo < 0.0:
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	tempo += delta
	_barra = lerpf(_barra, _feito, 1.0 - exp(-12.0 * delta))
	if _saindo >= 0.0:
		_saindo += delta
		_cortina.position.x = -(_cortina.size.x + 200.0) * pow(minf(1.0, _saindo / SAIDA), 2.0)
		if _saindo >= SAIDA:
			queue_free()
	_cortina.queue_redraw()


func _correr() -> void:
	var primeira := not aviso.text.is_empty()
	await get_tree().process_frame
	while Estoque.pronto < 1.0:
		Estoque.passar()
		_feito = Estoque.pronto * (LEITURA_NA_PRIMEIRA if primeira else PARTE_DA_LEITURA)
		await get_tree().process_frame
	if primeira:
		await _preparar_tudo()
	if destino == INICIO:
		# A escolha tambem se desenha uma vez, para abrir na hora depois.
		await _mostrar_uma_vez(ESCOLHA)
	var cena: Node = (load(destino) as PackedScene).instantiate()
	await _por_baixo(cena)
	_feito = 1.0
	for i in ASSENTAR:
		await get_tree().process_frame
	while tempo < MINIMO:
		await get_tree().process_frame
	if cena is LutaVisao:
		(cena as LutaVisao).descobrir()
	if not manual:
		get_tree().current_scene = cena
	_saindo = 0.0
	chegou.emit(cena)


## A cena entra antes da cortina na arvore, para a cortina receber os botoes primeiro.
func _por_baixo(cena: Node) -> void:
	if cena is LutaVisao:
		(cena as LutaVisao).coberta = true
	get_parent().add_child(cena)
	get_parent().move_child(cena, 0)
	await get_tree().process_frame


func _mostrar_uma_vez(caminho: String) -> void:
	var cena: Node = (load(caminho) as PackedScene).instantiate()
	await _por_baixo(cena)
	for i in ASSENTAR:
		await get_tree().process_frame
	cena.queue_free()
	await get_tree().process_frame


## Uma luta de mentira em cada mapa, ate todos os lutadores terem mostrado tudo.
func _preparar_tudo() -> void:
	var antes := [LutaVisao.mapa, LutaVisao.escolhidos.duplicate(), LutaVisao.formato]
	LutaVisao.formato = Formatos.DUELO
	await Preparo.mostrar_desenhos(get_parent(), func(quanto: float) -> void: _feito = lerpf(LEITURA_NA_PRIMEIRA, DESENHOS_NA_PRIMEIRA, quanto))
	var pares := Preparo.pares()
	for i in pares.size():
		LutaVisao.mapa = pares[i][0]
		LutaVisao.escolhidos = pares[i][1]
		var cena: LutaVisao = (load(LUTA) as PackedScene).instantiate()
		await _por_baixo(cena)
		await Preparo.ensaiar(cena)
		cena.queue_free()
		_feito = lerpf(DESENHOS_NA_PRIMEIRA, 0.95, (i + 1.0) / pares.size())
	LutaVisao.mapa = antes[0]
	LutaVisao.escolhidos = antes[1]
	LutaVisao.formato = antes[2]
	Preparo.anotar()


func _desenhar() -> void:
	var t := _cortina.size
	# A borda direita e torta, para a saida nao parecer uma porta de correr.
	var borda := 160.0
	_cortina.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(t.x + borda, 0), Vector2(t.x, t.y), Vector2(0, t.y)]), Estilo.TINTA)
	if _foto:
		var escala := maxf(t.x / _foto.get_width(), t.y / _foto.get_height()) * (1.02 + 0.01 * tempo)
		var tamanho := _foto.get_size() * escala
		_cortina.draw_texture_rect(_foto, Rect2((t - tamanho) / 2.0, tamanho), false, Color(0.42, 0.34, 0.5))
	# Faixas correndo em cima e embaixo.
	for alto: float in [0.0, t.y - 96.0]:
		_cortina.draw_rect(Rect2(0, alto, t.x, 96), Estilo.TINTA)
		var passo := 150.0
		var x := fposmod(tempo * VELOCIDADE_DAS_FAIXAS * (1.0 if alto == 0.0 else -1.0), passo) - passo * 2.0
		while x < t.x + passo:
			_cortina.draw_colored_polygon(PackedVector2Array([Vector2(x + 50, alto + 14), Vector2(x + 120, alto + 14), Vector2(x + 70, alto + 82), Vector2(x, alto + 82)]), Estilo.AMARELO if alto == 0.0 else Estilo.ROSA)
			x += passo
	var largo := t.x * 0.5
	var onde := Vector2((t.x - largo) / 2.0, t.y - 184.0)
	_inclinada(onde + Vector2(9, 9), largo, Estilo.ROSA)
	_inclinada(onde, largo, Estilo.CLARO)
	_inclinada(onde + Vector2(5, 5), largo - 10.0, Estilo.TINTA, 30.0)
	if _barra > 0.01:
		_inclinada(onde + Vector2(5, 5), (largo - 10.0) * _barra, Estilo.AMARELO, 30.0)


func _inclinada(de: Vector2, largo: float, cor: Color, alto := 40.0) -> void:
	var torto := alto * 0.35
	_cortina.draw_colored_polygon(PackedVector2Array([de + Vector2(torto, 0), de + Vector2(largo + torto, 0), de + Vector2(largo, alto), de + Vector2(0, alto)]), cor)
