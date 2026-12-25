class_name PosesInvocadora
extends RefCounted
## Poses da Invocadora. Como ler cada uma: poses.gd.

## Golpes comuns so dela ou dele.
const COMUNS := {
	# Unhada de cima, corpo baixo como bicho.
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.28, 0.05), "tronco": Vector3(-0.3, -0.8, 0), "cabeca": Vector3(0.2, 0.6, 0), "mao_d": Vector3(0.5, 1.75, 0.1), "mao_e": Vector3(-0.4, 0.85, -0.4), "pe_e": Vector3(-0.3, 0.12, -0.3), "pe_d": Vector3(0.34, 0.12, 0.3), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "quadril": Vector3(0, -0.32, -0.25), "tronco": Vector3(-0.55, 0.65, 0), "cabeca": Vector3(0.35, -0.4, 0), "mao_d": Vector3(-0.15, 1, -1.1), "mao_e": Vector3(-0.5, 0.8, 0.1), "pe_e": Vector3(-0.3, 0.12, -0.6), "pe_d": Vector3(0.34, 0.12, 0.45), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 }],
	},
	# A outra garra, de baixo para cima.
	&"leve_2": {
		"preparo": { "quadril": Vector3(0, -0.36, 0.05), "tronco": Vector3(-0.4, 0.7, 0), "cabeca": Vector3(0.3, -0.5, 0), "mao_e": Vector3(-0.5, 0.5, 0.2), "mao_d": Vector3(0.4, 0.95, -0.3), "pe_e": Vector3(-0.32, 0.12, 0.25), "pe_d": Vector3(0.32, 0.12, -0.3), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "quadril": Vector3(0, -0.12, -0.2), "tronco": Vector3(0, -0.7, 0), "cabeca": Vector3(0.1, 0.4, 0), "mao_e": Vector3(0.1, 1.65, -1), "mao_d": Vector3(0.5, 0.95, 0.1), "pe_d": Vector3(0.32, 0.12, -0.5), "pe_e": Vector3(-0.32, 0.12, 0.4), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 }],
	},
	# Cotovelada de lado a lado.
	&"leve_3": {
		"preparo": { "quadril": Vector3(0.05, -0.26, 0.1), "tronco": Vector3(-0.1, -1, 0), "cabeca": Vector3(0.1, 0.8, 0), "mao_d": Vector3(0.75, 1.3, 0.1), "mao_e": Vector3(-0.2, 1.1, -0.5), "pe_e": Vector3(-0.32, 0.12, -0.2), "pe_d": Vector3(0.36, 0.12, 0.25), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "quadril": Vector3(-0.05, -0.26, -0.25), "tronco": Vector3(-0.3, 1, 0), "cabeca": Vector3(0.1, -0.6, 0), "mao_d": Vector3(-0.1, 1.35, -0.6), "mao_e": Vector3(-0.7, 1.1, 0.2), "pe_e": Vector3(-0.34, 0.12, -0.55), "pe_d": Vector3(0.36, 0.12, 0.4), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 }],
	},
	# Coice com o corpo no chao.
	&"leve_4": {
		"preparo": { "quadril": Vector3(0, -0.46, 0.1), "corpo": Vector3(0, 1.4, 0), "tronco": Vector3(-0.7, 0, 0), "mao_d": Vector3(0.35, 0.3, -0.5), "mao_e": Vector3(-0.35, 0.3, -0.5), "pe_d": Vector3(0.25, 0.5, 0.3), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.15), "corpo": Vector3(0, 2.6, 0), "tronco": Vector3(-1, 0, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(0.4, 0.12, -0.6), "mao_e": Vector3(-0.35, 0.12, -0.6), "pe_d": Vector3(0.1, 1.05, 1.05), "pe_e": Vector3(-0.15, 0.12, 0.1), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 }],
	},
	# Pulo com as duas garras.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, -0.42, 0.2), "tronco": Vector3(-0.35, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.55, 0.7, 0.4), "mao_e": Vector3(-0.55, 0.7, 0.4), "pe_e": Vector3(-0.34, 0.12, -0.25), "pe_d": Vector3(0.34, 0.12, 0.35), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "quadril": Vector3(0, -0.06, -0.4), "corpo": Vector3(-0.25, 0, 0), "tronco": Vector3(-0.55, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.22, 1.25, -1.1), "mao_e": Vector3(-0.22, 1.25, -1.1), "pe_e": Vector3(-0.3, 0.3, 0.35), "pe_d": Vector3(0.3, 0.35, 0.45), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 }],
	},
	# Joelhada de bicho no ar.
	&"aereo": {
		"preparo": { "corpo": Vector3(0.25, 0, 0), "tronco": Vector3(-0.1, 0, 0), "mao_d": Vector3(0.5, 1.7, 0.15), "mao_e": Vector3(-0.5, 1.7, 0.15), "pe_d": Vector3(0.2, 0.6, 0.25), "pe_e": Vector3(-0.2, 0.6, 0.15), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "corpo": Vector3(0.2, 0.1, 0), "tronco": Vector3(-0.45, 0, 0), "cabeca": Vector3(0.1, 0, 0), "pe_d": Vector3(0.1, 0.95, -0.7), "pe_e": Vector3(-0.2, 0.35, 0.35), "mao_d": Vector3(0.5, 1.05, -0.4), "mao_e": Vector3(-0.5, 1.05, -0.4), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 }],
	},
	# Garras cruzadas no ar.
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0.1, 0, 0), "tronco": Vector3(0.25, 0, 0), "mao_d": Vector3(0.85, 1.75, 0.1), "mao_e": Vector3(-0.85, 1.75, 0.1), "pe_d": Vector3(0.22, 0.65, 0.1), "pe_e": Vector3(-0.22, 0.65, 0.1), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "corpo": Vector3(-0.35, 0, 0), "tronco": Vector3(-0.4, 0, 0), "mao_d": Vector3(-0.25, 1.1, -0.9), "mao_e": Vector3(0.25, 1.25, -0.95), "pe_d": Vector3(0.22, 0.5, 0.45), "pe_e": Vector3(-0.22, 0.6, 0.4), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 }],
	},
}

