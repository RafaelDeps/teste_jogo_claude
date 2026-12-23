class_name SomLuta
extends Node
## Sons e tremor de camera a partir dos eventos.

const VOZES := 14
const NOMES := ["impacto_leve", "impacto_pesado", "defesa", "defesa_perfeita", "muro", "dash", "pulo", "vento", "gongo",
		"fogo", "agua", "terra", "especial", "negado",
		"spray", "estouro", "mergulho", "tiro", "jato", "engate", "tirinho", "carregou"]
## Som de cada poder ao sair, ou ao nascer na arena.
const DO_PODER := { &"fogo": "fogo", &"agua": "agua", &"mergulho": "mergulho", &"marreta": "jato", &"torreta": "engate" }
const AO_NASCER := { &"terra_subiu": "terra", &"rajada": "spray", &"escopeta": "tiro", &"tiro_torreta": "tirinho", &"borbulha": "mergulho" }

var _sons := {}
var _vozes: Array[AudioStreamPlayer] = []
var _vez := 0


func _ready() -> void:
	for nome: String in NOMES:
		_sons[nome] = load("res://arte/sons/%s.wav" % nome)
	for i in VOZES:
		var v := AudioStreamPlayer.new()
		add_child(v)
		_vozes.append(v)


func reagir(e: Evento, camera: CameraLuta) -> void:
	match e.tipo:
		Evento.Tipo.ACERTO:
			var forte := e.forca >= 50.0
			_tocar("impacto_pesado" if forte else "impacto_leve", 0.0 if forte else -4.0)
			camera.tremer(clampf(0.25 + e.forca / 160.0, 0.0, 0.95))
		Evento.Tipo.DEFENDIDO:
			_tocar("defesa", -5.0)
			camera.tremer(0.2)
		Evento.Tipo.DEFESA_PERFEITA:
			_tocar("defesa_perfeita", 2.0)
			_tocar("impacto_pesado", -5.0)
			camera.tremer(0.75)
		Evento.Tipo.BATEU_NO_MURO:
			_tocar("muro", 1.0)
			camera.tremer(1.0)
		Evento.Tipo.DASH:
			_tocar("dash", -6.0)
		Evento.Tipo.PULO:
			_tocar("pulo", -10.0)
		Evento.Tipo.GOLPE_INICIOU:
			_tocar("vento", -9.0)
		Evento.Tipo.PODER_SAIU:
			if DO_PODER.has(e.nome):
				_tocar(DO_PODER[e.nome], -3.0)
		Evento.Tipo.EFEITO_NASCEU:
			if AO_NASCER.has(e.nome):
				_tocar(AO_NASCER[e.nome], -10.0 if e.nome in [&"tiro_torreta", &"rajada"] else 0.0)
			if e.nome in [&"terra_subiu", &"escopeta"]:
				camera.tremer(0.5)
		Evento.Tipo.EFEITO_ACABOU:
			if e.nome in [&"lata", &"torreta"] or (e.nome == &"explosao_tinta" and randf() < 0.3):
				_tocar("estouro", 0.0)
				camera.tremer(0.6)
		Evento.Tipo.TROCA_QUENTE:
			_tocar("engate", 2.0)
		Evento.Tipo.PROVOCOU:
			_tocar("carregou", -3.0)
		Evento.Tipo.PROVOCACAO_FALHOU:
			_tocar("negado", -6.0)
		Evento.Tipo.PODER_NEGADO:
			if e.quem == 0:
				_tocar("negado", -8.0)
		Evento.Tipo.ESPECIAL_SAIU:
			_tocar("especial", 1.0)
		Evento.Tipo.ROUND_COMECOU, Evento.Tipo.ROUND_ACABOU:
			_tocar("gongo", -2.0)


func _tocar(nome: String, volume: float) -> void:
	var v := _vozes[_vez]
	_vez = (_vez + 1) % VOZES
	v.stream = _sons[nome]
	v.volume_db = volume
	v.pitch_scale = randf_range(0.93, 1.08)
	v.play()


## Barulho da entrada de cada um, no instante em que ele chega.
func entrar(boneco: LutadorVisao) -> void:
	if boneco.kit == "tinta":
		if boneco.passou(Cenas.ENTRADA, Cenas.EMERGE):
			_tocar("mergulho", 2.0)
	elif boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		_tocar("terra", 1.0)
		_tocar("fogo" if boneco.kit == "elementos" else "impacto_pesado", 0.0)
