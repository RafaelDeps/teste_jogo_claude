class_name Poses
extends RefCounted
## Poses do corpo por acao, feitas a mao. Cada uma so diz o que muda em relacao ao descanso.
## Medidas a partir do pe do lutador; frente em -Z, direita em +X. Angulos em radianos.
##
## quadril: deslocamento do quadril. corpo: giro do corpo inteiro. tronco: inclina e torce so o tronco.
## cabeca: para onde olha. mao_*, pe_*: alvo de punho e tornozelo. punho_*: tamanho do punho.
## dedos_*: 0 aberta, 1 fechada; punho grande fecha a mao, e valor negativo a mantem aberta.

const DESCANSO := {
	"quadril": Vector3(0, -0.07, 0), "corpo": Vector3.ZERO, "tronco": Vector3(-0.14, -0.4, 0), "cabeca": Vector3(-0.05, 0, 0),
	"mao_e": Vector3(-0.27, 1.17, -0.4), "mao_d": Vector3(0.3, 1.05, -0.2),
	"pe_e": Vector3(-0.2, 0.12, -0.24), "pe_d": Vector3(0.24, 0.12, 0.24), "punho_e": 1.0, "punho_d": 1.0,
	"dedos_e": 0.35, "dedos_d": 0.35,
}

## Por golpe: `preparo`, uma pose por batida em `acerto`, e `volta` se a recuperacao tiver gesto proprio.
const GOLPES := {
	&"leve_1": {
		"preparo": { "tronco": Vector3(-0.05, -0.95, 0), "mao_d": Vector3(0.45, 1.15, 0.4), "mao_e": Vector3(-0.2, 1.2, -0.5) },
		"acerto": [{ "quadril": Vector3(0, -0.12, -0.16), "tronco": Vector3(-0.3, 0.75, 0), "mao_d": Vector3(0.02, 1.24, -1.25),
			"mao_e": Vector3(-0.4, 1.0, 0.2), "pe_e": Vector3(-0.22, 0.12, -0.45), "pe_d": Vector3(0.24, 0.12, 0.35), "punho_d": 1.45 }],
	},
	&"leve_2": {
		"preparo": { "tronco": Vector3(-0.05, 0.85, 0), "mao_e": Vector3(-0.5, 1.1, 0.4), "mao_d": Vector3(0.25, 1.2, -0.45) },
		"acerto": [{ "quadril": Vector3(0, -0.14, -0.2), "tronco": Vector3(-0.28, -0.85, 0.1), "mao_e": Vector3(0.0, 1.2, -1.3),
			"mao_d": Vector3(0.42, 1.0, 0.2), "pe_d": Vector3(0.22, 0.12, -0.4), "pe_e": Vector3(-0.24, 0.12, 0.35), "punho_e": 1.5 }],
	},
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.26, 0), "tronco": Vector3(-0.35, -0.8, 0), "mao_d": Vector3(0.4, 0.6, 0.25) },
		"acerto": [{ "quadril": Vector3(0, 0.1, -0.15), "tronco": Vector3(0.25, 0.7, 0), "cabeca": Vector3(0.3, 0, 0),
			"mao_d": Vector3(0.05, 1.9, -0.85), "mao_e": Vector3(-0.45, 0.9, 0.2), "pe_d": Vector3(0.2, 0.3, 0.1), "punho_d": 1.55 }],
	},
	&"leve_4": {
		"preparo": { "corpo": Vector3(0, 1.0, 0), "tronco": Vector3(-0.2, 0.5, 0), "pe_d": Vector3(0.3, 0.55, 0.35),
			"mao_e": Vector3(-0.5, 1.2, 0.2), "mao_d": Vector3(0.5, 1.2, 0.1) },
		"acerto": [{ "corpo": Vector3(0.15, -0.35, 0), "tronco": Vector3(0.4, -0.5, 0), "pe_d": Vector3(0.05, 1.2, -1.15),
			"mao_e": Vector3(-0.55, 1.1, 0.35), "mao_d": Vector3(0.5, 0.95, 0.4), "quadril": Vector3(0, 0.03, -0.1) }],
	},
	&"pesado": {
		"preparo": { "quadril": Vector3(0, 0.03, 0.12), "tronco": Vector3(0.5, 0, 0), "cabeca": Vector3(0.1, 0, 0),
			"mao_e": Vector3(-0.13, 1.95, 0.4), "mao_d": Vector3(0.13, 1.95, 0.4), "pe_e": Vector3(-0.22, 0.4, -0.35),
			"punho_e": 1.3, "punho_d": 1.3 },
		"acerto": [{ "quadril": Vector3(0, -0.32, -0.25), "tronco": Vector3(-0.95, 0, 0), "cabeca": Vector3(-0.2, 0, 0),
			"mao_e": Vector3(-0.13, 0.75, -1.2), "mao_d": Vector3(0.13, 0.75, -1.2), "pe_e": Vector3(-0.25, 0.12, -0.6),
			"pe_d": Vector3(0.25, 0.12, 0.45), "punho_e": 1.8, "punho_d": 1.8 }],
	},
	&"aereo": {
		"preparo": { "corpo": Vector3(0.5, 0, 0), "pe_d": Vector3(0.18, 0.7, 0.1), "pe_e": Vector3(-0.18, 0.6, 0.1) },
		"acerto": [{ "corpo": Vector3(0.45, 0.2, 0.2), "tronco": Vector3(-0.3, 0.3, 0), "pe_d": Vector3(0.05, 0.1, -0.75),
			"pe_e": Vector3(-0.2, 0.55, 0.05), "mao_e": Vector3(-0.6, 1.4, 0.2), "mao_d": Vector3(0.55, 1.45, 0.3) }],
	},
	&"fogo": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.12), "tronco": Vector3(-0.1, -1.2, 0), "mao_d": Vector3(0.48, 0.95, 0.35),
			"mao_e": Vector3(0.25, 1.1, 0.1), "punho_d": 1.5 },
		"acerto": [{ "quadril": Vector3(0, -0.22, -0.3), "tronco": Vector3(-0.35, 0.95, 0), "mao_d": Vector3(0.0, 1.15, -1.15),
			"mao_e": Vector3(-0.5, 1.15, 0.45), "pe_e": Vector3(-0.25, 0.12, -0.6), "pe_d": Vector3(0.25, 0.12, 0.5), "punho_d": 1.8 }],
	},
	&"agua": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.1), "tronco": Vector3(0.25, 1.1, 0), "mao_e": Vector3(-0.55, 1.75, 0.5),
			"mao_d": Vector3(0.3, 1.15, -0.45), "punho_e": 1.4 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.2), "tronco": Vector3(-0.4, -0.9, 0), "mao_e": Vector3(0.05, 1.15, -1.2),
			"mao_d": Vector3(0.5, 1.0, 0.35), "pe_e": Vector3(-0.22, 0.12, -0.5), "punho_e": 1.5 }],
		"volta": { "quadril": Vector3(0, -0.22, 0.25), "tronco": Vector3(0.2, 1.0, 0), "mao_e": Vector3(-0.45, 1.0, 0.45),
			"mao_d": Vector3(0.2, 1.1, -0.3), "punho_e": 1.3 },
	},
	&"terra": {
		"preparo": { "quadril": Vector3(0, 0.05, 0.05), "tronco": Vector3(0.25, 0, 0), "pe_d": Vector3(0.25, 0.75, -0.25),
			"mao_e": Vector3(-0.5, 1.7, -0.1), "mao_d": Vector3(0.5, 1.7, -0.1), "punho_e": 1.3, "punho_d": 1.3 },
		"acerto": [{ "quadril": Vector3(0, -0.36, -0.05), "tronco": Vector3(-0.35, 0, 0), "cabeca": Vector3(0.1, 0, 0),
			"pe_d": Vector3(0.38, 0.12, -0.3), "pe_e": Vector3(-0.38, 0.12, 0.1), "mao_e": Vector3(-0.5, 0.6, -0.55),
			"mao_d": Vector3(0.5, 0.6, -0.55), "punho_e": 1.4, "punho_d": 1.4 }],
		"volta": { "quadril": Vector3(0, -0.1, 0), "tronco": Vector3(0.2, 0, 0), "mao_e": Vector3(-0.42, 1.75, -0.5),
			"mao_d": Vector3(0.42, 1.75, -0.5) },
	},
	&"quatro_elementos": {
		"preparo": { "quadril": Vector3(0, 0.45, 0), "tronco": Vector3(0.3, 0, 0), "cabeca": Vector3(0.3, 0, 0),
			"mao_e": Vector3(-0.75, 2.0, 0), "mao_d": Vector3(0.75, 2.0, 0), "pe_e": Vector3(-0.15, 0.55, 0.1),
			"pe_d": Vector3(0.15, 0.7, 0.05), "punho_e": 1.5, "punho_d": 1.5 },
		"acerto": [
			{ "quadril": Vector3(0, 0.3, -0.2), "tronco": Vector3(-0.35, 0.95, 0), "mao_d": Vector3(0.0, 1.5, -1.15),
				"mao_e": Vector3(-0.6, 1.5, 0.4), "pe_e": Vector3(-0.2, 0.5, 0.2), "pe_d": Vector3(0.2, 0.35, 0.3), "punho_d": 2.0 },
			{ "quadril": Vector3(0, 0.3, -0.2), "tronco": Vector3(-0.35, -0.95, 0), "mao_e": Vector3(0.0, 1.5, -1.15),
				"mao_d": Vector3(0.6, 1.5, 0.4), "pe_e": Vector3(-0.2, 0.35, 0.3), "pe_d": Vector3(0.2, 0.5, 0.2), "punho_e": 2.0 },
			{ "quadril": Vector3(0, -0.36, 0), "tronco": Vector3(-0.4, 0, 0), "pe_d": Vector3(0.42, 0.12, -0.3),
				"pe_e": Vector3(-0.42, 0.12, 0.1), "mao_e": Vector3(-0.55, 0.55, -0.5), "mao_d": Vector3(0.55, 0.55, -0.5) },
			{ "quadril": Vector3(0, 0.1, -0.3), "tronco": Vector3(-0.5, 0, 0), "mao_e": Vector3(-0.12, 1.3, -1.2),
				"mao_d": Vector3(0.12, 1.3, -1.2), "pe_e": Vector3(-0.2, 0.12, -0.5), "pe_d": Vector3(0.22, 0.12, 0.5),
				"punho_e": 1.9, "punho_d": 1.9 },
		],
	},
	&"rajada": {
		"preparo": { "tronco": Vector3(0.05, -0.8, 0), "mao_d": Vector3(0.45, 1.35, 0.25), "mao_e": Vector3(-0.2, 1.25, -0.45), "punho_d": 1.3 },
		"acerto": [
			{ "quadril": Vector3(0, -0.12, 0.05), "tronco": Vector3(0.05, 0.6, 0), "mao_d": Vector3(-0.15, 1.3, -1.0), "mao_e": Vector3(-0.4, 1.1, 0.1), "punho_d": 1.4 },
			{ "quadril": Vector3(0, -0.12, 0.05), "tronco": Vector3(0.05, 0.4, 0), "mao_d": Vector3(0.05, 1.4, -1.05), "mao_e": Vector3(-0.4, 1.1, 0.1), "punho_d": 1.5 },
			{ "quadril": Vector3(0, -0.12, 0.05), "tronco": Vector3(0.05, 0.2, 0), "mao_d": Vector3(0.22, 1.3, -1.0), "mao_e": Vector3(-0.4, 1.1, 0.1), "punho_d": 1.4 },
		],
	},
	&"lata": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.12), "tronco": Vector3(0.45, -0.9, 0), "mao_d": Vector3(0.4, 1.8, 0.5),
			"mao_e": Vector3(-0.25, 1.45, -0.6), "pe_e": Vector3(-0.2, 0.45, -0.4), "punho_d": 1.2 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.2), "tronco": Vector3(-0.5, 0.8, 0), "mao_d": Vector3(0.0, 1.0, -1.05),
			"mao_e": Vector3(-0.5, 1.0, 0.4), "pe_e": Vector3(-0.22, 0.12, -0.5), "pe_d": Vector3(0.25, 0.3, 0.45) }],
	},
	&"mergulho": {
		"preparo": { "quadril": Vector3(0, 0.25, 0), "corpo": Vector3(-1.4, 0, 0), "mao_e": Vector3(-0.12, 2.0, 0), "mao_d": Vector3(0.12, 2.0, 0),
			"pe_e": Vector3(-0.15, 0.3, 0.1), "pe_d": Vector3(0.15, 0.15, 0.1) },
		"acerto": [{ "quadril": Vector3(0, 0.25, -0.1), "tronco": Vector3(0.35, 0.8, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.05, 2.2, -0.4),
			"mao_e": Vector3(-0.5, 0.9, 0.3), "pe_e": Vector3(-0.18, 0.55, -0.2), "pe_d": Vector3(0.15, 0.25, 0.15), "punho_d": 1.9 }],
	},
	&"explosao_tinta": {
		"preparo": { "quadril": Vector3(0, 0.3, 0), "tronco": Vector3(0.4, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_e": Vector3(-0.35, 2.15, 0.15),
			"mao_d": Vector3(0.35, 2.15, 0.15), "pe_e": Vector3(-0.18, 0.45, 0.1), "pe_d": Vector3(0.18, 0.6, 0.0), "punho_e": 1.6, "punho_d": 1.6 },
		"acerto": [{ "quadril": Vector3(0, -0.42, 0), "tronco": Vector3(-0.9, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_e": Vector3(-0.3, 0.25, -0.65),
			"mao_d": Vector3(0.3, 0.25, -0.65), "pe_e": Vector3(-0.4, 0.12, 0.05), "pe_d": Vector3(0.4, 0.12, 0.15), "punho_e": 1.8, "punho_d": 1.8 }],
	},
	# Lanca por cima do ombro, como quem caca.
	&"lanca_osso": {
		"preparo": { "quadril": Vector3(0, -0.06, 0.16), "tronco": Vector3(0.2, -1.05, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.42, 1.62, 0.45),
			"mao_e": Vector3(-0.15, 1.35, -0.75), "pe_e": Vector3(-0.2, 0.3, -0.45), "pe_d": Vector3(0.25, 0.12, 0.35), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.28), "tronco": Vector3(-0.55, 0.9, 0), "mao_d": Vector3(0.05, 1.05, -1.2), "mao_e": Vector3(-0.5, 0.95, 0.45),
			"pe_e": Vector3(-0.22, 0.12, -0.6), "pe_d": Vector3(0.25, 0.25, 0.5), "dedos_d": -0.4 }],
	},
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
	# Bracos abertos de urso, e fecham na frente.
	&"agarrao": {
		"preparo": { "quadril": Vector3(0, -0.24, 0.08), "tronco": Vector3(-0.2, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_e": Vector3(-0.95, 1.2, -0.2), "mao_d": Vector3(0.95, 1.2, -0.2),
			"pe_e": Vector3(-0.32, 0.12, -0.3), "pe_d": Vector3(0.34, 0.12, 0.3), "dedos_e": -0.8, "dedos_d": -0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.28, -0.25), "tronco": Vector3(-0.45, 0, 0), "cabeca": Vector3(0.25, 0, 0), "mao_e": Vector3(-0.2, 1.08, -0.92), "mao_d": Vector3(0.2, 1.08, -0.92),
			"pe_e": Vector3(-0.32, 0.12, -0.5), "pe_d": Vector3(0.32, 0.12, 0.42), "dedos_e": 0.5, "dedos_d": 0.5 }],
	},
	# O outro no alto da cabeca, as duas maos por baixo; depois o corpo todo joga.
	&"arremesso": {
		"preparo": { "quadril": Vector3(0, -0.06, 0), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(0.12, 0, 0), "mao_e": Vector3(-0.42, 2.1, -0.02), "mao_d": Vector3(0.42, 2.1, -0.02),
			"pe_e": Vector3(-0.32, 0.12, -0.1), "pe_d": Vector3(0.32, 0.12, 0.12), "dedos_e": -0.2, "dedos_d": -0.2 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.3), "tronco": Vector3(-0.75, 0, 0), "cabeca": Vector3(0.45, 0, 0), "mao_e": Vector3(-0.3, 1.2, -1.1), "mao_d": Vector3(0.3, 1.2, -1.1),
			"pe_e": Vector3(-0.28, 0.12, -0.62), "pe_d": Vector3(0.3, 0.2, 0.55), "dedos_e": -0.9, "dedos_d": -0.9 }],
	},
	# Raspa o pe como touro e vai de ombro.
	&"investida": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.2), "tronco": Vector3(-0.6, -0.35, 0), "cabeca": Vector3(0.45, 0.2, 0), "mao_e": Vector3(-0.45, 0.8, -0.35), "mao_d": Vector3(0.45, 0.95, 0.35),
			"pe_e": Vector3(-0.25, 0.12, -0.35), "pe_d": Vector3(0.25, 0.3, 0.55), "dedos_e": 0.9, "dedos_d": 0.9 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.1), "tronco": Vector3(-0.75, -0.6, 0), "cabeca": Vector3(0.45, 0.45, 0), "mao_e": Vector3(-0.25, 1.05, -0.55), "mao_d": Vector3(0.5, 1.0, 0.25),
			"dedos_e": 0.9, "dedos_d": 0.9 }],
		"corre": true,
	},
	# Agacha, sobe com os joelhos no peito e cai com os dois pes.
	&"pisao": {
		"preparo": { "quadril": Vector3(0, -0.45, 0.05), "tronco": Vector3(-0.55, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_e": Vector3(-0.5, 0.75, 0.45), "mao_d": Vector3(0.5, 0.75, 0.45),
			"pe_e": Vector3(-0.3, 0.12, -0.1), "pe_d": Vector3(0.3, 0.12, 0.1) },
		"acerto": [{ "quadril": Vector3(0, 0.05, 0), "tronco": Vector3(-0.35, 0, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_e": Vector3(-0.75, 1.85, 0.05), "mao_d": Vector3(0.75, 1.85, 0.05),
			"pe_e": Vector3(-0.22, 0.42, -0.3), "pe_d": Vector3(0.22, 0.42, -0.3), "punho_e": 1.2, "punho_d": 1.2 }],
		"volta": { "quadril": Vector3(0, -0.46, 0.05), "tronco": Vector3(-0.6, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_e": Vector3(-0.6, 0.55, -0.35), "mao_d": Vector3(0.6, 0.55, -0.35),
			"pe_e": Vector3(-0.42, 0.12, -0.12), "pe_d": Vector3(0.42, 0.12, 0.05), "punho_e": 1.3, "punho_d": 1.3 },
	},
	# Chama a plateia; abraca o outro de cabeca para baixo, sobe, e cai sentada.
	&"cravada": {
		"preparo": { "quadril": Vector3(0, -0.02, 0), "tronco": Vector3(0.25, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_e": Vector3(-0.85, 1.75, -0.05), "mao_d": Vector3(0.85, 1.75, -0.05),
			"pe_e": Vector3(-0.3, 0.12, -0.12), "pe_d": Vector3(0.3, 0.12, 0.12), "dedos_e": -0.8, "dedos_d": -0.8 },
		"acerto": [{ "quadril": Vector3(0, 0, 0), "tronco": Vector3(0.12, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_e": Vector3(-0.2, 1.12, -0.72), "mao_d": Vector3(0.2, 1.12, -0.72),
			"pe_e": Vector3(-0.2, 0.2, 0.2), "pe_d": Vector3(0.2, 0.32, 0.1), "dedos_e": 0.7, "dedos_d": 0.7 }],
		"momentos": [[0.72, { "quadril": Vector3(0, -0.2, 0.1), "tronco": Vector3(-0.2, 0, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_e": Vector3(-0.2, 1.05, -0.68), "mao_d": Vector3(0.2, 1.05, -0.68),
			"pe_e": Vector3(-0.42, 0.45, -0.55), "pe_d": Vector3(0.42, 0.45, -0.55), "dedos_e": 0.7, "dedos_d": 0.7 }],
			[0.88, { "quadril": Vector3(0, -0.52, 0.12), "tronco": Vector3(-0.3, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_e": Vector3(-0.35, 0.6, -0.6), "mao_d": Vector3(0.35, 0.6, -0.6),
			"pe_e": Vector3(-0.48, 0.12, -0.5), "pe_d": Vector3(0.48, 0.12, -0.5) }]],
		"volta": { "quadril": Vector3(0, -0.3, 0.1), "tronco": Vector3(-0.1, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_e": Vector3(-0.8, 1.5, -0.1), "mao_d": Vector3(0.8, 1.5, -0.1),
			"pe_e": Vector3(-0.38, 0.12, -0.3), "pe_d": Vector3(0.38, 0.12, 0.2), "dedos_e": -0.8, "dedos_d": -0.8 },
	},
	# Arremesso de dardo, de braco esticado e corpo de lado.
	&"seringa": {
		"preparo": { "quadril": Vector3(0, -0.06, 0.1), "tronco": Vector3(0.12, -0.9, 0), "cabeca": Vector3(0, 0.8, 0), "mao_d": Vector3(0.42, 1.55, 0.25), "mao_e": Vector3(-0.2, 1.35, -0.7),
			"pe_e": Vector3(-0.15, 0.12, -0.3), "pe_d": Vector3(0.2, 0.12, 0.35), "dedos_d": 0.8, "dedos_e": -0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.14, -0.22), "tronco": Vector3(-0.3, 0.8, 0), "cabeca": Vector3(0.1, -0.6, 0), "mao_d": Vector3(0.05, 1.4, -1.12), "mao_e": Vector3(-0.5, 0.95, 0.3),
			"pe_e": Vector3(-0.15, 0.12, -0.5), "pe_d": Vector3(0.2, 0.28, 0.5), "dedos_d": -0.5 }],
	},
	# Por baixo, como quem solta um brinde.
	&"frasco": {
		"preparo": { "quadril": Vector3(0, -0.16, 0.08), "tronco": Vector3(-0.15, -0.7, 0), "cabeca": Vector3(0.1, 0.6, 0), "mao_d": Vector3(0.5, 0.75, 0.45), "mao_e": Vector3(-0.35, 1.3, -0.5),
			"pe_e": Vector3(-0.18, 0.12, -0.35), "pe_d": Vector3(0.2, 0.12, 0.3), "dedos_d": 0.7 },
		"acerto": [{ "quadril": Vector3(0, 0.0, -0.12), "tronco": Vector3(0.12, 0.4, 0), "cabeca": Vector3(0.15, -0.3, 0), "mao_d": Vector3(0.15, 1.75, -0.85), "mao_e": Vector3(-0.55, 1.0, 0.25),
			"pe_e": Vector3(-0.15, 0.12, -0.4), "pe_d": Vector3(0.2, 0.25, 0.4), "dedos_d": -0.6 }],
	},
	# Crava a seringa na coxa e joga a cabeca para tras.
	&"adrenalina": {
		"preparo": { "quadril": Vector3(0, -0.08, 0), "tronco": Vector3(-0.15, 0.2, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_d": Vector3(0.45, 1.6, -0.25), "mao_e": Vector3(-0.45, 1.0, -0.2),
			"pe_e": Vector3(-0.2, 0.12, -0.15), "pe_d": Vector3(0.2, 0.12, 0.15), "dedos_d": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.18, 0), "tronco": Vector3(0.2, 0.1, 0), "cabeca": Vector3(0.45, 0, 0), "mao_d": Vector3(0.24, 0.88, -0.24), "mao_e": Vector3(-0.7, 1.15, 0.15),
			"pe_e": Vector3(-0.3, 0.12, -0.2), "pe_d": Vector3(0.28, 0.12, 0.15), "dedos_d": 1.0, "dedos_e": -0.6 }],
	},
	# Abre a valvula das costas; o gas sai com os bracos abertos, e a mao fechada estoura todo o veneno.
	&"overdose": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.05), "tronco": Vector3(-0.45, 0.3, 0), "cabeca": Vector3(0.35, -0.2, 0), "mao_d": Vector3(0.3, 1.5, 0.3), "mao_e": Vector3(-0.35, 1.0, -0.45),
			"pe_e": Vector3(-0.24, 0.12, -0.25), "pe_d": Vector3(0.24, 0.12, 0.25), "dedos_e": -0.4 },
		"acerto": [
			{ "quadril": Vector3(0, -0.05, 0), "tronco": Vector3(0.3, 0, 0), "cabeca": Vector3(0.25, 0, 0), "mao_e": Vector3(-0.8, 1.6, -0.1), "mao_d": Vector3(0.8, 1.6, -0.1), "pe_e": Vector3(-0.28, 0.12, -0.1), "pe_d": Vector3(0.28, 0.12, 0.1), "dedos_e": -0.8, "dedos_d": -0.8 },
			{ "quadril": Vector3(0, -0.12, -0.1), "tronco": Vector3(-0.1, 0.4, 0), "cabeca": Vector3(0.05, -0.3, 0), "mao_d": Vector3(0.12, 1.5, -0.85), "mao_e": Vector3(-0.5, 0.95, 0.25), "pe_e": Vector3(-0.2, 0.12, -0.35), "pe_d": Vector3(0.24, 0.12, 0.25), "dedos_d": 1.0 },
		],
	},
	# Agacha de lado e a perna varre rente ao chao, com as maos apoiadas atras.
	&"rasteira": {
		"preparo": { "corpo": Vector3(0, 1.2, 0), "quadril": Vector3(0, -0.42, 0.05), "tronco": Vector3(-0.5, 0.3, 0), "cabeca": Vector3(0.3, -0.8, 0), "mao_e": Vector3(-0.35, 0.4, -0.5), "mao_d": Vector3(0.5, 0.35, 0.3),
			"pe_e": Vector3(-0.2, 0.12, -0.1), "pe_d": Vector3(0.45, 0.13, 0.55), "dedos_e": -0.4, "dedos_d": -0.4 },
		"acerto": [{ "corpo": Vector3(0, -0.45, 0), "quadril": Vector3(0, -0.5, -0.1), "tronco": Vector3(0.35, -0.3, 0), "cabeca": Vector3(-0.2, 0.6, 0), "mao_e": Vector3(-0.5, 0.18, 0.4), "mao_d": Vector3(0.5, 0.18, 0.45),
			"pe_e": Vector3(-0.25, 0.12, 0.05), "pe_d": Vector3(0.1, 0.13, -1.35), "dedos_e": -0.6, "dedos_d": -0.6 }],
	},
	# Estrela de lado, no rumo pedido; `gira` da a volta inteira durante o golpe, e ele sai dela chutando.
	&"au": {
		"preparo": { "corpo": Vector3(0, 0.9, 0), "tronco": Vector3(-0.1, 0, -0.35), "cabeca": Vector3(0, -0.5, 0), "mao_e": Vector3(-0.25, 1.95, 0), "mao_d": Vector3(0.45, 1.7, 0), "pe_e": Vector3(-0.35, 0.3, 0), "pe_d": Vector3(0.35, 0.12, 0), "dedos_e": -0.6, "dedos_d": -0.6 },
		"acerto": [{ "corpo": Vector3(0, PI / 2, 0), "quadril": Vector3(0, 0.0, 0), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(0.35, 0, 0), "mao_e": Vector3(-0.32, 1.9, 0), "mao_d": Vector3(0.32, 1.9, 0),
			"pe_e": Vector3(-0.62, 0.3, 0), "pe_d": Vector3(0.62, 0.3, 0), "dedos_e": -0.6, "dedos_d": -0.6 }],
		"gira": Vector3(0, 0, -TAU), "sobe": 0.06,
		"volta": { "corpo": Vector3(0, -0.4, 0), "quadril": Vector3(0, 0.02, -0.08), "tronco": Vector3(0.35, -0.4, 0.15), "cabeca": Vector3(-0.2, 0.3, 0), "pe_d": Vector3(0.05, 1.3, -1.2), "mao_e": Vector3(-0.7, 1.2, 0.1), "mao_d": Vector3(0.65, 1.1, 0.35) },
	},
	&"au_chute": { "preparo": { "corpo": Vector3(0, 0.5, 0), "pe_d": Vector3(0.25, 0.6, 0.1) }, "acerto": [{ "corpo": Vector3(0, -0.4, 0), "quadril": Vector3(0, 0.02, -0.08), "tronco": Vector3(0.35, -0.4, 0.15), "cabeca": Vector3(-0.2, 0.3, 0), "pe_d": Vector3(0.05, 1.3, -1.2), "mao_e": Vector3(-0.7, 1.2, 0.1), "mao_d": Vector3(0.65, 1.1, 0.35) }] },
	# De costas, maos no chao, e o calcanhar vem por cima.
	&"meia_lua": {
		"preparo": { "corpo": Vector3(0, 1.7, 0), "quadril": Vector3(0, -0.2, 0), "tronco": Vector3(-1.1, 0.2, 0), "cabeca": Vector3(0.2, -0.6, 0), "mao_e": Vector3(-0.25, 0.3, -0.55), "mao_d": Vector3(0.3, 0.35, -0.5),
			"pe_e": Vector3(-0.2, 0.12, 0.0), "pe_d": Vector3(0.35, 0.2, 0.65), "dedos_e": -0.5, "dedos_d": -0.5 },
		"acerto": [{ "corpo": Vector3(0, 2.95, 0), "quadril": Vector3(0, -0.24, -0.18), "tronco": Vector3(-1.95, 0, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_e": Vector3(-0.25, 0.16, -0.55), "mao_d": Vector3(0.25, 0.16, -0.55), "pe_e": Vector3(-0.15, 0.12, 0.0), "pe_d": Vector3(0.08, 1.25, 1.2), "dedos_e": -0.6, "dedos_d": -0.6 }],
	},
	# Abre os bracos para a roda; depois ginga, e chuta quando cada marca fecha.
	&"roda": {
		"preparo": { "quadril": Vector3(0, -0.04, 0), "tronco": Vector3(0.22, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_e": Vector3(-0.85, 1.55, -0.05), "mao_d": Vector3(0.85, 1.55, -0.05), "pe_e": Vector3(-0.3, 0.12, -0.05), "pe_d": Vector3(0.3, 0.12, 0.05), "dedos_e": -0.6, "dedos_d": -0.6 },
		"acerto": [{ "quadril": Vector3(-0.15, -0.24, 0), "tronco": Vector3(-0.35, 0.5, 0), "cabeca": Vector3(0.1, -0.4, 0), "mao_e": Vector3(-0.15, 1.25, -0.5), "mao_d": Vector3(0.7, 0.95, 0.3), "pe_e": Vector3(-0.32, 0.12, -0.1), "pe_d": Vector3(0.25, 0.12, 0.62) }, { "quadril": Vector3(0.15, -0.24, 0), "tronco": Vector3(-0.35, -0.5, 0), "cabeca": Vector3(0.1, 0.4, 0), "mao_d": Vector3(0.15, 1.25, -0.5), "mao_e": Vector3(-0.7, 0.95, 0.3), "pe_d": Vector3(0.32, 0.12, -0.1), "pe_e": Vector3(-0.25, 0.12, 0.62) }],
		"momentos": [
			[0.11, { "quadril": Vector3(0, -0.02, -0.12), "tronco": Vector3(0.5, 0.1, 0), "cabeca": Vector3(-0.4, 0, 0), "pe_d": Vector3(0.05, 1.2, -1.15), "mao_e": Vector3(-0.5, 1.2, -0.3), "mao_d": Vector3(0.55, 1.0, 0.25) }],
			[0.2, { "quadril": Vector3(0.15, -0.24, 0), "tronco": Vector3(-0.35, -0.5, 0), "cabeca": Vector3(0.1, 0.4, 0), "mao_d": Vector3(0.15, 1.25, -0.5), "mao_e": Vector3(-0.7, 0.95, 0.3), "pe_d": Vector3(0.32, 0.12, -0.1), "pe_e": Vector3(-0.25, 0.12, 0.62) }],
			[0.395, { "corpo": Vector3(0, 0.55, 0.12), "quadril": Vector3(0, 0.02, -0.08), "tronco": Vector3(0.45, -0.3, 0.1), "cabeca": Vector3(-0.3, 0, 0), "pe_e": Vector3(-0.02, 1.35, -1.15), "mao_e": Vector3(-0.6, 1.0, 0.3), "mao_d": Vector3(0.5, 1.25, -0.2) }],
			[0.49, { "quadril": Vector3(-0.15, -0.24, 0), "tronco": Vector3(-0.35, 0.5, 0), "cabeca": Vector3(0.1, -0.4, 0), "mao_e": Vector3(-0.15, 1.25, -0.5), "mao_d": Vector3(0.7, 0.95, 0.3), "pe_e": Vector3(-0.32, 0.12, -0.1), "pe_d": Vector3(0.25, 0.12, 0.62) }],
			[0.68, { "corpo": Vector3(0, 2.95, 0), "quadril": Vector3(0, -0.24, -0.18), "tronco": Vector3(-1.95, 0, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_e": Vector3(-0.25, 0.16, -0.55), "mao_d": Vector3(0.25, 0.16, -0.55), "pe_e": Vector3(-0.15, 0.12, 0.0), "pe_d": Vector3(0.08, 1.25, 1.2), "dedos_e": -0.6, "dedos_d": -0.6 }],
			[0.78, { "quadril": Vector3(0.15, -0.24, 0), "tronco": Vector3(-0.35, -0.5, 0), "cabeca": Vector3(0.1, 0.4, 0), "mao_d": Vector3(0.15, 1.25, -0.5), "mao_e": Vector3(-0.7, 0.95, 0.3), "pe_d": Vector3(0.32, 0.12, -0.1), "pe_e": Vector3(-0.25, 0.12, 0.62) }],
			[0.965, { "corpo": Vector3(0, -0.4, 0), "quadril": Vector3(0, 0.02, -0.08), "tronco": Vector3(0.35, -0.4, 0.15), "cabeca": Vector3(-0.2, 0.3, 0), "pe_d": Vector3(0.05, 1.3, -1.2), "mao_e": Vector3(-0.7, 1.2, 0.1), "mao_d": Vector3(0.65, 1.1, 0.35) }],
		],
	},
	# A porta gruda no ima atras do corpo, e o braco pesado roda com ela para a frente.
	&"porta": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.14), "tronco": Vector3(0.05, -1.15, 0), "cabeca": Vector3(0, 0.8, 0), "mao_d": Vector3(0.78, 1.15, 0.42), "mao_e": Vector3(-0.3, 1.25, -0.6),
			"pe_e": Vector3(-0.28, 0.25, -0.35), "pe_d": Vector3(0.32, 0.12, 0.32), "dedos_e": -0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.25), "tronco": Vector3(-0.35, 0.95, 0), "cabeca": Vector3(0.1, -0.6, 0), "mao_d": Vector3(0.0, 1.2, -1.1), "mao_e": Vector3(-0.7, 1.05, 0.4),
			"pe_e": Vector3(-0.3, 0.12, -0.6), "pe_d": Vector3(0.32, 0.12, 0.5) }],
	},
	# Estica o ima, finca os pes e puxa com a barriga para tras.
	&"ima": {
		"preparo": { "quadril": Vector3(0, -0.14, 0), "tronco": Vector3(-0.2, 0.4, 0), "cabeca": Vector3(0.05, -0.3, 0), "mao_d": Vector3(0.16, 1.3, -1.0), "mao_e": Vector3(-0.15, 1.2, -0.45),
			"pe_e": Vector3(-0.32, 0.12, -0.4), "pe_d": Vector3(0.34, 0.12, 0.3), "dedos_e": 0.5 },
		"acerto": [{ "quadril": Vector3(0, -0.28, 0.25), "tronco": Vector3(0.35, -0.25, 0), "cabeca": Vector3(-0.2, 0.2, 0), "mao_d": Vector3(0.32, 1.28, -0.75), "mao_e": Vector3(0.05, 1.15, -0.5),
			"pe_e": Vector3(-0.34, 0.12, -0.5), "pe_d": Vector3(0.36, 0.12, 0.4), "dedos_e": 0.9 }],
	},
	# Ima no alto, chamando; depois bate no peito, fechado.
	&"blindagem": {
		"preparo": { "quadril": Vector3(0, -0.02, 0), "tronco": Vector3(0.2, -0.2, 0), "cabeca": Vector3(0.35, 0, 0), "mao_d": Vector3(0.4, 1.95, -0.1), "mao_e": Vector3(-0.6, 1.0, 0.1),
			"pe_e": Vector3(-0.3, 0.12, -0.12), "pe_d": Vector3(0.32, 0.12, 0.12) },
		"acerto": [{ "quadril": Vector3(0, -0.24, 0), "tronco": Vector3(-0.3, 0.1, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_d": Vector3(0.12, 1.2, -0.66), "mao_e": Vector3(-0.4, 1.0, -0.5),
			"pe_e": Vector3(-0.38, 0.12, -0.2), "pe_d": Vector3(0.4, 0.12, 0.15), "dedos_e": 1.0 }],
	},
	# Assobia para o guindaste de braco erguido, e desce o braco: solta.
	&"prensa": {
		"preparo": { "quadril": Vector3(0, 0, 0), "tronco": Vector3(0.3, 0.1, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.45, 2.05, -0.15), "mao_e": Vector3(-0.1, 1.5, -0.42),
			"pe_e": Vector3(-0.28, 0.12, -0.12), "pe_d": Vector3(0.3, 0.12, 0.12), "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.34, -0.1), "tronco": Vector3(-0.6, 0.35, 0), "cabeca": Vector3(0.45, -0.2, 0), "mao_d": Vector3(0.3, 0.7, -0.85), "mao_e": Vector3(-0.7, 1.15, 0.3),
			"pe_e": Vector3(-0.35, 0.12, -0.35), "pe_d": Vector3(0.36, 0.12, 0.35), "dedos_e": -0.4 }],
	},
	# Raspa uma roda no chao ate acender, e sai deslizando.
	&"rastro": {
		"preparo": { "quadril": Vector3(0, -0.26, 0.05), "tronco": Vector3(-0.45, -0.5, 0), "cabeca": Vector3(0.2, 0.4, 0), "mao_e": Vector3(-0.5, 1.05, -0.45), "mao_d": Vector3(0.6, 0.95, 0.4),
			"pe_e": Vector3(-0.15, 0.12, -0.15), "pe_d": Vector3(0.5, 0.12, 0.55) },
		"acerto": [{ "quadril": Vector3(0, -0.22, -0.1), "tronco": Vector3(-0.5, 0.5, 0), "cabeca": Vector3(0.25, -0.4, 0), "mao_e": Vector3(-0.6, 1.0, 0.45), "mao_d": Vector3(0.4, 1.15, -0.5),
			"pe_e": Vector3(-0.2, 0.12, 0.4), "pe_d": Vector3(0.18, 0.3, -0.45) }],
	},
	# Puxa a caixa por cima do ombro e arremessa com o corpo todo.
	&"encomenda": {
		"preparo": { "quadril": Vector3(0, -0.1, 0.12), "tronco": Vector3(0.3, -0.9, 0), "cabeca": Vector3(-0.1, 0.7, 0), "mao_d": Vector3(0.45, 1.75, 0.3), "mao_e": Vector3(-0.35, 1.3, -0.6),
			"pe_e": Vector3(-0.2, 0.3, -0.4), "pe_d": Vector3(0.22, 0.12, 0.3), "dedos_d": -0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.28), "tronco": Vector3(-0.55, 0.8, 0), "cabeca": Vector3(0.25, -0.5, 0), "mao_d": Vector3(0.1, 1.25, -1.15), "mao_e": Vector3(-0.6, 1.05, 0.45),
			"pe_e": Vector3(-0.2, 0.12, -0.55), "pe_d": Vector3(0.25, 0.35, 0.6), "dedos_d": -0.8 }],
	},
	# Bate a palma no chao: aqui.
	&"atalho": {
		"preparo": { "quadril": Vector3(0, -0.1, 0), "tronco": Vector3(0.05, 0.4, 0), "mao_e": Vector3(-0.3, 1.75, -0.2), "mao_d": Vector3(0.5, 1.0, 0.2), "pe_e": Vector3(-0.2, 0.12, -0.2), "pe_d": Vector3(0.25, 0.12, 0.25) },
		"acerto": [{ "quadril": Vector3(0, -0.46, 0.02), "tronco": Vector3(-0.8, -0.3, 0), "cabeca": Vector3(0.6, 0.2, 0), "mao_e": Vector3(-0.15, 0.2, -0.5), "mao_d": Vector3(0.6, 1.1, 0.45),
			"pe_e": Vector3(-0.3, 0.12, -0.2), "pe_d": Vector3(0.45, 0.12, 0.35), "dedos_e": -0.6 }],
	},
	# Encolhe, some, e ja chega derrapando de lado com a perna esticada.
	&"retorno": {
		"preparo": { "quadril": Vector3(0, -0.34, 0.1), "tronco": Vector3(-0.6, -0.9, 0), "cabeca": Vector3(0.3, 0.8, 0), "mao_e": Vector3(0.1, 1.0, -0.4), "mao_d": Vector3(0.35, 0.85, 0.4),
			"pe_e": Vector3(-0.22, 0.12, -0.3), "pe_d": Vector3(0.22, 0.2, 0.35), "dedos_e": 1.0, "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.42, 0.05), "tronco": Vector3(-0.35, 0.9, -0.2), "cabeca": Vector3(0.1, -0.8, 0), "mao_e": Vector3(-0.75, 1.2, 0.35), "mao_d": Vector3(0.75, 1.1, -0.35),
			"pe_e": Vector3(-0.12, 0.12, 0.15), "pe_d": Vector3(0.35, 0.14, -0.7), "dedos_e": -0.4, "dedos_d": -0.4 }],
	},
	# Posicao de largada; depois cada passada corta com um patim ou com a mao.
	&"expressa": {
		"preparo": { "quadril": Vector3(0, -0.42, 0.15), "tronco": Vector3(-1.0, 0, 0), "cabeca": Vector3(0.9, 0, 0), "mao_e": Vector3(-0.22, 0.2, -0.6), "mao_d": Vector3(0.6, 1.1, 0.6),
			"pe_e": Vector3(-0.18, 0.12, -0.35), "pe_d": Vector3(0.2, 0.2, 0.7) },
		"acerto": [
			{ "quadril": Vector3(0, -0.2, -0.1), "tronco": Vector3(-0.7, 0.9, 0), "cabeca": Vector3(0.4, -0.6, 0), "mao_d": Vector3(-0.1, 1.15, -1.1), "mao_e": Vector3(-0.6, 1.0, 0.5), "pe_e": Vector3(-0.2, 0.12, -0.5), "pe_d": Vector3(0.2, 0.4, 0.65) },
			{ "corpo": Vector3(0, 0.5, 0.25), "quadril": Vector3(0, -0.1, 0), "tronco": Vector3(0.2, -0.3, 0.3), "mao_d": Vector3(0.6, 1.2, 0.3), "mao_e": Vector3(-0.6, 1.3, -0.2), "pe_d": Vector3(0.25, 0.95, -0.95), "pe_e": Vector3(-0.12, 0.12, 0.1) },
			{ "quadril": Vector3(0, -0.24, -0.1), "tronco": Vector3(-0.7, -0.9, 0), "cabeca": Vector3(0.4, 0.6, 0), "mao_e": Vector3(0.1, 1.15, -1.1), "mao_d": Vector3(0.6, 1.0, 0.5), "pe_d": Vector3(0.2, 0.12, -0.5), "pe_e": Vector3(-0.2, 0.4, 0.65) },
		],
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
	# Mao aberta para o outro; no fim arranca para tras com o corpo todo.
	&"roubo": {
		"preparo": { "quadril": Vector3(0, -0.12, -0.12), "tronco": Vector3(-0.2, 0.75, 0), "cabeca": Vector3(0.1, -0.35, 0), "mao_d": Vector3(0.1, 1.5, -1.1),
			"mao_e": Vector3(-0.5, 0.95, 0.35), "pe_e": Vector3(-0.22, 0.12, -0.4), "pe_d": Vector3(0.25, 0.12, 0.4), "punho_d": 1.7, "dedos_d": -1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.05, 0.15), "tronco": Vector3(0.25, -0.9, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.55, 1.75, 0.35),
			"mao_e": Vector3(-0.4, 1.3, -0.6), "pe_e": Vector3(-0.22, 0.12, -0.35), "pe_d": Vector3(0.25, 0.12, 0.35), "punho_d": 1.9 }],
	},
	# Sacode o dado junto da orelha e solta por baixo, de leve.
	&"dado": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.05), "tronco": Vector3(0.1, -0.7, 0), "cabeca": Vector3(0, 0.35, 0.15), "mao_d": Vector3(0.42, 1.75, 0.1),
			"mao_e": Vector3(-0.3, 1.0, -0.2), "punho_d": 1.25 },
		"acerto": [{ "quadril": Vector3(0, -0.18, -0.1), "tronco": Vector3(-0.3, 0.55, 0), "mao_d": Vector3(0.12, 1.0, -1.05),
			"mao_e": Vector3(-0.45, 1.0, 0.3), "pe_e": Vector3(-0.22, 0.12, -0.4), "pe_d": Vector3(0.24, 0.12, 0.35), "punho_d": 1.3 }],
	},
	# Braco cruzado com o leque a mostra; depois abre de uma vez.
	&"cartas": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.1), "tronco": Vector3(0.05, 0.85, 0), "cabeca": Vector3(0, -0.3, 0), "mao_d": Vector3(-0.42, 1.5, -0.35),
			"mao_e": Vector3(-0.35, 0.9, 0.3), "punho_d": 1.2 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.15), "tronco": Vector3(-0.25, -0.75, 0), "mao_d": Vector3(0.65, 1.3, -0.95),
			"mao_e": Vector3(-0.5, 1.0, 0.35), "pe_e": Vector3(-0.22, 0.12, -0.45), "pe_d": Vector3(0.24, 0.12, 0.35), "punho_d": 1.4 }],
	},
	# Mao la atras e no alto; depois varre a frente inteira.
	&"corte": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.2), "tronco": Vector3(0.2, -1.15, 0), "cabeca": Vector3(0, 0.4, 0), "mao_d": Vector3(0.7, 1.7, 0.45),
			"mao_e": Vector3(-0.1, 1.25, -0.6), "pe_d": Vector3(0.3, 0.12, 0.5), "punho_d": 1.4 },
		"acerto": [{ "quadril": Vector3(0, -0.32, -0.3), "tronco": Vector3(-0.45, 1.1, 0), "mao_d": Vector3(-0.6, 1.0, -0.85),
			"mao_e": Vector3(-0.55, 1.1, 0.4), "pe_e": Vector3(-0.28, 0.12, -0.6), "pe_d": Vector3(0.28, 0.2, 0.55), "punho_d": 1.6 }],
	},
	&"escopeta": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.05), "tronco": Vector3(-0.1, -0.35, 0), "mao_d": Vector3(0.22, 1.12, -0.3), "mao_e": Vector3(0.12, 1.1, -0.75) },
		"acerto": [{ "quadril": Vector3(0, -0.1, 0.25), "tronco": Vector3(0.45, -0.3, 0), "mao_d": Vector3(0.25, 1.4, 0.0), "mao_e": Vector3(0.1, 1.45, -0.4),
			"pe_e": Vector3(-0.22, 0.25, -0.35), "pe_d": Vector3(0.25, 0.12, 0.45) }],
	},
	&"marreta": {
		"preparo": { "quadril": Vector3(0, -0.15, 0.2), "tronco": Vector3(0.2, -1.1, 0), "mao_d": Vector3(0.5, 1.5, 0.55), "mao_e": Vector3(0.3, 1.35, 0.3) },
		"acerto": [{ "quadril": Vector3(0, -0.25, -0.25), "tronco": Vector3(-0.5, 0.9, 0), "mao_d": Vector3(-0.05, 1.05, -0.9), "mao_e": Vector3(-0.2, 1.1, -0.75),
			"pe_e": Vector3(-0.25, 0.12, -0.6), "pe_d": Vector3(0.25, 0.25, 0.55) }],
	},
	&"torreta": {
		"preparo": { "quadril": Vector3(0, 0.05, 0), "tronco": Vector3(0.3, -0.4, 0), "mao_d": Vector3(0.3, 1.95, 0.1), "mao_e": Vector3(-0.3, 1.3, -0.4), "punho_d": 1.3 },
		"acerto": [{ "quadril": Vector3(0, -0.4, -0.05), "tronco": Vector3(-0.75, 0.3, 0), "mao_d": Vector3(0.1, 0.35, -0.75), "mao_e": Vector3(-0.35, 0.8, 0.1),
			"pe_e": Vector3(-0.25, 0.12, -0.4), "pe_d": Vector3(0.25, 0.15, 0.45), "punho_d": 1.4 }],
	},
	&"todas_as_armas": {
		"preparo": { "quadril": Vector3(0, 0.02, 0), "tronco": Vector3(0.15, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_e": Vector3(0.12, 1.2, -0.32),
			"mao_d": Vector3(-0.12, 1.26, -0.36) },
		"acerto": [
			{ "quadril": Vector3(0, -0.15, 0), "tronco": Vector3(-0.2, 0.7, 0), "mao_d": Vector3(0.05, 1.4, -1.0), "mao_e": Vector3(-0.45, 1.0, 0.15), "punho_d": 1.5 },
			{ "quadril": Vector3(0, -0.12, 0.04), "tronco": Vector3(-0.12, 0.6, 0), "mao_d": Vector3(0.05, 1.5, -0.95), "mao_e": Vector3(-0.45, 1.05, 0.15), "punho_d": 1.4 },
		],
	},
}

