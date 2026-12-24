class_name MapaVisao
extends Node3D
## Desenha um mapa: poe as tintas nas malhas pelo nome e mexe o que gira ou balanca com as mesmas contas das regras.

const LUGAR := preload("res://jogo/visao/shaders/lugar.gdshader")
## Tintas com `feito` usam outro desenho em vez do comum.
const SHADERS := "res://jogo/visao/shaders/%s.gdshader"
const TEXTURAS := "res://arte/texturas/mapas/%s.png"

const AMBIENTE := "res://arte/sons/ambiente/%s.wav"
const VOLUME_DO_AMBIENTE := -15.0

@export var tintas: TintasMapa

## Os dois que a camera mostra; os mapas nao abrem buraco no cenario, mas a tela inicial usa.
var alvos: Array[Vector3] = []
var dados: DadosMapa
var _moveis := {}
var _materiais := {}

@onready var modelo: Node3D = $Modelo


func _ready() -> void:
	_tocar_ambiente()
	for malha: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		var partes := String(malha.name).split("__")
		malha.material_override = material(partes[1])
		if partes[0].begins_with("movel"):
			var i := int(partes[0].trim_prefix("movel"))
			if not _moveis.has(i):
				_moveis[i] = []
			_moveis[i].append(malha)
		if tintas.tintas[partes[1]].has("anda"):
			malha.extra_cull_margin = 400.0
		if tintas.tintas[partes[1]].has("roda_ritmo"):
			malha.extra_cull_margin = 30.0
		if tintas.tintas[partes[1]].get("sem_sombra", false):
			malha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func material(nome: String) -> ShaderMaterial:
	if _materiais.has(nome):
		return _materiais[nome]
	var t: Dictionary = tintas.tintas[nome]
	var m := ShaderMaterial.new()
	m.shader = load(SHADERS % t.feito) if t.has("feito") else LUGAR
	for chave: String in t:
		if chave == "arte":
			m.set_shader_parameter("arte", load(TEXTURAS % t.arte))
			m.set_shader_parameter("com_arte", 1.0)
		elif not chave in ["sem_sombra", "feito"]:
			m.set_shader_parameter(chave, t[chave])
	_materiais[nome] = m
	return m


## O barulho do lugar, em volta sem fim, bem por baixo dos golpes.
func _tocar_ambiente() -> void:
	var caminho := AMBIENTE % scene_file_path.get_file().get_basename()
	if not ResourceLoader.exists(caminho):
		return
	var som: AudioStreamWAV = load(caminho)
	som.loop_mode = AudioStreamWAV.LOOP_FORWARD
	som.loop_end = int(som.get_length() * som.mix_rate)
	var tocador := AudioStreamPlayer.new()
	tocador.stream = som
	tocador.volume_db = VOLUME_DO_AMBIENTE
	tocador.autoplay = true
	add_child(tocador)


## Uma vez por quadro, com o passo da luta em fracao.
func acompanhar(passo: float) -> void:
	for i: int in _moveis:
		var b := dados.blocos[i]
		var onde := Transform3D(Basis(Vector3.UP, Mapa.giro_de(b, passo)), Mapa.centro_de(b, passo))
		for malha: MeshInstance3D in _moveis[i]:
			malha.transform = onde
