class_name Musica
extends AudioStreamPlayer
## Trilha em duas camadas sincronizadas: a calma toca sempre, a de aperto entra com a luta por um fio.

const NENHUMA := "nenhuma"
const OPCOES: Array[String] = [NENHUMA, "veludo", "soda", "beco"]
const VOLUME := -7.0
## Quanto da camada de aperto entra ou sai por segundo.
const PRESSA := 1.4

## Fica em silencio ate o usuario escolher uma na tela inicial.
static var escolhida := NENHUMA

var aperto := 0.0
var _par: AudioStreamSynchronized


static func proxima() -> void:
	escolhida = OPCOES[(OPCOES.find(escolhida) + 1) % OPCOES.size()]


static func camadas(nome: String) -> Array[AudioStreamWAV]:
	var duas: Array[AudioStreamWAV] = []
	for camada: String in ["calma", "aperto"]:
		var som: AudioStreamWAV = load("res://arte/sons/musica/%s_%s.wav" % [nome, camada])
		som.loop_mode = AudioStreamWAV.LOOP_FORWARD
		som.loop_end = roundi(som.get_length() * som.mix_rate)
		duas.append(som)
	return duas


func tocar() -> void:
	stop()
	aperto = 0.0
	if escolhida == NENHUMA:
		return
	_par = AudioStreamSynchronized.new()
	_par.stream_count = 2
	var duas := camadas(escolhida)
	for i in 2:
		_par.set_sync_stream(i, duas[i])
	_ajustar()
	stream = _par
	volume_db = VOLUME
	play()


func seguir(intensidade: float, delta: float) -> void:
	aperto = move_toward(aperto, intensidade, PRESSA * delta)
	if playing:
		_ajustar()


func _ajustar() -> void:
	_par.set_sync_stream_volume(1, linear_to_db(maxf(aperto, 0.0001)))
