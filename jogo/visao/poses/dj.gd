class_name PosesDj
extends RefCounted
## Poses do DJ. Como ler cada uma: poses.gd.

## Golpes comuns so dela ou dele.
const COMUNS := {
	# Tapa no ar, como quem empurra um botao, com o quadril de lado.
	&"leve_1": {
		"preparo": { "quadril": Vector3(0.12, -0.14, 0.05), "tronco": Vector3(-0.05, -0.7, 0.12), "cabeca": Vector3(0, 0.4, -0.1), "mao_d": Vector3(0.5, 1.55, 0.15), "mao_e": Vector3(-0.45, 1, -0.1), "pe_e": Vector3(-0.24, 0.12, -0.2), "pe_d": Vector3(0.3, 0.12, 0.2), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(-0.1, -0.2, -0.16), "tronco": Vector3(-0.2, 0.75, -0.12), "cabeca": Vector3(0.1, -0.4, 0.1), "mao_d": Vector3(0, 1.3, -1.18), "mao_e": Vector3(-0.6, 1.25, 0.2), "pe_e": Vector3(-0.28, 0.12, -0.42), "pe_d": Vector3(0.28, 0.12, 0.35), "dedos_d": -0.4, "dedos_e": -0.4 }],
	},
	# O outro lado do passo.
	&"leve_2": {
		"preparo": { "quadril": Vector3(-0.12, -0.14, 0.05), "tronco": Vector3(-0.05, 0.7, -0.12), "cabeca": Vector3(0, -0.4, 0.1), "mao_e": Vector3(-0.5, 1.55, 0.15), "mao_d": Vector3(0.45, 1, -0.1), "pe_e": Vector3(-0.3, 0.12, 0.2), "pe_d": Vector3(0.26, 0.12, -0.2), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(0.1, -0.2, -0.16), "tronco": Vector3(-0.2, -0.75, 0.12), "cabeca": Vector3(0.1, 0.4, -0.1), "mao_e": Vector3(0, 1.3, -1.18), "mao_d": Vector3(0.6, 1.25, 0.2), "pe_d": Vector3(0.28, 0.12, -0.42), "pe_e": Vector3(-0.28, 0.12, 0.35), "dedos_d": -0.4, "dedos_e": -0.4 }],
	},
	# Desliza de lado e chuta baixo.
	&"leve_3": {
		"preparo": { "corpo": Vector3(0, 0.5, 0), "quadril": Vector3(0.1, -0.2, 0.1), "tronco": Vector3(-0.1, 0.2, 0), "pe_d": Vector3(0.3, 0.35, 0.35), "mao_d": Vector3(0.7, 1.4, 0.1), "mao_e": Vector3(-0.6, 1.3, 0), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "corpo": Vector3(0.05, -0.35, -0.12), "quadril": Vector3(-0.1, -0.16, -0.1), "tronco": Vector3(0.15, -0.4, 0.1), "pe_d": Vector3(0.08, 0.75, -1.12), "mao_d": Vector3(0.75, 1.1, 0.35), "mao_e": Vector3(-0.7, 1.45, -0.1), "dedos_d": -0.4, "dedos_e": -0.4 }],
	},
	# Giro de costas com o braco aberto.
	&"leve_4": {
		"preparo": { "corpo": Vector3(0, -0.9, 0), "quadril": Vector3(0, -0.16, 0), "tronco": Vector3(-0.05, -0.4, 0), "cabeca": Vector3(0, 0.9, 0), "mao_d": Vector3(0.5, 1.35, 0.1), "mao_e": Vector3(-0.4, 1.35, -0.2), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "corpo": Vector3(0, 0.5, 0), "quadril": Vector3(0, -0.18, -0.15), "tronco": Vector3(0, 0.4, 0), "cabeca": Vector3(0, -0.6, 0), "mao_d": Vector3(-0.35, 1.45, -1.1), "mao_e": Vector3(-0.9, 1.35, 0.35), "pe_e": Vector3(-0.34, 0.12, -0.3), "pe_d": Vector3(0.34, 0.12, 0.3), "dedos_d": -0.4, "dedos_e": -0.4 }],
	},
	# No tempo: aponta para o alto e solta a mao na frente.
	&"leve_ritmo": {
		"preparo": { "quadril": Vector3(0, -0.02, 0.05), "tronco": Vector3(0.2, -0.3, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.25, 2.1, -0.1), "mao_e": Vector3(-0.4, 1, -0.15), "pe_e": Vector3(-0.2, 0.3, -0.25), "dedos_d": 0.2, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(0.08, -0.26, -0.2), "tronco": Vector3(-0.3, 0.3, 0.1), "cabeca": Vector3(-0.1, -0.2, 0), "mao_d": Vector3(0.02, 1.15, -1.2), "mao_e": Vector3(-0.55, 2, 0.05), "pe_e": Vector3(-0.3, 0.12, -0.5), "pe_d": Vector3(0.32, 0.12, 0.35), "dedos_d": -0.6, "dedos_e": 0.2 }],
	},
	# As duas maos no baixo: empurra o grave.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.15), "tronco": Vector3(0.3, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.5, 1.7, 0.3), "mao_e": Vector3(-0.5, 1.7, 0.3), "pe_e": Vector3(-0.24, 0.3, -0.3), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.3), "tronco": Vector3(-0.45, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.28, 1.15, -1.05), "mao_e": Vector3(-0.28, 1.15, -1.05), "pe_e": Vector3(-0.34, 0.12, -0.6), "pe_d": Vector3(0.34, 0.12, 0.45), "dedos_d": -0.4, "dedos_e": -0.4, "punho_d": 1.4, "punho_e": 1.4 }],
	},
	# Moonwalk para tras e volta com o joelho.
	&"pesado_abre": {
		"preparo": { "quadril": Vector3(0, -0.1, 0.3), "tronco": Vector3(-0.15, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.4, 0.95, -0.35), "mao_e": Vector3(-0.45, 1.2, 0.3), "pe_d": Vector3(0.2, 0.12, 0.55), "pe_e": Vector3(-0.2, 0.25, 0.1), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(0, 0.04, -0.3), "tronco": Vector3(0.15, 0.2, 0), "cabeca": Vector3(0, 0, 0), "pe_d": Vector3(0.08, 1, -0.75), "pe_e": Vector3(-0.18, 0.12, -0.05), "mao_d": Vector3(0.6, 1, 0.4), "mao_e": Vector3(-0.35, 1.5, -0.45), "dedos_d": -0.4, "dedos_e": -0.4 }],
	},
	# Tesoura no ar.
	&"aereo": {
		"preparo": { "corpo": Vector3(0.2, 0.3, 0), "pe_d": Vector3(0.25, 0.7, 0.2), "pe_e": Vector3(-0.25, 0.6, 0.2), "mao_d": Vector3(0.7, 1.5, 0), "mao_e": Vector3(-0.7, 1.4, 0), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "corpo": Vector3(0.3, -0.2, 0.1), "pe_d": Vector3(0.1, 0.75, -0.95), "pe_e": Vector3(-0.22, 0.2, 0.35), "mao_d": Vector3(0.8, 1.55, 0.2), "mao_e": Vector3(-0.8, 1.35, 0.1), "dedos_d": -0.4, "dedos_e": -0.4 }],
	},
	# Girando de lado, a mao corta.
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0, -0.8, 0.1), "tronco": Vector3(0, -0.4, 0), "mao_d": Vector3(0.75, 1.6, 0.1), "mao_e": Vector3(-0.4, 1.3, -0.2), "pe_d": Vector3(0.2, 0.6, 0.2), "pe_e": Vector3(-0.2, 0.5, 0), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "corpo": Vector3(-0.15, 0.6, -0.1), "tronco": Vector3(-0.2, 0.4, 0), "mao_d": Vector3(-0.2, 1.25, -1.1), "mao_e": Vector3(-0.85, 1.5, 0.3), "pe_d": Vector3(0.22, 0.45, 0.4), "pe_e": Vector3(-0.2, 0.7, 0.1), "dedos_d": -0.4, "dedos_e": -0.4 }],
	},
}

