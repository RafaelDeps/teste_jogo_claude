class_name Troca
extends RefCounted
## De uma tela para outra sem travar: a nova entra num quadro e a velha so e desfeita depois.

static var _indo := false


static func para(arvore: SceneTree, caminho: String) -> void:
	if _indo:
		return
	_indo = true
	await arvore.process_frame
	var velha := arvore.current_scene
	var nova: Node = (load(caminho) as PackedScene).instantiate()
	velha.process_mode = Node.PROCESS_MODE_DISABLED
	velha.call(&"hide")
	# Quem se desenha por cima de tudo nao some junto com a cena.
	for capa: CanvasLayer in velha.find_children("*", "CanvasLayer", true, false):
		capa.hide()
	arvore.root.add_child(nova)
	arvore.current_scene = nova
	for i in 2:
		await arvore.process_frame
	if velha.has_method(&"guardar"):
		velha.call(&"guardar")
	velha.queue_free()
	_indo = false