## Golpes comuns de quem luta com espada: corta em vez de socar.
const COM_ESPADA := {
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
}
## Luta livre: tapa de mao aberta no peito, cotovelada, joelhada, bota na cara e o braco inteiro no pescoco.
const NO_RINGUE := {
	&"leve_1": {
		"preparo": { "tronco": Vector3(0.1, -1.05, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.8, 1.45, 0.35), "mao_e": Vector3(-0.2, 1.15, -0.5), "dedos_d": -0.6 },
		"acerto": [{ "quadril": Vector3(0, -0.14, -0.18), "tronco": Vector3(-0.25, 0.85, 0), "cabeca": Vector3(0, -0.4, 0), "mao_d": Vector3(-0.1, 1.22, -1.15), "mao_e": Vector3(-0.5, 1.0, 0.25),
			"pe_e": Vector3(-0.25, 0.12, -0.5), "pe_d": Vector3(0.28, 0.12, 0.38), "dedos_d": -0.4 }],
	},
	&"leve_2": {
		"preparo": { "tronco": Vector3(-0.05, 1.0, 0), "cabeca": Vector3(0, -0.4, 0), "mao_e": Vector3(-0.6, 1.4, 0.35), "mao_d": Vector3(0.3, 1.1, -0.4), "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.16, -0.22), "tronco": Vector3(-0.35, -0.95, 0), "cabeca": Vector3(0, 0.5, 0), "mao_e": Vector3(0.15, 1.3, -1.1), "mao_d": Vector3(0.5, 1.0, 0.25),
			"pe_d": Vector3(0.26, 0.12, -0.42), "pe_e": Vector3(-0.28, 0.12, 0.38), "dedos_e": 1.0 }],
	},
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.18, 0.05), "tronco": Vector3(-0.2, 0.2, 0), "mao_e": Vector3(-0.3, 1.4, -0.75), "mao_d": Vector3(0.3, 1.4, -0.75), "pe_d": Vector3(0.24, 0.2, 0.45), "dedos_e": 0.6, "dedos_d": 0.6 },
		"acerto": [{ "quadril": Vector3(0, 0.06, -0.25), "tronco": Vector3(0.2, -0.2, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_e": Vector3(-0.3, 0.95, -0.45), "mao_d": Vector3(0.35, 0.95, -0.35),
			"pe_d": Vector3(0.1, 0.75, -0.45), "pe_e": Vector3(-0.2, 0.12, 0.1), "dedos_e": 0.8, "dedos_d": 0.8 }],
	},
	&"leve_4": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.1), "tronco": Vector3(0.1, 0, 0), "pe_d": Vector3(0.18, 0.7, -0.15), "mao_e": Vector3(-0.5, 1.2, -0.3), "mao_d": Vector3(0.5, 1.2, -0.3) },
		"acerto": [{ "quadril": Vector3(0, 0.02, -0.15), "tronco": Vector3(0.55, 0, 0), "cabeca": Vector3(-0.3, 0, 0), "pe_d": Vector3(0.05, 1.3, -1.1), "pe_e": Vector3(-0.2, 0.12, 0.05),
			"mao_e": Vector3(-0.7, 1.15, 0.2), "mao_d": Vector3(0.7, 1.15, 0.25), "punho_e": 1.2, "punho_d": 1.2 }],
	},
	&"pesado": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.15), "tronco": Vector3(0.15, -1.2, 0), "cabeca": Vector3(0, 0.7, 0), "mao_d": Vector3(0.95, 1.45, 0.45), "mao_e": Vector3(-0.1, 1.2, -0.6),
			"pe_e": Vector3(-0.28, 0.25, -0.35), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.26, -0.3), "tronco": Vector3(-0.4, 0.8, 0), "cabeca": Vector3(0.1, -0.4, 0), "mao_d": Vector3(0.25, 1.3, -1.2), "mao_e": Vector3(-0.65, 1.1, 0.4),
			"pe_e": Vector3(-0.28, 0.12, -0.62), "pe_d": Vector3(0.3, 0.12, 0.5), "punho_d": 1.7, "dedos_d": 1.0 }],
	},
	&"aereo": {
		"preparo": { "tronco": Vector3(0.3, -0.6, 0), "cabeca": Vector3(-0.2, 0.3, 0), "mao_d": Vector3(0.35, 1.95, 0.1), "mao_e": Vector3(-0.6, 1.35, -0.2), "pe_d": Vector3(0.2, 0.55, 0.2), "pe_e": Vector3(-0.2, 0.5, 0.0), "dedos_d": 1.0 },
		"acerto": [{ "corpo": Vector3(-0.8, 0, 0), "quadril": Vector3(0, 0.05, -0.1), "tronco": Vector3(-0.3, 0.7, 0), "cabeca": Vector3(0.5, -0.4, 0), "mao_d": Vector3(0.1, 1.05, -0.7), "mao_e": Vector3(-0.8, 1.3, 0.25),
			"pe_d": Vector3(0.3, 0.3, 0.3), "pe_e": Vector3(-0.3, 0.4, 0.25), "punho_d": 1.4, "dedos_d": 1.0 }],
	},
}
## De patins: tapa, cotovelo, rasteira, calcanhar no queixo, chute rodado e pisao com as quatro rodas.
const NO_PATINS := {
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.05), "tronco": Vector3(-0.1, -0.8, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.5, 1.25, 0.3), "mao_e": Vector3(-0.25, 1.2, -0.45), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.18, -0.2), "tronco": Vector3(-0.35, 0.8, 0), "cabeca": Vector3(0.1, -0.5, 0), "mao_d": Vector3(0.0, 1.25, -1.1), "mao_e": Vector3(-0.5, 1.0, 0.35),
			"pe_e": Vector3(-0.18, 0.12, -0.45), "pe_d": Vector3(0.2, 0.32, 0.5), "dedos_d": 1.0 }],
	},
	&"leve_2": {
		"preparo": { "quadril": Vector3(0, -0.14, 0), "tronco": Vector3(-0.15, 0.8, 0), "cabeca": Vector3(0, -0.4, 0), "mao_e": Vector3(-0.5, 1.2, 0.3), "mao_d": Vector3(0.25, 1.2, -0.4), "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.18, -0.24), "tronco": Vector3(-0.35, -0.9, 0), "cabeca": Vector3(0.1, 0.5, 0), "mao_e": Vector3(0.05, 1.22, -1.1), "mao_d": Vector3(0.5, 1.0, 0.35),
			"pe_d": Vector3(0.18, 0.12, -0.45), "pe_e": Vector3(-0.2, 0.32, 0.5), "dedos_e": 1.0 }],
	},
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.05), "tronco": Vector3(-0.4, -0.7, 0), "cabeca": Vector3(0.2, 0.6, 0), "mao_e": Vector3(-0.3, 0.7, -0.4), "mao_d": Vector3(0.65, 1.1, 0.3), "pe_d": Vector3(0.6, 0.14, 0.35) },
		"acerto": [{ "quadril": Vector3(0, -0.42, 0.05), "tronco": Vector3(-0.3, 0.7, 0.2), "cabeca": Vector3(0.1, -0.6, 0), "mao_e": Vector3(-0.35, 0.25, 0.2), "mao_d": Vector3(0.6, 1.2, 0.35),
			"pe_d": Vector3(0.05, 0.2, -1.05), "pe_e": Vector3(-0.2, 0.12, 0.15) }],
	},
	&"leve_4": {
		"preparo": { "corpo": Vector3(0, 0.6, 0), "quadril": Vector3(0, -0.14, 0.05), "tronco": Vector3(-0.2, -0.3, 0), "mao_e": Vector3(-0.5, 1.2, -0.2), "mao_d": Vector3(0.55, 1.1, 0.3), "pe_d": Vector3(0.25, 0.5, 0.25) },
		"acerto": [{ "corpo": Vector3(0.1, -0.3, 0), "quadril": Vector3(0, 0.04, -0.15), "tronco": Vector3(0.6, 0, 0.1), "cabeca": Vector3(-0.35, 0, 0), "pe_d": Vector3(0.05, 1.35, -1.0), "pe_e": Vector3(-0.12, 0.12, 0.08),
			"mao_e": Vector3(-0.75, 1.2, 0.15), "mao_d": Vector3(0.75, 1.05, 0.3) }],
	},
	&"pesado": {
		"preparo": { "corpo": Vector3(0, 1.3, 0), "quadril": Vector3(0, -0.24, 0.05), "tronco": Vector3(-0.35, 0.5, 0), "cabeca": Vector3(0.1, -0.7, 0), "mao_e": Vector3(-0.35, 1.1, -0.45), "mao_d": Vector3(0.45, 1.0, -0.35),
			"pe_d": Vector3(0.3, 0.3, 0.4), "pe_e": Vector3(-0.18, 0.12, -0.05) },
		"acerto": [{ "corpo": Vector3(0, -0.5, 0), "quadril": Vector3(0, -0.02, -0.12), "tronco": Vector3(0.25, 0.3, 0.4), "cabeca": Vector3(-0.1, 0.4, -0.2), "pe_d": Vector3(0.45, 1.1, -1.05), "pe_e": Vector3(-0.1, 0.12, 0.05),
			"mao_e": Vector3(-0.75, 1.25, -0.1), "mao_d": Vector3(0.7, 1.1, 0.45) }],
	},
	&"aereo": {
		"preparo": { "tronco": Vector3(-0.3, 0, 0), "mao_e": Vector3(-0.7, 1.5, 0.1), "mao_d": Vector3(0.7, 1.5, 0.1), "pe_e": Vector3(-0.15, 0.65, -0.25), "pe_d": Vector3(0.15, 0.65, -0.25) },
		"acerto": [{ "corpo": Vector3(0.35, 0, 0), "tronco": Vector3(-0.2, 0, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_e": Vector3(-0.75, 1.75, 0.15), "mao_d": Vector3(0.75, 1.75, 0.15), "pe_e": Vector3(-0.14, 0.2, -0.55), "pe_d": Vector3(0.14, 0.1, -0.5) }],
	},
}
## Peso de ferro: o ima e um martelo, a outra mao da tapa, e a barriga tambem bate.
const NO_FERRO := {
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.1, 0.08), "tronco": Vector3(0, -1.05, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.75, 1.1, 0.4), "mao_e": Vector3(-0.25, 1.2, -0.5), "pe_e": Vector3(-0.28, 0.12, -0.25), "pe_d": Vector3(0.3, 0.12, 0.28) },
		"acerto": [{ "quadril": Vector3(0, -0.16, -0.2), "tronco": Vector3(-0.25, 0.8, 0), "cabeca": Vector3(0, -0.5, 0), "mao_d": Vector3(0.0, 1.25, -1.15), "mao_e": Vector3(-0.55, 1.0, 0.25),
			"pe_e": Vector3(-0.3, 0.12, -0.5), "pe_d": Vector3(0.32, 0.12, 0.38) }],
	},
	&"leve_2": {
		"preparo": { "tronco": Vector3(0.05, 1.0, 0), "cabeca": Vector3(0, -0.5, 0), "mao_e": Vector3(-0.8, 1.45, 0.3), "mao_d": Vector3(0.35, 1.0, -0.4), "pe_e": Vector3(-0.3, 0.12, 0.25), "pe_d": Vector3(0.3, 0.12, -0.2), "dedos_e": -0.6 },
		"acerto": [{ "quadril": Vector3(0, -0.14, -0.2), "tronco": Vector3(-0.2, -0.85, 0), "cabeca": Vector3(0, 0.5, 0), "mao_e": Vector3(0.12, 1.3, -1.12), "mao_d": Vector3(0.6, 0.95, 0.2),
			"pe_d": Vector3(0.3, 0.12, -0.42), "pe_e": Vector3(-0.32, 0.12, 0.36), "dedos_e": -0.4 }],
	},
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.32, 0.05), "tronco": Vector3(-0.35, -0.7, 0), "cabeca": Vector3(0.3, 0.4, 0), "mao_d": Vector3(0.5, 0.55, 0.2), "mao_e": Vector3(-0.35, 1.2, -0.45), "pe_e": Vector3(-0.3, 0.12, -0.25), "pe_d": Vector3(0.32, 0.12, 0.25) },
		"acerto": [{ "quadril": Vector3(0, 0.06, -0.18), "tronco": Vector3(0.3, 0.55, 0), "cabeca": Vector3(0.25, -0.3, 0), "mao_d": Vector3(0.1, 1.85, -0.8), "mao_e": Vector3(-0.6, 0.95, 0.2),
			"pe_e": Vector3(-0.3, 0.12, -0.35), "pe_d": Vector3(0.3, 0.25, 0.2) }],
	},
	# Barrigada: bracos para tras, a barriga vai na frente.
	&"leve_4": {
		"preparo": { "quadril": Vector3(0, -0.2, 0.25), "tronco": Vector3(-0.45, 0, 0), "cabeca": Vector3(0.35, 0, 0), "mao_e": Vector3(-0.55, 1.05, -0.35), "mao_d": Vector3(0.55, 1.05, -0.35), "pe_e": Vector3(-0.3, 0.12, -0.2), "pe_d": Vector3(0.32, 0.12, 0.35) },
		"acerto": [{ "quadril": Vector3(0, 0.0, -0.55), "tronco": Vector3(0.6, 0, 0), "cabeca": Vector3(-0.35, 0, 0), "mao_e": Vector3(-0.8, 1.15, 0.15), "mao_d": Vector3(0.8, 1.15, 0.15),
			"pe_e": Vector3(-0.3, 0.12, -0.45), "pe_d": Vector3(0.32, 0.3, 0.1), "dedos_e": 1.0 }],
	},
	# O ima sobe com o corpo inteiro e desce como um bate-estaca.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, 0.0, 0.14), "tronco": Vector3(0.4, -0.5, 0), "cabeca": Vector3(0.1, 0.4, 0), "mao_d": Vector3(0.35, 2.0, 0.3), "mao_e": Vector3(-0.4, 1.35, -0.45), "pe_e": Vector3(-0.3, 0.4, -0.35), "pe_d": Vector3(0.32, 0.12, 0.25) },
		"acerto": [{ "quadril": Vector3(0, -0.38, -0.28), "tronco": Vector3(-0.75, 0.45, 0), "cabeca": Vector3(0.35, -0.3, 0), "mao_d": Vector3(0.05, 0.75, -1.2), "mao_e": Vector3(-0.7, 1.1, 0.35),
			"pe_e": Vector3(-0.34, 0.12, -0.62), "pe_d": Vector3(0.34, 0.12, 0.46) }],
	},
	&"aereo": {
		"preparo": { "tronco": Vector3(0.3, -0.5, 0), "cabeca": Vector3(-0.2, 0.3, 0), "mao_d": Vector3(0.4, 1.95, 0.15), "mao_e": Vector3(-0.65, 1.35, -0.1), "pe_d": Vector3(0.24, 0.55, 0.15), "pe_e": Vector3(-0.24, 0.5, 0.0) },
		"acerto": [{ "corpo": Vector3(-0.45, 0, 0), "tronco": Vector3(-0.5, 0.5, 0), "cabeca": Vector3(0.45, -0.3, 0), "mao_d": Vector3(0.05, 0.7, -0.85), "mao_e": Vector3(-0.85, 1.4, 0.25),
			"pe_d": Vector3(0.32, 0.5, 0.25), "pe_e": Vector3(-0.32, 0.6, 0.15) }],
	},
}
## Quem troca golpes comuns pelos seus, pela passiva.
## De agulha: estocadas com o injetor, tapa de costas de mao, salto da bota e a injecao com as duas maos.
const NA_AGULHA := {
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.06, 0.06), "tronco": Vector3(0, -0.8, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.42, 1.3, 0.25), "mao_e": Vector3(-0.25, 1.3, -0.5), "dedos_d": 0.9 },
		"acerto": [{ "quadril": Vector3(0, -0.12, -0.2), "tronco": Vector3(-0.2, 0.8, 0), "cabeca": Vector3(0, -0.6, 0), "mao_d": Vector3(0.0, 1.32, -1.1), "mao_e": Vector3(-0.42, 1.05, 0.25),
			"pe_e": Vector3(-0.15, 0.12, -0.42), "pe_d": Vector3(0.18, 0.2, 0.42), "dedos_d": 0.9 }],
	},
	&"leve_2": {
		"preparo": { "quadril": Vector3(0, -0.06, 0), "tronco": Vector3(0, 0.9, 0), "cabeca": Vector3(0, -0.6, 0), "mao_e": Vector3(0.3, 1.4, -0.25), "mao_d": Vector3(0.4, 1.0, 0.2), "dedos_e": -0.2 },
		"acerto": [{ "quadril": Vector3(0, -0.12, -0.2), "tronco": Vector3(-0.1, -0.7, 0), "cabeca": Vector3(0, 0.4, 0), "mao_e": Vector3(-0.12, 1.38, -1.08), "mao_d": Vector3(0.45, 1.0, 0.3),
			"pe_d": Vector3(0.16, 0.12, -0.4), "pe_e": Vector3(-0.18, 0.2, 0.42), "dedos_e": -0.5 }],
	},
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.1), "tronco": Vector3(0.1, -0.3, 0), "mao_e": Vector3(-0.4, 1.2, -0.3), "mao_d": Vector3(0.45, 1.1, 0.1), "pe_d": Vector3(0.14, 0.75, -0.3), "pe_e": Vector3(-0.12, 0.12, 0.05) },
		"acerto": [{ "quadril": Vector3(0, 0.0, -0.1), "tronco": Vector3(0.35, 0.2, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_e": Vector3(-0.6, 1.1, 0.1), "mao_d": Vector3(0.6, 1.1, 0.2), "pe_d": Vector3(0.05, 1.0, -1.05), "pe_e": Vector3(-0.12, 0.12, 0.05) }],
	},
	&"leve_4": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.05), "tronco": Vector3(-0.4, -0.7, 0), "cabeca": Vector3(0.3, 0.5, 0), "mao_d": Vector3(0.45, 0.6, 0.2), "mao_e": Vector3(-0.3, 1.2, -0.45), "dedos_d": 0.9,
			"pe_e": Vector3(-0.2, 0.12, -0.3), "pe_d": Vector3(0.22, 0.12, 0.25) },
		"acerto": [{ "quadril": Vector3(0, 0.03, -0.2), "tronco": Vector3(0.2, 0.7, 0), "cabeca": Vector3(0.2, -0.5, 0), "mao_d": Vector3(0.05, 1.85, -0.85), "mao_e": Vector3(-0.5, 0.95, 0.3), "dedos_d": 0.9,
			"pe_e": Vector3(-0.15, 0.12, -0.4), "pe_d": Vector3(0.2, 0.3, 0.45) }],
	},
	&"pesado": {
		"preparo": { "quadril": Vector3(0, 0.02, 0.12), "tronco": Vector3(0.35, -0.3, 0), "cabeca": Vector3(-0.1, 0.2, 0), "mao_d": Vector3(0.2, 2.0, 0.05), "mao_e": Vector3(-0.05, 1.95, 0.0), "dedos_d": 1.0, "dedos_e": 1.0,
			"pe_e": Vector3(-0.18, 0.3, -0.35), "pe_d": Vector3(0.2, 0.12, 0.3) },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.3), "tronco": Vector3(-0.75, 0.2, 0), "cabeca": Vector3(0.4, -0.1, 0), "mao_d": Vector3(0.08, 0.95, -1.12), "mao_e": Vector3(-0.12, 1.02, -1.0), "dedos_d": 1.0, "dedos_e": 1.0,
			"pe_e": Vector3(-0.2, 0.12, -0.6), "pe_d": Vector3(0.24, 0.25, 0.5) }],
	},
}
## Capoeira: as maos equilibram e protegem, quem bate e a perna.
const NA_GINGA := {
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.06, 0.06), "tronco": Vector3(-0.1, 0.3, 0), "pe_d": Vector3(0.14, 0.75, -0.2), "mao_e": Vector3(-0.2, 1.25, -0.5), "mao_d": Vector3(0.45, 1.1, 0.1) },
		"acerto": [{ "quadril": Vector3(0, -0.02, -0.12), "tronco": Vector3(0.5, 0.1, 0), "cabeca": Vector3(-0.4, 0, 0), "pe_d": Vector3(0.05, 1.2, -1.15), "mao_e": Vector3(-0.5, 1.2, -0.3), "mao_d": Vector3(0.55, 1.0, 0.25) }],
	},
	&"leve_2": {
		"preparo": { "corpo": Vector3(0, -1.0, 0), "tronco": Vector3(0, -0.3, 0), "cabeca": Vector3(0, 0.7, 0), "pe_e": Vector3(-0.3, 0.6, 0.35), "mao_d": Vector3(0.3, 1.25, -0.45), "mao_e": Vector3(-0.5, 1.1, 0.1) },
		"acerto": [{ "corpo": Vector3(0, 0.55, 0.12), "quadril": Vector3(0, 0.02, -0.08), "tronco": Vector3(0.45, -0.3, 0.1), "cabeca": Vector3(-0.3, 0, 0), "pe_e": Vector3(-0.02, 1.35, -1.15), "mao_e": Vector3(-0.6, 1.0, 0.3), "mao_d": Vector3(0.5, 1.25, -0.2) }],
	},
	# Queixada: a perna cruza e abre em leque para fora.
	&"leve_3": {
		"preparo": { "corpo": Vector3(0, 0.9, 0), "quadril": Vector3(0, -0.14, 0), "tronco": Vector3(-0.2, 0.4, 0), "cabeca": Vector3(0, -0.6, 0), "pe_d": Vector3(-0.15, 0.4, -0.3), "mao_e": Vector3(-0.3, 1.25, -0.4), "mao_d": Vector3(0.2, 1.2, -0.45) },
		"acerto": [{ "corpo": Vector3(0, -0.75, 0), "quadril": Vector3(0, 0.02, 0), "tronco": Vector3(0.4, 0.2, -0.1), "cabeca": Vector3(-0.2, 0.5, 0), "pe_d": Vector3(0.15, 1.45, -1.05), "mao_e": Vector3(-0.7, 1.15, -0.1), "mao_d": Vector3(0.6, 0.95, 0.35) }],
	},
	# Armada: vira de costas e volta com o calcanhar.
	&"leve_4": {
		"preparo": { "corpo": Vector3(0, 2.5, 0), "quadril": Vector3(0, -0.12, 0), "tronco": Vector3(-0.1, 0.3, 0), "cabeca": Vector3(0, 0.6, 0), "pe_d": Vector3(0.3, 0.45, 0.3), "mao_e": Vector3(-0.5, 1.25, -0.2), "mao_d": Vector3(0.5, 1.25, -0.2) },
		"acerto": [{ "corpo": Vector3(0, -0.4, 0), "quadril": Vector3(0, 0.02, -0.08), "tronco": Vector3(0.35, -0.4, 0.15), "cabeca": Vector3(-0.2, 0.3, 0), "pe_d": Vector3(0.05, 1.3, -1.2), "mao_e": Vector3(-0.7, 1.2, 0.1), "mao_d": Vector3(0.65, 1.1, 0.35) }],
	},
	# Martelo rodado, com o corpo todo atras do pe.
	&"pesado": {
		"preparo": { "corpo": Vector3(0, -2.3, 0), "quadril": Vector3(0, -0.28, 0), "tronco": Vector3(-0.45, -0.4, 0), "cabeca": Vector3(0.2, 0.7, 0), "pe_d": Vector3(0.35, 0.3, 0.45), "pe_e": Vector3(-0.2, 0.12, -0.1), "mao_e": Vector3(-0.35, 0.85, -0.5), "mao_d": Vector3(0.6, 0.9, 0.1) },
		"acerto": [{ "corpo": Vector3(0, 0.35, 0.22), "quadril": Vector3(0, 0.05, -0.12), "tronco": Vector3(0.6, 0.35, 0), "cabeca": Vector3(-0.45, -0.2, 0), "pe_d": Vector3(0.0, 1.5, -1.25), "mao_e": Vector3(-0.75, 1.05, 0.25), "mao_d": Vector3(0.7, 0.8, 0.45) }],
	},
	&"aereo": {
		"preparo": { "corpo": Vector3(0.2, 1.3, 0), "tronco": Vector3(-0.2, 0.3, 0), "pe_d": Vector3(0.25, 0.75, 0.15), "pe_e": Vector3(-0.2, 0.6, 0.0), "mao_e": Vector3(-0.6, 1.5, 0.0), "mao_d": Vector3(0.6, 1.4, 0.2) },
		"acerto": [{ "corpo": Vector3(0.15, -0.5, -0.3), "tronco": Vector3(0.3, -0.3, 0), "cabeca": Vector3(-0.3, 0.3, 0), "pe_d": Vector3(0.1, 0.8, -1.1), "pe_e": Vector3(-0.2, 0.55, 0.15), "mao_e": Vector3(-0.75, 1.4, 0.1), "mao_d": Vector3(0.7, 1.45, 0.35) }],
	},
}
const DE_QUEM := { &"fio": COM_ESPADA, &"plateia": NO_RINGUE, &"embalo": NO_PATINS, &"diagnostico": NA_AGULHA, &"ferro_velho": NO_FERRO, &"ginga": NA_GINGA }

