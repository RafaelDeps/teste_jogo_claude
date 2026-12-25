class_name PosesElementos
extends RefCounted
## Poses do Elementalista. Como ler cada uma: poses.gd.

## Golpes comuns so dela ou dele.
const COMUNS := {
	# Palma direita que empurra, a outra na cintura.
	&"leve_1": {
		"preparo": { "quadril": Vector3(0, -0.18, 0.1), "tronco": Vector3(-0.05, -0.9, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.4, 1, 0.25), "mao_e": Vector3(-0.15, 1.3, -0.55), "pe_e": Vector3(-0.26, 0.12, -0.3), "pe_d": Vector3(0.3, 0.12, 0.3), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "quadril": Vector3(0, -0.22, -0.2), "tronco": Vector3(-0.2, 0.7, 0), "cabeca": Vector3(0, -0.4, 0), "mao_d": Vector3(0.02, 1.32, -1.15), "mao_e": Vector3(-0.42, 0.95, 0.1), "pe_e": Vector3(-0.26, 0.12, -0.5), "pe_d": Vector3(0.3, 0.12, 0.42), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# A outra palma, por baixo.
	&"leve_2": {
		"preparo": { "quadril": Vector3(0, -0.22, 0.05), "tronco": Vector3(-0.1, 0.8, 0), "cabeca": Vector3(0, -0.5, 0), "mao_e": Vector3(-0.45, 0.85, 0.3), "mao_d": Vector3(0.2, 1.3, -0.6), "pe_e": Vector3(-0.28, 0.12, 0.3), "pe_d": Vector3(0.28, 0.12, -0.3), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "quadril": Vector3(0, -0.18, -0.2), "tronco": Vector3(-0.15, -0.75, 0), "cabeca": Vector3(0, 0.5, 0), "mao_e": Vector3(0, 1.1, -1.2), "mao_d": Vector3(0.45, 1.15, 0.05), "pe_d": Vector3(0.28, 0.12, -0.5), "pe_e": Vector3(-0.28, 0.12, 0.42), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# As duas maos varrem em circulo, como agua.
	&"leve_3": {
		"preparo": { "quadril": Vector3(-0.08, -0.2, 0.08), "tronco": Vector3(0, 1, 0), "cabeca": Vector3(0, -0.7, 0), "mao_d": Vector3(-0.4, 1.45, -0.2), "mao_e": Vector3(-0.75, 1.2, 0.2), "pe_e": Vector3(-0.36, 0.12, -0.15), "pe_d": Vector3(0.34, 0.12, 0.2), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "quadril": Vector3(0.1, -0.26, -0.18), "tronco": Vector3(-0.2, -0.85, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.75, 1.25, -0.75), "mao_e": Vector3(0.3, 1.05, -0.95), "pe_e": Vector3(-0.4, 0.12, -0.35), "pe_d": Vector3(0.4, 0.12, 0.25), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# Chute rodado baixo, com os bracos abertos.
	&"leve_4": {
		"preparo": { "corpo": Vector3(0, 0.9, 0), "quadril": Vector3(0, -0.15, 0), "tronco": Vector3(-0.1, 0.4, 0), "pe_d": Vector3(0.35, 0.4, 0.3), "mao_d": Vector3(0.6, 1.3, 0.2), "mao_e": Vector3(-0.6, 1.3, 0.1), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "corpo": Vector3(0.1, -0.6, 0.12), "quadril": Vector3(0, -0.1, -0.1), "tronco": Vector3(0.25, -0.3, 0), "pe_d": Vector3(0.1, 0.95, -1.15), "mao_d": Vector3(0.7, 1.35, 0.25), "mao_e": Vector3(-0.65, 1.25, 0.15), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# Junta as maos do lado e solta as duas palmas.
	&"pesado": {
		"preparo": { "quadril": Vector3(0, -0.32, 0.18), "tronco": Vector3(-0.05, -1.15, 0), "cabeca": Vector3(0, 0.9, 0), "mao_d": Vector3(0.4, 0.95, 0.35), "mao_e": Vector3(0.22, 1.1, 0.2), "pe_e": Vector3(-0.3, 0.12, -0.4), "pe_d": Vector3(0.34, 0.12, 0.42), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.35), "tronco": Vector3(-0.4, 0, 0), "cabeca": Vector3(0.15, 0, 0), "mao_d": Vector3(0.1, 1.3, -1.12), "mao_e": Vector3(-0.1, 1.12, -1.12), "pe_e": Vector3(-0.3, 0.12, -0.75), "pe_d": Vector3(0.34, 0.12, 0.5), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# Pisa e sobe a palma do chao.
	&"pesado_meio": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.1), "tronco": Vector3(0.1, 0.5, 0), "pe_d": Vector3(0.28, 0.7, -0.2), "mao_d": Vector3(0.45, 1.6, 0.1), "mao_e": Vector3(-0.5, 1.5, 0), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "quadril": Vector3(0, -0.4, -0.15), "tronco": Vector3(-0.5, -0.3, 0), "cabeca": Vector3(0.4, 0.2, 0), "pe_d": Vector3(0.42, 0.12, -0.4), "pe_e": Vector3(-0.36, 0.12, 0.3), "mao_d": Vector3(0.3, 0.85, -0.9), "mao_e": Vector3(-0.3, 1.6, -0.6), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# Chute de lado no ar.
	&"aereo": {
		"preparo": { "corpo": Vector3(0.2, 0.5, 0), "pe_d": Vector3(0.3, 0.75, 0.1), "pe_e": Vector3(-0.2, 0.55, 0.1), "mao_d": Vector3(0.5, 1.5, 0.1), "mao_e": Vector3(-0.4, 1.4, -0.2), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "corpo": Vector3(0.25, -0.45, 0.25), "tronco": Vector3(-0.1, 0.2, 0), "pe_d": Vector3(0.12, 0.75, -0.95), "pe_e": Vector3(-0.2, 0.6, 0.2), "mao_d": Vector3(0.75, 1.6, 0.1), "mao_e": Vector3(-0.7, 1.4, 0.1), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# Palma no ar, com o corpo esticado.
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0, -0.3, 0), "tronco": Vector3(0.1, -0.7, 0), "mao_d": Vector3(0.6, 1.5, 0.3), "mao_e": Vector3(-0.2, 1.4, -0.5), "pe_d": Vector3(0.2, 0.6, 0.25), "pe_e": Vector3(-0.2, 0.5, 0), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "corpo": Vector3(-0.35, 0.2, 0), "tronco": Vector3(-0.2, 0.6, 0), "mao_d": Vector3(0.05, 1.35, -1.15), "mao_e": Vector3(-0.65, 1.45, 0.35), "pe_d": Vector3(0.2, 0.45, 0.4), "pe_e": Vector3(-0.2, 0.7, 0.1), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# Os dois bracos para baixo, abrindo o ar.
	&"aereo_3": {
		"preparo": { "corpo": Vector3(0.1, 0, 0), "tronco": Vector3(0.2, 0, 0), "mao_d": Vector3(0.45, 2, 0.1), "mao_e": Vector3(-0.45, 2, 0.1), "pe_d": Vector3(0.2, 0.7, 0.1), "pe_e": Vector3(-0.2, 0.7, 0), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "corpo": Vector3(-0.3, 0, 0), "tronco": Vector3(-0.35, 0, 0), "mao_d": Vector3(0.55, 0.95, -0.85), "mao_e": Vector3(-0.55, 0.95, -0.85), "pe_d": Vector3(0.22, 0.4, 0.4), "pe_e": Vector3(-0.22, 0.55, 0.3), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
}

const GOLPES := {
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
	# Os dois punhos juntos, um em cima do outro, com fogo atras.
	&"elementos_fogo": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.22), "tronco": Vector3(-0.05, -0.8, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.5, 1.35, 0.3), "mao_e": Vector3(-0.4, 1, 0.3), "pe_e": Vector3(-0.28, 0.12, -0.35), "pe_d": Vector3(0.32, 0.12, 0.45), "dedos_d": 1.0, "dedos_e": 1.0, "punho_d": 1.5, "punho_e": 1.5 },
		"acerto": [{ "quadril": Vector3(0, -0.28, -0.38), "tronco": Vector3(-0.45, 0.15, 0), "cabeca": Vector3(0.3, -0.1, 0), "mao_d": Vector3(0.06, 1.45, -1.12), "mao_e": Vector3(-0.06, 1.05, -1.12), "pe_e": Vector3(-0.3, 0.12, -0.75), "pe_d": Vector3(0.32, 0.12, 0.6), "dedos_d": 1.0, "dedos_e": 1.0, "punho_d": 1.7, "punho_e": 1.7 }],
	},
	# Puxa a onda de tras e varre com o corpo todo.
	&"elementos_agua": {
		"preparo": { "quadril": Vector3(-0.12, -0.34, 0.12), "tronco": Vector3(0.05, 1.3, 0), "cabeca": Vector3(0, -1, 0), "mao_d": Vector3(-0.35, 0.75, 0.3), "mao_e": Vector3(-0.8, 0.85, 0.45), "pe_e": Vector3(-0.42, 0.12, 0.1), "pe_d": Vector3(0.4, 0.12, -0.1), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "quadril": Vector3(0.16, -0.2, -0.15), "tronco": Vector3(-0.15, -1.1, 0), "cabeca": Vector3(0, 0.7, 0), "mao_d": Vector3(0.95, 1.55, -0.35), "mao_e": Vector3(0.45, 1.35, -0.8), "pe_e": Vector3(-0.44, 0.12, -0.3), "pe_d": Vector3(0.42, 0.12, 0.05), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# Bate o pe e levanta a pedra com as palmas viradas para cima.
	&"elementos_pedra": {
		"preparo": { "quadril": Vector3(0, -0.02, 0.12), "tronco": Vector3(0.2, 0, 0), "pe_d": Vector3(0.28, 0.85, -0.3), "mao_d": Vector3(0.35, 0.9, -0.35), "mao_e": Vector3(-0.35, 0.9, -0.35), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "quadril": Vector3(0, -0.42, -0.05), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(0.15, 0, 0), "pe_d": Vector3(0.42, 0.12, -0.35), "pe_e": Vector3(-0.4, 0.12, 0.2), "mao_d": Vector3(0.4, 1.75, -0.7), "mao_e": Vector3(-0.4, 1.75, -0.7), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# O braco vira pedra: arma de longe e soca com o ombro.
	&"elementos_punho": {
		"preparo": { "quadril": Vector3(0.08, -0.3, 0.28), "tronco": Vector3(0.1, -1.35, 0), "cabeca": Vector3(0, 1.1, 0), "mao_d": Vector3(0.7, 1.15, 0.7), "mao_e": Vector3(-0.1, 1.35, -0.65), "pe_e": Vector3(-0.3, 0.12, -0.45), "pe_d": Vector3(0.4, 0.12, 0.55), "dedos_d": 1.0, "dedos_e": -0.6, "punho_d": 1.6 },
		"acerto": [{ "quadril": Vector3(-0.04, -0.36, -0.45), "tronco": Vector3(-0.5, 1.15, 0), "cabeca": Vector3(0.25, -0.8, 0), "mao_d": Vector3(-0.05, 1.2, -1.25), "mao_e": Vector3(-0.6, 1.1, 0.55), "pe_e": Vector3(-0.32, 0.12, -0.9), "pe_d": Vector3(0.36, 0.12, 0.65), "dedos_d": 1.0, "dedos_e": 0.8, "punho_d": 1.8 }],
	},
	# Roda e puxa o vento do chao para o ceu.
	&"elementos_coluna": {
		"preparo": { "quadril": Vector3(0, -0.44, 0.05), "corpo": Vector3(0, -0.7, 0), "tronco": Vector3(-0.4, -0.7, 0), "cabeca": Vector3(0.3, 0.8, 0), "mao_d": Vector3(0.5, 0.45, 0.1), "mao_e": Vector3(0.1, 0.5, -0.3), "pe_e": Vector3(-0.36, 0.12, -0.2), "pe_d": Vector3(0.36, 0.12, 0.25), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "quadril": Vector3(0, 0.08, -0.1), "corpo": Vector3(0, 0.4, 0), "tronco": Vector3(0.4, 0.4, 0), "cabeca": Vector3(0.5, -0.3, 0), "mao_d": Vector3(0.25, 2.15, -0.3), "mao_e": Vector3(-0.35, 2.05, -0.2), "pe_e": Vector3(-0.2, 0.12, -0.25), "pe_d": Vector3(0.22, 0.35, 0.2), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
	},
	# Tres cortes de mao aberta: um lado, o outro, e os dois.
	&"elementos_vento": {
		"preparo": { "corpo": Vector3(0.1, 0.4, 0), "tronco": Vector3(0, 0.8, 0), "mao_d": Vector3(-0.3, 1.6, -0.2), "mao_e": Vector3(-0.7, 1.5, 0.2), "pe_d": Vector3(0.2, 0.65, 0.2), "pe_e": Vector3(-0.2, 0.5, 0.05), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [
			{ "corpo": Vector3(0, -0.3, 0), "tronco": Vector3(-0.1, -0.7, 0), "mao_d": Vector3(0.95, 1.4, -0.4), "mao_e": Vector3(-0.3, 1.3, -0.4), "pe_d": Vector3(0.2, 0.5, 0.35), "pe_e": Vector3(-0.2, 0.65, 0), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
			{ "corpo": Vector3(0, 0.3, 0), "tronco": Vector3(-0.1, 0.7, 0), "mao_e": Vector3(-0.95, 1.4, -0.4), "mao_d": Vector3(0.3, 1.3, -0.4), "pe_d": Vector3(0.2, 0.65, 0), "pe_e": Vector3(-0.2, 0.5, 0.35), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
			{ "corpo": Vector3(-0.2, 0, 0), "tronco": Vector3(-0.4, 0, 0), "mao_d": Vector3(0.15, 1.3, -1.15), "mao_e": Vector3(-0.15, 1.3, -1.15), "pe_d": Vector3(0.22, 0.45, 0.45), "pe_e": Vector3(-0.22, 0.5, 0.4), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 },
		],
	},
	# Encolhe em bola e desce com o pe em chamas.
	&"elementos_cometa": {
		"preparo": { "quadril": Vector3(0, 0.2, 0), "corpo": Vector3(0.3, 0, 0), "tronco": Vector3(-0.5, 0, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.3, 1.3, -0.3), "mao_e": Vector3(-0.3, 1.3, -0.3), "pe_d": Vector3(0.2, 0.85, -0.2), "pe_e": Vector3(-0.2, 0.85, -0.15), "dedos_d": 1.0, "dedos_e": 1.0 },
		"acerto": [{ "corpo": Vector3(0.2, 0, 0), "tronco": Vector3(0.1, 0.3, 0), "cabeca": Vector3(-0.4, 0, 0), "pe_d": Vector3(0.06, 0, -0.35), "pe_e": Vector3(-0.2, 0.8, 0.2), "mao_d": Vector3(0.7, 1.85, 0.25), "mao_e": Vector3(-0.75, 1.75, 0.2), "dedos_d": -0.7, "dedos_e": -0.7, "punho_d": 1.25, "punho_e": 1.25 }],
		"volta": { "quadril": Vector3(0, -0.5, 0.05), "tronco": Vector3(-0.55, 0.4, 0), "cabeca": Vector3(0.4, -0.2, 0), "mao_d": Vector3(0.2, 0.2, -0.5), "mao_e": Vector3(-0.85, 1.1, 0.25), "pe_d": Vector3(0.2, 0.12, -0.55), "pe_e": Vector3(-0.35, 0.12, 0.4), "dedos_d": 1.0, "dedos_e": -0.6, "punho_d": 1.4 },
	},
}
