class_name PosesFera
extends RefCounted
## Poses da fera em que a Maldita vira. Sempre baixa, com as maos perto do chao. Como ler cada uma: poses.gd.

const COMUNS := {
	# Patada com as garras.
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.22, 0.1), "tronco": Vector3(-0.1, -1.1, 0.15), "cabeca": Vector3(0.3, 0.7, 0), "mao_d": Vector3(0.95, 1.5, 0.4), "mao_e": Vector3(-0.5, 0.7, -0.45), "dedos_d": -0.5, "boca": 0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.28, -0.3), "tronco": Vector3(-0.6, 0.95, -0.15), "cabeca": Vector3(0.5, -0.5, 0), "mao_d": Vector3(-0.1, 1, -1.25), "mao_e": Vector3(-0.75, 0.75, 0.35), "pe_e": Vector3(-0.34, 0.12, -0.55), "pe_d": Vector3(0.34, 0.12, 0.42), "dedos_d": -0.25, "boca": 0.5 }],
	},
	&"leve_2": {
		"preparo": { "quadril": Vector3(0, -0.26, 0), "tronco": Vector3(-0.2, 1.1, -0.15), "cabeca": Vector3(0.3, -0.7, 0), "mao_e": Vector3(-0.95, 1.45, 0.4), "mao_d": Vector3(0.45, 0.75, -0.35), "dedos_e": -0.5, "boca": 0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.28, -0.34), "tronco": Vector3(-0.6, -1, 0.15), "cabeca": Vector3(0.5, 0.5, 0), "mao_e": Vector3(0.15, 1, -1.25), "mao_d": Vector3(0.8, 0.75, 0.35), "pe_d": Vector3(0.34, 0.12, -0.55), "pe_e": Vector3(-0.36, 0.12, 0.42), "dedos_e": -0.25, "boca": 0.5 }],
	},
	# Mordida curta.
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.12), "tronco": Vector3(-0.25, 0.2, 0), "cabeca": Vector3(0.55, 0, 0), "mao_d": Vector3(0.65, 0.95, -0.35), "mao_e": Vector3(-0.65, 0.95, -0.35), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.26, -0.4), "tronco": Vector3(-1, 0, 0), "cabeca": Vector3(0.75, 0, 0), "mao_d": Vector3(0.5, 1.1, -0.9), "mao_e": Vector3(-0.5, 1.1, -0.9), "pe_e": Vector3(-0.34, 0.12, -0.65), "pe_d": Vector3(0.36, 0.12, 0.45), "dedos_d": 0.2, "dedos_e": 0.2, "boca": 0.0 }],
	},
	# As duas garras de baixo para cima.
	&"leve_4": {
		"preparo": { "quadril": Vector3(0, -0.45, 0.05), "tronco": Vector3(-0.8, 0, 0), "cabeca": Vector3(0.7, 0, 0), "mao_d": Vector3(0.5, 0.3, -0.1), "mao_e": Vector3(-0.5, 0.3, -0.1), "pe_e": Vector3(-0.36, 0.12, -0.3), "pe_d": Vector3(0.36, 0.12, 0.3), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 0.2 },
		"acerto": [{ "quadril": Vector3(0, 0.04, -0.25), "tronco": Vector3(0.3, 0, 0), "cabeca": Vector3(0.35, 0, 0), "mao_d": Vector3(0.3, 1.8, -0.9), "mao_e": Vector3(-0.3, 1.8, -0.9), "pe_e": Vector3(-0.32, 0.12, -0.45), "pe_d": Vector3(0.32, 0.25, 0.4), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 1.0 }],
	},
	# As duas maos fechadas caem do alto.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, 0.02, 0.15), "tronco": Vector3(0.45, 0, 0), "cabeca": Vector3(0.35, 0, 0), "mao_d": Vector3(0.16, 2.05, 0.3), "mao_e": Vector3(-0.16, 2.05, 0.3), "pe_e": Vector3(-0.32, 0.35, -0.3), "pe_d": Vector3(0.34, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": 1.0, "punho_d": 1.3, "punho_e": 1.3, "boca": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.42, -0.32), "tronco": Vector3(-1.05, 0, 0), "cabeca": Vector3(0.7, 0, 0), "mao_d": Vector3(0.16, 0.6, -1.15), "mao_e": Vector3(-0.16, 0.6, -1.15), "pe_e": Vector3(-0.36, 0.12, -0.65), "pe_d": Vector3(0.36, 0.12, 0.5), "dedos_d": 1.0, "dedos_e": 1.0, "punho_d": 1.7, "punho_e": 1.7, "boca": 0.3 }],
	},
	# Ombrada.
	&"pesado_abre": {
		"preparo": { "quadril": Vector3(0, -0.35, 0.18), "tronco": Vector3(-0.4, -0.7, 0), "cabeca": Vector3(0.4, 0.5, 0), "mao_d": Vector3(0.55, 0.9, 0.2), "mao_e": Vector3(-0.5, 0.7, -0.4), "pe_e": Vector3(-0.34, 0.12, -0.3), "pe_d": Vector3(0.36, 0.12, 0.4), "dedos_d": 0.8, "dedos_e": -0.5 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.45), "tronco": Vector3(-0.7, 0.95, -0.1), "cabeca": Vector3(0.5, -0.8, 0), "mao_d": Vector3(0.35, 1.05, -0.85), "mao_e": Vector3(-0.75, 0.9, 0.4), "pe_e": Vector3(-0.36, 0.12, -0.7), "pe_d": Vector3(0.36, 0.12, 0.5), "dedos_d": 0.8, "dedos_e": -0.5, "boca": 0.4 }],
	},
	# Garra de baixo, com o corpo todo.
	&"pesado_meio": {
		"preparo": { "quadril": Vector3(0, -0.42, 0.05), "tronco": Vector3(-0.6, -0.9, 0.1), "cabeca": Vector3(0.55, 0.6, 0), "mao_d": Vector3(0.6, 0.25, 0.3), "mao_e": Vector3(-0.55, 0.9, -0.4), "pe_e": Vector3(-0.36, 0.12, -0.3), "pe_d": Vector3(0.36, 0.12, 0.35), "dedos_d": -0.5, "boca": 0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.02, -0.28), "tronco": Vector3(0.25, 0.85, 0), "cabeca": Vector3(0.4, -0.5, 0), "mao_d": Vector3(0.05, 1.75, -1), "mao_e": Vector3(-0.8, 0.75, 0.4), "pe_e": Vector3(-0.32, 0.12, -0.5), "pe_d": Vector3(0.34, 0.25, 0.42), "dedos_d": -0.5, "boca": 0.8 }],
	},
	&"aereo": {
		"preparo": { "corpo": Vector3(0.25, 0, 0), "tronco": Vector3(0.1, -1, 0), "cabeca": Vector3(0.1, 0.6, 0), "mao_d": Vector3(0.85, 1.8, 0.3), "mao_e": Vector3(-0.6, 1.1, -0.3), "pe_d": Vector3(0.26, 0.5, 0.3), "pe_e": Vector3(-0.26, 0.45, 0.05), "dedos_d": -0.5, "boca": 0.4 },
		"acerto": [{ "corpo": Vector3(-0.4, 0, 0), "tronco": Vector3(-0.55, 0.95, 0), "cabeca": Vector3(0.6, -0.5, 0), "mao_d": Vector3(-0.1, 0.8, -1.15), "mao_e": Vector3(-0.85, 1.4, 0.3), "pe_d": Vector3(0.28, 0.4, 0.45), "pe_e": Vector3(-0.28, 0.6, 0.05), "dedos_d": -0.25, "boca": 0.6 }],
	},
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0.2, 0, 0), "tronco": Vector3(0, 1.05, 0), "cabeca": Vector3(0.1, -0.6, 0), "mao_e": Vector3(-0.85, 1.8, 0.3), "mao_d": Vector3(0.6, 1.1, -0.2), "pe_d": Vector3(0.26, 0.45, 0.05), "pe_e": Vector3(-0.26, 0.5, 0.3), "dedos_e": -0.5, "boca": 0.4 },
		"acerto": [{ "corpo": Vector3(-0.4, 0, 0), "tronco": Vector3(-0.55, -1, 0), "cabeca": Vector3(0.6, 0.5, 0), "mao_e": Vector3(0.15, 0.8, -1.15), "mao_d": Vector3(0.85, 1.4, 0.3), "pe_d": Vector3(0.28, 0.6, 0.05), "pe_e": Vector3(-0.28, 0.4, 0.45), "dedos_e": -0.25, "boca": 0.6 }],
	},
	&"aereo_3": {
		"preparo": { "corpo": Vector3(0.35, 0, 0), "tronco": Vector3(0.3, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.75, 1.6, 0.2), "mao_e": Vector3(-0.75, 1.6, 0.2), "pe_d": Vector3(0.26, 0.6, 0.2), "pe_e": Vector3(-0.26, 0.6, 0.2), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 1.0 },
		"acerto": [{ "corpo": Vector3(-0.65, 0, 0), "tronco": Vector3(-0.7, 0, 0), "cabeca": Vector3(0.8, 0, 0), "mao_d": Vector3(0.5, 1, -0.9), "mao_e": Vector3(-0.5, 1, -0.9), "pe_d": Vector3(0.28, 0.4, 0.5), "pe_e": Vector3(-0.28, 0.5, 0.4), "dedos_d": 0.2, "dedos_e": 0.2, "boca": 0.0 }],
	},
}

