class_name PosesCampea
extends RefCounted
## Poses da Campea. Como ler cada uma: poses.gd.

## Luta livre: tapa de mao aberta no peito, cotovelada, joelhada, bota na cara e o braco inteiro no pescoco.
const COMUNS := {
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
	# Tapa de esquerda com o corpo todo atras.
	&"pesado_abre": {
		"preparo": { "quadril": Vector3(0, -0.1, 0.12), "tronco": Vector3(0.2, 0.95, 0), "cabeca": Vector3(0, -0.5, 0), "mao_e": Vector3(-0.95, 1.5, 0.4), "mao_d": Vector3(0.25, 1.2, -0.5), "pe_e": Vector3(-0.3, 0.12, 0.25), "pe_d": Vector3(0.3, 0.2, -0.3), "dedos_e": -0.6 },
		"acerto": [{ "quadril": Vector3(0, -0.2, -0.26), "tronco": Vector3(-0.35, -0.85, 0), "cabeca": Vector3(0.1, 0.5, 0), "mao_e": Vector3(0.1, 1.35, -1.15), "mao_d": Vector3(0.65, 1.05, 0.35), "pe_d": Vector3(0.28, 0.12, -0.5), "pe_e": Vector3(-0.3, 0.12, 0.42), "punho_e": 1.4, "dedos_e": -0.4 }],
	},
	# Antebraco de cima para baixo.
	&"pesado_meio": {
		"preparo": { "quadril": Vector3(0, 0, 0.1), "tronco": Vector3(0.3, -0.6, 0), "cabeca": Vector3(0.1, 0.4, 0), "mao_d": Vector3(0.5, 1.95, 0.2), "mao_e": Vector3(-0.4, 1.3, -0.5), "pe_e": Vector3(-0.26, 0.3, -0.3), "pe_d": Vector3(0.28, 0.12, 0.25), "dedos_d": 1.0 },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.28), "tronco": Vector3(-0.7, 0.5, 0), "cabeca": Vector3(0.4, -0.3, 0), "mao_d": Vector3(0.05, 0.95, -1.1), "mao_e": Vector3(-0.6, 1.1, 0.35), "pe_e": Vector3(-0.28, 0.12, -0.6), "pe_d": Vector3(0.3, 0.12, 0.5), "punho_d": 1.5, "dedos_d": 1.0 }],
	},
}

