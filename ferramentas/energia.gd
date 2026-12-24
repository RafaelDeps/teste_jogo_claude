extends SceneTree
## Mede quanto a placa de video gasta em cada cena, e quanto o jogo usa do processador.
## Uso: godot --path . -s ferramentas/energia.gd -- [mapa=NOME] [mapas] [iguais]
##   mapas: um duelo em cada mapa; iguais: a luta de 4 com quatro Capoeiristas, os mais pesados
## Precisa do nvidia-smi, da janela na frente e do notebook na tomada.

const AQUECER := 4.0
const MEDIR := 9.0

var _arquivo := OS.get_temp_dir().path_join("energia_%d.csv" % OS.get_process_id())


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if FileAccess.get_file_as_string("/sys/class/power_supply/BAT0/status").strip_edges() == "Discharging" or FileAccess.get_file_as_string("/sys/class/power_supply/BAT1/status").strip_edges() == "Discharging":
		print("AVISO: na bateria. Os numeros so valem na tomada.")
	# Sem o stdbuf as linhas so chegam ao arquivo no fim.
	var medidor := OS.create_process("sh", ["-c", "exec stdbuf -oL nvidia-smi --query-gpu=power.draw,utilization.gpu,clocks.gr,temperature.gpu --format=csv,noheader,nounits -lms 250 > " + _arquivo])
	var mapa := "parque"
	for a in args:
		if a.begins_with("mapa="):
			mapa = a.trim_prefix("mapa=")
	if "mapas" in args:
		for m in Mapas.ORDEM:
			await _luta(["capoeirista", "sucateiro"], Formatos.DUELO, m)
	elif "iguais" in args:
		await _luta(["capoeirista", "capoeirista", "capoeirista", "capoeirista"], "todos", mapa)
	else:
		change_scene_to_file("res://jogo/telas/inicio.tscn")
		await _medir("menu")
		change_scene_to_file("res://jogo/telas/escolha.tscn")
		await _medir("escolha")
		await _luta(["capoeirista", "sucateiro"], Formatos.DUELO, mapa)
		await _luta(["capoeirista", "sucateiro", "campea", "dj"], "todos", mapa)
	OS.kill(medidor)
	DirAccess.remove_absolute(_arquivo)
	quit()


func _luta(nomes: Array[String], formato: String, mapa: String) -> void:
	LutaVisao.escolhidos = nomes
	LutaVisao.formato = formato
	LutaVisao.mapa = mapa
	change_scene_to_file("res://jogo/telas/luta.tscn")
	while not current_scene is LutaVisao:
		await process_frame
	var l: LutaVisao = current_scene
	var parceiro := Bot.new(load("res://dados/bot/medio.tres"), 77)
	l.roteiro = func(x: Luta) -> Comando: return parceiro.decidir(x, 0)
	l.abertura.pular()
	await _medir("%d lutadores, %s" % [nomes.size(), Mapas.rotulo(mapa)])


func _medir(nome: String) -> void:
	await create_timer(AQUECER, true, false, true).timeout
	var linhas := _linhas().size()
	var cpu := _processador()
	var de := Time.get_ticks_msec()
	var quadros := Engine.get_frames_drawn()
	await create_timer(MEDIR, true, false, true).timeout
	var tempo := (Time.get_ticks_msec() - de) / 1000.0
	var soma := [0.0, 0.0, 0.0, 0.0]
	var minhas := _linhas().slice(linhas)
	for l: String in minhas:
		for i in 4:
			soma[i] += l.get_slice(",", i).to_float() / minhas.size()
	print("%-34s %5.1f W  placa %3.0f%% a %4.0f MHz, %2.0f C  processador %3.0f%% de um nucleo  %5.1f quadros por s" % [nome, soma[0], soma[1], soma[2], soma[3],
		(_processador() - cpu) / tempo, (Engine.get_frames_drawn() - quadros) / tempo])


func _linhas() -> PackedStringArray:
	return FileAccess.get_file_as_string(_arquivo).strip_edges().split("\n")


## Centesimos de segundo de processador gastos ate agora.
func _processador() -> float:
	var f := FileAccess.open("/proc/self/stat", FileAccess.READ)
	var campos := f.get_line().get_slice(") ", 1).split(" ")
	return campos[11].to_float() + campos[12].to_float()