const GOLPES := {
	# Encolhe de quatro, salta com as garras na frente e cai agachada.
	&"bote": {
		"preparo": { "quadril": Vector3(0, -0.55, 0.2), "tronco": Vector3(-1.05, 0, 0), "cabeca": Vector3(0.95, 0, 0), "mao_d": Vector3(0.45, 0.2, -0.55), "mao_e": Vector3(-0.45, 0.2, -0.55), "pe_e": Vector3(-0.34, 0.12, 0.1), "pe_d": Vector3(0.34, 0.12, 0.35), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 0.2 },
		"acerto": [{ "quadril": Vector3(0, 0.1, -0.1), "corpo": Vector3(-0.75, 0, 0), "tronco": Vector3(-0.3, 0, 0), "cabeca": Vector3(0.85, 0, 0), "mao_d": Vector3(0.35, 1.75, -0.75), "mao_e": Vector3(-0.35, 1.75, -0.75), "pe_e": Vector3(-0.25, 0.25, 0.5), "pe_d": Vector3(0.25, 0.4, 0.35), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 1.0 }],
		"volta": { "quadril": Vector3(0, -0.5, -0.05), "tronco": Vector3(-0.95, 0, 0), "cabeca": Vector3(0.85, 0, 0), "mao_d": Vector3(0.45, 0.2, -0.75), "mao_e": Vector3(-0.45, 0.2, -0.75), "pe_e": Vector3(-0.36, 0.12, -0.1), "pe_d": Vector3(0.36, 0.12, 0.4), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 0.3 },
	},
	# Enche o peito e joga a cabeca para tras.
	&"uivo": {
		"preparo": { "quadril": Vector3(0, -0.4, 0.05), "tronco": Vector3(-0.9, 0, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_d": Vector3(0.6, 0.6, -0.35), "mao_e": Vector3(-0.6, 0.6, -0.35), "pe_e": Vector3(-0.36, 0.12, -0.25), "pe_d": Vector3(0.36, 0.12, 0.25), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.06, 0.02), "tronco": Vector3(0.5, 0, 0), "cabeca": Vector3(0.85, 0, 0), "mao_d": Vector3(0.85, 0.85, 0.35), "mao_e": Vector3(-0.85, 0.85, 0.35), "pe_e": Vector3(-0.38, 0.12, -0.25), "pe_d": Vector3(0.38, 0.12, 0.25), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 1.0 }],
		"volta": { "quadril": Vector3(0, -0.1, 0.02), "tronco": Vector3(0.4, 0, 0), "cabeca": Vector3(0.75, 0, 0), "mao_d": Vector3(0.8, 0.8, 0.3), "mao_e": Vector3(-0.8, 0.8, 0.3), "pe_e": Vector3(-0.38, 0.12, -0.25), "pe_d": Vector3(0.38, 0.12, 0.25), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 0.8 },
	},
	# Uma garra, a outra, e a primeira de novo, sem parar para respirar.
	&"maldita_fera_despedaca": {
		"preparo": { "quadril": Vector3(0, -0.32, 0.08), "tronco": Vector3(-0.3, -1, 0), "cabeca": Vector3(0.5, 0.6, 0), "mao_d": Vector3(0.9, 1.6, 0.3), "mao_e": Vector3(-0.9, 1.3, 0.1), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 0.6 },
		"acerto": [
			{ "quadril": Vector3(0, -0.32, -0.25), "tronco": Vector3(-0.65, 0.95, -0.1), "cabeca": Vector3(0.55, -0.5, 0), "mao_d": Vector3(-0.25, 0.85, -1.2), "mao_e": Vector3(-0.95, 1.6, 0.2), "pe_e": Vector3(-0.34, 0.12, -0.5), "pe_d": Vector3(0.36, 0.12, 0.42), "dedos_d": -0.3, "dedos_e": -0.5, "boca": 0.8 },
			{ "quadril": Vector3(0, -0.32, -0.4), "tronco": Vector3(-0.65, -1, 0.1), "cabeca": Vector3(0.55, 0.5, 0), "mao_d": Vector3(0.95, 1.6, 0.2), "mao_e": Vector3(0.25, 0.85, -1.2), "pe_e": Vector3(-0.36, 0.12, 0.42), "pe_d": Vector3(0.34, 0.12, -0.55), "dedos_d": -0.5, "dedos_e": -0.3, "boca": 0.5 },
			{ "quadril": Vector3(0, -0.36, -0.5), "tronco": Vector3(-0.8, 0.9, 0), "cabeca": Vector3(0.65, -0.5, 0), "mao_d": Vector3(-0.1, 1.1, -1.3), "mao_e": Vector3(-0.8, 0.9, 0.4), "pe_e": Vector3(-0.34, 0.12, -0.75), "pe_d": Vector3(0.36, 0.12, 0.5), "dedos_d": -0.3, "dedos_e": -0.5, "boca": 1.0 },
		],
	},
	# Abre a boca inteira, fecha, e joga o outro para tras com o pescoco.
	&"maldita_fera_mandibula": {
		"preparo": { "quadril": Vector3(0, -0.32, 0.2), "tronco": Vector3(-0.05, 0.25, 0), "cabeca": Vector3(0.75, -0.2, 0), "mao_d": Vector3(0.85, 1.2, -0.3), "mao_e": Vector3(-0.85, 1.2, -0.3), "pe_e": Vector3(-0.34, 0.12, -0.3), "pe_d": Vector3(0.36, 0.12, 0.4), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.5), "tronco": Vector3(-1.1, 0, 0), "cabeca": Vector3(0.8, 0, 0), "mao_d": Vector3(0.45, 1.05, -1), "mao_e": Vector3(-0.45, 1.05, -1), "pe_e": Vector3(-0.36, 0.12, -0.75), "pe_d": Vector3(0.38, 0.12, 0.5), "dedos_d": 0.4, "dedos_e": 0.4, "boca": 0.05 }],
		"volta": { "quadril": Vector3(0, -0.14, 0), "tronco": Vector3(0.45, -0.6, 0), "cabeca": Vector3(0.5, -0.6, 0), "mao_d": Vector3(0.75, 1.1, 0.1), "mao_e": Vector3(-0.75, 1.3, -0.2), "pe_e": Vector3(-0.36, 0.12, -0.3), "pe_d": Vector3(0.36, 0.12, 0.35), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 0.7 },
	},
	# Bracos cruzados, e abre rasgando para os dois lados.
	&"maldita_fera_garras": {
		"preparo": { "quadril": Vector3(0, -0.34, 0.1), "tronco": Vector3(-0.6, 0, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(-0.4, 1.35, -0.45), "mao_e": Vector3(0.4, 1.15, -0.45), "pe_e": Vector3(-0.34, 0.12, -0.3), "pe_d": Vector3(0.36, 0.12, 0.35), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 0.2 },
		"acerto": [{ "quadril": Vector3(0, -0.28, -0.42), "tronco": Vector3(-0.4, 0, 0), "cabeca": Vector3(0.55, 0, 0), "mao_d": Vector3(0.7, 1.1, -1), "mao_e": Vector3(-0.7, 1.1, -1), "pe_e": Vector3(-0.36, 0.12, -0.65), "pe_d": Vector3(0.38, 0.12, 0.48), "dedos_d": -0.3, "dedos_e": -0.3, "boca": 1.0 }],
		"volta": { "quadril": Vector3(0, -0.26, -0.3), "tronco": Vector3(-0.25, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(1.05, 0.95, -0.1), "mao_e": Vector3(-1.05, 0.95, -0.1), "pe_e": Vector3(-0.36, 0.12, -0.55), "pe_d": Vector3(0.38, 0.12, 0.45), "dedos_d": -0.3, "dedos_e": -0.3, "boca": 0.7 },
	},
	# Ergue os dois punhos e quebra o chao em volta.
	&"maldita_fera_esmaga": {
		"preparo": { "quadril": Vector3(0, 0.12, 0.05), "tronco": Vector3(0.5, 0, 0), "cabeca": Vector3(0.55, 0, 0), "mao_d": Vector3(0.3, 2.15, 0.1), "mao_e": Vector3(-0.3, 2.15, 0.1), "pe_e": Vector3(-0.3, 0.3, -0.15), "pe_d": Vector3(0.3, 0.3, 0.15), "dedos_d": 1.0, "dedos_e": 1.0, "punho_d": 1.4, "punho_e": 1.4, "boca": 0.7 },
		"acerto": [{ "quadril": Vector3(0, -0.55, -0.05), "tronco": Vector3(-1.15, 0, 0), "cabeca": Vector3(0.95, 0, 0), "mao_d": Vector3(0.4, 0.2, -0.6), "mao_e": Vector3(-0.4, 0.2, -0.6), "pe_e": Vector3(-0.42, 0.12, -0.2), "pe_d": Vector3(0.42, 0.12, 0.25), "dedos_d": 1.0, "dedos_e": 1.0, "punho_d": 1.7, "punho_e": 1.7, "boca": 1.0 }],
	},
	# Baixa a cabeca e sobe com os chifres.
	&"maldita_fera_chifrada": {
		"preparo": { "quadril": Vector3(0, -0.5, 0.05), "tronco": Vector3(-1.1, 0, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_d": Vector3(0.6, 0.45, 0.1), "mao_e": Vector3(-0.6, 0.45, 0.1), "pe_e": Vector3(-0.36, 0.12, -0.35), "pe_d": Vector3(0.36, 0.12, 0.35), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, 0.18, -0.3), "tronco": Vector3(0.35, 0, 0), "cabeca": Vector3(0.8, 0, 0), "mao_d": Vector3(0.75, 0.8, 0.35), "mao_e": Vector3(-0.75, 0.8, 0.35), "pe_e": Vector3(-0.28, 0.22, -0.2), "pe_d": Vector3(0.28, 0.45, 0.3), "dedos_d": 1.0, "dedos_e": 1.0, "boca": 0.6 }],
	},
	# Passa voando baixo com a garra.
	&"maldita_fera_rasante": {
		"preparo": { "corpo": Vector3(-0.2, 0, 0), "tronco": Vector3(0, -1.1, 0), "cabeca": Vector3(0.4, 0.7, 0), "mao_d": Vector3(0.95, 1.6, 0.4), "mao_e": Vector3(-0.5, 1.2, -0.5), "pe_d": Vector3(0.26, 0.55, 0.35), "pe_e": Vector3(-0.26, 0.5, 0.2), "dedos_d": -0.5, "boca": 0.5 },
		"acerto": [{ "corpo": Vector3(-1, 0, -0.3), "tronco": Vector3(-0.2, 0.9, 0), "cabeca": Vector3(0.9, -0.4, 0), "mao_d": Vector3(0.1, 1.3, -0.9), "mao_e": Vector3(-0.85, 1.2, 0.3), "pe_d": Vector3(0.28, 0.25, 0.4), "pe_e": Vector3(-0.28, 0.4, 0.3), "dedos_d": -0.25, "boca": 1.0 }],
	},
	# Despenca de punhos.
	&"maldita_fera_queda": {
		"preparo": { "quadril": Vector3(0, 0.18, 0), "corpo": Vector3(0.2, 0, 0), "tronco": Vector3(0.45, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.22, 2.1, 0.15), "mao_e": Vector3(-0.22, 2.1, 0.15), "pe_d": Vector3(0.24, 0.7, 0.15), "pe_e": Vector3(-0.24, 0.7, 0.15), "dedos_d": 1.0, "dedos_e": 1.0, "punho_d": 1.3, "punho_e": 1.3, "boca": 1.0 },
		"acerto": [{ "corpo": Vector3(-0.55, 0, 0), "tronco": Vector3(-0.85, 0, 0), "cabeca": Vector3(0.9, 0, 0), "mao_d": Vector3(0.25, 0.35, -0.75), "mao_e": Vector3(-0.25, 0.35, -0.75), "pe_d": Vector3(0.28, 0.5, 0.45), "pe_e": Vector3(-0.28, 0.5, 0.45), "dedos_d": 1.0, "dedos_e": 1.0, "punho_d": 1.5, "punho_e": 1.5, "boca": 0.8 }],
		"volta": { "quadril": Vector3(0, -0.55, -0.02), "tronco": Vector3(-1.1, 0, 0), "cabeca": Vector3(0.95, 0, 0), "mao_d": Vector3(0.45, 0.2, -0.6), "mao_e": Vector3(-0.45, 0.2, -0.6), "pe_e": Vector3(-0.42, 0.12, -0.15), "pe_d": Vector3(0.42, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": 1.0, "boca": 0.6 },
	},
}

const PARADA := { "quadril": Vector3(0, -0.24, 0.06), "tronco": Vector3(-0.68, 0.1, 0), "cabeca": Vector3(0.62, -0.05, 0), "mao_d": Vector3(0.5, 0.62, -0.42), "mao_e": Vector3(-0.52, 0.55, -0.38), "pe_e": Vector3(-0.34, 0.12, -0.26), "pe_d": Vector3(0.36, 0.12, 0.3), "dedos_d": -0.35, "dedos_e": -0.35, "boca": 0.12 }


## Parada ela respira pesado, muda o peso de lado e as vezes vira a cabeca de estalo.
static func espreita(tempo: float) -> Dictionary:
	var p := Poses.completa(PARADA)
	var folego := sin(tempo * 5.2)
	var lado := sin(tempo * 1.7)
	var estalo := smoothstep(0.93, 0.97, sin(tempo * 2.3 + sin(tempo * 0.9)))
	p.quadril += Vector3(0.05 * lado, 0.025 * folego, 0)
	p.tronco += Vector3(0.05 * folego, 0.16 * lado, 0)
	p.cabeca += Vector3(-0.04 * folego, -0.12 * lado, 0.38 * estalo)
	p.mao_d += Vector3(0, 0.05 * folego, 0.05 * lado)
	p.mao_e += Vector3(0, 0.05 * folego, -0.05 * lado)
	p.boca = 0.14 + 0.1 * folego + 0.3 * estalo
	return p


## Corre de quatro: as maos vao juntas na frente, os pes empurram atras.
static func galope(passada: float, rumo: Vector3) -> Dictionary:
	var s := sin(passada)
	var c := cos(passada)
	var p := Poses.completa(PARADA)
	p.quadril = Vector3(0, -0.32 + 0.1 * maxf(0.0, c), 0)
	p.tronco = Vector3(-1.12 - 0.16 * s, 0, -rumo.x * 0.25)
	p.cabeca = Vector3(0.95 + 0.1 * s, 0, 0)
	p.mao_d = Vector3(0.36, 0.2 + 0.3 * maxf(0.0, c), -0.5) + rumo * 0.45 * s
	p.mao_e = Vector3(-0.36, 0.2 + 0.3 * maxf(0.0, cos(passada + 0.5)), -0.5) + rumo * 0.45 * sin(passada + 0.5)
	p.pe_d = Vector3(0.28, 0.12 + 0.3 * maxf(0.0, -c), 0.12) - rumo * 0.5 * s
	p.pe_e = Vector3(-0.28, 0.12 + 0.3 * maxf(0.0, -cos(passada + 0.5)), 0.12) - rumo * 0.5 * sin(passada + 0.5)
	p.boca = 0.35 + 0.2 * s
	return p