## Preso na mao de alguem: atravessado no alto da cabeca, dobrado no ombro, ou de cabeca para baixo.
const NO_ALTO := { "corpo": Vector3(1.5, PI / 2, 0), "quadril": Vector3(0, -0.52, 0), "tronco": Vector3(0.25, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_e": Vector3(-0.55, 1.75, 0.35), "mao_d": Vector3(0.6, 1.6, 0.3),
	"pe_e": Vector3(-0.2, 0.3, 0.3), "pe_d": Vector3(0.22, 0.2, -0.15), "dedos_e": -0.6, "dedos_d": -0.6 }
const NO_OMBRO := { "corpo": Vector3(-0.35, 0, 0), "quadril": Vector3(0, 0.22, 0.05), "tronco": Vector3(-1.1, 0, 0), "cabeca": Vector3(0.2, 0, 0.1), "mao_e": Vector3(-0.35, 0.95, -0.75), "mao_d": Vector3(0.35, 1.0, -0.75),
	"pe_e": Vector3(-0.2, 0.3, -0.45), "pe_d": Vector3(0.2, 0.22, -0.3), "dedos_e": -0.6, "dedos_d": -0.6 }
const DE_CABECA := { "corpo": Vector3(PI, 0, 0), "quadril": Vector3(0, 0.12, 0), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_e": Vector3(-0.55, 1.5, -0.1), "mao_d": Vector3(0.55, 1.6, 0.1),
	"pe_e": Vector3(-0.25, 0.25, 0.25), "pe_d": Vector3(0.25, 0.2, -0.2), "dedos_e": -0.6, "dedos_d": -0.6 }

## As duas pontas da ginga: perna direita atras, perna esquerda atras.
const GINGA_E := { "quadril": Vector3(-0.15, -0.24, 0), "tronco": Vector3(-0.35, 0.5, 0), "cabeca": Vector3(0.1, -0.4, 0), "mao_e": Vector3(-0.15, 1.25, -0.5), "mao_d": Vector3(0.7, 0.95, 0.3), "pe_e": Vector3(-0.32, 0.12, -0.1), "pe_d": Vector3(0.25, 0.12, 0.62) }
const GINGA_D := { "quadril": Vector3(0.15, -0.24, 0), "tronco": Vector3(-0.35, -0.5, 0), "cabeca": Vector3(0.1, 0.4, 0), "mao_d": Vector3(0.15, 1.25, -0.5), "mao_e": Vector3(-0.7, 0.95, 0.3), "pe_d": Vector3(0.32, 0.12, -0.1), "pe_e": Vector3(-0.25, 0.12, 0.62) }

const DASH := { "quadril": Vector3(0, -0.2, 0), "corpo": Vector3(-0.75, 0, 0), "tronco": Vector3(-0.2, 0, 0), "cabeca": Vector3(-0.2, 0, 0),
	"mao_e": Vector3(-0.42, 0.95, 0.5), "mao_d": Vector3(0.42, 0.95, 0.5), "pe_e": Vector3(-0.15, 0.2, 0.25), "pe_d": Vector3(0.15, 0.35, 0.05) }
## Pendurado na corrente, com o corpo esticado atras da mao. De lado, o corpo inteiro deita no rumo.
const PUXADO := { "quadril": Vector3(0, 0.02, 0), "tronco": Vector3(0.12, 0.5, 0), "cabeca": Vector3(0.45, 0, 0),
	"mao_d": Vector3(0.12, 2.15, -0.05), "mao_e": Vector3(-0.5, 0.75, 0.3), "pe_e": Vector3(-0.12, 0.0, 0.3), "pe_d": Vector3(0.14, 0.3, 0.1), "punho_d": 1.35 }
const PUXADO_DE_LADO := { "corpo": Vector3(-1.2, 0, 0), "quadril": Vector3(0, 0.02, 0), "tronco": Vector3(0.1, 0.5, 0), "cabeca": Vector3(0.6, 0, 0),
	"mao_d": Vector3(0.1, 2.15, 0.05), "mao_e": Vector3(-0.55, 0.8, 0.25), "pe_e": Vector3(-0.14, 0.0, 0.25), "pe_d": Vector3(0.16, 0.35, 0.3), "punho_d": 1.35 }
const GUARDA := { "quadril": Vector3(0, -0.2, 0.08), "tronco": Vector3(-0.3, 0, 0), "cabeca": Vector3(-0.3, 0, 0),
	"mao_e": Vector3(-0.13, 1.28, -0.4), "mao_d": Vector3(0.13, 1.18, -0.44), "pe_e": Vector3(-0.28, 0.12, -0.25), "pe_d": Vector3(0.3, 0.12, 0.3) }
const ATORDOADO := { "quadril": Vector3(0, -0.08, 0.15), "tronco": Vector3(0.6, 0.25, 0), "cabeca": Vector3(0.7, 0.2, 0.2),
	"mao_e": Vector3(-0.6, 1.2, -0.3), "mao_d": Vector3(0.6, 1.05, -0.35), "pe_e": Vector3(-0.2, 0.2, -0.35) }
const VOANDO := { "tronco": Vector3(0.4, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_e": Vector3(-0.75, 1.5, -0.1), "mao_d": Vector3(0.75, 1.4, -0.1),
	"pe_e": Vector3(-0.35, 0.3, -0.35), "pe_d": Vector3(0.35, 0.2, -0.2) }
const EXPOSTO := { "quadril": Vector3(0, -0.12, 0.05), "tronco": Vector3(-0.35, 0, 0), "cabeca": Vector3(-0.45, 0, 0),
	"mao_e": Vector3(-0.35, 0.62, -0.15), "mao_d": Vector3(0.35, 0.62, -0.15) }
const CAIDO := { "mao_e": Vector3(-0.75, 1.2, 0), "mao_d": Vector3(0.75, 1.3, 0), "pe_e": Vector3(-0.25, 0.12, 0), "pe_d": Vector3(0.28, 0.15, 0) }
const SUBINDO := { "tronco": Vector3(-0.1, 0, 0), "cabeca": Vector3(0.15, 0, 0), "mao_e": Vector3(-0.55, 1.45, 0.05), "mao_d": Vector3(0.55, 1.45, 0.05),
	"pe_e": Vector3(-0.17, 0.5, -0.25), "pe_d": Vector3(0.17, 0.2, 0.25) }
const DESCENDO := { "tronco": Vector3(-0.25, 0, 0), "cabeca": Vector3(-0.35, 0, 0), "mao_e": Vector3(-0.7, 1.6, 0.0), "mao_d": Vector3(0.7, 1.6, 0.0),
	"pe_e": Vector3(-0.2, 0.25, -0.15), "pe_d": Vector3(0.2, 0.35, 0.15) }
## Palma aberta na frente e o corpo de lado: nada parecido com a guarda fechada.
const PARRY := { "quadril": Vector3(0, -0.12, 0), "tronco": Vector3(0.05, 0.5, 0), "cabeca": Vector3(0, -0.4, 0),
	"mao_d": Vector3(0.34, 1.22, -0.72), "mao_e": Vector3(-0.62, 0.95, 0.3), "pe_e": Vector3(-0.3, 0.12, 0.34), "pe_d": Vector3(0.28, 0.12, -0.36) }
## Errou: o corpo passa do ponto e os bracos caem.
const PARRY_ERROU := { "quadril": Vector3(0, -0.2, -0.05), "tronco": Vector3(-0.85, 0.3, 0.12), "cabeca": Vector3(-0.4, 0, 0.15),
	"mao_d": Vector3(0.3, 0.45, -0.62), "mao_e": Vector3(-0.6, 0.72, 0.3), "pe_e": Vector3(-0.28, 0.12, 0.34), "pe_d": Vector3(0.26, 0.12, -0.4) }
const APARANDO := { "tronco": Vector3(0.1, -0.9, 0), "mao_d": Vector3(0.8, 1.6, -0.5), "mao_e": Vector3(-0.35, 0.85, 0.35), "punho_d": 1.5 }
const VITORIA := { "tronco": Vector3(0.15, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.3, 2.05, 0), "mao_e": Vector3(-0.42, 0.95, -0.1),
	"punho_d": 1.3 }


## Pose completa: o descanso com as mudancas por cima.
static func completa(mudancas: Dictionary) -> Dictionary:
	return DESCANSO.merged(mudancas, true)


static func golpe(l: Lutador) -> Dictionary:
	var g := l.golpe_atual
	var tabela: Dictionary = DE_QUEM.get(l.dados.passiva, {}).get(g.nome, GOLPES.get(g.nome, GOLPES[&"pesado"]))
	var n := l.passos_no_estado
	if n <= g.preparo:
		return completa(tabela.preparo)
	var batidas: Array = tabela.acerto
	var p := g as DadosPoder
	var i := 0
	if p and p.intervalo > 0:
		i = (n - g.preparo - 1) / p.intervalo
		# Quando ha menos poses do que batidas, elas se alternam.
		i = i % batidas.size() if p.batidas > batidas.size() else mini(i, batidas.size() - 1)
	var acerto := completa(batidas[i])
	for m: Array in tabela.get("momentos", []):
		if float(n - g.preparo) / g.ativo >= m[0]:
			acerto = completa(m[1])
	if tabela.has("corre") and n <= g.preparo + g.ativo:
		var s := sin(n * 0.62)
		acerto.pe_e = Vector3(-0.2, 0.12 + 0.3 * maxf(0.0, cos(n * 0.62)), -0.55 * s)
		acerto.pe_d = Vector3(0.2, 0.12 + 0.3 * maxf(0.0, -cos(n * 0.62)), 0.55 * s)
	var volta := clampf(float(n - g.preparo - g.ativo) / g.recuperacao, 0.0, 1.0)
	if tabela.has("gira") and volta <= 0.0:
		var t := float(n - g.preparo) / g.ativo
		acerto.corpo += tabela.gira * t
		acerto.quadril += Vector3.UP * tabela.sobe * sin(PI * t)
	if volta <= 0.0:
		return acerto
	if tabela.has("volta"):
		return misturar(completa(tabela.volta), DESCANSO, smoothstep(0.5, 1.0, volta))
	return misturar(acerto, DESCANSO, volta * volta)


static func misturar(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var m := {}
	for chave: String in a:
		m[chave] = lerp(a[chave], b[chave], k)
	return m


## O passo da ginga: o peso vai de um lado para o outro, uma perna recua e o braco do lado dela protege o rosto. `s` vai de -1 a 1.
static func ginga(s: float) -> Dictionary:
	var para := smoothstep(-0.7, 0.7, s)
	var p := misturar(completa(GINGA_E), completa(GINGA_D), para)
	var troca := 1.0 - absf(s)
	p.quadril += Vector3(0, 0.08 * troca, 0)
	p.pe_d += Vector3(0, 0.09 * troca, 0) if s < 0.0 else Vector3.ZERO
	p.pe_e += Vector3(0, 0.09 * troca, 0) if s >= 0.0 else Vector3.ZERO
	return p
