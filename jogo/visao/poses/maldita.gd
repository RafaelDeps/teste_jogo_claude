class_name PosesMaldita
extends RefCounted
## Poses da Maldita, a mulher, e dos poderes que servem as duas formas. Como ler cada uma: poses.gd.

## Briga suja: unhada, sola de bota, joelho e soco que quase leva ela junto.
const COMUNS := {
	# Unhada larga, com o corpo todo atras.
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.08), "tronco": Vector3(0.15, -1.1, 0.1), "cabeca": Vector3(0.05, 0.6, 0), "mao_d": Vector3(0.75, 1.7, 0.3), "mao_e": Vector3(-0.35, 1, -0.4), "dedos_d": -0.5 },
		"acerto": [{ "quadril": Vector3(0, -0.18, -0.2), "tronco": Vector3(-0.35, 0.9, -0.1), "cabeca": Vector3(0.15, -0.5, 0), "mao_d": Vector3(-0.08, 1.15, -1.2), "mao_e": Vector3(-0.6, 0.95, 0.35), "pe_e": Vector3(-0.25, 0.12, -0.5), "pe_d": Vector3(0.26, 0.12, 0.4), "dedos_d": -0.2 }],
	},
	# A outra mao volta no mesmo embalo.
	&"leve_2": {
		"preparo": { "tronco": Vector3(0, 1.05, -0.1), "cabeca": Vector3(0, -0.5, 0), "mao_e": Vector3(-0.75, 1.55, 0.3), "mao_d": Vector3(0.3, 1, -0.35), "dedos_e": -0.5 },
		"acerto": [{ "quadril": Vector3(0, -0.18, -0.24), "tronco": Vector3(-0.35, -0.95, 0.1), "cabeca": Vector3(0.15, 0.5, 0), "mao_e": Vector3(0.1, 1.2, -1.2), "mao_d": Vector3(0.6, 0.95, 0.35), "pe_d": Vector3(0.26, 0.12, -0.45), "pe_e": Vector3(-0.28, 0.12, 0.38), "dedos_e": -0.2 }],
	},
	# Sola da bota na barriga.
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.02, 0.12), "tronco": Vector3(0.15, 0.2, 0), "cabeca": Vector3(-0.1, -0.1, 0), "pe_d": Vector3(0.15, 0.75, -0.2), "mao_e": Vector3(-0.5, 1.2, -0.3), "mao_d": Vector3(0.55, 1.15, -0.15) },
		"acerto": [{ "quadril": Vector3(0, 0.02, -0.12), "tronco": Vector3(0.5, -0.2, 0.1), "cabeca": Vector3(-0.35, 0.1, 0), "pe_d": Vector3(0.05, 1.02, -1.15), "pe_e": Vector3(-0.18, 0.12, 0.08), "mao_e": Vector3(-0.7, 1.2, 0.25), "mao_d": Vector3(0.65, 0.95, 0.3) }],
	},
	# Gira e larga as costas da mao.
	&"leve_4": {
		"preparo": { "quadril": Vector3(0, -0.14, 0.05), "corpo": Vector3(0, -1.3, 0), "tronco": Vector3(-0.15, -0.5, 0), "cabeca": Vector3(0, 0.9, 0), "mao_d": Vector3(0.3, 1.2, -0.5), "mao_e": Vector3(-0.5, 1.1, 0.1), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.16, -0.2), "corpo": Vector3(0, 0.5, 0), "tronco": Vector3(-0.15, 0.7, -0.15), "cabeca": Vector3(0.1, -0.8, 0), "mao_d": Vector3(0.45, 1.35, -1.05), "mao_e": Vector3(-0.7, 1, 0.3), "pe_e": Vector3(-0.3, 0.12, -0.4), "pe_d": Vector3(0.3, 0.12, 0.4), "dedos_d": 1.0, "punho_d": 1.3 }],
	},
	# Esperou, e vem de joelho.
	&"leve_ritmo": {
		"preparo": { "quadril": Vector3(0, -0.22, 0.1), "tronco": Vector3(-0.35, 0.2, 0), "cabeca": Vector3(0.3, 0, 0), "mao_e": Vector3(-0.3, 1.45, -0.75), "mao_d": Vector3(0.3, 1.45, -0.75), "pe_d": Vector3(0.24, 0.15, 0.5), "dedos_e": 0.7, "dedos_d": 0.7 },
		"acerto": [{ "quadril": Vector3(0, 0.1, -0.3), "tronco": Vector3(0.25, -0.15, 0), "cabeca": Vector3(-0.25, 0, 0), "mao_e": Vector3(-0.35, 0.85, -0.35), "mao_d": Vector3(0.38, 0.85, -0.25), "pe_d": Vector3(0.08, 0.95, -0.6), "pe_e": Vector3(-0.2, 0.12, 0.1), "dedos_e": 1.0, "dedos_d": 1.0 }],
	},
	# Soco de briga de bar: vem la de tras e quase leva ela junto.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, -0.14, 0.2), "tronco": Vector3(0.3, -1.3, 0.15), "cabeca": Vector3(0, 0.9, 0), "mao_d": Vector3(0.85, 1.35, 0.65), "mao_e": Vector3(-0.25, 1.15, -0.55), "pe_e": Vector3(-0.28, 0.28, -0.3), "pe_d": Vector3(0.3, 0.12, 0.35), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0.05, -0.3, -0.35), "tronco": Vector3(-0.65, 0.95, -0.2), "cabeca": Vector3(0.35, -0.6, 0.1), "mao_d": Vector3(0.02, 1.25, -1.3), "mao_e": Vector3(-0.8, 1.25, 0.5), "pe_e": Vector3(-0.3, 0.12, -0.68), "pe_d": Vector3(0.34, 0.2, 0.55), "punho_d": 1.7, "dedos_d": 1.0 }],
	},
	# Empurrao com as duas maos.
	&"pesado_abre": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.18), "tronco": Vector3(0.2, 0, 0), "cabeca": Vector3(-0.1, 0, 0.1), "mao_d": Vector3(0.3, 1.25, 0.05), "mao_e": Vector3(-0.3, 1.25, 0.05), "pe_e": Vector3(-0.28, 0.12, -0.28), "pe_d": Vector3(0.28, 0.12, 0.35), "dedos_d": -0.6, "dedos_e": -0.6 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.3), "tronco": Vector3(-0.55, 0, 0), "cabeca": Vector3(0.35, 0, -0.1), "mao_d": Vector3(0.2, 1.25, -1.15), "mao_e": Vector3(-0.2, 1.25, -1.15), "pe_e": Vector3(-0.28, 0.12, -0.62), "pe_d": Vector3(0.3, 0.12, 0.5), "dedos_d": -0.8, "dedos_e": -0.8 }],
	},
	# Cotovelo de cima para baixo.
	&"pesado_meio": {
		"preparo": { "quadril": Vector3(0, 0.02, 0.1), "tronco": Vector3(0.3, -0.6, 0), "cabeca": Vector3(0.1, 0.4, 0), "mao_d": Vector3(0.45, 2, 0.1), "mao_e": Vector3(-0.45, 1.2, -0.45), "pe_e": Vector3(-0.25, 0.35, -0.3), "pe_d": Vector3(0.28, 0.12, 0.25), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.32, -0.28), "tronco": Vector3(-0.75, 0.6, 0), "cabeca": Vector3(0.4, -0.4, 0), "mao_d": Vector3(-0.05, 1, -0.95), "mao_e": Vector3(-0.65, 1.1, 0.35), "pe_e": Vector3(-0.28, 0.12, -0.6), "pe_d": Vector3(0.3, 0.12, 0.5), "dedos_d": 1.0, "punho_d": 1.2 }],
	},
	&"aereo": {
		"preparo": { "corpo": Vector3(0.3, 0, 0), "tronco": Vector3(0.2, -0.8, 0), "cabeca": Vector3(-0.2, 0.5, 0), "mao_d": Vector3(0.55, 1.95, 0.2), "mao_e": Vector3(-0.5, 1.3, -0.2), "pe_d": Vector3(0.2, 0.55, 0.25), "pe_e": Vector3(-0.2, 0.45, 0), "dedos_d": -0.5 },
		"acerto": [{ "corpo": Vector3(-0.35, 0, 0), "tronco": Vector3(-0.45, 0.8, 0), "cabeca": Vector3(0.4, -0.4, 0), "mao_d": Vector3(-0.05, 0.85, -1), "mao_e": Vector3(-0.75, 1.5, 0.25), "pe_d": Vector3(0.22, 0.4, 0.4), "pe_e": Vector3(-0.22, 0.6, 0.05), "dedos_d": -0.2 }],
	},
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0.2, 0, 0), "tronco": Vector3(0.1, 0.85, 0), "cabeca": Vector3(-0.1, -0.5, 0), "mao_e": Vector3(-0.65, 1.8, 0.2), "mao_d": Vector3(0.5, 1.3, -0.1), "pe_d": Vector3(0.2, 0.5, 0.15), "pe_e": Vector3(-0.2, 0.5, 0.1), "dedos_e": -0.5 },
		"acerto": [{ "corpo": Vector3(-0.3, 0, 0), "tronco": Vector3(-0.4, -0.85, 0), "cabeca": Vector3(0.35, 0.4, 0), "mao_e": Vector3(0.1, 0.95, -1), "mao_d": Vector3(0.75, 1.45, 0.25), "pe_d": Vector3(0.22, 0.6, 0.05), "pe_e": Vector3(-0.22, 0.4, 0.4), "dedos_e": -0.2 }],
	},
	&"aereo_3": {
		"preparo": { "corpo": Vector3(0.5, 0, 0), "tronco": Vector3(0, 0.2, 0), "pe_d": Vector3(0.12, 0.95, -0.1), "pe_e": Vector3(-0.2, 0.6, 0.15), "mao_e": Vector3(-0.6, 1.4, -0.1), "mao_d": Vector3(0.6, 1.4, 0.1) },
		"acerto": [{ "corpo": Vector3(0.55, 0.15, 0), "tronco": Vector3(-0.2, -0.2, 0), "cabeca": Vector3(-0.2, 0, 0), "pe_d": Vector3(0.05, 0.55, -1.05), "pe_e": Vector3(-0.2, 0.7, 0.1), "mao_e": Vector3(-0.75, 1.45, 0.2), "mao_d": Vector3(0.7, 1.3, 0.3) }],
	},
}

