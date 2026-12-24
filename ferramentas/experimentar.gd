extends SceneTree
## Abre uma luta direto com dois lutadores, mesmo que nao estejam na tela de escolha. O segundo e do bot.
## Uso: godot --path . -s ferramentas/experimentar.gd -- sombra elementos [facil|medio|dificil]


## Nome que aparece no jogo e o nome do arquivo.
const APELIDOS := { "sombra": "apostador", "elementalista": "elementos" }


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for i in mini(2, args.size()):
		args[i] = APELIDOS.get(args[i], args[i])
		if not ResourceLoader.exists(LutaVisao.LUTADORES % args[i]):
			printerr("Nao existe o lutador '%s'." % args[i])
			quit(1)
			return
		LutaVisao.escolhidos[i] = args[i]
	if args.size() > 2:
		LutaVisao.dificuldade = args[2]
	change_scene_to_file("res://jogo/telas/luta.tscn")
