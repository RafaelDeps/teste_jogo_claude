class_name Estoque
extends RefCounted
## Guarda na memoria tudo que o jogo usa, da abertura ate fechar. Quem esta guardado aqui sai na hora de
## qualquer `load`, entao o resto do jogo nao precisa saber que isto existe.

const PASTAS: Array[String] = ["res://arte/modelos", "res://arte/texturas", "res://arte/sons", "res://dados", "res://jogo/visao", "res://jogo/telas"]
const TIPOS := ["glb", "png", "wav", "tres", "tscn", "gdshader"]
## Modelos antigos, que ficam no projeto mas nao no jogo.
const DE_FORA := "guardados"
## Quantos carregam ao mesmo tempo.
const JUNTOS := 12

static var guardado := {}
static var pronto: float:
	get:
		return float(guardado.size()) / caminhos.size() if not caminhos.is_empty() else 0.0
static var caminhos := PackedStringArray()
static var _pedidos: Array[String] = []
static var _proximo := 0


static func achar() -> PackedStringArray:
	var todos := PackedStringArray()
	var pilha := PASTAS.duplicate()
	while not pilha.is_empty():
		var pasta: String = pilha.pop_back()
		for nome in ResourceLoader.list_directory(pasta):
			if nome.ends_with("/"):
				if nome.trim_suffix("/") != DE_FORA:
					pilha.append(pasta.path_join(nome.trim_suffix("/")))
			elif nome.get_extension() in TIPOS:
				todos.append(pasta.path_join(nome))
	return todos


## Um pouco por quadro, em segundo plano. Depois de pronto nao faz nada.
static func passar() -> void:
	if caminhos.is_empty():
		caminhos = achar()
	while _pedidos.size() < JUNTOS and _proximo < caminhos.size():
		ResourceLoader.load_threaded_request(caminhos[_proximo])
		_pedidos.append(caminhos[_proximo])
		_proximo += 1
	for caminho: String in _pedidos.duplicate():
		if ResourceLoader.load_threaded_get_status(caminho) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			guardado[caminho] = ResourceLoader.load_threaded_get(caminho)
			_pedidos.erase(caminho)


static func esvaziar() -> void:
	for caminho in _pedidos:
		ResourceLoader.load_threaded_get(caminho)
	_pedidos.clear()
	guardado.clear()
	caminhos.clear()
	_proximo = 0