const GOLPES := {
	# Pisa e soca o chao: o grave sai dali.
	&"grave": {
		"preparo": { "quadril": Vector3(0, 0.06, 0.05), "tronco": Vector3(0.25, -0.5, 0), "cabeca": Vector3(0.1, 0.3, 0), "mao_d": Vector3(0.3, 2.0, 0.1), "mao_e": Vector3(-0.5, 1.2, -0.3),
			"pe_d": Vector3(0.22, 0.5, 0.0), "punho_d": 1.4 },
		"acerto": [{ "quadril": Vector3(0, -0.42, -0.1), "tronco": Vector3(-0.85, 0.35, 0), "cabeca": Vector3(0.45, -0.2, 0), "mao_d": Vector3(0.12, 0.16, -0.6), "mao_e": Vector3(-0.7, 1.1, 0.35),
			"pe_e": Vector3(-0.32, 0.12, -0.45), "pe_d": Vector3(0.35, 0.12, 0.3), "punho_d": 1.7 }],
	},
	# Braco do toca-discos na frente; a outra mao risca o disco para tras.
	&"scratch": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.05), "tronco": Vector3(-0.1, 0.35, 0), "cabeca": Vector3(-0.15, -0.1, 0.12), "mao_e": Vector3(0.12, 1.12, -0.62), "mao_d": Vector3(0.12, 1.3, -0.62), "dedos_d": -0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.2, 0.1), "tronco": Vector3(0.05, -0.75, 0), "cabeca": Vector3(-0.05, 0.5, 0.15), "mao_e": Vector3(-0.1, 1.15, -0.65), "mao_d": Vector3(0.75, 1.35, 0.25),
			"pe_e": Vector3(-0.28, 0.12, -0.4), "pe_d": Vector3(0.3, 0.12, 0.35), "dedos_d": -0.7 }],
	},
	# Tira o peso das costas por cima da cabeca e planta no chao.
	&"caixa_som": {
		"preparo": { "quadril": Vector3(0, 0.0, 0.05), "tronco": Vector3(0.3, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_e": Vector3(-0.3, 1.95, 0.1), "mao_d": Vector3(0.3, 1.95, 0.1),
			"pe_e": Vector3(-0.25, 0.25, -0.3), "dedos_e": 0.9, "dedos_d": 0.9 },
		"acerto": [{ "quadril": Vector3(0, -0.35, -0.1), "tronco": Vector3(-0.65, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_e": Vector3(-0.35, 0.65, -0.8), "mao_d": Vector3(0.35, 0.65, -0.8),
			"pe_e": Vector3(-0.32, 0.12, -0.4), "pe_d": Vector3(0.32, 0.12, 0.35), "dedos_e": -0.4, "dedos_d": -0.4 }],
	},
	# Mao no fone, dedo para o ceu, tudo mudo; depois o corpo inteiro explode, tres vezes.
	&"drop": {
		"preparo": { "quadril": Vector3(0, -0.1, 0), "tronco": Vector3(0.05, 0.25, 0), "cabeca": Vector3(-0.35, -0.1, -0.2), "mao_e": Vector3(-0.2, 1.58, -0.06), "mao_d": Vector3(0.35, 2.15, -0.1),
			"pe_e": Vector3(-0.22, 0.12, -0.1), "pe_d": Vector3(0.22, 0.12, 0.1), "dedos_e": 0.2 },
		"acerto": [
			{ "quadril": Vector3(0, -0.4, 0), "tronco": Vector3(-0.7, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_e": Vector3(-0.35, 0.2, -0.5), "mao_d": Vector3(0.35, 0.2, -0.5), "pe_e": Vector3(-0.4, 0.12, -0.25), "pe_d": Vector3(0.4, 0.12, 0.25), "punho_e": 1.5, "punho_d": 1.5 },
			{ "quadril": Vector3(0, -0.12, 0), "tronco": Vector3(0.35, 0.3, 0), "cabeca": Vector3(0.35, 0, 0), "mao_e": Vector3(-0.95, 1.4, -0.05), "mao_d": Vector3(0.95, 1.4, -0.05), "pe_e": Vector3(-0.38, 0.12, -0.2), "pe_d": Vector3(0.38, 0.12, 0.2), "dedos_e": -0.7, "dedos_d": -0.7 },
			{ "quadril": Vector3(0, 0.3, 0), "tronco": Vector3(0.4, -0.2, 0), "cabeca": Vector3(0.4, 0, 0), "mao_e": Vector3(-0.7, 2.05, 0), "mao_d": Vector3(0.7, 2.05, 0), "pe_e": Vector3(-0.3, 0.5, 0.15), "pe_d": Vector3(0.3, 0.4, 0.05), "dedos_e": -0.8, "dedos_d": -0.8 },
		],
		"volta": { "quadril": Vector3(0, -0.2, 0), "tronco": Vector3(-0.25, 0, 0), "mao_e": Vector3(-0.45, 0.9, -0.2), "mao_d": Vector3(0.45, 0.9, -0.2) },
	},
	# Abre os bracos e gira: o som sai para todo lado.
	&"dj_tapas": {
		"preparo": { "quadril": Vector3(0, -0.34, 0), "corpo": Vector3(0, -0.8, 0), "tronco": Vector3(-0.35, -0.4, 0), "cabeca": Vector3(0.3, 0.4, 0), "mao_d": Vector3(0.2, 1.05, -0.35), "mao_e": Vector3(-0.2, 1.05, -0.35), "pe_e": Vector3(-0.3, 0.12, -0.15), "pe_d": Vector3(0.3, 0.12, 0.15), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.04, 0), "corpo": Vector3(0, 0.3, 0), "tronco": Vector3(0.25, 0.2, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(1, 1.5, -0.15), "mao_e": Vector3(-1, 1.5, -0.15), "pe_e": Vector3(-0.4, 0.12, -0.1), "pe_d": Vector3(0.4, 0.12, 0.1), "dedos_d": -0.8, "dedos_e": -0.8, "punho_d": 1.3, "punho_e": 1.3 }],
		"gira": Vector3(0, TAU, 0),
		"sobe": 0.05,
	},
	# Joga o disco como frisbee e pega na volta.
	&"dj_disco": {
		"preparo": { "quadril": Vector3(0.1, -0.2, 0.15), "tronco": Vector3(0, 1.25, 0), "cabeca": Vector3(0, -1, 0), "mao_d": Vector3(-0.35, 1.25, -0.1), "mao_e": Vector3(-0.55, 1.05, 0.25), "pe_e": Vector3(-0.3, 0.12, 0.15), "pe_d": Vector3(0.32, 0.12, -0.25), "dedos_d": 0.8, "dedos_e": -0.4 },
		"acerto": [
			{ "quadril": Vector3(-0.05, -0.22, -0.25), "tronco": Vector3(-0.2, -0.8, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.55, 1.35, -1.02), "mao_e": Vector3(-0.6, 1.1, 0.2), "pe_d": Vector3(0.3, 0.12, -0.55), "pe_e": Vector3(-0.3, 0.12, 0.4), "dedos_d": -0.6, "dedos_e": -0.4 },
			{ "quadril": Vector3(0.05, -0.12, 0.08), "tronco": Vector3(0.1, -0.3, 0), "cabeca": Vector3(0, 0.2, 0), "mao_d": Vector3(0.3, 1.45, -0.8), "mao_e": Vector3(-0.45, 1.1, -0.1), "pe_d": Vector3(0.3, 0.12, -0.2), "pe_e": Vector3(-0.28, 0.12, 0.2), "dedos_d": 0.5, "dedos_e": -0.4 },
		],
	},
	# Pisa no chao com o corpo inteiro e abre as palmas para baixo.
	&"dj_grave": {
		"preparo": { "quadril": Vector3(0, 0.06, 0.05), "tronco": Vector3(0.15, 0, 0), "cabeca": Vector3(0.2, 0, 0), "pe_d": Vector3(0.28, 0.75, -0.35), "mao_d": Vector3(0.6, 1.75, 0), "mao_e": Vector3(-0.6, 1.75, 0), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.46, -0.12), "tronco": Vector3(-0.5, 0, 0), "cabeca": Vector3(0.5, 0, 0), "pe_d": Vector3(0.36, 0.12, -0.45), "pe_e": Vector3(-0.42, 0.12, 0.3), "mao_d": Vector3(0.55, 0.7, -0.6), "mao_e": Vector3(-0.55, 0.7, -0.6), "dedos_d": -0.9, "dedos_e": -0.9, "punho_d": 1.3, "punho_e": 1.3 }],
	},
	# Ergue a caixa de som e bate com ela.
	&"dj_caixa": {
		"preparo": { "quadril": Vector3(0, 0.04, 0.08), "tronco": Vector3(0.4, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.32, 2.05, 0.05), "mao_e": Vector3(-0.32, 2.05, 0.05), "pe_e": Vector3(-0.3, 0.12, -0.2), "pe_d": Vector3(0.3, 0.12, 0.22), "dedos_d": -0.2, "dedos_e": -0.2 },
		"acerto": [{ "quadril": Vector3(0, -0.42, -0.3), "tronco": Vector3(-0.9, 0, 0), "cabeca": Vector3(0.55, 0, 0), "mao_d": Vector3(0.32, 0.8, -1), "mao_e": Vector3(-0.32, 0.8, -1), "pe_e": Vector3(-0.36, 0.12, -0.62), "pe_d": Vector3(0.36, 0.12, 0.45), "dedos_d": -0.2, "dedos_e": -0.2 }],
	},
	# Puxa o volume para cima com as duas maos.
	&"dj_volume": {
		"preparo": { "quadril": Vector3(0, -0.38, 0), "tronco": Vector3(-0.45, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.3, 0.55, -0.5), "mao_e": Vector3(-0.3, 0.55, -0.5), "pe_e": Vector3(-0.32, 0.12, -0.2), "pe_d": Vector3(0.32, 0.12, 0.25), "dedos_d": 0.5, "dedos_e": 0.5 },
		"acerto": [{ "quadril": Vector3(0.05, 0.08, -0.1), "tronco": Vector3(0.35, 0.2, 0.1), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.4, 2.1, -0.35), "mao_e": Vector3(-0.5, 1.35, -0.65), "pe_e": Vector3(-0.22, 0.12, -0.25), "pe_d": Vector3(0.24, 0.3, 0.2), "dedos_d": -0.7, "dedos_e": -0.7 }],
	},
	# Tres batidas no ar, dancando.
	&"dj_notas": {
		"preparo": { "corpo": Vector3(0, 0.3, 0.15), "tronco": Vector3(0, 0.3, 0), "mao_d": Vector3(0.3, 1.8, -0.2), "mao_e": Vector3(-0.6, 1.2, 0.2), "pe_d": Vector3(0.25, 0.7, 0.1), "pe_e": Vector3(-0.2, 0.5, 0), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [
			{ "corpo": Vector3(0, -0.2, -0.2), "tronco": Vector3(-0.1, -0.5, 0), "mao_d": Vector3(0.7, 1.5, -0.8), "mao_e": Vector3(-0.6, 1.7, 0.1), "pe_d": Vector3(0.25, 0.4, 0.2), "pe_e": Vector3(-0.2, 0.8, -0.1), "dedos_d": -0.4, "dedos_e": -0.4 },
			{ "corpo": Vector3(0, 0.2, 0.2), "tronco": Vector3(-0.1, 0.5, 0), "mao_e": Vector3(-0.7, 1.5, -0.8), "mao_d": Vector3(0.6, 1.7, 0.1), "pe_d": Vector3(0.2, 0.8, -0.1), "pe_e": Vector3(-0.25, 0.4, 0.2), "dedos_d": -0.4, "dedos_e": -0.4 },
			{ "corpo": Vector3(0.25, 0, 0), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.85, 1.75, -0.25), "mao_e": Vector3(-0.85, 1.75, -0.25), "pe_d": Vector3(0.15, 0.6, -1), "pe_e": Vector3(-0.15, 0.55, -1), "dedos_d": -0.4, "dedos_e": -0.4 },
		],
	},
	# Pula em cima do disco e desce surfando.
	&"dj_voador": {
		"preparo": { "quadril": Vector3(0, 0.15, 0), "corpo": Vector3(0, 0.6, 0), "tronco": Vector3(-0.1, 0, 0), "mao_d": Vector3(0.75, 1.6, 0), "mao_e": Vector3(-0.75, 1.6, 0), "pe_d": Vector3(0.25, 0.7, 0), "pe_e": Vector3(-0.25, 0.7, 0), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.25, 0), "corpo": Vector3(-0.1, 1.3, 0), "tronco": Vector3(-0.2, -0.3, 0.15), "cabeca": Vector3(0, -0.8, 0), "mao_d": Vector3(0.85, 1.45, 0.15), "mao_e": Vector3(-0.85, 1.2, -0.1), "pe_d": Vector3(0.36, 0.12, 0.05), "pe_e": Vector3(-0.36, 0.12, -0.05), "dedos_d": -0.4, "dedos_e": -0.4 }],
		"volta": { "quadril": Vector3(0, -0.42, 0), "corpo": Vector3(0, 1.3, 0), "tronco": Vector3(-0.4, -0.5, 0), "cabeca": Vector3(0.2, -0.7, 0), "mao_d": Vector3(0.9, 1.1, 0.1), "mao_e": Vector3(-0.8, 0.85, -0.2), "pe_d": Vector3(0.46, 0.12, 0.05), "pe_e": Vector3(-0.46, 0.12, -0.05), "dedos_d": -0.4, "dedos_e": -0.4 },
	},
}
