class_name PosesVocalista
extends RefCounted
## Poses do Vocalista. Como ler cada uma: poses.gd.

## Parado e ereto, com o ferro em pe na frente e as duas maos no alto dele.
const NO_PEDESTAL := { "quadril": Vector3(0, -0.12, 0.06), "tronco": Vector3(-0.12, 0, 0), "cabeca": Vector3(0.05, 0, 0), "mao_d": Vector3(0.09, 1.34, -0.4), "mao_e": Vector3(-0.09, 1.2, -0.42),
	"pe_e": Vector3(-0.32, 0.12, -0.3), "pe_d": Vector3(0.34, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": 1.0 }

## Alto e sem pressa: braco comprido, bota e cabelo.
const COMUNS := {
	# Costas da mao, com o bracelete de espetos.
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.06, 0.05), "tronco": Vector3(0, 1.1, 0), "cabeca": Vector3(0.05, -0.85, 0), "mao_d": Vector3(-0.4, 1.42, -0.3), "mao_e": Vector3(-0.45, 0.95, 0.1), "pe_e": Vector3(-0.24, 0.12, -0.24), "pe_d": Vector3(0.28, 0.12, 0.26), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.12, -0.15), "tronco": Vector3(-0.15, 0.5, 0), "cabeca": Vector3(0.05, -0.35, 0), "mao_d": Vector3(0.12, 1.36, -1.25), "mao_e": Vector3(-0.5, 0.9, 0.25), "pe_e": Vector3(-0.26, 0.12, -0.3), "pe_d": Vector3(0.28, 0.12, -0.35), "dedos_d": 1.0 }],
	},
	# Palma reta, com o corpo atras.
	&"leve_2": {
		"preparo": { "quadril": Vector3(0, -0.1, 0.06), "tronco": Vector3(-0.05, 0.9, 0), "cabeca": Vector3(0.05, -0.6, 0), "mao_e": Vector3(-0.5, 1.2, 0.25), "mao_d": Vector3(0.25, 1.15, -0.45), "pe_e": Vector3(-0.28, 0.12, 0.28), "pe_d": Vector3(0.26, 0.12, -0.28), "dedos_e": 0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.16, -0.22), "tronco": Vector3(-0.22, -0.8, 0), "cabeca": Vector3(0.1, 0.55, 0), "mao_e": Vector3(0.0, 1.3, -1.24), "mao_d": Vector3(0.45, 1.0, 0.15), "pe_e": Vector3(-0.28, 0.12, -0.5), "pe_d": Vector3(0.3, 0.12, 0.4), "punho_e": 1.3, "dedos_e": -0.5 }],
	},
	# Cabecada de quem ouviu a musica certa.
	&"leve_3": {
		"preparo": { "quadril": Vector3(0, 0.02, 0.12), "tronco": Vector3(0.45, 0.1, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(0.55, 1.1, 0.2), "mao_e": Vector3(-0.55, 1.1, 0.2), "pe_e": Vector3(-0.26, 0.12, -0.3), "pe_d": Vector3(0.28, 0.12, 0.26), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.3), "tronco": Vector3(-0.95, 0, 0), "cabeca": Vector3(-0.35, 0, 0), "mao_d": Vector3(0.55, 1.0, 0.35), "mao_e": Vector3(-0.55, 1.0, 0.35), "pe_e": Vector3(-0.28, 0.12, -0.5), "pe_d": Vector3(0.3, 0.12, 0.4), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	# Sola da bota no peito, de cima.
	&"leve_4": {
		"preparo": { "quadril": Vector3(0, 0.0, 0.1), "tronco": Vector3(0.2, 0.25, 0), "cabeca": Vector3(-0.05, -0.2, 0), "pe_d": Vector3(0.18, 0.95, -0.3), "pe_e": Vector3(-0.12, 0.12, 0.05), "mao_e": Vector3(-0.6, 1.25, -0.1), "mao_d": Vector3(0.6, 1.15, 0.1) },
		"acerto": [{ "quadril": Vector3(0, -0.02, -0.12), "tronco": Vector3(0.42, 0.1, 0), "cabeca": Vector3(-0.35, 0, 0), "pe_d": Vector3(0.1, 1.12, -1.02), "pe_e": Vector3(-0.12, 0.12, 0.05), "mao_e": Vector3(-0.7, 1.2, 0.1), "mao_d": Vector3(0.7, 1.1, 0.15) }],
	},
	# Esperou: joga o cabelo para tras e desce com o punho de espetos.
	&"leve_ritmo": {
		"preparo": { "quadril": Vector3(0, 0.03, 0.1), "tronco": Vector3(0.3, -0.45, 0), "cabeca": Vector3(0.5, 0.2, 0), "mao_d": Vector3(0.38, 2.05, 0.15), "mao_e": Vector3(-0.4, 1.0, -0.3), "pe_e": Vector3(-0.25, 0.12, -0.3), "pe_d": Vector3(0.28, 0.12, 0.25), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.2), "tronco": Vector3(-0.65, 0.4, 0), "cabeca": Vector3(0.3, -0.3, 0), "mao_d": Vector3(0.05, 1.0, -1.08), "mao_e": Vector3(-0.6, 1.0, 0.3), "pe_e": Vector3(-0.3, 0.12, -0.55), "pe_d": Vector3(0.32, 0.12, 0.42), "punho_d": 1.4, "dedos_d": 1.0 }],
	},
	# O braco inteiro, da ponta da ombreira ate os espetos.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, -0.16, 0.16), "tronco": Vector3(0.15, -1.3, 0.1), "cabeca": Vector3(0.05, 0.95, 0), "mao_d": Vector3(0.95, 1.35, 0.45), "mao_e": Vector3(-0.25, 1.3, -0.5), "pe_e": Vector3(-0.3, 0.12, -0.32), "pe_d": Vector3(0.34, 0.12, 0.36), "dedos_d": -0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.3), "tronco": Vector3(-0.3, 1.05, -0.12), "cabeca": Vector3(0.2, -0.8, 0), "mao_d": Vector3(-0.1, 1.35, -1.26), "mao_e": Vector3(-0.6, 1.05, 0.35), "pe_e": Vector3(-0.32, 0.12, -0.58), "pe_d": Vector3(0.34, 0.18, 0.46), "punho_d": 1.2, "dedos_d": -0.4 }],
	},
	# Ombro de espetos primeiro.
	&"pesado_abre": {
		"preparo": { "quadril": Vector3(0, -0.26, 0.18), "corpo": Vector3(0, -0.6, 0), "tronco": Vector3(-0.25, -0.2, 0), "cabeca": Vector3(0.1, 0.7, 0), "mao_e": Vector3(-0.25, 1.0, -0.2), "mao_d": Vector3(0.45, 0.95, 0.15), "pe_e": Vector3(-0.35, 0.12, -0.2), "pe_d": Vector3(0.38, 0.12, 0.3), "dedos_e": 1.0, "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.48), "corpo": Vector3(0, -1.0, 0), "tronco": Vector3(-0.3, 0, 0.42), "cabeca": Vector3(0.15, 0.9, 0), "mao_e": Vector3(-0.35, 0.85, -0.1), "mao_d": Vector3(0.5, 1.1, 0.35), "pe_e": Vector3(-0.55, 0.12, -0.1), "pe_d": Vector3(0.6, 0.18, 0.15), "dedos_e": 1.0, "dedos_d": 1.0 }],
	},
	# Joelho, puxando o outro para baixo.
	&"pesado_meio": {
		"preparo": { "quadril": Vector3(0, -0.14, 0.05), "tronco": Vector3(-0.15, 0.2, 0), "cabeca": Vector3(0.05, -0.1, 0), "mao_d": Vector3(0.28, 1.55, -0.75), "mao_e": Vector3(-0.28, 1.55, -0.75), "pe_e": Vector3(-0.2, 0.12, -0.2), "pe_d": Vector3(0.28, 0.12, 0.45), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, 0.05, -0.32), "tronco": Vector3(-0.1, -0.1, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.3, 1.0, -0.62), "mao_e": Vector3(-0.3, 1.0, -0.62), "pe_e": Vector3(-0.14, 0.18, -0.05), "pe_d": Vector3(0.14, 0.75, -0.35), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	&"aereo": {
		"preparo": { "corpo": Vector3(0.15, 0, 0), "tronco": Vector3(0.1, 0.8, 0), "cabeca": Vector3(-0.1, -0.5, 0), "mao_d": Vector3(-0.3, 1.6, -0.35), "mao_e": Vector3(-0.6, 1.3, 0.2), "pe_d": Vector3(0.2, 0.5, 0.3), "pe_e": Vector3(-0.2, 0.55, -0.05), "dedos_d": 1.0 },
		"acerto": [{ "corpo": Vector3(-0.2, 0, 0), "tronco": Vector3(-0.25, 0.4, 0), "cabeca": Vector3(0.2, -0.3, 0), "mao_d": Vector3(0.2, 1.05, -1.1), "mao_e": Vector3(-0.65, 1.4, 0.2), "pe_d": Vector3(0.22, 0.45, 0.4), "pe_e": Vector3(-0.22, 0.65, 0.0), "dedos_d": 1.0 }],
	},
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0.25, 0, 0), "tronco": Vector3(0.3, 0, 0), "cabeca": Vector3(0.45, 0, 0), "mao_d": Vector3(0.6, 1.5, 0.2), "mao_e": Vector3(-0.6, 1.5, 0.2), "pe_d": Vector3(0.2, 0.6, 0.1), "pe_e": Vector3(-0.2, 0.5, 0.2), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "corpo": Vector3(-0.45, 0, 0), "tronco": Vector3(-0.8, 0, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.6, 1.25, 0.4), "mao_e": Vector3(-0.6, 1.25, 0.4), "pe_d": Vector3(0.22, 0.5, 0.45), "pe_e": Vector3(-0.22, 0.6, 0.35), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	&"aereo_3": {
		"preparo": { "corpo": Vector3(0.35, 0, 0), "tronco": Vector3(-0.1, 0.3, 0), "cabeca": Vector3(-0.1, -0.2, 0), "pe_d": Vector3(0.14, 1.0, -0.2), "pe_e": Vector3(-0.18, 0.5, 0.15), "mao_e": Vector3(-0.6, 1.4, 0.1), "mao_d": Vector3(0.6, 1.3, 0.1) },
		"acerto": [{ "corpo": Vector3(0.3, 0, 0), "tronco": Vector3(0.2, 0.1, 0), "cabeca": Vector3(-0.4, 0, 0), "pe_d": Vector3(0.1, 0.35, -1.0), "pe_e": Vector3(-0.2, 0.6, 0.2), "mao_e": Vector3(-0.75, 1.4, 0.3), "mao_d": Vector3(0.75, 1.3, 0.3) }],
	},
}