const GOLPES := {
	# Rasga o ar de baixo para cima, e o rasgo sai voando.
	&"rasgo": {
		"preparo": { "quadril": Vector3(0, -0.34, 0.1), "tronco": Vector3(-0.45, -1.1, 0.15), "cabeca": Vector3(0.35, 0.8, 0), "mao_d": Vector3(0.7, 0.4, 0.45), "mao_e": Vector3(-0.3, 1.05, -0.55), "pe_e": Vector3(-0.3, 0.12, -0.35), "pe_d": Vector3(0.34, 0.12, 0.35), "dedos_d": -0.5 },
		"acerto": [{ "quadril": Vector3(0, 0.04, -0.2), "tronco": Vector3(0.3, 0.85, -0.1), "cabeca": Vector3(0.1, -0.5, 0), "mao_d": Vector3(-0.2, 1.9, -0.85), "mao_e": Vector3(-0.65, 0.8, 0.45), "pe_e": Vector3(-0.28, 0.12, -0.45), "pe_d": Vector3(0.28, 0.22, 0.42), "dedos_d": -0.5 }],
	},
	# Vira as costas, planta as maos e solta os dois pes, como bicho encurralado.
	&"coice": {
		"preparo": { "quadril": Vector3(0, -0.3, -0.1), "corpo": Vector3(0, 1.9, 0), "tronco": Vector3(-0.7, 0, 0), "cabeca": Vector3(0.4, -0.9, 0), "mao_d": Vector3(0.32, 0.5, -0.55), "mao_e": Vector3(-0.32, 0.5, -0.55), "pe_d": Vector3(0.15, 0.45, -0.05), "pe_e": Vector3(-0.15, 0.45, -0.05), "dedos_d": -0.6, "dedos_e": -0.6 },
		"acerto": [{ "quadril": Vector3(0, 0.02, -0.1), "corpo": Vector3(0, 3.1416, 0), "tronco": Vector3(-1.25, 0, 0), "cabeca": Vector3(0.8, 0, 0), "mao_d": Vector3(0.32, 0.16, -0.62), "mao_e": Vector3(-0.32, 0.16, -0.62), "pe_d": Vector3(0.1, 1.05, 1.05), "pe_e": Vector3(-0.1, 0.95, 1.05), "dedos_d": -0.6, "dedos_e": -0.6 }],
	},
	# Se dobra segurando a barriga, e de repente abre inteira.
	&"surto": {
		"preparo": { "quadril": Vector3(0, -0.36, 0.05), "tronco": Vector3(-0.95, 0.1, 0), "cabeca": Vector3(-0.4, 0, 0.1), "mao_d": Vector3(-0.12, 0.95, -0.3), "mao_e": Vector3(0.12, 0.85, -0.3), "pe_e": Vector3(-0.24, 0.12, -0.15), "pe_d": Vector3(0.24, 0.12, 0.15), "dedos_d": 0.9, "dedos_e": 0.9 },
		"acerto": [{ "quadril": Vector3(0, 0.06, 0), "tronco": Vector3(0.6, 0, 0), "cabeca": Vector3(0.65, 0, 0), "mao_d": Vector3(1, 1.5, -0.05), "mao_e": Vector3(-1, 1.5, -0.05), "pe_e": Vector3(-0.36, 0.12, -0.2), "pe_d": Vector3(0.36, 0.12, 0.2), "dedos_d": -0.7, "dedos_e": -0.7, "boca": 1.0 }],
	},
	# Soca o chao com a mao da brasa; depois fecha uma mao na outra, e a boca fecha junto.
	&"fome": {
		"preparo": { "quadril": Vector3(0, -0.5, -0.1), "tronco": Vector3(-0.95, 0.35, 0), "cabeca": Vector3(0.75, -0.2, 0), "mao_d": Vector3(0.2, 0.14, -0.7), "mao_e": Vector3(-0.8, 1.25, 0.35), "pe_e": Vector3(-0.34, 0.12, -0.4), "pe_d": Vector3(0.34, 0.12, 0.35), "dedos_d": -0.6, "dedos_e": -0.6 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.05), "tronco": Vector3(-0.15, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_d": Vector3(0.05, 1.9, -0.75), "mao_e": Vector3(-0.05, 0.55, -0.8), "pe_e": Vector3(-0.32, 0.12, -0.3), "pe_d": Vector3(0.32, 0.12, 0.3), "dedos_d": -0.7, "dedos_e": -0.7, "boca": 1.0 }],
		"volta": { "quadril": Vector3(0, -0.24, -0.1), "tronco": Vector3(-0.35, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.05, 1.32, -0.8), "mao_e": Vector3(-0.05, 1.12, -0.8), "pe_e": Vector3(-0.32, 0.12, -0.35), "pe_d": Vector3(0.32, 0.12, 0.3), "dedos_d": 0.5, "dedos_e": 0.5 },
	},
	# Agarra a propria cabeca e cai de joelho.
	&"voltar": {
		"preparo": { "quadril": Vector3(0, -0.3, 0), "tronco": Vector3(-0.6, 0, 0.1), "cabeca": Vector3(-0.3, 0, 0.15), "mao_d": Vector3(0.22, 1.45, -0.2), "mao_e": Vector3(-0.22, 1.45, -0.2), "pe_e": Vector3(-0.26, 0.12, -0.2), "pe_d": Vector3(0.26, 0.12, 0.2), "dedos_d": 0.4, "dedos_e": 0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.5, 0.05), "tronco": Vector3(-0.75, 0.1, -0.1), "cabeca": Vector3(-0.35, 0, -0.15), "mao_d": Vector3(0.2, 1.2, -0.35), "mao_e": Vector3(-0.3, 0.35, -0.5), "pe_e": Vector3(-0.3, 0.12, -0.35), "pe_d": Vector3(0.28, 0.12, 0.45) }],
	},
	# Uma mao e a outra, em xis.
	&"maldita_unhadas": {
		"preparo": { "quadril": Vector3(0, -0.1, 0.1), "tronco": Vector3(0.15, -1, 0), "cabeca": Vector3(0.05, 0.6, 0), "mao_d": Vector3(0.75, 1.85, 0.2), "mao_e": Vector3(-0.75, 1.6, 0.1), "dedos_d": -0.5, "dedos_e": -0.5 },
		"acerto": [
			{ "quadril": Vector3(0, -0.18, -0.25), "tronco": Vector3(-0.35, 0.85, 0), "cabeca": Vector3(0.15, -0.5, 0), "mao_d": Vector3(-0.25, 0.95, -1.1), "mao_e": Vector3(-0.8, 1.7, 0.15), "pe_e": Vector3(-0.26, 0.12, -0.5), "pe_d": Vector3(0.28, 0.12, 0.4), "dedos_d": -0.3, "dedos_e": -0.5 },
			{ "quadril": Vector3(0, -0.24, -0.4), "tronco": Vector3(-0.45, -0.9, 0), "cabeca": Vector3(0.25, 0.5, 0), "mao_d": Vector3(0.75, 1, 0.3), "mao_e": Vector3(0.25, 0.95, -1.15), "pe_d": Vector3(0.26, 0.12, -0.6), "pe_e": Vector3(-0.28, 0.12, 0.4), "dedos_d": -0.5, "dedos_e": -0.3 },
		],
	},
	# Arranca a corrente da coleira e estala.
	&"maldita_chicotada": {
		"preparo": { "quadril": Vector3(0, -0.08, 0.12), "tronco": Vector3(0.25, -1.1, 0.1), "cabeca": Vector3(0.1, 0.8, 0), "mao_d": Vector3(0.8, 1.85, 0.55), "mao_e": Vector3(-0.1, 1.38, -0.25), "pe_e": Vector3(-0.28, 0.25, -0.3), "pe_d": Vector3(0.3, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": 0.9 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.3), "tronco": Vector3(-0.45, 0.75, -0.1), "cabeca": Vector3(0.3, -0.5, 0), "mao_d": Vector3(0.05, 1.2, -1.15), "mao_e": Vector3(-0.7, 1.15, 0.35), "pe_e": Vector3(-0.3, 0.12, -0.62), "pe_d": Vector3(0.32, 0.12, 0.5), "dedos_d": 1.0, "dedos_e": 0.5 }],
	},
	# Gira com o casaco aberto na mao e da na cara.
	&"maldita_casaco": {
		"preparo": { "quadril": Vector3(0, -0.16, 0.08), "corpo": Vector3(0, 1.4, 0), "tronco": Vector3(-0.1, 0.6, 0), "cabeca": Vector3(0, -1, 0), "mao_e": Vector3(-0.55, 1.25, -0.35), "mao_d": Vector3(0.4, 1.1, -0.1), "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.14, -0.15), "corpo": Vector3(0, -0.7, 0), "tronco": Vector3(0, -0.6, 0.15), "cabeca": Vector3(0.1, 0.9, 0), "mao_e": Vector3(-0.45, 1.5, -1), "mao_d": Vector3(0.6, 1.05, 0.3), "pe_e": Vector3(-0.3, 0.12, 0.25), "pe_d": Vector3(0.32, 0.12, -0.3), "dedos_e": 1.0 }],
	},
	# Puxa pelo colarinho e entra com a testa.
	&"maldita_cabecada": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.15), "tronco": Vector3(0.5, 0, 0), "cabeca": Vector3(0.55, 0, 0), "mao_d": Vector3(0.2, 1.35, -0.7), "mao_e": Vector3(-0.2, 1.35, -0.7), "pe_e": Vector3(-0.28, 0.12, -0.3), "pe_d": Vector3(0.28, 0.12, 0.32), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.08, -0.42), "tronco": Vector3(-0.9, 0, 0), "cabeca": Vector3(-0.35, 0, 0), "mao_d": Vector3(0.35, 0.95, -0.2), "mao_e": Vector3(-0.35, 0.95, -0.2), "pe_e": Vector3(-0.26, 0.12, -0.65), "pe_d": Vector3(0.28, 0.25, 0.4), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	# Bico da bota no queixo, quase caindo para tras.
	&"maldita_bota": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.05), "tronco": Vector3(-0.35, 0.3, 0), "cabeca": Vector3(0.25, 0, 0), "pe_d": Vector3(0.25, 0.2, 0.6), "mao_e": Vector3(-0.4, 1, -0.45), "mao_d": Vector3(0.55, 0.85, 0.2) },
		"acerto": [{ "quadril": Vector3(0, 0.06, -0.05), "corpo": Vector3(0.25, 0, 0), "tronco": Vector3(0.45, -0.2, 0.1), "cabeca": Vector3(-0.3, 0, 0), "pe_d": Vector3(0.05, 1.7, -0.7), "pe_e": Vector3(-0.15, 0.12, 0.05), "mao_e": Vector3(-0.8, 1.05, 0.25), "mao_d": Vector3(0.75, 0.9, 0.4) }],
	},
	# As duas maos de cima para baixo.
	&"maldita_arranhao": {
		"preparo": { "corpo": Vector3(0.35, 0, 0), "tronco": Vector3(0.45, 0, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_d": Vector3(0.35, 2, 0.25), "mao_e": Vector3(-0.35, 2, 0.25), "pe_d": Vector3(0.2, 0.6, 0.3), "pe_e": Vector3(-0.2, 0.6, 0.3), "dedos_d": -0.5, "dedos_e": -0.5 },
		"acerto": [{ "corpo": Vector3(-0.5, 0, 0), "tronco": Vector3(-0.7, 0, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(0.2, 0.75, -0.95), "mao_e": Vector3(-0.2, 0.75, -0.95), "pe_d": Vector3(0.22, 0.45, 0.45), "pe_e": Vector3(-0.22, 0.55, 0.35), "dedos_d": -0.3, "dedos_e": -0.3 }],
	},
	# Cai com as duas botas.
	&"maldita_salto": {
		"preparo": { "quadril": Vector3(0, 0.12, 0), "corpo": Vector3(0.25, 0, 0), "tronco": Vector3(-0.4, 0, 0), "cabeca": Vector3(-0.1, 0, 0), "pe_d": Vector3(0.16, 0.75, -0.25), "pe_e": Vector3(-0.16, 0.75, -0.25), "mao_d": Vector3(0.65, 1.8, 0.1), "mao_e": Vector3(-0.65, 1.8, 0.1) },
		"acerto": [{ "corpo": Vector3(0.35, 0, 0), "tronco": Vector3(-0.15, 0, 0), "cabeca": Vector3(-0.35, 0, 0), "pe_d": Vector3(0.12, -0.02, -0.45), "pe_e": Vector3(-0.12, 0.02, -0.45), "mao_d": Vector3(0.75, 1.85, 0.15), "mao_e": Vector3(-0.75, 1.85, 0.15) }],
		"volta": { "quadril": Vector3(0, -0.48, 0.05), "tronco": Vector3(-0.6, 0, 0), "cabeca": Vector3(0.55, 0, 0.1), "mao_d": Vector3(0.55, 0.5, -0.35), "mao_e": Vector3(-0.35, 0.16, -0.45), "pe_d": Vector3(0.38, 0.12, 0.15), "pe_e": Vector3(-0.38, 0.12, -0.2) },
	},
}
