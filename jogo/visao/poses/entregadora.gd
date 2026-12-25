class_name PosesEntregadora
extends RefCounted
## Poses da Entregadora. Como ler cada uma: poses.gd.

## De patins: tapa, cotovelo, rasteira, calcanhar no queixo, chute rodado e pisao com as quatro rodas.
const COMUNS := {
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
	# Rodada baixa, varrendo com o patins.
	&"leve_5": {
		"preparo": { "corpo": Vector3(0, 1.1, 0), "quadril": Vector3(0, -0.3, 0.05), "tronco": Vector3(-0.3, 0.3, 0), "pe_d": Vector3(0.35, 0.25, 0.35), "mao_d": Vector3(0.6, 1, 0.2), "mao_e": Vector3(-0.6, 1, 0), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "corpo": Vector3(0, -0.5, 0), "quadril": Vector3(0, -0.36, -0.1), "tronco": Vector3(-0.15, -0.3, 0), "pe_d": Vector3(0.1, 0.35, -1.18), "mao_d": Vector3(0.75, 0.95, 0.35), "mao_e": Vector3(-0.75, 1.15, 0.1), "dedos_d": 0.8, "dedos_e": 0.8 }],
	},
	# Ombrada patinando.
	&"pesado_meio": {
		"preparo": { "quadril": Vector3(0, -0.16, 0.25), "tronco": Vector3(-0.05, -0.6, 0), "mao_d": Vector3(0.35, 1.1, 0.3), "mao_e": Vector3(-0.4, 1.3, -0.35), "pe_e": Vector3(-0.2, 0.12, -0.35), "pe_d": Vector3(0.24, 0.25, 0.55), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0.05, -0.26, -0.45), "corpo": Vector3(0, 0.7, 0), "tronco": Vector3(-0.4, 0.3, -0.15), "cabeca": Vector3(0.1, -0.8, 0), "mao_d": Vector3(0.15, 1.1, -0.3), "mao_e": Vector3(-0.55, 1, 0.4), "pe_e": Vector3(-0.2, 0.12, -0.65), "pe_d": Vector3(0.24, 0.35, 0.75), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	# Chute de dentro para fora, com as rodas.
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0.1, 0.8, 0), "pe_d": Vector3(0.1, 0.8, 0.1), "pe_e": Vector3(-0.2, 0.5, 0.1), "mao_d": Vector3(0.6, 1.4, 0.1), "mao_e": Vector3(-0.6, 1.5, 0), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "corpo": Vector3(0.2, -0.5, -0.15), "pe_d": Vector3(0.45, 0.9, -0.95), "pe_e": Vector3(-0.2, 0.55, 0.25), "mao_d": Vector3(0.8, 1.2, 0.25), "mao_e": Vector3(-0.65, 1.65, 0), "dedos_d": 0.8, "dedos_e": 0.8 }],
	},
	# Os dois patins juntos.
	&"aereo_3": {
		"preparo": { "corpo": Vector3(0.3, 0, 0), "quadril": Vector3(0, 0.1, 0), "tronco": Vector3(-0.4, 0, 0), "pe_d": Vector3(0.15, 0.85, -0.25), "pe_e": Vector3(-0.15, 0.85, -0.25), "mao_d": Vector3(0.5, 1.3, 0.2), "mao_e": Vector3(-0.5, 1.3, 0.2), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "corpo": Vector3(0.75, 0, 0), "tronco": Vector3(-0.2, 0, 0), "cabeca": Vector3(-0.3, 0, 0), "pe_d": Vector3(0.13, 0.35, -1), "pe_e": Vector3(-0.13, 0.35, -1), "mao_d": Vector3(0.65, 1.6, 0.35), "mao_e": Vector3(-0.65, 1.6, 0.35), "dedos_d": 0.8, "dedos_e": 0.8 }],
	},
}