const GOLPES := {
	# Enche o peito, e solta com o corpo dobrado por cima do microfone.
	&"gutural": {
		"preparo": { "quadril": Vector3(0, -0.02, 0.14), "tronco": Vector3(0.38, 0, 0), "cabeca": Vector3(0.45, 0, 0), "mao_d": Vector3(0.1, 1.38, -0.36), "mao_e": Vector3(-0.1, 1.24, -0.38), "pe_e": Vector3(-0.32, 0.12, -0.3), "pe_d": Vector3(0.34, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [
			{ "quadril": Vector3(0, -0.24, 0.0), "tronco": Vector3(-0.52, 0.05, 0), "cabeca": Vector3(0.38, 0, 0.06), "mao_d": Vector3(0.1, 1.36, -0.48), "mao_e": Vector3(-0.1, 1.2, -0.48), "pe_e": Vector3(-0.38, 0.12, -0.42), "pe_d": Vector3(0.4, 0.12, 0.42), "dedos_d": 1.0, "dedos_e": 1.0 },
			{ "quadril": Vector3(0, -0.28, 0.0), "tronco": Vector3(-0.6, -0.05, 0), "cabeca": Vector3(0.44, 0, -0.06), "mao_d": Vector3(0.1, 1.34, -0.48), "mao_e": Vector3(-0.1, 1.18, -0.48), "pe_e": Vector3(-0.38, 0.12, -0.42), "pe_d": Vector3(0.4, 0.12, 0.42), "dedos_d": 1.0, "dedos_e": 1.0 },
		],
		"volta": { "quadril": Vector3(0, -0.16, 0.05), "tronco": Vector3(-0.35, 0, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.1, 1.3, -0.42), "mao_e": Vector3(-0.35, 0.8, -0.1), "pe_e": Vector3(-0.34, 0.12, -0.32), "pe_d": Vector3(0.36, 0.12, 0.32), "dedos_d": 1.0 },
	},
	# Dardo: o ferro atras da orelha, e o corpo inteiro vai junto.
	&"pedestal": {
		"preparo": { "quadril": Vector3(0, -0.08, 0.18), "tronco": Vector3(0.3, -0.95, 0.05), "cabeca": Vector3(0, 0.8, 0), "mao_d": Vector3(0.5, 1.75, 0.35), "mao_e": Vector3(-0.15, 1.5, -0.7), "pe_e": Vector3(-0.26, 0.3, -0.45), "pe_d": Vector3(0.32, 0.12, 0.34), "dedos_d": 1.0, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.3), "tronco": Vector3(-0.6, 0.75, 0), "cabeca": Vector3(0.4, -0.55, 0), "mao_d": Vector3(0.05, 1.25, -1.2), "mao_e": Vector3(-0.6, 1.0, 0.35), "pe_e": Vector3(-0.3, 0.12, -0.6), "pe_d": Vector3(0.32, 0.25, 0.5), "dedos_d": -0.4 }],
	},
	# Mao aberta para o lado, chamando; quando vem, fecha.
	&"volta_pedestal": {
		"preparo": { "quadril": Vector3(0, -0.06, 0), "tronco": Vector3(-0.05, 0.5, 0), "cabeca": Vector3(0.05, -0.4, 0), "mao_d": Vector3(0.12, 1.45, -0.85), "mao_e": Vector3(-0.4, 0.9, 0.05), "dedos_d": -0.5 },
		"acerto": [{ "quadril": Vector3(0, -0.14, 0.12), "tronco": Vector3(0.2, -0.75, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.6, 1.4, 0.15), "mao_e": Vector3(-0.3, 1.05, -0.35), "pe_e": Vector3(-0.3, 0.12, -0.35), "pe_d": Vector3(0.34, 0.12, 0.3), "dedos_d": 1.0 }],
	},
	# Aperta o peito com as duas maos e abre os bracos de uma vez.
	&"sangria": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.05), "tronco": Vector3(-0.7, 0, 0), "cabeca": Vector3(-0.35, 0, 0), "mao_d": Vector3(-0.1, 1.1, -0.42), "mao_e": Vector3(0.1, 1.05, -0.44), "pe_e": Vector3(-0.28, 0.12, -0.15), "pe_d": Vector3(0.28, 0.12, 0.15), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, 0.0, 0.05), "tronco": Vector3(0.45, 0, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(0.95, 1.5, 0.1), "mao_e": Vector3(-0.95, 1.5, 0.1), "pe_e": Vector3(-0.4, 0.12, -0.15), "pe_d": Vector3(0.4, 0.12, 0.15), "dedos_d": -0.5, "dedos_e": -0.5 }],
	},
	# Divide a plateia com os bracos, espera, e manda bater.
	&"muro": {
		"preparo": { "quadril": Vector3(0, -0.06, 0.04), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_d": Vector3(0.12, 1.4, -0.55), "mao_e": Vector3(-0.12, 1.4, -0.55), "pe_e": Vector3(-0.3, 0.12, -0.12), "pe_d": Vector3(0.3, 0.12, 0.12), "punho_d": 1.2, "punho_e": 1.2 },
		"acerto": [{ "quadril": Vector3(0, -0.02, 0.04), "tronco": Vector3(0.25, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.98, 1.6, -0.15), "mao_e": Vector3(-0.98, 1.6, -0.15), "pe_e": Vector3(-0.34, 0.12, -0.12), "pe_d": Vector3(0.34, 0.12, 0.12), "dedos_d": -0.4, "dedos_e": -0.4 }],
		"momentos": [
			[0.5, { "quadril": Vector3(0, 0.02, 0.08), "tronco": Vector3(0.35, 0, 0), "cabeca": Vector3(0.35, 0, 0), "mao_d": Vector3(0.7, 2.1, -0.05), "mao_e": Vector3(-0.7, 2.1, -0.05), "pe_e": Vector3(-0.34, 0.12, -0.12), "pe_d": Vector3(0.34, 0.12, 0.12), "dedos_d": 1.0, "dedos_e": 1.0 }],
			[0.84, { "quadril": Vector3(0, -0.36, -0.05), "tronco": Vector3(-0.75, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.14, 0.85, -0.7), "mao_e": Vector3(-0.14, 0.85, -0.7), "pe_e": Vector3(-0.42, 0.12, -0.25), "pe_d": Vector3(0.42, 0.12, 0.25), "dedos_d": 1.0, "dedos_e": 1.0 }],
		],
	},
	# Tres cabecadas, com o cabelo todo indo junto.
	&"vocalista_bate_cabeca": {
		"preparo": { "quadril": Vector3(0, 0.02, 0.12), "tronco": Vector3(0.45, 0.1, 0), "cabeca": Vector3(0.65, 0, 0), "mao_d": Vector3(0.6, 1.2, -0.1), "mao_e": Vector3(-0.6, 1.2, -0.1), "pe_e": Vector3(-0.34, 0.12, -0.32), "pe_d": Vector3(0.36, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [
			{ "quadril": Vector3(0, -0.24, -0.26), "tronco": Vector3(-1.0, 0.12, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_d": Vector3(0.6, 1.0, 0.2), "mao_e": Vector3(-0.6, 1.0, 0.2), "pe_e": Vector3(-0.36, 0.12, -0.5), "pe_d": Vector3(0.38, 0.12, 0.38), "dedos_d": 1.0, "dedos_e": 1.0 },
			{ "quadril": Vector3(0, -0.14, -0.28), "tronco": Vector3(-0.5, -0.25, 0.15), "cabeca": Vector3(0.15, 0.2, 0.2), "mao_d": Vector3(0.62, 1.1, 0.1), "mao_e": Vector3(-0.62, 1.1, 0.1), "pe_e": Vector3(-0.36, 0.12, -0.5), "pe_d": Vector3(0.38, 0.12, 0.38), "dedos_d": 1.0, "dedos_e": 1.0 },
			{ "quadril": Vector3(0, -0.32, -0.36), "tronco": Vector3(-1.15, 0, 0), "cabeca": Vector3(-0.4, 0, 0), "mao_d": Vector3(0.65, 1.0, 0.4), "mao_e": Vector3(-0.65, 1.0, 0.4), "pe_e": Vector3(-0.38, 0.12, -0.62), "pe_d": Vector3(0.4, 0.12, 0.42), "dedos_d": 1.0, "dedos_e": 1.0 },
		],
	},
	# Agarra o ferro com uma mao e abre a outra para a plateia.
	&"vocalista_refrao": {
		"preparo": { "quadril": Vector3(0, -0.02, 0.12), "tronco": Vector3(0.32, 0.15, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.05, 1.38, -0.38), "mao_e": Vector3(-0.5, 1.5, 0.1), "pe_e": Vector3(-0.3, 0.12, -0.3), "pe_d": Vector3(0.32, 0.12, 0.3), "dedos_d": 1.0, "dedos_e": -0.4 },
		"acerto": [
			{ "quadril": Vector3(0.04, -0.2, -0.05), "tronco": Vector3(-0.45, 0.2, 0.08), "cabeca": Vector3(0.35, -0.1, 0.1), "mao_d": Vector3(0.05, 1.36, -0.48), "mao_e": Vector3(-0.85, 1.25, -0.25), "pe_e": Vector3(-0.36, 0.12, -0.42), "pe_d": Vector3(0.38, 0.12, 0.38), "dedos_d": 1.0, "dedos_e": -0.5 },
			{ "quadril": Vector3(-0.04, -0.24, -0.05), "tronco": Vector3(-0.55, -0.05, -0.08), "cabeca": Vector3(0.42, 0.1, -0.1), "mao_d": Vector3(0.05, 1.34, -0.48), "mao_e": Vector3(-0.7, 1.75, -0.35), "pe_e": Vector3(-0.36, 0.12, -0.42), "pe_d": Vector3(0.38, 0.12, 0.38), "dedos_d": 1.0, "dedos_e": -0.5 },
		],
	},
	# Laco de microfone: o pulso roda no alto, o corpo acompanha.
	&"vocalista_cabo": {
		"preparo": { "quadril": Vector3(0, -0.1, 0.05), "tronco": Vector3(0.1, -0.9, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.6, 1.75, 0.2), "mao_e": Vector3(-0.35, 1.05, -0.3), "pe_e": Vector3(-0.3, 0.12, -0.28), "pe_d": Vector3(0.32, 0.12, 0.28), "dedos_d": 1.0 },
		"acerto": [
			{ "quadril": Vector3(0, -0.16, -0.05), "tronco": Vector3(-0.05, 0.7, 0), "cabeca": Vector3(0.05, -0.45, 0), "mao_d": Vector3(-0.1, 1.85, -0.5), "mao_e": Vector3(-0.65, 1.0, 0.2), "pe_e": Vector3(-0.36, 0.12, -0.3), "pe_d": Vector3(0.36, 0.12, 0.3), "dedos_d": 1.0 },
			{ "quadril": Vector3(0, -0.18, -0.02), "tronco": Vector3(0.1, 0.1, 0.12), "cabeca": Vector3(0.1, 0, -0.1), "mao_d": Vector3(-0.25, 2.0, 0.15), "mao_e": Vector3(-0.7, 1.0, 0.05), "pe_e": Vector3(-0.38, 0.12, -0.3), "pe_d": Vector3(0.38, 0.12, 0.28), "dedos_d": 1.0 },
			{ "quadril": Vector3(0, -0.24, -0.15), "tronco": Vector3(-0.3, 0.9, 0), "cabeca": Vector3(0.15, -0.65, 0), "mao_d": Vector3(-0.05, 1.35, -1.0), "mao_e": Vector3(-0.7, 1.05, 0.3), "pe_e": Vector3(-0.36, 0.12, -0.5), "pe_d": Vector3(0.38, 0.12, 0.4), "dedos_d": 1.0 },
		],
	},
	# O ferro atras das costas e depois no chao, com o peso todo.
	&"vocalista_breakdown": {
		"preparo": { "quadril": Vector3(0, 0.05, 0.14), "tronco": Vector3(0.45, -0.1, 0), "cabeca": Vector3(0.1, 0, 0), "mao_d": Vector3(0.12, 2.02, 0.12), "mao_e": Vector3(-0.08, 1.9, -0.22), "pe_e": Vector3(-0.3, 0.3, -0.35), "pe_d": Vector3(0.32, 0.12, 0.26), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.48, -0.22), "tronco": Vector3(-0.95, 0.05, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.06, 0.58, -0.92), "mao_e": Vector3(-0.06, 0.78, -0.55), "pe_e": Vector3(-0.38, 0.12, -0.6), "pe_d": Vector3(0.42, 0.12, 0.45), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	# Puxa de baixo para cima com as garras.
	&"vocalista_gancho": {
		"preparo": { "quadril": Vector3(0, -0.38, 0.1), "tronco": Vector3(-0.35, -0.8, 0), "cabeca": Vector3(0.25, 0.6, 0), "mao_d": Vector3(0.5, 0.62, 0.1), "mao_e": Vector3(0.22, 0.95, -0.15), "pe_e": Vector3(-0.34, 0.12, -0.34), "pe_d": Vector3(0.36, 0.12, 0.32), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "quadril": Vector3(0, 0.02, -0.15), "tronco": Vector3(0.3, 0.45, 0), "cabeca": Vector3(0.25, -0.3, 0), "mao_d": Vector3(0.05, 1.75, -0.72), "mao_e": Vector3(-0.1, 1.38, -0.5), "pe_e": Vector3(-0.3, 0.12, -0.42), "pe_d": Vector3(0.34, 0.25, 0.35), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	&"vocalista_cabo_solto": {
		"preparo": { "corpo": Vector3(0.1, 0, 0), "tronco": Vector3(0.15, -0.8, 0), "cabeca": Vector3(-0.1, 0.6, 0), "mao_d": Vector3(0.65, 1.8, 0.25), "mao_e": Vector3(-0.4, 1.3, -0.35), "pe_d": Vector3(0.22, 0.55, 0.25), "pe_e": Vector3(-0.22, 0.6, 0.0), "dedos_d": 1.0 },
		"acerto": [
			{ "corpo": Vector3(-0.2, 0, 0), "tronco": Vector3(-0.3, 0.75, 0), "cabeca": Vector3(0.25, -0.5, 0), "mao_d": Vector3(0.05, 1.25, -1.05), "mao_e": Vector3(-0.7, 1.4, 0.2), "pe_d": Vector3(0.24, 0.5, 0.4), "pe_e": Vector3(-0.24, 0.65, 0.05), "dedos_d": 1.0 },
			{ "corpo": Vector3(-0.25, 0, 0), "tronco": Vector3(-0.4, 0.5, 0), "cabeca": Vector3(0.3, -0.35, 0), "mao_d": Vector3(0.2, 1.05, -1.0), "mao_e": Vector3(-0.75, 1.5, 0.15), "pe_d": Vector3(0.26, 0.65, 0.1), "pe_e": Vector3(-0.26, 0.5, 0.4), "dedos_d": 1.0 },
		],
	},
	# Se joga do palco de bracos abertos, de peito.
	&"vocalista_palco": {
		"preparo": { "corpo": Vector3(0.35, 0, 0), "tronco": Vector3(0.3, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.75, 1.9, 0.0), "mao_e": Vector3(-0.75, 1.9, 0.0), "pe_d": Vector3(0.2, 0.5, 0.35), "pe_e": Vector3(-0.2, 0.55, 0.3), "dedos_d": -0.4, "dedos_e": -0.4 },
		"acerto": [{ "corpo": Vector3(-1.2, 0, 0), "tronco": Vector3(0.25, 0, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(0.95, 1.65, 0.0), "mao_e": Vector3(-0.95, 1.65, 0.0), "pe_d": Vector3(0.26, 0.15, 0.1), "pe_e": Vector3(-0.26, 0.2, 0.15), "dedos_d": -0.4, "dedos_e": -0.4 }],
		"volta": { "quadril": Vector3(0, -0.5, 0.05), "tronco": Vector3(-0.6, 0.2, 0), "cabeca": Vector3(0.45, -0.1, 0), "mao_d": Vector3(0.38, 0.14, -0.5), "mao_e": Vector3(-0.4, 0.16, -0.45), "pe_e": Vector3(-0.38, 0.12, -0.3), "pe_d": Vector3(0.42, 0.12, 0.4), "dedos_d": -0.3, "dedos_e": -0.3 },
	},
}
