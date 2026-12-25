class_name PosesRonin
extends RefCounted
## Poses do Ronin. Como ler cada uma: poses.gd.

## Golpes comuns de quem luta com espada: corta em vez de socar.
const COMUNS := {
	&"leve_1": {
		"preparo": { "tronco": Vector3(0.05, -1.0, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.55, 1.6, 0.3), "mao_e": Vector3(-0.25, 1.15, -0.4), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.16, -0.18), "tronco": Vector3(-0.3, 0.85, 0), "cabeca": Vector3(0, -0.4, 0), "mao_d": Vector3(-0.3, 1.0, -1.0), "mao_e": Vector3(-0.5, 1.0, 0.25),
			"pe_e": Vector3(-0.22, 0.12, -0.5), "pe_d": Vector3(0.24, 0.12, 0.38), "dedos_d": 1.0 }],
	},
	&"leve_2": {
		"preparo": { "tronco": Vector3(-0.05, 0.9, 0), "cabeca": Vector3(0, -0.4, 0), "mao_d": Vector3(-0.42, 1.2, -0.45), "mao_e": Vector3(-0.45, 1.05, 0.2), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.16, -0.2), "tronco": Vector3(-0.2, -0.75, 0), "cabeca": Vector3(0, 0.4, 0), "mao_d": Vector3(0.75, 1.3, -0.8), "mao_e": Vector3(-0.45, 1.0, 0.1),
			"pe_d": Vector3(0.22, 0.12, -0.45), "pe_e": Vector3(-0.24, 0.12, 0.38), "dedos_d": 1.0 }],
	},
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.3, 0), "tronco": Vector3(-0.35, -0.8, 0), "cabeca": Vector3(0.2, 0.4, 0), "mao_d": Vector3(0.45, 0.6, 0.3), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, 0.08, -0.15), "tronco": Vector3(0.25, 0.5, 0), "cabeca": Vector3(0.25, 0, 0), "mao_d": Vector3(0.1, 1.95, -0.65), "mao_e": Vector3(-0.45, 0.9, 0.2),
			"pe_d": Vector3(0.2, 0.3, 0.1), "dedos_d": 1.0 }],
	},
	# Volta inteira, com a espada esticada.
	&"leve_4": {
		"preparo": { "corpo": Vector3(0, 2.4, 0), "quadril": Vector3(0, -0.2, 0), "tronco": Vector3(-0.1, 0.5, 0), "mao_d": Vector3(-0.3, 1.25, -0.5), "mao_e": Vector3(-0.45, 1.1, 0.2), "dedos_d": 1.0 },
		"acerto": [{ "corpo": Vector3(0, -0.3, 0), "quadril": Vector3(0, -0.3, -0.15), "tronco": Vector3(-0.2, -0.7, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.9, 1.1, -0.55), "mao_e": Vector3(-0.6, 1.2, 0.3),
			"pe_e": Vector3(-0.3, 0.12, -0.5), "pe_d": Vector3(0.3, 0.12, 0.45), "dedos_d": 1.0 }],
	},
	# As duas maos no punho, por cima da cabeca.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, 0.03, 0.12), "tronco": Vector3(0.4, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_e": Vector3(-0.02, 1.88, 0.1), "mao_d": Vector3(0.06, 2.0, 0.12),
			"pe_e": Vector3(-0.22, 0.35, -0.35), "dedos_e": 1.0, "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.36, -0.25), "tronco": Vector3(-0.8, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_e": Vector3(-0.02, 0.78, -0.8), "mao_d": Vector3(0.06, 0.8, -0.95),
			"pe_e": Vector3(-0.25, 0.12, -0.62), "pe_d": Vector3(0.25, 0.12, 0.48), "dedos_e": 1.0, "dedos_d": 1.0 }],
	},
	&"aereo": {
		"preparo": { "tronco": Vector3(0.2, -0.9, 0), "mao_d": Vector3(0.5, 1.85, 0.25), "mao_e": Vector3(-0.5, 1.3, -0.2), "pe_d": Vector3(0.18, 0.6, 0.15), "pe_e": Vector3(-0.18, 0.5, -0.1), "dedos_d": 1.0 },
		"acerto": [{ "corpo": Vector3(-0.35, 0, 0), "tronco": Vector3(-0.5, 0.8, 0), "cabeca": Vector3(0.3, -0.3, 0), "mao_d": Vector3(-0.25, 0.75, -0.85), "mao_e": Vector3(-0.65, 1.35, 0.3),
			"pe_d": Vector3(0.2, 0.55, 0.3), "pe_e": Vector3(-0.2, 0.7, 0.1), "dedos_d": 1.0 }],
	},
	# Corte de cima para o lado, com as duas maos.
	&"pesado_abre": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.14), "tronco": Vector3(0.25, -0.7, 0), "cabeca": Vector3(0.05, 0.5, 0), "mao_d": Vector3(0.35, 1.9, 0.2), "mao_e": Vector3(0.15, 1.8, 0.1), "pe_e": Vector3(-0.22, 0.12, -0.3), "pe_d": Vector3(0.26, 0.12, 0.32), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.28, -0.22), "tronco": Vector3(-0.55, 0.6, 0), "cabeca": Vector3(0.25, -0.4, 0), "mao_d": Vector3(-0.2, 0.85, -0.95), "mao_e": Vector3(-0.3, 0.85, -0.8), "pe_e": Vector3(-0.26, 0.12, -0.58), "pe_d": Vector3(0.26, 0.12, 0.45), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
}

