class_name Leitor
extends RefCounted
## Transforma teclado, mouse e controle em comandos. As acoes chegam por evento, para nenhum toque
## rapido se perder entre dois passos.

signal controle_perdido

const ACOES := {
	&"pulo": Comando.Acao.PULO, &"dash": Comando.Acao.DASH, &"leve": Comando.Acao.LEVE,
	&"pesado": Comando.Acao.PESADO, &"poder_1": Comando.Acao.PODER_1, &"poder_2": Comando.Acao.PODER_2,
	&"poder_3": Comando.Acao.PODER_3, &"especial": Comando.Acao.ESPECIAL, &"provocar": Comando.Acao.PROVOCAR,
	&"aparar": Comando.Acao.APARAR,
}

const RADIANOS_POR_PONTO := 0.0026
const GIRO_DO_ANALOGICO := 3.4

## Escolhida na pausa.
static var rapidez := 1.0

var usando_controle := false
var _aparelho := 0
var _pendente := Comando.new()
## Pulo e dash no mesmo passo: o dash sai agora e o pulo no passo seguinte.
var _pulo_depois := false
var _gatilhos := {}
## Quanto o mouse andou desde a ultima leitura, em radianos: x para a direita, y para baixo.
var _olhada := Vector2.ZERO


## Eixo do controle (x direita, y para tras) para o plano da arena, dado o giro da camera.
static func para_arena(eixo: Vector2, giro: float) -> Vector2:
	var v := Vector3(eixo.x, 0, eixo.y).rotated(Vector3.UP, giro)
	return Vector2(v.x, v.z)


func receber(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_olhada += (e as InputEventMouseMotion).relative * RADIANOS_POR_PONTO * rapidez
		return
	var eixo := e as InputEventJoypadMotion
	notar_aparelho(e)
	for nome: StringName in ACOES:
		if not e.is_action(nome):
			continue
		var apertado := e.is_action_pressed(nome)
		# Gatilhos mandam varios eventos enquanto descem: vale so o primeiro.
		var novo: bool = apertado and not (eixo and _gatilhos.get(nome, false))
		if eixo:
			_gatilhos[nome] = apertado
		if novo:
			var par := [_pendente.acao, ACOES[nome]]
			_pulo_depois = _pulo_depois or (Comando.Acao.PULO in par and Comando.Acao.DASH in par)
			_pendente.apertar(ACOES[nome])


## Giro pedido para a camera desde a ultima chamada, com mouse e analogico direito.
func olhada(delta: float) -> Vector2:
	var v := _olhada
	_olhada = Vector2.ZERO
	return v + Input.get_vector(&"olhar_esquerda", &"olhar_direita", &"olhar_cima", &"olhar_baixo") * GIRO_DO_ANALOGICO * rapidez * delta


## O comando deste passo. Limpa as acoes apertadas.
func comando(giro: float) -> Comando:
	var c := _pendente
	_pendente = Comando.new()
	if _pulo_depois:
		_pendente.apertar(Comando.Acao.PULO)
		_pulo_depois = false
	c.mover = para_arena(Input.get_vector(&"mover_esquerda", &"mover_direita", &"mover_frente", &"mover_tras"), giro)
	c.defender = Input.is_action_pressed(&"defesa")
	return c


## So troca o desenho dos botoes na tela: nao vira comando.
func notar_aparelho(e: InputEvent) -> void:
	var eixo := e as InputEventJoypadMotion
	if e is InputEventJoypadButton or (eixo and absf(eixo.axis_value) > 0.3):
		usando_controle = true
		_aparelho = e.device
	elif e is InputEventKey or e is InputEventMouseButton:
		usando_controle = false


func controle_mudou(aparelho: int, ligado: bool) -> void:
	if not ligado and usando_controle and aparelho == _aparelho:
		usando_controle = false
		controle_perdido.emit()
