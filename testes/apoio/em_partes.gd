class_name EmPartes
## Divide um teste longo em processos que rodam ao mesmo tempo. Um pedaco que quebra volta como null.


static func rodar(script: String, pedacos: Array) -> Array:
	var pasta := DirAccess.create_temp("partes")
	var processos: Array[int] = []
	var saidas: Array[String] = []
	for pedaco: Array in pedacos:
		saidas.append(pasta.get_current_dir().path_join("%d.json" % saidas.size()))
		var args := PackedStringArray(["--headless", "--path", ProjectSettings.globalize_path("res://"),
			"-s", "res://testes/apoio/parte.gd", "--", saidas[-1], script])
		for valor: Variant in pedaco:
			args.append(str(valor))
		processos.append(OS.create_process(OS.get_executable_path(), args))
	for pid in processos:
		while pid > 0 and OS.is_process_running(pid):
			OS.delay_msec(20)
	return saidas.map(func(s: String) -> Variant:
		return JSON.parse_string(FileAccess.get_file_as_string(s)) if FileAccess.file_exists(s) else null)