const GOLPES := {
	# Lanca por cima do ombro, como quem caca.
	&"lanca_osso": {
		"preparo": { "quadril": Vector3(0, -0.06, 0.16), "tronco": Vector3(0.2, -1.05, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.42, 1.62, 0.45),
			"mao_e": Vector3(-0.15, 1.35, -0.75), "pe_e": Vector3(-0.2, 0.3, -0.45), "pe_d": Vector3(0.25, 0.12, 0.35), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.28), "tronco": Vector3(-0.55, 0.9, 0), "mao_d": Vector3(0.05, 1.05, -1.2), "mao_e": Vector3(-0.5, 0.95, 0.45),
			"pe_e": Vector3(-0.22, 0.12, -0.6), "pe_d": Vector3(0.25, 0.25, 0.5), "dedos_d": -0.4 }],
	},
	# Coleira jogada por baixo, no chao.
	&"lobo": {
		"preparo": { "quadril": Vector3(0, -0.22, 0.05), "tronco": Vector3(-0.2, -0.8, 0), "mao_d": Vector3(0.45, 0.85, 0.35), "mao_e": Vector3(-0.35, 1.15, -0.45),
			"pe_e": Vector3(-0.22, 0.12, -0.45), "pe_d": Vector3(0.25, 0.12, 0.35), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.2), "tronco": Vector3(-0.5, 0.6, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.1, 0.95, -1.05),
			"mao_e": Vector3(-0.5, 1.0, 0.3), "pe_e": Vector3(-0.22, 0.12, -0.55), "pe_d": Vector3(0.25, 0.2, 0.45), "dedos_d": -0.6 }],
	},
	# A do urso pesa: ergue com as duas e bate no chao.
	&"urso": {
		"preparo": { "quadril": Vector3(0, 0.02, 0.05), "tronco": Vector3(0.35, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_e": Vector3(-0.2, 1.95, 0.1),
			"mao_d": Vector3(0.2, 1.95, 0.1), "pe_e": Vector3(-0.22, 0.3, -0.25), "dedos_e": 1.0, "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.4, -0.1), "tronco": Vector3(-0.8, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_e": Vector3(-0.25, 0.4, -0.8),
			"mao_d": Vector3(0.25, 0.4, -0.8), "pe_e": Vector3(-0.32, 0.12, -0.4), "pe_d": Vector3(0.32, 0.12, 0.35), "dedos_e": -0.6, "dedos_d": -0.6 }],
	},
	# Assobio com a mao na boca, braco aberto; depois aponta a cada passagem da fera.
	&"fera_unica": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.05), "tronco": Vector3(0.3, -0.35, 0), "cabeca": Vector3(0.35, 0.2, 0), "mao_d": Vector3(0.08, 1.52, -0.26),
			"mao_e": Vector3(-0.75, 1.55, -0.1), "pe_e": Vector3(-0.28, 0.12, -0.25), "pe_d": Vector3(0.3, 0.12, 0.3), "dedos_e": -0.8 },
		"acerto": [
			{ "quadril": Vector3(0, -0.15, -0.15), "tronco": Vector3(-0.2, 0.7, 0), "mao_d": Vector3(0.0, 1.45, -1.1), "mao_e": Vector3(-0.5, 0.95, 0.35), "pe_e": Vector3(-0.25, 0.12, -0.5), "pe_d": Vector3(0.25, 0.12, 0.45) },
			{ "quadril": Vector3(0, -0.15, -0.1), "tronco": Vector3(-0.1, -0.7, 0), "mao_e": Vector3(-0.1, 1.45, -1.1), "mao_d": Vector3(0.6, 1.2, 0.35), "pe_e": Vector3(-0.3, 0.12, -0.3), "pe_d": Vector3(0.3, 0.12, 0.3) },
			{ "quadril": Vector3(0, -0.3, -0.1), "tronco": Vector3(-0.6, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_e": Vector3(-0.6, 0.65, -0.5), "mao_d": Vector3(0.6, 0.65, -0.5), "pe_e": Vector3(-0.38, 0.12, -0.25), "pe_d": Vector3(0.38, 0.12, 0.25) },
		],
	},
	# Puxa a lanca das costas e fura.
	&"invocadora_lanca": {
		"preparo": { "quadril": Vector3(0, -0.26, 0.2), "tronco": Vector3(0.05, -1.05, 0), "cabeca": Vector3(0, 0.8, 0), "mao_d": Vector3(0.4, 1.2, 0.4), "mao_e": Vector3(0.15, 1.25, -0.35), "pe_e": Vector3(-0.3, 0.12, -0.35), "pe_d": Vector3(0.34, 0.12, 0.42), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.34, -0.35), "tronco": Vector3(-0.4, 0.75, 0), "cabeca": Vector3(0.2, -0.5, 0), "mao_d": Vector3(0.05, 1.2, -1.12), "mao_e": Vector3(-0.05, 1.1, -0.6), "pe_e": Vector3(-0.3, 0.12, -0.8), "pe_d": Vector3(0.34, 0.12, 0.58), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	# O braco vira a boca do lobo.
	&"invocadora_mordida": {
		"preparo": { "quadril": Vector3(-0.05, -0.3, 0.15), "tronco": Vector3(-0.1, -1.1, 0.1), "cabeca": Vector3(0.1, 0.9, 0), "mao_d": Vector3(0.65, 1.4, 0.35), "mao_e": Vector3(-0.35, 1, -0.45), "pe_e": Vector3(-0.32, 0.12, -0.35), "pe_d": Vector3(0.36, 0.12, 0.4), "dedos_d": -0.8, "dedos_e": 0.55, "punho_d": 1.3 },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.35), "tronco": Vector3(-0.4, 0.85, -0.1), "cabeca": Vector3(0.2, -0.6, 0), "mao_d": Vector3(-0.02, 1.3, -1.05), "mao_e": Vector3(-0.65, 0.75, 0.35), "pe_e": Vector3(-0.34, 0.12, -0.7), "pe_d": Vector3(0.36, 0.12, 0.55), "dedos_d": 0.9, "dedos_e": 0.55, "punho_d": 1.3 }],
	},
	# Patada de urso, com o corpo inteiro girando.
	&"invocadora_patada": {
		"preparo": { "quadril": Vector3(0.1, -0.3, 0.1), "tronco": Vector3(0.1, 1.3, 0), "cabeca": Vector3(0, -1, 0), "mao_e": Vector3(-1, 1.65, 0.5), "mao_d": Vector3(0.3, 1.15, -0.45), "pe_e": Vector3(-0.38, 0.12, 0.15), "pe_d": Vector3(0.36, 0.12, -0.2), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.5 },
		"acerto": [{ "quadril": Vector3(-0.05, -0.32, -0.25), "tronco": Vector3(-0.3, -1, 0), "cabeca": Vector3(0.1, 0.6, 0), "mao_e": Vector3(0.5, 1.05, -0.95), "mao_d": Vector3(0.6, 0.95, 0.4), "pe_d": Vector3(0.38, 0.12, -0.55), "pe_e": Vector3(-0.38, 0.12, 0.45), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.5 }],
	},
	# Ergue o urso nas costas e cai com as duas patas.
	&"invocadora_patas": {
		"preparo": { "quadril": Vector3(0, 0.06, 0.1), "tronco": Vector3(0.45, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.55, 2.1, 0.2), "mao_e": Vector3(-0.55, 2.1, 0.2), "pe_e": Vector3(-0.34, 0.12, -0.1), "pe_d": Vector3(0.34, 0.12, 0.2), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "quadril": Vector3(0, -0.5, -0.3), "tronco": Vector3(-0.85, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.4, 0.6, -1), "mao_e": Vector3(-0.4, 0.6, -1), "pe_e": Vector3(-0.42, 0.12, -0.6), "pe_d": Vector3(0.42, 0.12, 0.4), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 }],
	},
	# Cabecada de baixo para cima, com chifres.
	&"invocadora_chifres": {
		"preparo": { "quadril": Vector3(0, -0.5, 0.15), "tronco": Vector3(-0.9, 0, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_d": Vector3(0.55, 0.6, 0.35), "mao_e": Vector3(-0.55, 0.6, 0.35), "pe_e": Vector3(-0.34, 0.12, -0.4), "pe_d": Vector3(0.34, 0.12, 0.35), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "quadril": Vector3(0, 0.08, -0.3), "tronco": Vector3(0.35, 0, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(0.75, 1.1, 0.45), "mao_e": Vector3(-0.75, 1.1, 0.45), "pe_e": Vector3(-0.24, 0.12, -0.35), "pe_d": Vector3(0.26, 0.35, 0.3), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 }],
	},
	# Tres unhadas no ar.
	&"invocadora_garras": {
		"preparo": { "corpo": Vector3(0, -0.3, 0), "tronco": Vector3(0.1, -0.6, 0), "mao_d": Vector3(0.7, 1.8, 0.2), "mao_e": Vector3(-0.35, 1.3, -0.4), "pe_d": Vector3(0.22, 0.7, 0.1), "pe_e": Vector3(-0.22, 0.6, 0.1), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [
			{ "corpo": Vector3(-0.2, 0.2, 0), "tronco": Vector3(-0.3, 0.6, 0), "mao_d": Vector3(-0.35, 1.05, -0.9), "mao_e": Vector3(-0.6, 1.65, 0.2), "pe_d": Vector3(0.22, 0.5, 0.4), "pe_e": Vector3(-0.22, 0.7, 0.1), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
			{ "corpo": Vector3(-0.2, -0.2, 0), "tronco": Vector3(-0.3, -0.6, 0), "mao_e": Vector3(0.35, 1.05, -0.9), "mao_d": Vector3(0.6, 1.65, 0.2), "pe_d": Vector3(0.22, 0.7, 0.1), "pe_e": Vector3(-0.22, 0.5, 0.4), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
			{ "corpo": Vector3(-0.4, 0, 0), "tronco": Vector3(-0.5, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.3, 1.45, -1.08), "mao_e": Vector3(-0.3, 0.95, -1.02), "pe_d": Vector3(0.24, 0.6, 0.5), "pe_e": Vector3(-0.24, 0.65, 0.45), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		],
	},
	# Manda o lobo puxar pela perna.
	&"invocadora_perna": {
		"preparo": { "quadril": Vector3(0, 0.1, 0), "tronco": Vector3(-0.2, -0.4, 0), "cabeca": Vector3(-0.4, 0, 0), "mao_d": Vector3(0.25, 1.95, -0.15), "mao_e": Vector3(-0.5, 1.4, 0), "pe_d": Vector3(0.24, 0.7, 0.1), "pe_e": Vector3(-0.24, 0.6, 0.1), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "corpo": Vector3(-0.7, 0, 0), "tronco": Vector3(-0.4, 0.2, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.1, 0.6, -0.75), "mao_e": Vector3(-0.7, 1.5, 0.35), "pe_d": Vector3(0.24, 0.75, 0.4), "pe_e": Vector3(-0.24, 0.6, 0.45), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 }],
		"volta": { "quadril": Vector3(0, -0.54, -0.05), "tronco": Vector3(-0.65, 0, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(0.4, 0.12, -0.6), "mao_e": Vector3(-0.4, 0.12, -0.5), "pe_d": Vector3(0.4, 0.12, 0.35), "pe_e": Vector3(-0.38, 0.12, -0.1), "dedos_d": 0.55, "dedos_e": 0.55, "punho_d": 1.2, "punho_e": 1.2 },
	},
}
