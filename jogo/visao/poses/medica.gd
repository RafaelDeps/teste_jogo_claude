class_name PosesMedica
extends RefCounted
## Poses da Medica. Como ler cada uma: poses.gd.

## Quem troca golpes comuns pelos seus, pela passiva.
## De agulha: estocadas com o injetor, tapa de costas de mao, salto da bota e a injecao com as duas maos.
const COMUNS := {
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
	# Dois dedos no ponto certo.
	&"leve_ritmo": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.1), "tronco": Vector3(0.05, -0.8, 0), "cabeca": Vector3(0, 0.6, 0), "mao_d": Vector3(0.35, 1.45, 0.15), "mao_e": Vector3(-0.25, 1.2, -0.5), "pe_e": Vector3(-0.22, 0.12, -0.25), "pe_d": Vector3(0.24, 0.12, 0.3), "dedos_d": 0.7, "dedos_e": 0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.16, -0.25), "tronco": Vector3(-0.2, 0.85, 0), "cabeca": Vector3(0.1, -0.6, 0), "mao_d": Vector3(0.02, 1.48, -1.2), "mao_e": Vector3(-0.35, 1.05, 0.15), "pe_e": Vector3(-0.2, 0.12, -0.52), "pe_d": Vector3(0.24, 0.12, 0.42), "dedos_d": 0.75, "dedos_e": 0.3 }],
	},
	# Chute reto e limpo.
	&"aereo": {
		"preparo": { "corpo": Vector3(0.2, 0, 0), "pe_d": Vector3(0.16, 0.85, -0.1), "pe_e": Vector3(-0.16, 0.6, 0.1), "mao_d": Vector3(0.4, 1.2, -0.2), "mao_e": Vector3(-0.4, 1.25, -0.25), "dedos_d": 0.3, "dedos_e": 0.3 },
		"acerto": [{ "corpo": Vector3(0.4, 0, 0), "tronco": Vector3(-0.15, 0, 0), "pe_d": Vector3(0.05, 0.7, -1), "pe_e": Vector3(-0.16, 0.5, 0.15), "mao_d": Vector3(0.5, 1.2, 0.15), "mao_e": Vector3(-0.5, 1.3, 0.1), "dedos_d": 0.3, "dedos_e": 0.3 }],
	},
	# Corte de mao, descendo.
	&"aereo_2": {
		"preparo": { "corpo": Vector3(0.1, -0.4, 0), "tronco": Vector3(0.15, -0.6, 0), "mao_d": Vector3(0.5, 1.9, 0.1), "mao_e": Vector3(-0.35, 1.3, -0.35), "pe_d": Vector3(0.18, 0.6, 0.2), "pe_e": Vector3(-0.18, 0.5, 0), "dedos_d": 0.1, "dedos_e": 0.3 },
		"acerto": [{ "corpo": Vector3(-0.3, 0.2, 0), "tronco": Vector3(-0.35, 0.5, 0), "mao_d": Vector3(-0.12, 1, -1.05), "mao_e": Vector3(-0.5, 1.35, 0.3), "pe_d": Vector3(0.18, 0.45, 0.4), "pe_e": Vector3(-0.18, 0.65, 0.2), "dedos_d": 0.1, "dedos_e": 0.3 }],
	},
}