const GOLPES := {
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
	# Vira de lado e entra com o cotovelo.
	&"campea_cotovelo": {
		"preparo": { "corpo": Vector3(0, -0.6, 0), "quadril": Vector3(0, -0.18, 0.16), "tronco": Vector3(0.05, -0.6, 0), "cabeca": Vector3(0, 1, 0), "mao_d": Vector3(0.55, 1.4, 0.1), "mao_e": Vector3(-0.1, 1.3, -0.5), "pe_e": Vector3(-0.28, 0.12, -0.25), "pe_d": Vector3(0.3, 0.12, 0.35), "dedos_d": 1.0, "dedos_e": 0.8 },
		"acerto": [{ "corpo": Vector3(0, 1.05, 0), "quadril": Vector3(0, -0.24, -0.42), "tronco": Vector3(-0.05, 0.35, -0.2), "cabeca": Vector3(0, -0.95, 0), "mao_d": Vector3(-0.3, 1.2, -0.28), "mao_e": Vector3(-0.5, 1.0, 0.1), "pe_d": Vector3(0.5, 0.12, -0.15), "pe_e": Vector3(-0.45, 0.12, 0.2), "dedos_d": 1.0, "dedos_e": 0.8 }],
	},
	# Bracos abertos, e as duas palmas fecham no peito dele.
	&"campea_tapao": {
		"preparo": { "quadril": Vector3(0, -0.05, 0.15), "tronco": Vector3(0.3, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_d": Vector3(1, 1.6, 0.15), "mao_e": Vector3(-1, 1.6, 0.15), "pe_e": Vector3(-0.24, 0.3, -0.35), "pe_d": Vector3(0.28, 0.12, 0.28), "dedos_d": -0.8, "dedos_e": -0.8, "punho_d": 1.25, "punho_e": 1.25 },
		"acerto": [{ "quadril": Vector3(0, -0.18, -0.25), "tronco": Vector3(-0.45, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.16, 1.42, -1), "mao_e": Vector3(-0.16, 1.42, -1), "pe_e": Vector3(-0.3, 0.12, -0.55), "pe_d": Vector3(0.3, 0.12, 0.45), "dedos_d": -0.4, "dedos_e": -0.4, "punho_d": 1.35, "punho_e": 1.35 }],
	},
	# Puxa pelos ombros e pula com a testa.
	&"campea_cabeca": {
		"preparo": { "quadril": Vector3(0, -0.34, 0.1), "tronco": Vector3(0.35, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.35, 1.25, -0.55), "mao_e": Vector3(-0.35, 1.25, -0.55), "pe_e": Vector3(-0.28, 0.12, -0.25), "pe_d": Vector3(0.28, 0.12, 0.3), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, 0.22, -0.35), "tronco": Vector3(-0.95, 0, 0), "cabeca": Vector3(-0.35, 0, 0), "mao_d": Vector3(0.55, 0.85, 0.3), "mao_e": Vector3(-0.55, 0.85, 0.3), "pe_e": Vector3(-0.2, 0.35, 0.35), "pe_d": Vector3(0.2, 0.5, 0.45), "dedos_d": 1.0, "dedos_e": 1.0 }],
	},
	# Agarra por baixo e joga para tras, por cima do ombro.
	&"campea_ombro": {
		"preparo": { "quadril": Vector3(0, -0.34, -0.12), "tronco": Vector3(-0.4, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_d": Vector3(0.25, 1, -0.85), "mao_e": Vector3(-0.25, 1, -0.85), "pe_e": Vector3(-0.34, 0.12, -0.35), "pe_d": Vector3(0.34, 0.12, 0.2), "dedos_d": 0.8, "dedos_e": 0.8 },
		"acerto": [{ "quadril": Vector3(0, -0.08, 0.1), "tronco": Vector3(0.75, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.3, 2.05, 0.35), "mao_e": Vector3(-0.3, 2.05, 0.35), "pe_e": Vector3(-0.3, 0.12, -0.2), "pe_d": Vector3(0.3, 0.12, 0.25), "dedos_d": -0.6, "dedos_e": -0.6 }],
		"volta": { "quadril": Vector3(0, -0.16, 0.08), "tronco": Vector3(0.3, 0.5, 0), "cabeca": Vector3(0.1, 0.9, 0), "mao_d": Vector3(0.75, 1.35, 0.35), "mao_e": Vector3(-0.75, 1.25, 0.15), "pe_e": Vector3(-0.34, 0.12, -0.15), "pe_d": Vector3(0.34, 0.12, 0.2), "dedos_d": -0.6, "dedos_e": -0.6 },
	},
	# Abraca pela cintura e lanca para o ceu.
	&"campea_alto": {
		"preparo": { "quadril": Vector3(0, -0.42, -0.15), "tronco": Vector3(-0.55, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.3, 0.7, -0.7), "mao_e": Vector3(-0.3, 0.7, -0.7), "pe_e": Vector3(-0.34, 0.12, -0.3), "pe_d": Vector3(0.34, 0.12, 0.2), "dedos_d": 0.7, "dedos_e": 0.7 },
		"acerto": [{ "quadril": Vector3(0, 0.1, -0.05), "tronco": Vector3(0.3, 0, 0), "cabeca": Vector3(0.55, 0, 0), "mao_d": Vector3(0.3, 2.1, -0.35), "mao_e": Vector3(-0.3, 2.1, -0.35), "pe_e": Vector3(-0.3, 0.12, -0.15), "pe_d": Vector3(0.3, 0.2, 0.15), "dedos_d": -0.7, "dedos_e": -0.7 }],
	},
	# No ar, uma mao e a outra.
	&"campea_tapas": {
		"preparo": { "corpo": Vector3(0.1, 0, 0), "tronco": Vector3(0.1, -0.9, 0), "cabeca": Vector3(0, 0.5, 0), "mao_d": Vector3(0.85, 1.6, 0.3), "mao_e": Vector3(-0.3, 1.3, -0.4), "pe_d": Vector3(0.24, 0.55, 0.2), "pe_e": Vector3(-0.24, 0.5, 0.05), "dedos_d": -0.7, "dedos_e": -0.7 },
		"acerto": [
			{ "corpo": Vector3(-0.1, 0, 0), "tronco": Vector3(-0.2, 0.85, 0), "cabeca": Vector3(0, -0.4, 0), "mao_d": Vector3(-0.05, 1.4, -1.05), "mao_e": Vector3(-0.75, 1.5, 0.2), "pe_d": Vector3(0.24, 0.45, 0.35), "pe_e": Vector3(-0.24, 0.65, 0), "dedos_d": -0.5, "dedos_e": -0.7, "punho_d": 1.3 },
			{ "corpo": Vector3(-0.1, 0, 0), "tronco": Vector3(-0.2, -0.85, 0), "cabeca": Vector3(0, 0.4, 0), "mao_e": Vector3(0.05, 1.4, -1.05), "mao_d": Vector3(0.8, 1.5, 0.2), "pe_d": Vector3(0.24, 0.65, 0), "pe_e": Vector3(-0.24, 0.45, 0.35), "dedos_d": -0.7, "dedos_e": -0.5, "punho_e": 1.3 },
		],
	},
	# Cotovelo na frente, corpo deitado no ar.
	&"campea_voador": {
		"preparo": { "quadril": Vector3(0, 0.15, 0), "corpo": Vector3(0.2, 0, 0), "tronco": Vector3(0.3, -0.4, 0), "cabeca": Vector3(-0.2, 0.2, 0), "mao_d": Vector3(0.25, 2, 0), "mao_e": Vector3(-0.5, 1.5, -0.1), "pe_d": Vector3(0.24, 0.7, 0.1), "pe_e": Vector3(-0.24, 0.6, 0.1), "dedos_d": 1.0 },
		"acerto": [{ "corpo": Vector3(-1.15, 0, -0.35), "tronco": Vector3(-0.15, 0.3, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.15, 1.35, -0.35), "mao_e": Vector3(-0.7, 1.5, 0.1), "pe_d": Vector3(0.25, 0.2, 0.2), "pe_e": Vector3(-0.25, 0.35, 0.2), "dedos_d": 1.0, "punho_d": 1.2 }],
		"volta": { "quadril": Vector3(0, -0.5, 0.05), "tronco": Vector3(-0.7, 0.5, 0), "cabeca": Vector3(0.4, -0.3, 0), "mao_d": Vector3(0.25, 0.55, -0.45), "mao_e": Vector3(-0.6, 0.7, -0.2), "pe_d": Vector3(0.4, 0.12, 0.3), "pe_e": Vector3(-0.36, 0.12, -0.3), "dedos_d": 1.0 },
	},
}
