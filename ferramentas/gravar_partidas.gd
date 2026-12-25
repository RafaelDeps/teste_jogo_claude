extends SceneTree
## Grava as lutas que testes/regras/test_partidas_gravadas.gd joga de novo.
## Uso: godot --headless --path . -s ferramentas/gravar_partidas.gd
## So grave de novo quando uma regra, um valor de equilibrio ou o bot mudou de proposito.

const PASSOS := 5400
const PARTIDAS := [
	["elementos_tinta", ["elementos", "tinta"], "duelo", "", 11],
	["arsenal_sombra", ["arsenal", "apostador"], "duelo", "telhados_cidade", 12],
	["invocadora_dj", ["invocadora", "dj"], "duelo", "telhados_japao", 13],
	["ronin_campea", ["ronin", "campea"], "duelo", "parque", 14],
	["entregadora_medica", ["entregadora", "medica"], "duelo", "drive_in", 15],
	["sucateiro_capoeirista", ["sucateiro", "capoeirista"], "duelo", "porto", 16],
	["quatro", ["capoeirista", "sucateiro", "tinta", "invocadora"], "todos", "porto", 17],
	["times", ["medica", "apostador", "dj", "ronin"], "2x2", "telhados_cidade", 18],
	["maldita_maldita", ["maldita", "maldita"], "duelo", "barracao", 19],
	["motoqueira_navio", ["motoqueira", "motoqueira"], "duelo", "navio", 20],
	["vocalista_laje", ["vocalista", "vocalista"], "duelo", "laje", 21],
]


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(PartidasGravadas.PASTA)
	for p: Array in PARTIDAS:
		var resumos := PartidasGravadas.jogar(p[1], p[2], p[3], p[4], PASSOS)
		var f := FileAccess.open("%s/%s.json" % [PartidasGravadas.PASTA, p[0]], FileAccess.WRITE)
		f.store_string(JSON.stringify({ "lutadores": p[1], "formato": p[2], "mapa": p[3], "semente": p[4], "passos": PASSOS, "resumos": resumos }, "", false) + "\n")
		print("%s: %d segundos" % [p[0], resumos.size() - 1])
	quit()