const GOLPES := {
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
	# Um corte fino, de um lado ao outro, sem esforco.
	&"medica_bisturi": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.12), "tronco": Vector3(0.05, 0.95, 0), "cabeca": Vector3(0, -0.7, 0), "mao_d": Vector3(-0.4, 1.55, -0.15), "mao_e": Vector3(-0.45, 1, 0.2), "pe_e": Vector3(-0.24, 0.12, 0.2), "pe_d": Vector3(0.22, 0.12, -0.25), "dedos_d": 0.9, "dedos_e": 0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.18, -0.24), "tronco": Vector3(-0.1, -0.75, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.75, 1.3, -0.9), "mao_e": Vector3(-0.4, 1.05, 0.1), "pe_d": Vector3(0.22, 0.12, -0.52), "pe_e": Vector3(-0.24, 0.12, 0.4), "dedos_d": 0.9, "dedos_e": 0.3 }],
	},
	# Segura o ombro e aplica.
	&"medica_injecao": {
		"preparo": { "quadril": Vector3(0, -0.1, 0.15), "tronco": Vector3(0, -1.05, 0), "cabeca": Vector3(0, 0.8, 0), "mao_d": Vector3(0.5, 1.6, 0.35), "mao_e": Vector3(-0.1, 1.4, -0.7), "pe_e": Vector3(-0.22, 0.12, -0.3), "pe_d": Vector3(0.26, 0.12, 0.4), "dedos_d": 0.8, "dedos_e": -0.4 },
		"acerto": [{ "quadril": Vector3(0, -0.22, -0.32), "tronco": Vector3(-0.35, 0.6, 0), "cabeca": Vector3(0.15, -0.4, 0), "mao_d": Vector3(0.06, 1.4, -1.1), "mao_e": Vector3(-0.2, 1.5, -0.95), "pe_e": Vector3(-0.22, 0.12, -0.68), "pe_d": Vector3(0.26, 0.12, 0.55), "dedos_d": 0.9, "dedos_e": 0.5 }],
	},
	# Quebra o frasco no chao na frente dele e recua o rosto.
	&"medica_gas": {
		"preparo": { "quadril": Vector3(0, 0, 0.1), "tronco": Vector3(0.25, -0.6, 0), "cabeca": Vector3(0, 0.4, 0), "mao_d": Vector3(0.4, 2, 0.15), "mao_e": Vector3(-0.35, 1.2, -0.4), "pe_e": Vector3(-0.2, 0.12, -0.25), "pe_d": Vector3(0.24, 0.12, 0.3), "dedos_d": 0.7, "dedos_e": 0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.1), "tronco": Vector3(-0.3, 0.6, 0), "cabeca": Vector3(0.1, -1, 0), "mao_d": Vector3(0.2, 0.75, -0.95), "mao_e": Vector3(-0.15, 1.6, -0.25), "pe_e": Vector3(-0.26, 0.12, -0.5), "pe_d": Vector3(0.3, 0.12, 0.4), "dedos_d": -0.7, "dedos_e": 0.5 }],
	},
	# Esfrega as maos e encosta as duas.
	&"medica_choque": {
		"preparo": { "quadril": Vector3(0, -0.18, 0.15), "tronco": Vector3(-0.1, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_d": Vector3(0.1, 1.25, -0.4), "mao_e": Vector3(-0.1, 1.25, -0.4), "pe_e": Vector3(-0.24, 0.12, -0.25), "pe_d": Vector3(0.26, 0.12, 0.35), "dedos_d": -0.5, "dedos_e": -0.5 },
		"acerto": [{ "quadril": Vector3(0, -0.24, -0.35), "tronco": Vector3(-0.35, 0, 0), "cabeca": Vector3(0.15, 0, 0), "mao_d": Vector3(0.24, 1.32, -1.12), "mao_e": Vector3(-0.24, 1.32, -1.12), "pe_e": Vector3(-0.24, 0.12, -0.72), "pe_d": Vector3(0.28, 0.12, 0.55), "dedos_d": -0.9, "dedos_e": -0.9, "punho_d": 1.35, "punho_e": 1.35 }],
	},
	# Chama por baixo com dois dedos.
	&"medica_seringa": {
		"preparo": { "quadril": Vector3(0, -0.3, 0.05), "tronco": Vector3(-0.3, -0.5, 0), "cabeca": Vector3(0.3, 0.3, 0), "mao_d": Vector3(0.4, 0.6, -0.3), "mao_e": Vector3(-0.5, 1.05, 0.1), "pe_e": Vector3(-0.26, 0.12, -0.25), "pe_d": Vector3(0.28, 0.12, 0.3), "dedos_d": 0.3, "dedos_e": 0.3 },
		"acerto": [{ "quadril": Vector3(0, 0.03, -0.05), "tronco": Vector3(0.3, 0.2, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.2, 2, -0.6), "mao_e": Vector3(-0.45, 0.95, 0.25), "pe_e": Vector3(-0.2, 0.12, -0.2), "pe_d": Vector3(0.22, 0.12, 0.2), "dedos_d": 0.75, "dedos_e": 0.3 }],
	},
	# Tres bisturis entre os dedos: dois cortes e um lance.
	&"medica_tres": {
		"preparo": { "corpo": Vector3(0, -0.3, 0), "tronco": Vector3(0, -0.6, 0), "mao_d": Vector3(0.5, 1.75, 0.15), "mao_e": Vector3(-0.4, 1.3, -0.35), "pe_d": Vector3(0.2, 0.65, 0.15), "pe_e": Vector3(-0.18, 0.5, 0), "dedos_d": 0.8, "dedos_e": 0.3 },
		"acerto": [
			{ "corpo": Vector3(0, 0.3, 0.1), "tronco": Vector3(-0.1, 0.5, 0), "mao_d": Vector3(-0.45, 1.3, -0.8), "mao_e": Vector3(-0.55, 1.3, 0.25), "pe_d": Vector3(0.2, 0.5, 0.35), "pe_e": Vector3(-0.18, 0.65, 0.1), "dedos_d": 0.8, "dedos_e": 0.3 },
			{ "corpo": Vector3(0, -0.3, -0.1), "tronco": Vector3(-0.1, -0.6, 0), "mao_d": Vector3(0.75, 1.65, -0.7), "mao_e": Vector3(-0.45, 1.2, 0.15), "pe_d": Vector3(0.2, 0.65, 0.1), "pe_e": Vector3(-0.18, 0.5, 0.35), "dedos_d": 0.8, "dedos_e": 0.3 },
			{ "corpo": Vector3(-0.15, 0.2, 0), "tronco": Vector3(-0.35, 0.5, 0), "mao_d": Vector3(0.05, 1.4, -1.18), "mao_e": Vector3(-0.6, 1.2, 0.35), "pe_d": Vector3(0.2, 0.45, 0.45), "pe_e": Vector3(-0.18, 0.6, 0.3), "dedos_d": -0.5, "dedos_e": 0.3 },
		],
	},
	# Desce em pe na seringa, com as duas maos no embolo.
	&"medica_agulha": {
		"preparo": { "quadril": Vector3(0, 0.12, 0), "tronco": Vector3(-0.1, 0, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.1, 1.75, -0.25), "mao_e": Vector3(-0.1, 1.75, -0.25), "pe_d": Vector3(0.16, 0.75, 0.1), "pe_e": Vector3(-0.16, 0.65, 0), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "corpo": Vector3(-0.05, 0, 0), "tronco": Vector3(-0.45, 0, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_d": Vector3(0.1, 1.05, -0.45), "mao_e": Vector3(-0.1, 1.05, -0.45), "pe_d": Vector3(0.3, 0.55, 0.3), "pe_e": Vector3(-0.3, 0.6, 0.25), "dedos_d": 0.9, "dedos_e": 0.9 }],
		"volta": { "quadril": Vector3(0, -0.34, 0.05), "tronco": Vector3(-0.6, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.1, 0.75, -0.6), "mao_e": Vector3(-0.1, 0.75, -0.6), "pe_d": Vector3(0.3, 0.12, 0.3), "pe_e": Vector3(-0.28, 0.12, -0.2), "dedos_d": 0.9, "dedos_e": 0.9 },
	},
}
