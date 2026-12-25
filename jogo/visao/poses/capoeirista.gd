class_name PosesCapoeirista
extends RefCounted
## Poses do Capoeirista. Como ler cada uma: poses.gd.

## Capoeira: as maos equilibram e protegem, quem bate e a perna.
const COMUNS := {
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
	# Bencao: a sola do pe, reta, no peito.
	&"leve_ritmo": {
		"preparo": { "quadril": Vector3(0, -0.12, 0.15), "tronco": Vector3(-0.2, 0.3, 0), "pe_d": Vector3(0.15, 0.95, -0.2), "mao_d": Vector3(0.3, 1.3, -0.45), "mao_e": Vector3(-0.65, 1, 0.3), "dedos_d": -0.3, "dedos_e": -0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.02, -0.2), "tronco": Vector3(0.55, 0, 0), "cabeca": Vector3(-0.2, 0, 0), "pe_d": Vector3(0.04, 1.25, -1.18), "pe_e": Vector3(-0.12, 0.12, 0.05), "mao_d": Vector3(0.7, 1.05, 0.4), "mao_e": Vector3(-0.7, 1.05, 0.35), "dedos_d": -0.3, "dedos_e": -0.3 }],
	},
	# Armada: gira de costas e a perna vem esticada.
	&"pesado_abre": {
		"preparo": { "corpo": Vector3(0, -1.6, 0), "quadril": Vector3(0, -0.16, 0.05), "tronco": Vector3(-0.05, -0.4, 0), "cabeca": Vector3(0, 0.9, 0), "pe_d": Vector3(0.3, 0.35, 0.2), "mao_d": Vector3(0.5, 1.2, 0), "mao_e": Vector3(-0.4, 1.3, -0.2), "dedos_d": -0.3, "dedos_e": -0.3 },
		"acerto": [{ "corpo": Vector3(0.05, 0.5, 0.1), "quadril": Vector3(0, 0, -0.1), "tronco": Vector3(0.3, 0.3, 0.1), "cabeca": Vector3(0, -0.4, 0), "pe_d": Vector3(-0.1, 1.45, -1.05), "pe_e": Vector3(-0.05, 0.12, 0.05), "mao_d": Vector3(0.8, 1.4, 0.2), "mao_e": Vector3(-0.75, 1.2, 0.3), "dedos_d": -0.3, "dedos_e": -0.3 }],
	},
	# Queixada: o pe sobe por dentro e desce por fora.
	&"pesado_meio": {
		"preparo": { "corpo": Vector3(0, 0.7, 0), "quadril": Vector3(0.1, -0.2, 0.1), "tronco": Vector3(-0.15, 0.3, 0), "pe_e": Vector3(-0.05, 0.3, 0.45), "mao_d": Vector3(0.35, 1.35, -0.35), "mao_e": Vector3(-0.6, 1.1, 0.3), "dedos_d": -0.3, "dedos_e": -0.3 },
		"acerto": [{ "corpo": Vector3(0.1, -0.35, -0.12), "quadril": Vector3(0, 0.02, -0.1), "tronco": Vector3(0.35, -0.3, 0), "pe_e": Vector3(0.2, 1.6, -0.9), "pe_d": Vector3(0.08, 0.12, 0.05), "mao_d": Vector3(0.85, 1.15, 0.2), "mao_e": Vector3(-0.65, 1.35, 0.2), "dedos_d": -0.3, "dedos_e": -0.3 }],
	},
}

