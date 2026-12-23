extends SceneTree
## Roda um pedaco de um teste longo num processo proprio e grava o resultado em JSON.
## Chamado por EmPartes.rodar: arquivo de saida, script com `static func parte(args) -> Variant`, argumentos.


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var script: GDScript = load(args[1])
	var resultado := JSON.stringify(script.parte(args.slice(2)))
	FileAccess.open(args[0], FileAccess.WRITE).store_string(resultado)
	quit()