const GOLPES := {
	# Mao no punho, joelho dobrado, corpo quase no chao; depois ele ja passou.
	&"saque": {
		"preparo": { "quadril": Vector3(0, -0.34, 0.1), "tronco": Vector3(-0.5, 0.75, 0), "cabeca": Vector3(0.35, -0.6, 0), "mao_d": Vector3(-0.12, 0.7, -0.33), "mao_e": Vector3(-0.27, 0.66, -0.15),
			"pe_e": Vector3(-0.25, 0.12, 0.45), "pe_d": Vector3(0.22, 0.12, -0.5), "dedos_d": 1.0, "dedos_e": 0.9 },
		"acerto": [{ "quadril": Vector3(0, -0.36, -0.2), "tronco": Vector3(-0.35, -0.95, 0), "cabeca": Vector3(0.1, 0.7, 0), "mao_d": Vector3(0.95, 1.25, -0.25), "mao_e": Vector3(-0.42, 0.9, 0.2),
			"pe_e": Vector3(-0.22, 0.12, 0.6), "pe_d": Vector3(0.25, 0.12, -0.6), "dedos_d": 1.0 }],
	},
	&"contra_corte": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.12), "tronco": Vector3(0.1, 0.9, 0), "cabeca": Vector3(0, -0.6, 0), "mao_d": Vector3(-0.35, 1.45, -0.35), "mao_e": Vector3(-0.4, 1.0, 0.1),
			"pe_e": Vector3(-0.25, 0.12, 0.35), "pe_d": Vector3(0.22, 0.12, -0.4), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.38, -0.2), "tronco": Vector3(-0.4, -1.0, 0), "cabeca": Vector3(0.1, 0.7, 0), "mao_d": Vector3(0.95, 0.95, -0.2), "mao_e": Vector3(-0.5, 1.2, 0.3),
			"pe_e": Vector3(-0.22, 0.12, 0.62), "pe_d": Vector3(0.25, 0.12, -0.62), "dedos_d": 1.0 }],
	},
	# Lamina deitada na frente do rosto, dois dedos no dorso: pode vir.
	&"postura": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.05), "tronco": Vector3(-0.05, -0.5, 0), "cabeca": Vector3(0, 0.35, 0), "mao_d": Vector3(0.42, 1.16, -0.34), "mao_e": Vector3(-0.25, 1.1, -0.5),
			"pe_e": Vector3(-0.24, 0.12, -0.4), "pe_d": Vector3(0.28, 0.12, 0.35), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.28, 0.08), "tronco": Vector3(-0.1, -0.65, 0), "cabeca": Vector3(-0.05, 0.5, 0), "mao_d": Vector3(0.38, 1.14, -0.42), "mao_e": Vector3(-0.2, 1.2, -0.56),
			"pe_e": Vector3(-0.26, 0.12, -0.48), "pe_d": Vector3(0.3, 0.12, 0.4), "dedos_d": 1.0, "dedos_e": -0.3 }],
	},
	# Espada la atras, por baixo; sobe rasgando o ar e solta a meia-lua.
	&"crescente": {
		"preparo": { "quadril": Vector3(0, -0.28, 0.15), "tronco": Vector3(0.0, -1.2, 0), "cabeca": Vector3(0, 0.7, 0), "mao_d": Vector3(0.7, 0.75, 0.5), "mao_e": Vector3(0.2, 1.05, -0.35),
			"pe_e": Vector3(-0.22, 0.12, -0.45), "pe_d": Vector3(0.28, 0.12, 0.45), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.25), "tronco": Vector3(-0.2, 1.05, 0), "cabeca": Vector3(0, -0.5, 0), "mao_d": Vector3(-0.55, 1.55, -0.85), "mao_e": Vector3(-0.55, 0.95, 0.4),
			"pe_e": Vector3(-0.24, 0.12, -0.6), "pe_d": Vector3(0.26, 0.2, 0.55), "dedos_d": 1.0 }],
	},
	# Mao no punho, cabeca baixa; do outro lado, de costas, ele guarda a espada devagar.
	&"mil_cortes": {
		"preparo": { "quadril": Vector3(0, -0.42, 0.12), "tronco": Vector3(-0.6, 0.8, 0), "cabeca": Vector3(-0.3, -0.4, 0), "mao_d": Vector3(-0.12, 0.61, -0.31), "mao_e": Vector3(-0.27, 0.58, -0.14),
			"pe_e": Vector3(-0.28, 0.12, 0.5), "pe_d": Vector3(0.25, 0.12, -0.55), "dedos_d": 1.0, "dedos_e": 0.9 },
		"acerto": [
			{ "quadril": Vector3(0, -0.4, -0.2), "tronco": Vector3(-0.35, -1.0, 0), "cabeca": Vector3(-0.1, 0.8, 0), "mao_d": Vector3(0.95, 1.3, -0.2), "mao_e": Vector3(-0.42, 0.9, 0.2),
				"pe_e": Vector3(-0.22, 0.12, 0.65), "pe_d": Vector3(0.25, 0.12, -0.65), "dedos_d": 1.0 },
			{ "quadril": Vector3(0, -0.02, 0), "tronco": Vector3(-0.1, 0.55, 0), "cabeca": Vector3(-0.35, -0.3, 0), "mao_d": Vector3(-0.12, 1.07, -0.41), "mao_e": Vector3(-0.27, 0.98, -0.2),
				"pe_e": Vector3(-0.15, 0.12, 0.05), "pe_d": Vector3(0.15, 0.12, -0.08), "dedos_d": 1.0, "dedos_e": 0.9 },
		],
	},
	# Terceiro corte: a lamina cresce e varre tudo na frente.
	&"ronin_luz": {
		"preparo": { "quadril": Vector3(0, -0.22, 0.16), "corpo": Vector3(0, -0.4, 0), "tronco": Vector3(0.05, -1.2, 0), "cabeca": Vector3(0, 0.9, 0), "mao_d": Vector3(0.85, 1.25, 0.5), "mao_e": Vector3(0.35, 1.25, -0.1), "pe_e": Vector3(-0.24, 0.12, -0.35), "pe_d": Vector3(0.3, 0.12, 0.4), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.34, -0.3), "tronco": Vector3(-0.3, 1.1, 0), "cabeca": Vector3(0, -0.6, 0), "mao_d": Vector3(-0.7, 1.15, -0.75), "mao_e": Vector3(-0.6, 1.1, 0.3), "pe_e": Vector3(-0.3, 0.12, -0.72), "pe_d": Vector3(0.3, 0.12, 0.6), "dedos_d": 1.0 }],
	},
	# Espada guardada, corpo baixo; saca num clarao e guarda de novo.
	&"ronin_relampago": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.12), "tronco": Vector3(-0.4, 0.85, 0), "cabeca": Vector3(0.25, -0.7, 0), "mao_d": Vector3(-0.12, 0.735, -0.31), "mao_e": Vector3(-0.27, 0.69, -0.13), "pe_e": Vector3(-0.24, 0.12, -0.36), "pe_d": Vector3(0.26, 0.12, 0.5), "dedos_d": 1.0, "dedos_e": 0.9 },
		"acerto": [{ "quadril": Vector3(0, -0.32, -0.3), "tronco": Vector3(-0.2, -1.05, 0), "cabeca": Vector3(0.05, 0.8, 0), "mao_d": Vector3(1, 1.35, -0.45), "mao_e": Vector3(-0.4, 0.95, 0.15), "pe_e": Vector3(-0.24, 0.12, -0.7), "pe_d": Vector3(0.28, 0.12, 0.6), "dedos_d": 1.0 }],
		"volta": { "quadril": Vector3(0, -0.1, 0), "tronco": Vector3(-0.1, 0.6, 0), "cabeca": Vector3(-0.25, -0.4, 0), "mao_d": Vector3(-0.12, 0.99, -0.41), "mao_e": Vector3(-0.27, 0.9, -0.2), "pe_e": Vector3(-0.22, 0.12, -0.4), "pe_d": Vector3(0.26, 0.12, 0.35), "dedos_d": 1.0, "dedos_e": 0.9 },
	},
	# O corpo inteiro vira uma linha atras da ponta.
	&"ronin_estocada": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.2), "tronco": Vector3(0.05, -1.1, 0), "cabeca": Vector3(0, 0.8, 0), "mao_d": Vector3(0.4, 1.25, 0.5), "mao_e": Vector3(-0.1, 1.25, -0.75), "pe_e": Vector3(-0.2, 0.12, -0.25), "pe_d": Vector3(0.28, 0.12, 0.45), "dedos_d": 1.0, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.34, -0.4), "tronco": Vector3(-0.5, 0.9, 0), "cabeca": Vector3(0.3, -0.6, 0), "mao_d": Vector3(0.02, 1.22, -1.25), "mao_e": Vector3(-0.55, 1.15, 0.5), "pe_e": Vector3(-0.2, 0.12, -0.85), "pe_d": Vector3(0.3, 0.12, 0.62), "dedos_d": 1.0, "dedos_e": -0.4 }],
	},
	# Parado, espada em pe do lado do rosto; depois um corte so, ate o chao.
	&"ronin_silencio": {
		"preparo": { "quadril": Vector3(0, 0, 0.05), "tronco": Vector3(0.05, -0.25, 0), "cabeca": Vector3(-0.15, 0.2, 0), "mao_d": Vector3(0.28, 1.55, -0.22), "mao_e": Vector3(0.14, 1.42, -0.24), "pe_e": Vector3(-0.16, 0.12, -0.12), "pe_d": Vector3(0.2, 0.12, 0.14), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.46, -0.3), "tronco": Vector3(-0.95, 0.15, 0), "cabeca": Vector3(0.55, -0.1, 0), "mao_d": Vector3(0.08, 0.55, -0.95), "mao_e": Vector3(0, 0.5, -0.8), "pe_e": Vector3(-0.3, 0.12, -0.75), "pe_d": Vector3(0.3, 0.12, 0.6), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	# De baixo para cima, na ponta dos pes.
	&"ronin_lua": {
		"preparo": { "quadril": Vector3(0, -0.4, 0.1), "tronco": Vector3(-0.35, -1.1, 0), "cabeca": Vector3(0.3, 0.7, 0), "mao_d": Vector3(0.6, 0.45, 0.35), "mao_e": Vector3(0.1, 0.8, -0.3), "pe_e": Vector3(-0.24, 0.12, -0.35), "pe_d": Vector3(0.3, 0.12, 0.4), "dedos_d": 1.0, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, 0.14, -0.15), "tronco": Vector3(0.35, 0.6, 0), "cabeca": Vector3(0.4, -0.3, 0), "mao_d": Vector3(-0.15, 2.05, -0.5), "mao_e": Vector3(-0.5, 1, 0.25), "pe_e": Vector3(-0.18, 0.12, -0.3), "pe_d": Vector3(0.2, 0.35, 0.3), "dedos_d": 1.0 }],
	},
	# Dois cortes no ar que se cruzam.
	&"ronin_cruz": {
		"preparo": { "corpo": Vector3(0.15, 0, 0), "tronco": Vector3(0.1, -0.9, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.6, 1.75, 0.2), "mao_e": Vector3(-0.4, 1.3, -0.3), "pe_d": Vector3(0.2, 0.6, 0.2), "pe_e": Vector3(-0.2, 0.5, 0), "dedos_d": 1.0 },
		"acerto": [
			{ "corpo": Vector3(-0.1, 0, 0), "tronco": Vector3(-0.3, 0.9, 0), "cabeca": Vector3(0.1, -0.5, 0), "mao_d": Vector3(-0.5, 0.95, -0.75), "mao_e": Vector3(-0.65, 1.3, 0.2), "pe_d": Vector3(0.22, 0.5, 0.35), "pe_e": Vector3(-0.2, 0.65, 0), "dedos_d": 1.0 },
			{ "corpo": Vector3(-0.1, 0, 0), "tronco": Vector3(-0.2, -0.9, 0), "cabeca": Vector3(0.1, 0.6, 0), "mao_d": Vector3(0.8, 0.95, -0.7), "mao_e": Vector3(-0.55, 1.35, 0.2), "pe_d": Vector3(0.2, 0.7, 0), "pe_e": Vector3(-0.22, 0.5, 0.35), "dedos_d": 1.0 },
		],
	},
	# As duas maos no punho e a ponta para o chao.
	&"ronin_ponta": {
		"preparo": { "quadril": Vector3(0, 0.15, 0), "tronco": Vector3(0.2, 0, 0), "cabeca": Vector3(-0.5, 0, 0), "mao_d": Vector3(0.08, 1.85, -0.25), "mao_e": Vector3(-0.06, 1.72, -0.24), "pe_d": Vector3(0.2, 0.7, 0.15), "pe_e": Vector3(-0.2, 0.6, 0.05), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "corpo": Vector3(-0.1, 0, 0), "tronco": Vector3(-0.25, 0, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.06, 1.2, -0.42), "mao_e": Vector3(-0.06, 1.07, -0.4), "pe_d": Vector3(0.24, 0.75, 0.25), "pe_e": Vector3(-0.24, 0.85, 0.15), "dedos_d": 1.0, "dedos_e": 1.0 }],
		"volta": { "quadril": Vector3(0, -0.5, 0), "tronco": Vector3(-0.55, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.06, 0.8, -0.5), "mao_e": Vector3(-0.06, 0.68, -0.48), "pe_d": Vector3(0.3, 0.12, 0.4), "pe_e": Vector3(-0.32, 0.12, -0.35), "dedos_d": 1.0, "dedos_e": 1.0 },
	},
}