const GOLPES := {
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
	# Duas pernas em sequencia, sem parar de rodar.
	&"capoeirista_giros": {
		"preparo": { "corpo": Vector3(0, 1, 0), "quadril": Vector3(0, -0.24, 0.05), "tronco": Vector3(-0.3, 0.3, 0), "pe_d": Vector3(0.35, 0.25, 0.4), "mao_d": Vector3(0.4, 1.2, -0.35), "mao_e": Vector3(-0.65, 0.9, 0.3), "dedos_d": -0.3, "dedos_e": -0.3 },
		"acerto": [
			{ "corpo": Vector3(0.1, -0.2, 0.2), "quadril": Vector3(0, -0.06, -0.12), "tronco": Vector3(0.3, -0.3, 0.1), "pe_d": Vector3(-0.05, 1.2, -1.15), "pe_e": Vector3(-0.1, 0.12, 0.05), "mao_d": Vector3(0.85, 1.05, 0.3), "mao_e": Vector3(-0.7, 1.4, 0.1), "dedos_d": -0.3, "dedos_e": -0.3 },
			{ "corpo": Vector3(0.1, 0.3, -0.2), "quadril": Vector3(0, -0.02, -0.15), "tronco": Vector3(0.3, 0.3, -0.1), "pe_e": Vector3(0.1, 1.4, -1.1), "pe_d": Vector3(0.1, 0.12, 0.05), "mao_e": Vector3(-0.85, 1.05, 0.3), "mao_d": Vector3(0.7, 1.4, 0.1), "dedos_d": -0.3, "dedos_e": -0.3 },
		],
	},
	# Meia-lua de compasso: mao no chao e o calcanhar da a volta.
	&"capoeirista_volta": {
		"preparo": { "corpo": Vector3(0, -1.2, 0), "quadril": Vector3(0, -0.4, 0.05), "tronco": Vector3(-0.8, -0.5, 0), "cabeca": Vector3(0.4, 0.5, 0), "mao_d": Vector3(0.3, 0.35, -0.3), "mao_e": Vector3(-0.3, 0.6, -0.3), "pe_d": Vector3(0.3, 0.12, 0.45), "pe_e": Vector3(-0.3, 0.12, -0.2), "dedos_d": -0.3, "dedos_e": -0.3 },
		"acerto": [{ "corpo": Vector3(0, 2.6, 0), "quadril": Vector3(0, -0.3, -0.05), "tronco": Vector3(-1.25, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.25, 0.1, -0.5), "mao_e": Vector3(-0.35, 0.1, -0.45), "pe_d": Vector3(0.05, 1.25, 1.1), "pe_e": Vector3(-0.12, 0.12, 0), "dedos_d": -0.3, "dedos_e": -0.3 }],
	},
	# Cai para tras nas maos e empurra com os dois pes.
	&"capoeirista_pes": {
		"preparo": { "quadril": Vector3(0, -0.42, 0.2), "corpo": Vector3(0.35, 0, 0), "tronco": Vector3(0.1, 0, 0), "mao_d": Vector3(0.4, 0.45, 0.55), "mao_e": Vector3(-0.4, 0.45, 0.55), "pe_d": Vector3(0.2, 0.5, -0.2), "pe_e": Vector3(-0.2, 0.5, -0.2), "dedos_d": -0.3, "dedos_e": -0.3 },
		"acerto": [{ "quadril": Vector3(0, -0.3, -0.05), "corpo": Vector3(0.95, 0, 0), "tronco": Vector3(-0.15, 0, 0), "cabeca": Vector3(-0.5, 0, 0), "mao_d": Vector3(0.4, 0.5, 0.75), "mao_e": Vector3(-0.4, 0.5, 0.75), "pe_d": Vector3(0.13, 0.1, -1.15), "pe_e": Vector3(-0.13, 0.1, -1.15), "dedos_d": -0.3, "dedos_e": -0.3 }],
	},
	# Mortal para a frente com o calcanhar no fim.
	&"capoeirista_mortal": {
		"preparo": { "quadril": Vector3(0, -0.44, 0.15), "tronco": Vector3(-0.55, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.55, 0.65, 0.45), "mao_e": Vector3(-0.55, 0.65, 0.45), "pe_e": Vector3(-0.24, 0.12, -0.25), "pe_d": Vector3(0.26, 0.12, 0.3), "dedos_d": -0.3, "dedos_e": -0.3 },
		"acerto": [{ "quadril": Vector3(0, 0.2, 0), "corpo": Vector3(0, 0, 0), "tronco": Vector3(-0.6, 0, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_d": Vector3(0.35, 1, -0.45), "mao_e": Vector3(-0.35, 1, -0.45), "pe_d": Vector3(0.15, 0.75, -0.3), "pe_e": Vector3(-0.15, 0.65, -0.2), "dedos_d": -0.3, "dedos_e": -0.3 }],
		"gira": Vector3(-TAU, 0, 0),
		"sobe": 0.75,
		"volta": { "quadril": Vector3(0, -0.4, -0.1), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(-0.1, 0, 0), "pe_d": Vector3(0.12, 0.35, -1.1), "pe_e": Vector3(-0.25, 0.12, 0.3), "mao_d": Vector3(0.75, 1.1, 0.3), "mao_e": Vector3(-0.75, 1.1, 0.3), "dedos_d": -0.3, "dedos_e": -0.3 },
	},
	# De cabeca para baixo, os dois pes sobem.
	&"capoeirista_bananeira": {
		"preparo": { "quadril": Vector3(0, -0.5, -0.1), "tronco": Vector3(-1, 0, 0), "cabeca": Vector3(0.5, 0, 0), "mao_d": Vector3(0.3, 0.12, -0.55), "mao_e": Vector3(-0.3, 0.12, -0.55), "pe_d": Vector3(0.22, 0.12, 0.35), "pe_e": Vector3(-0.22, 0.12, 0.2), "dedos_d": -0.3, "dedos_e": -0.3 },
		"acerto": [{ "corpo": Vector3(-2.75, 0, 0), "quadril": Vector3(0, -0.02, 0), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(0.4, 0, 0), "mao_d": Vector3(0.3, 1.6, 0.1), "mao_e": Vector3(-0.3, 1.6, 0.1), "pe_d": Vector3(0.14, 0, -0.25), "pe_e": Vector3(-0.14, 0.1, -0.05), "dedos_d": -0.3, "dedos_e": -0.3 }],
	},
	# Gira no ar como parafuso, chutando.
	&"capoeirista_parafuso": {
		"preparo": { "corpo": Vector3(0, -0.8, 0.2), "pe_d": Vector3(0.25, 0.7, 0.2), "pe_e": Vector3(-0.2, 0.5, 0.1), "mao_d": Vector3(0.3, 1.4, -0.3), "mao_e": Vector3(-0.3, 1.4, -0.3), "dedos_d": -0.3, "dedos_e": -0.3 },
		"acerto": [
			{ "corpo": Vector3(0.2, -0.3, 0.45), "pe_d": Vector3(0, 0.75, -1.05), "pe_e": Vector3(-0.2, 0.5, 0.3), "mao_d": Vector3(0.7, 1.5, 0.2), "mao_e": Vector3(-0.7, 1.6, 0), "dedos_d": -0.3, "dedos_e": -0.3 },
			{ "corpo": Vector3(0.2, 0.3, -0.45), "pe_e": Vector3(0, 0.75, -1.05), "pe_d": Vector3(0.2, 0.5, 0.3), "mao_d": Vector3(0.7, 1.6, 0), "mao_e": Vector3(-0.7, 1.5, 0.2), "dedos_d": -0.3, "dedos_e": -0.3 },
			{ "corpo": Vector3(0.35, -0.2, 0.8), "tronco": Vector3(0.1, 0, 0), "pe_d": Vector3(0.08, 0.9, -1.1), "pe_e": Vector3(-0.1, 0.75, -0.9), "mao_d": Vector3(0.85, 1.4, 0.2), "mao_e": Vector3(-0.8, 1.6, 0.2), "dedos_d": -0.3, "dedos_e": -0.3 },
		],
	},
	# O calcanhar desce como machado.
	&"capoeirista_calcanhar": {
		"preparo": { "corpo": Vector3(0.35, 0, 0), "quadril": Vector3(0, 0.12, 0), "tronco": Vector3(-0.1, 0, 0), "pe_d": Vector3(0.1, 1.75, -0.55), "pe_e": Vector3(-0.2, 0.6, 0.15), "mao_d": Vector3(0.75, 1.4, 0.1), "mao_e": Vector3(-0.75, 1.4, 0.1), "dedos_d": -0.3, "dedos_e": -0.3 },
		"acerto": [{ "corpo": Vector3(-0.05, 0, 0), "tronco": Vector3(-0.3, 0, 0), "cabeca": Vector3(-0.2, 0, 0), "pe_d": Vector3(0.08, 0.05, -0.7), "pe_e": Vector3(-0.22, 0.75, 0.4), "mao_d": Vector3(0.85, 1.6, 0.3), "mao_e": Vector3(-0.85, 1.6, 0.3), "dedos_d": -0.3, "dedos_e": -0.3 }],
		"volta": { "quadril": Vector3(0, -0.5, 0), "corpo": Vector3(0, 0.5, 0), "tronco": Vector3(-0.55, 0, 0), "cabeca": Vector3(0.4, -0.3, 0), "pe_d": Vector3(0.15, 0.12, -0.8), "pe_e": Vector3(-0.32, 0.12, 0.3), "mao_d": Vector3(0.35, 0.15, 0.1), "mao_e": Vector3(-0.85, 1.2, 0.25), "dedos_d": -0.3, "dedos_e": -0.3 },
	},
}
