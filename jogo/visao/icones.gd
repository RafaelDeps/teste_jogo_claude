class_name Icones
extends RefCounted
## Desenho simples de cada poder para o painel. Pontos de -1 a 1, com Y para baixo.

const CORES := { &"fogo": Color(0.93, 0.3, 0.1), &"agua": Color(0.15, 0.5, 0.92), &"terra": Color(0.55, 0.4, 0.25) }
const FORMAS := {
	&"fogo": [[0.0, -1.0, 0.35, -0.45, 0.6, -0.65, 0.8, 0.1, 0.65, 0.7, 0.2, 1.0, -0.3, 1.0, -0.7, 0.65, -0.8, 0.1, -0.5, -0.35, -0.3, -0.1]],
	&"agua": [[-1.0, 0.35, -0.75, -0.3, -0.2, -0.75, 0.45, -0.75, 0.9, -0.3, 0.85, 0.15, 0.5, 0.3, 0.55, -0.1, 0.25, -0.35, -0.1, -0.1, -0.1, 0.45, 0.3, 0.8, 1.0, 0.85, 1.0, 1.0, -1.0, 1.0]],
	&"terra": [[-1.0, 0.9, -0.75, 0.0, -0.45, 0.35, -0.1, -1.0, 0.3, 0.2, 0.6, -0.35, 1.0, 0.9]],
}


static func cor(nome: StringName) -> Color:
	return CORES.get(nome, Color(0.6, 0.6, 0.6))


static func desenhar(em: CanvasItem, nome: StringName, centro: Vector2, tamanho: float, tinta: Color) -> void:
	for forma: Array in FORMAS.get(nome, []):
		var pontos := PackedVector2Array()
		for i in range(0, forma.size(), 2):
			pontos.append(centro + Vector2(forma[i], forma[i + 1]) * tamanho)
		em.draw_colored_polygon(pontos, tinta)
