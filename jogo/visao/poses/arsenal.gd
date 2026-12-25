class_name PosesArsenal
extends RefCounted
## Poses da Arsenal. Como ler cada uma: poses.gd.

## Golpes de oficina: ombro, soqueira e as duas maos juntas.
const COMUNS := {
	# Direto de quem aperta parafuso: ombro na frente.
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.1, 0.08), "tronco": Vector3(-0.1, -0.85, 0), "cabeca": Vector3(0, 0.4, 0), "mao_d": Vector3(0.5, 1.28, 0.32), "mao_e": Vector3(-0.22, 1.22, -0.45), "punho_d": 1.25 },
		"acerto": [
			{ "quadril": Vector3(0, -0.14, -0.22), "tronco": Vector3(-0.35, 0.95, 0.06), "cabeca": Vector3(0.05, -0.5, 0), "mao_d": Vector3(0, 1.3, -1.27), "mao_e": Vector3(-0.36, 1.18, -0.05), "pe_d": Vector3(0.26, 0.14, 0.45), "pe_e": Vector3(-0.24, 0.12, -0.5), "punho_d": 1.6 },
		],
	},
	# Cruzado de esquerda por cima, com a soqueira.
	&"leve_2": {
		"preparo": { "quadril": Vector3(0, -0.12, 0), "tronco": Vector3(0, 1.05, 0), "cabeca": Vector3(0, -0.5, 0), "mao_d": Vector3(0.28, 1.2, -0.42), "mao_e": Vector3(-0.62, 1.45, 0.35), "punho_e": 1.25 },
		"acerto": [
			{ "quadril": Vector3(0, -0.18, -0.2), "tronco": Vector3(-0.4, -1, 0.12), "cabeca": Vector3(0.1, 0.5, 0), "mao_d": Vector3(0.4, 1.12, 0.1), "mao_e": Vector3(0.1, 1.22, -1.26), "pe_d": Vector3(0.24, 0.12, -0.42), "pe_e": Vector3(-0.26, 0.14, 0.42), "punho_e": 1.7 },
		],
	},
	# Martelada com os dois punhos fechados juntos, de lado.
	&"pesado_abre": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.16), "tronco": Vector3(0.15, -1.2, 0), "cabeca": Vector3(0, 0.7, 0), "mao_d": Vector3(0.7, 1.5, 0.45), "mao_e": Vector3(0.42, 1.42, 0.4), "pe_d": Vector3(0.28, 0.12, 0.42), "pe_e": Vector3(-0.24, 0.12, -0.18), "punho_d": 1.4, "punho_e": 1.4 },
		"acerto": [
			{ "quadril": Vector3(0, -0.28, -0.26), "tronco": Vector3(-0.45, 0.95, 0), "cabeca": Vector3(0.1, -0.4, 0), "mao_d": Vector3(-0.08, 1.12, -1.18), "mao_e": Vector3(-0.24, 1.18, -1.05), "pe_d": Vector3(0.28, 0.15, 0.55), "pe_e": Vector3(-0.28, 0.12, -0.58), "punho_d": 1.8, "punho_e": 1.8 },
		],
	},
	# Ombrada: entra com o corpo e a mao segura o braco.
	&"pesado_meio": {
		"preparo": { "quadril": Vector3(0, -0.24, 0.14), "tronco": Vector3(-0.1, -0.5, 0), "cabeca": Vector3(0, 0.3, 0), "mao_d": Vector3(0.3, 1.05, -0.1), "mao_e": Vector3(-0.1, 1.2, -0.4), "pe_d": Vector3(0.28, 0.12, 0.4), "pe_e": Vector3(-0.24, 0.12, -0.1) },
		"acerto": [
			{ "quadril": Vector3(0, -0.22, -0.55), "corpo": Vector3(-0.2, 0.5, 0), "tronco": Vector3(-0.45, 0.75, 0.1), "cabeca": Vector3(0.2, -0.7, 0), "mao_d": Vector3(0.05, 1.12, -0.95), "mao_e": Vector3(0.18, 1.02, -0.62), "pe_d": Vector3(0.24, 0.2, 0.62), "pe_e": Vector3(-0.24, 0.12, -0.72), "punho_d": 1.2 },
		],
	},
	# Marretada com as maos juntas, de cima.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, 0.04, 0.12), "tronco": Vector3(0.5, 0.1, 0), "cabeca": Vector3(0.1, 0, 0), "mao_d": Vector3(0.1, 2, 0.38), "mao_e": Vector3(-0.1, 2, 0.38), "pe_d": Vector3(0.24, 0.12, 0.3), "pe_e": Vector3(-0.22, 0.4, -0.35), "punho_d": 1.4, "punho_e": 1.4 },
		"acerto": [
			{ "quadril": Vector3(0, -0.34, -0.24), "tronco": Vector3(-0.95, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_d": Vector3(0.1, 0.72, -1.2), "mao_e": Vector3(-0.1, 0.72, -1.2), "pe_d": Vector3(0.3, 0.12, 0.42), "pe_e": Vector3(-0.3, 0.12, -0.6), "punho_d": 1.9, "punho_e": 1.9 },
		],
	},
	# Joelhada.
	&"aereo": {
		"preparo": { "corpo": Vector3(0.15, 0, 0), "tronco": Vector3(-0.15, -0.4, 0), "cabeca": Vector3(0, 0.2, 0), "mao_d": Vector3(0.4, 1.3, -0.35), "mao_e": Vector3(-0.4, 1.35, -0.35), "pe_d": Vector3(0.2, 0.45, 0.35), "pe_e": Vector3(-0.18, 0.55, 0.1) },
		"acerto": [
			{ "quadril": Vector3(0, 0.05, -0.15), "corpo": Vector3(0.35, 0, 0), "tronco": Vector3(-0.25, 0.3, 0), "cabeca": Vector3(0.1, -0.2, 0), "mao_d": Vector3(0.5, 1.15, 0.3), "mao_e": Vector3(-0.5, 1.2, 0.25), "pe_d": Vector3(0.1, 0.95, -0.72), "pe_e": Vector3(-0.18, 0.3, 0.25) },
		],
	},
	# Cotovelo virando o corpo.
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0, 1, 0), "tronco": Vector3(0, 0.7, 0), "cabeca": Vector3(0, -0.7, 0), "mao_d": Vector3(0.3, 1.3, -0.35), "mao_e": Vector3(-0.5, 1.35, 0.2), "pe_d": Vector3(0.2, 0.6, 0.2), "pe_e": Vector3(-0.18, 0.5, 0.1), "punho_e": 1.2 },
		"acerto": [
			{ "corpo": Vector3(-0.1, -0.6, 0), "tronco": Vector3(-0.2, -0.9, 0.1), "cabeca": Vector3(0, 0.7, 0), "mao_d": Vector3(0.45, 1.1, 0.25), "mao_e": Vector3(0.02, 1.32, -1.1), "pe_d": Vector3(0.2, 0.7, 0.35), "pe_e": Vector3(-0.18, 0.4, -0.2), "punho_e": 1.5 },
		],
	},
}
const GOLPES := {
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
	# Escopeta de tras para a frente: quem bate e a coronha.
	&"arsenal_coronha": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.18), "tronco": Vector3(0.05, -1.05, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.5, 1.32, 0.35), "mao_e": Vector3(0.22, 1.2, -0.25), "pe_d": Vector3(0.28, 0.12, 0.42), "pe_e": Vector3(-0.22, 0.12, -0.2) },
		"acerto": [
			{ "quadril": Vector3(0, -0.24, -0.34), "tronco": Vector3(-0.4, 0.85, 0), "cabeca": Vector3(0.1, -0.4, 0), "mao_d": Vector3(0.08, 1.3, -1), "mao_e": Vector3(-0.1, 1.12, -0.62), "pe_d": Vector3(0.28, 0.16, 0.58), "pe_e": Vector3(-0.26, 0.12, -0.66) },
		],
	},
	# Marreta na horizontal, duas maos, uma volta inteira.
	&"arsenal_giro": {
		"preparo": { "quadril": Vector3(0, -0.26, 0.1), "corpo": Vector3(0, -0.6, 0), "tronco": Vector3(-0.05, -1, 0), "cabeca": Vector3(0, 0.8, 0), "mao_d": Vector3(0.72, 1.1, 0.35), "mao_e": Vector3(0.42, 1.05, 0.15), "pe_d": Vector3(0.34, 0.12, 0.36), "pe_e": Vector3(-0.32, 0.12, -0.2) },
		"acerto": [
			{ "quadril": Vector3(0, -0.22, 0), "corpo": Vector3(0, -0.4, 0), "tronco": Vector3(-0.2, 0.3, 0.1), "cabeca": Vector3(0, -0.3, 0), "mao_d": Vector3(0.3, 1.12, -0.95), "mao_e": Vector3(0.05, 1.1, -0.75), "pe_d": Vector3(0.4, 0.12, 0.3), "pe_e": Vector3(-0.36, 0.12, -0.3) },
		],
		"volta": { "quadril": Vector3(0, -0.28, -0.1), "corpo": Vector3(0, 0.5, 0), "tronco": Vector3(-0.25, 0.8, 0), "cabeca": Vector3(0, -0.5, 0), "mao_d": Vector3(-0.5, 0.85, -0.6), "mao_e": Vector3(-0.6, 0.95, -0.35), "pe_d": Vector3(0.34, 0.12, 0.35), "pe_e": Vector3(-0.34, 0.12, -0.4) },
		"gira": Vector3(0, TAU, 0), "sobe": 0.0,
	},
	# Encosta o cano na barriga dele.
	&"arsenal_queima_roupa": {
		"preparo": { "quadril": Vector3(0, -0.28, 0.12), "tronco": Vector3(-0.2, -0.75, 0), "cabeca": Vector3(0.05, 0.5, 0), "mao_d": Vector3(0.36, 0.92, 0.18), "mao_e": Vector3(0.2, 1, -0.4), "pe_d": Vector3(0.28, 0.12, 0.4), "pe_e": Vector3(-0.26, 0.12, -0.28) },
		"acerto": [
			{ "quadril": Vector3(0, -0.26, -0.3), "tronco": Vector3(-0.35, -0.2, 0), "cabeca": Vector3(0.15, 0.1, 0), "mao_d": Vector3(0.2, 1, -0.62), "mao_e": Vector3(0.05, 1.05, -1), "pe_d": Vector3(0.28, 0.12, 0.5), "pe_e": Vector3(-0.28, 0.12, -0.6) },
		],
		"volta": { "quadril": Vector3(0, -0.14, 0.3), "tronco": Vector3(0.42, -0.4, 0), "cabeca": Vector3(-0.1, 0.2, 0), "mao_d": Vector3(0.34, 1.45, -0.1), "mao_e": Vector3(0.12, 1.4, -0.5), "pe_d": Vector3(0.28, 0.12, 0.55), "pe_e": Vector3(-0.2, 0.42, -0.3) },
	},
	# Marreta la em cima, na ponta dos pes, e o chao no fim.
	&"arsenal_racha": {
		"preparo": { "quadril": Vector3(0, 0.12, 0.14), "tronco": Vector3(0.55, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.12, 2.08, 0.32), "mao_e": Vector3(-0.1, 2, 0.2), "pe_d": Vector3(0.22, 0.2, 0.3), "pe_e": Vector3(-0.2, 0.5, -0.35), "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [
			{ "quadril": Vector3(0, -0.5, -0.3), "tronco": Vector3(-1.05, 0.1, 0), "cabeca": Vector3(0.55, 0, 0), "mao_d": Vector3(0.08, 0.62, -0.95), "mao_e": Vector3(-0.12, 0.7, -0.75), "pe_d": Vector3(0.34, 0.12, 0.4), "pe_e": Vector3(-0.34, 0.12, -0.62), "punho_d": 1.4, "punho_e": 1.4 },
		],
		"volta": { "quadril": Vector3(0, -0.46, -0.24), "tronco": Vector3(-0.85, 0.1, 0), "cabeca": Vector3(0.55, 0, 0), "mao_d": Vector3(0.1, 0.62, -0.88), "mao_e": Vector3(-0.3, 0.62, -0.4), "pe_d": Vector3(0.34, 0.12, 0.4), "pe_e": Vector3(-0.34, 0.12, -0.58) },
	},
	# Chave inglesa saindo do chao.
	&"arsenal_chave": {
		"preparo": { "quadril": Vector3(0, -0.4, 0.08), "tronco": Vector3(-0.4, -1, 0), "cabeca": Vector3(0.3, 0.6, 0), "mao_d": Vector3(0.55, 0.42, 0.42), "mao_e": Vector3(-0.25, 1.1, -0.42), "pe_d": Vector3(0.3, 0.12, 0.35), "pe_e": Vector3(-0.26, 0.12, -0.28) },
		"acerto": [
			{ "quadril": Vector3(0, 0.1, -0.2), "tronco": Vector3(0.35, 0.6, 0), "cabeca": Vector3(0.45, -0.3, 0), "mao_d": Vector3(0.12, 2, -0.75), "mao_e": Vector3(-0.5, 0.85, 0.3), "pe_d": Vector3(0.2, 0.3, 0.35), "pe_e": Vector3(-0.2, 0.12, -0.35), "punho_d": 1.2 },
		],
	},
	# Uma, outra, e o pe.
	&"arsenal_pistolas": {
		"preparo": { "corpo": Vector3(0.1, 0, 0), "tronco": Vector3(0, 0, 0), "cabeca": Vector3(0, 0, 0), "mao_d": Vector3(0.32, 1, -0.1), "mao_e": Vector3(-0.32, 1, -0.1), "pe_d": Vector3(0.2, 0.65, 0.15), "pe_e": Vector3(-0.18, 0.6, 0.05) },
		"acerto": [
			{ "corpo": Vector3(0.1, 0, 0), "tronco": Vector3(0, 0.75, 0), "cabeca": Vector3(0, -0.6, 0), "mao_d": Vector3(0.05, 1.42, -1.18), "mao_e": Vector3(-0.4, 1.05, -0.05), "pe_d": Vector3(0.2, 0.65, 0.3), "pe_e": Vector3(-0.18, 0.5, -0.1) },
			{ "corpo": Vector3(0.1, 0, 0), "tronco": Vector3(0, -0.75, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.42, 1.5, -0.35), "mao_e": Vector3(-0.05, 1.42, -1.18), "pe_d": Vector3(0.2, 0.5, 0.1), "pe_e": Vector3(-0.18, 0.7, 0.3) },
			{ "quadril": Vector3(0, 0, -0.1), "corpo": Vector3(0.6, 0, 0), "tronco": Vector3(0.1, 0.2, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_d": Vector3(0.62, 1.4, 0.3), "mao_e": Vector3(-0.62, 1.4, 0.3), "pe_d": Vector3(0.06, 1, -1.12), "pe_e": Vector3(-0.18, 0.65, 0.05) },
		],
	},
	# Cano para baixo, joelhos no peito.
	&"arsenal_coice": {
		"preparo": { "quadril": Vector3(0, 0.15, 0), "corpo": Vector3(0.1, 0, 0), "tronco": Vector3(-0.35, -0.3, 0), "cabeca": Vector3(-0.5, 0, 0), "mao_d": Vector3(0.2, 1.2, -0.35), "mao_e": Vector3(0, 1.05, -0.45), "pe_d": Vector3(0.22, 0.85, -0.1), "pe_e": Vector3(-0.22, 0.8, -0.05) },
		"acerto": [
			{ "quadril": Vector3(0, 0.05, 0), "corpo": Vector3(-0.3, 0, 0), "tronco": Vector3(-0.55, 0, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_d": Vector3(0.1, 0.62, -0.62), "mao_e": Vector3(-0.08, 0.42, -0.72), "pe_d": Vector3(0.3, 0.8, 0.3), "pe_e": Vector3(-0.3, 0.85, 0.25) },
		],
		"volta": { "quadril": Vector3(0, -0.44, -0.05), "tronco": Vector3(-0.5, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.15, 0.7, -0.55), "mao_e": Vector3(-0.1, 0.5, -0.65), "pe_d": Vector3(0.36, 0.12, 0.36), "pe_e": Vector3(-0.34, 0.12, -0.42) },
	},
}