const GOLPES := {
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
	# Dois chutes seguidos, um pe e o outro, rodando.
	&"entregadora_rodas": {
		"preparo": { "corpo": Vector3(0, -0.7, 0), "quadril": Vector3(0, -0.12, 0.1), "tronco": Vector3(0.05, -0.4, 0), "cabeca": Vector3(0, 0.6, 0), "pe_d": Vector3(0.3, 0.55, 0.35), "mao_d": Vector3(0.65, 1.4, 0.1), "mao_e": Vector3(-0.6, 1.3, -0.1), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [
			{ "corpo": Vector3(0.1, 0.4, 0.1), "quadril": Vector3(0, 0, -0.12), "tronco": Vector3(0.3, 0.2, 0), "pe_d": Vector3(-0.05, 1.15, -1.12), "pe_e": Vector3(-0.2, 0.12, 0), "mao_d": Vector3(0.75, 1.2, 0.3), "mao_e": Vector3(-0.7, 1.35, 0.1), "dedos_d": 0.8, "dedos_e": 0.8 },
			{ "corpo": Vector3(0.1, -0.5, -0.1), "quadril": Vector3(0, 0, -0.15), "tronco": Vector3(0.3, -0.2, 0), "pe_e": Vector3(0.05, 1.25, -1.12), "pe_d": Vector3(0.2, 0.12, 0), "mao_e": Vector3(-0.75, 1.2, 0.3), "mao_d": Vector3(0.7, 1.35, 0.1), "dedos_d": 0.8, "dedos_e": 0.8 },
		],
	},
	# Agacha numa perna so e roda.
	&"entregadora_piao": {
		"preparo": { "quadril": Vector3(0, -0.42, 0), "corpo": Vector3(0, -0.9, 0), "tronco": Vector3(-0.4, -0.4, 0), "cabeca": Vector3(0.3, 0.5, 0), "mao_d": Vector3(0.3, 1, -0.35), "mao_e": Vector3(-0.3, 1, -0.35), "pe_d": Vector3(0.3, 0.12, 0.3), "pe_e": Vector3(-0.2, 0.12, -0.1), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.44, 0), "tronco": Vector3(-0.3, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.95, 1.05, 0), "mao_e": Vector3(-0.95, 1.05, 0), "pe_d": Vector3(0.15, 0.3, -1.05), "pe_e": Vector3(-0.08, 0.12, 0.05), "dedos_d": 0.8, "dedos_e": 0.8 }],
		"gira": Vector3(0, TAU * 2.0, 0),
		"sobe": 0.0,
	},
	# Gira a mochila pela alca e acerta.
	&"entregadora_mochila": {
		"preparo": { "quadril": Vector3(-0.05, -0.18, 0.15), "tronco": Vector3(0.1, -1.3, 0), "cabeca": Vector3(0, 1.1, 0), "mao_d": Vector3(0.9, 1.1, 0.55), "mao_e": Vector3(-0.2, 1.2, -0.5), "pe_e": Vector3(-0.26, 0.12, -0.3), "pe_d": Vector3(0.3, 0.12, 0.42), "dedos_d": 1.0, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0.05, -0.22, -0.3), "tronco": Vector3(-0.25, 1.1, 0), "cabeca": Vector3(0, -0.7, 0), "mao_d": Vector3(-0.25, 1.35, -1.1), "mao_e": Vector3(-0.75, 1.05, 0.4), "pe_e": Vector3(-0.28, 0.12, -0.65), "pe_d": Vector3(0.3, 0.25, 0.6), "dedos_d": 1.0, "dedos_e": 0.8 }],
	},
	# Agacha como quem larga na corrida e passa por cima.
	&"entregadora_atropelo": {
		"preparo": { "quadril": Vector3(0, -0.46, 0.3), "tronco": Vector3(-0.75, 0, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(0.3, 0.35, -0.35), "mao_e": Vector3(-0.45, 0.75, 0.55), "pe_e": Vector3(-0.2, 0.12, -0.3), "pe_d": Vector3(0.24, 0.15, 0.65), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.35), "corpo": Vector3(-0.35, 0, 0), "tronco": Vector3(-0.45, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.55, 1, 0.6), "mao_e": Vector3(-0.4, 1.15, -0.6), "pe_e": Vector3(-0.15, 0.12, -0.7), "pe_d": Vector3(0.2, 0.45, 0.8), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	# Sobe na rampa e leva junto com o joelho.
	&"entregadora_rampa": {
		"preparo": { "quadril": Vector3(0, -0.4, 0.15), "tronco": Vector3(-0.45, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.55, 0.7, 0.35), "mao_e": Vector3(-0.55, 0.7, 0.35), "pe_e": Vector3(-0.24, 0.12, -0.35), "pe_d": Vector3(0.26, 0.12, 0.35), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, 0.14, -0.25), "corpo": Vector3(0.25, 0, 0), "tronco": Vector3(0.2, 0, 0), "cabeca": Vector3(0.3, 0, 0), "pe_d": Vector3(0.1, 1.1, -0.85), "pe_e": Vector3(-0.15, 0.3, 0.1), "mao_d": Vector3(0.75, 1.9, 0.1), "mao_e": Vector3(-0.75, 1.9, 0.1), "dedos_d": 0.8, "dedos_e": 0.8 }],
	},
	# Pedala no ar com as rodas na cara dele.
	&"entregadora_pedalada": {
		"preparo": { "corpo": Vector3(0.35, 0, 0), "pe_d": Vector3(0.15, 0.9, -0.2), "pe_e": Vector3(-0.15, 0.5, 0.1), "mao_d": Vector3(0.7, 1.4, 0.2), "mao_e": Vector3(-0.7, 1.4, 0.2), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [
			{ "corpo": Vector3(0.45, 0.1, 0), "pe_d": Vector3(0.1, 0.95, -1), "pe_e": Vector3(-0.12, 0.45, -0.25), "mao_d": Vector3(0.75, 1.45, 0.25), "mao_e": Vector3(-0.7, 1.5, 0.2), "dedos_d": 0.8, "dedos_e": 0.8 },
			{ "corpo": Vector3(0.45, -0.1, 0), "pe_e": Vector3(-0.1, 0.95, -1), "pe_d": Vector3(0.12, 0.45, -0.25), "mao_e": Vector3(-0.75, 1.45, 0.25), "mao_d": Vector3(0.7, 1.5, 0.2), "dedos_d": 0.8, "dedos_e": 0.8 },
		],
	},
	# Um patins esticado para baixo, freando.
	&"entregadora_patins": {
		"preparo": { "quadril": Vector3(0, 0.15, 0), "corpo": Vector3(0.1, 0.3, 0), "pe_d": Vector3(0.2, 0.8, 0.1), "pe_e": Vector3(-0.2, 0.7, 0), "mao_d": Vector3(0.6, 1.7, 0), "mao_e": Vector3(-0.6, 1.7, 0), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "corpo": Vector3(0.15, 0.5, 0.1), "tronco": Vector3(0.1, -0.3, 0), "cabeca": Vector3(-0.3, -0.3, 0), "pe_d": Vector3(0.06, -0.02, -0.45), "pe_e": Vector3(-0.2, 0.85, 0.3), "mao_d": Vector3(0.85, 1.6, 0.2), "mao_e": Vector3(-0.7, 1.9, 0.1), "dedos_d": 0.8, "dedos_e": 0.8 }],
		"volta": { "quadril": Vector3(0, -0.45, 0.1), "corpo": Vector3(0, 0.6, 0), "tronco": Vector3(-0.4, 0, 0), "cabeca": Vector3(0.3, -0.4, 0), "pe_d": Vector3(0.2, 0.12, -0.7), "pe_e": Vector3(-0.3, 0.12, 0.35), "mao_d": Vector3(0.9, 1.1, 0.1), "mao_e": Vector3(-0.65, 0.35, 0.35), "dedos_d": 0.8, "dedos_e": 0.2 },
	},
}
