class_name Cenas
extends RefCounted
## Entrada, provocacao e vitoria de cada lutador: poses por momento, em segundos. O corpo desliza de
## uma para a outra sozinho.

const ENTRADA := &"entrada"
const PROVOCACAO := &"provocacao"
const VITORIA := &"vitoria"
const FRASES := { "vocalista": "Abre a roda", "motoqueira": "Sai da pista", "maldita": "Quem me acordou?", "elementos": "Quatro de uma vez", "tinta": "Essa parede é minha", "arsenal": "Trouxe tudo", "apostador": "A casa sempre perde", "invocadora": "Senta. Fica. Morde", "dj": "Aumenta o grave", "ronin": "Meia espada já basta", "campea": "Vem buscar o cinturão", "entregadora": "Chegou antes do prazo", "medica": "Vai arder só um pouquinho", "sucateiro": "Tudo tem conserto. Você, não", "capoeirista": "Entra na roda" }
## De quanto em quanto tempo a vitoria se repete.
const VOLTA := 1.2
const QUEDA := 0.36
const ALTO := 9.0
## A tinta borbulha antes de ele pular para fora.
const EMERGE := 0.45
const SALTO := 0.6
## Quando a Motoqueira larga a moto na entrada.
const DESMONTA := 1.0
## Quando o Vocalista solta a voz na entrada.
const GRITA := 1.05

const TABELA := {
	"elementos": {
		&"entrada": [
			[0.0, { "tronco": Vector3(-0.3, 0, 0), "mao_e": Vector3(-0.8, 1.5, 0.2), "mao_d": Vector3(0.8, 1.5, 0.2), "pe_e": Vector3(-0.2, 0.45, -0.2), "pe_d": Vector3(0.2, 0.25, 0.2) }],
			[0.36, { "quadril": Vector3(0, -0.45, 0), "tronco": Vector3(-0.8, 0.2, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.1, 0.12, -0.5), "mao_e": Vector3(-0.75, 1.0, 0.4), "pe_e": Vector3(-0.35, 0.12, -0.3), "pe_d": Vector3(0.4, 0.12, 0.35), "punho_d": 1.4 }],
			[0.85, { "tronco": Vector3(0.15, 0, 0), "cabeca": Vector3(0.1, 0, 0), "mao_d": Vector3(0.75, 1.35, -0.15), "mao_e": Vector3(-0.75, 1.35, -0.15), "punho_d": 1.4, "punho_e": 1.4 }],
			[1.35, {}],
		],
		&"provocacao": [
			[0.0, { "tronco": Vector3(0.1, -0.7, 0), "mao_d": Vector3(0.3, 1.25, -0.75), "mao_e": Vector3(-0.35, 0.95, 0.15), "cabeca": Vector3(0.1, 0.2, 0.15), "punho_d": 1.3 }],
			[0.28, { "tronco": Vector3(0.1, -0.7, 0), "mao_d": Vector3(0.25, 1.45, -0.45), "mao_e": Vector3(-0.35, 0.95, 0.15), "cabeca": Vector3(0.1, 0.2, -0.1), "punho_d": 1.4 }],
			[0.45, { "tronco": Vector3(0.1, -0.7, 0), "mao_d": Vector3(0.3, 1.25, -0.75), "mao_e": Vector3(-0.35, 0.95, 0.15), "cabeca": Vector3(0.1, 0.2, 0.15), "punho_d": 1.3 }],
			[0.62, { "tronco": Vector3(0.1, -0.7, 0), "mao_d": Vector3(0.25, 1.45, -0.45), "mao_e": Vector3(-0.35, 0.95, 0.15), "cabeca": Vector3(0.1, 0.2, -0.1), "punho_d": 1.5 }],
			[0.85, {}],
		],
		&"vitoria": [
			[0.0, { "quadril": Vector3(0, 0.02, 0), "tronco": Vector3(0.2, 0, 0), "cabeca": Vector3(0.25, 0, 0), "mao_d": Vector3(0.62, 1.75, 0), "mao_e": Vector3(-0.62, 1.75, 0), "punho_d": 1.4, "punho_e": 1.4 }],
			[0.6, { "quadril": Vector3(0, -0.08, 0), "tronco": Vector3(0.1, 0.25, 0), "cabeca": Vector3(0.2, 0, 0.1), "mao_d": Vector3(0.7, 1.5, 0), "mao_e": Vector3(-0.7, 1.5, 0), "punho_d": 1.4, "punho_e": 1.4 }],
		],
	},
	"tinta": {
		&"entrada": [
			[0.0, { "mao_e": Vector3(-0.15, 2.0, 0), "mao_d": Vector3(0.15, 2.0, 0), "pe_e": Vector3(-0.15, 0.4, 0.1), "pe_d": Vector3(0.15, 0.2, 0.1) }],
			[1.05, { "quadril": Vector3(0, -0.35, 0), "tronco": Vector3(-0.4, 0.3, 0), "mao_d": Vector3(0.6, 0.8, 0.3), "mao_e": Vector3(-0.7, 1.0, -0.2), "pe_e": Vector3(-0.4, 0.12, -0.2), "pe_d": Vector3(0.4, 0.12, 0.25) }],
			[1.25, { "quadril": Vector3(0.05, -0.08, 0), "tronco": Vector3(0.18, -0.3, 0.12), "cabeca": Vector3(0, 0.1, -0.3), "mao_d": Vector3(0.5, 1.65, -0.3), "mao_e": Vector3(-0.32, 0.8, 0.0), "punho_d": 1.4 }],
		],
		&"provocacao": [
			[0.0, { "tronco": Vector3(0, -0.4, 0), "mao_d": Vector3(-0.35, 1.75, -0.6), "punho_d": 1.3 }],
			[0.16, { "tronco": Vector3(0, 0.2, 0), "mao_d": Vector3(0.6, 1.75, -0.6), "punho_d": 1.3 }],
			[0.32, { "tronco": Vector3(0, -0.4, 0), "mao_d": Vector3(-0.35, 1.2, -0.65), "punho_d": 1.3 }],
			[0.48, { "tronco": Vector3(0, 0.2, 0), "mao_d": Vector3(0.6, 1.2, -0.6), "punho_d": 1.3 }],
			[0.66, { "tronco": Vector3(0.2, 0, 0.1), "cabeca": Vector3(0.1, 0, 0.35), "mao_d": Vector3(0.62, 1.25, -0.1), "mao_e": Vector3(-0.62, 1.25, -0.1) }],
		],
		&"vitoria": [
			[0.0, { "quadril": Vector3(0.06, -0.06, 0), "tronco": Vector3(0.2, -0.2, 0.15), "cabeca": Vector3(0, 0, -0.3), "mao_d": Vector3(0.45, 1.78, -0.2), "mao_e": Vector3(-0.3, 0.85, 0.05), "punho_d": 1.5 }],
			[0.6, { "quadril": Vector3(-0.06, -0.12, 0), "tronco": Vector3(0.1, 0.3, -0.15), "cabeca": Vector3(0, 0, 0.3), "mao_d": Vector3(0.2, 1.75, -0.45), "mao_e": Vector3(-0.3, 0.85, 0.05), "punho_d": 1.5 }],
		],
	},
	"arsenal": {
		&"entrada": [
			[0.0, { "tronco": Vector3(0.3, 0, 0), "mao_d": Vector3(0.15, 2.0, 0.3), "mao_e": Vector3(-0.1, 1.9, 0.3), "pe_e": Vector3(-0.25, 0.45, -0.1), "pe_d": Vector3(0.25, 0.35, 0.2) }],
			[0.36, { "quadril": Vector3(0, -0.4, 0), "tronco": Vector3(-0.8, 0, 0), "mao_d": Vector3(0.12, 0.75, -0.75), "mao_e": Vector3(-0.05, 0.8, -0.65), "pe_e": Vector3(-0.42, 0.12, -0.2), "pe_d": Vector3(0.42, 0.12, 0.3) }],
			[0.95, { "tronco": Vector3(0.15, -0.35, 0), "cabeca": Vector3(0.1, 0.2, 0), "mao_d": Vector3(0.42, 1.5, 0.12), "mao_e": Vector3(-0.38, 0.85, 0.05), "pe_e": Vector3(-0.3, 0.12, -0.2) }],
		],
		&"provocacao": [
			[0.0, { "mao_d": Vector3(0.6, 1.25, -0.4), "mao_e": Vector3(-0.6, 1.25, -0.4), "tronco": Vector3(0.1, 0, 0) }],
			[0.22, { "mao_d": Vector3(0.12, 1.2, -0.5), "mao_e": Vector3(-0.1, 1.2, -0.5), "tronco": Vector3(-0.15, 0, 0), "punho_d": 1.15 }],
			[0.36, { "mao_d": Vector3(0.6, 1.25, -0.4), "mao_e": Vector3(-0.6, 1.25, -0.4), "tronco": Vector3(0.1, 0, 0) }],
			[0.52, { "mao_d": Vector3(0.12, 1.2, -0.5), "mao_e": Vector3(-0.1, 1.2, -0.5), "tronco": Vector3(-0.15, 0, 0), "punho_d": 1.3 }],
			[0.7, { "tronco": Vector3(0.05, 0.5, 0), "mao_d": Vector3(0.1, 1.4, -0.95), "mao_e": Vector3(-0.35, 0.9, 0.1), "cabeca": Vector3(0.1, 0, 0), "punho_d": 1.3 }],
		],
		&"vitoria": [
			[0.0, { "quadril": Vector3(0, 0.03, 0), "tronco": Vector3(0.2, -0.2, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.4, 1.8, 0), "mao_e": Vector3(-0.4, 0.85, 0.05) }],
			[0.6, { "quadril": Vector3(0, -0.15, 0), "tronco": Vector3(0.1, -0.2, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.4, 1.5, 0), "mao_e": Vector3(-0.4, 0.85, 0.05) }],
		],
	},
	"apostador": {
		# Desce pendurado na corrente, solta e joga o dado para o alto.
		&"entrada": [
			[0.0, { "tronco": Vector3(0.12, 0.2, 0.1), "cabeca": Vector3(-0.35, 0, 0), "mao_d": Vector3(0.16, 2.3, -0.05), "mao_e": Vector3(-0.55, 1.0, 0.1), "pe_e": Vector3(-0.1, 0.35, -0.12), "pe_d": Vector3(0.12, 0.1, 0.08) }],
			[0.36, { "quadril": Vector3(0, -0.4, 0), "tronco": Vector3(-0.55, 0.35, 0), "cabeca": Vector3(-0.25, 0, 0), "mao_d": Vector3(0.6, 1.35, 0.35), "mao_e": Vector3(-0.45, 0.25, -0.35), "pe_e": Vector3(-0.3, 0.12, -0.4), "pe_d": Vector3(0.35, 0.12, 0.4) }],
			[0.8, { "tronco": Vector3(0.05, -0.35, 0), "cabeca": Vector3(0.05, 0.25, 0.12), "mao_d": Vector3(0.38, 1.2, -0.5), "mao_e": Vector3(-0.3, 0.8, 0.12), "pe_e": Vector3(-0.2, 0.12, -0.15) }],
			[1.3, { "tronco": Vector3(0.05, -0.35, 0), "cabeca": Vector3(0.05, 0.25, -0.12), "mao_d": Vector3(0.32, 1.35, -0.55), "mao_e": Vector3(-0.3, 0.8, 0.12), "pe_e": Vector3(-0.2, 0.12, -0.15), "punho_d": 1.2 }],
		],
		# Joga o dado para cima, sem olhar, e pega.
		&"provocacao": [
			[0.0, { "quadril": Vector3(0.05, -0.03, 0), "tronco": Vector3(0.08, -0.45, 0.08), "cabeca": Vector3(0.05, 0.35, 0.2), "mao_d": Vector3(0.4, 1.05, -0.45), "mao_e": Vector3(-0.28, 0.82, 0.18) }],
			[0.14, { "quadril": Vector3(0.05, 0.02, 0), "tronco": Vector3(0.12, -0.45, 0.08), "cabeca": Vector3(0.05, 0.35, 0.2), "mao_d": Vector3(0.4, 1.45, -0.5), "mao_e": Vector3(-0.28, 0.82, 0.18) }],
			[0.62, { "quadril": Vector3(0.05, -0.05, 0), "tronco": Vector3(0.05, -0.3, 0.05), "cabeca": Vector3(0.05, 0.3, -0.2), "mao_d": Vector3(0.36, 1.25, -0.5), "mao_e": Vector3(-0.28, 0.82, 0.18), "punho_d": 1.35 }],
			[0.85, {}],
		],
		# Leque aberto na frente da mascara e uma mesura.
		&"vitoria": [
			[0.0, { "quadril": Vector3(0, 0.02, 0), "tronco": Vector3(0.1, -0.4, 0), "cabeca": Vector3(0.1, 0.3, 0.15), "mao_d": Vector3(0.42, 1.2, -0.45), "mao_e": Vector3(-0.3, 0.9, 0.25), "punho_d": 1.2 }],
			[0.6, { "quadril": Vector3(0, -0.1, 0.05), "tronco": Vector3(-0.5, 0.15, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.75, 1.3, -0.25), "mao_e": Vector3(-0.1, 0.95, -0.35), "pe_e": Vector3(-0.15, 0.12, 0.25), "punho_d": 1.2 }],
		],
	},
	"dj": {
		# Cai socando o chao, levanta e ajeita o fone balancando a cabeca.
		&"entrada": [
			[0.0, { "tronco": Vector3(0.2, 0, 0), "mao_d": Vector3(0.4, 2.0, 0.1), "mao_e": Vector3(-0.8, 1.4, 0.1), "pe_e": Vector3(-0.25, 0.45, -0.2), "pe_d": Vector3(0.25, 0.3, 0.25) }],
			[0.36, { "quadril": Vector3(0, -0.45, 0), "tronco": Vector3(-0.8, 0.3, 0), "cabeca": Vector3(0.45, 0, 0), "mao_d": Vector3(0.15, 0.14, -0.5), "mao_e": Vector3(-0.8, 1.05, 0.35), "pe_e": Vector3(-0.38, 0.12, -0.35), "pe_d": Vector3(0.4, 0.12, 0.35), "punho_d": 1.5 }],
			[0.85, { "quadril": Vector3(0.03, -0.05, 0), "tronco": Vector3(0.05, 0.25, 0.05), "cabeca": Vector3(-0.25, 0, -0.18), "mao_e": Vector3(-0.2, 1.58, -0.05), "mao_d": Vector3(0.42, 0.95, -0.25) }],
			[1.1, { "quadril": Vector3(0.03, -0.12, 0), "tronco": Vector3(-0.1, 0.25, 0.05), "cabeca": Vector3(0.12, 0, -0.18), "mao_e": Vector3(-0.2, 1.52, -0.08), "mao_d": Vector3(0.42, 1.05, -0.35) }],
			[1.35, { "quadril": Vector3(0.03, -0.05, 0), "tronco": Vector3(0.05, 0.25, 0.05), "cabeca": Vector3(-0.25, 0, -0.18), "mao_e": Vector3(-0.2, 1.58, -0.05), "mao_d": Vector3(0.42, 0.95, -0.25) }],
		],
		# Mao em concha na orelha: nao ouvi.
		&"provocacao": [
			[0.0, { "quadril": Vector3(0.05, -0.05, 0), "tronco": Vector3(-0.1, 0.5, 0.05), "cabeca": Vector3(0.0, 0.35, 0.2), "mao_d": Vector3(0.24, 1.6, -0.05), "mao_e": Vector3(-0.4, 0.9, 0.05), "dedos_d": -0.3 }],
			[0.32, { "quadril": Vector3(0.08, -0.12, -0.08), "tronco": Vector3(-0.35, 0.6, 0.1), "cabeca": Vector3(0.05, 0.4, 0.3), "mao_d": Vector3(0.25, 1.5, -0.2), "mao_e": Vector3(-0.45, 0.95, 0.15), "dedos_d": -0.5 }],
			[0.7, { "tronco": Vector3(0.1, -0.3, 0), "cabeca": Vector3(0.1, 0.3, -0.1), "mao_d": Vector3(0.55, 0.85, -0.4), "mao_e": Vector3(-0.35, 0.9, 0.05), "dedos_d": -0.6 }],
		],
		# Mao para o alto, pulando no ritmo da plateia.
		&"vitoria": [
			[0.0, { "quadril": Vector3(0, -0.18, 0), "tronco": Vector3(-0.15, 0.2, 0), "cabeca": Vector3(-0.2, 0, -0.1), "mao_d": Vector3(0.4, 1.7, -0.2), "mao_e": Vector3(-0.2, 1.55, -0.06), "dedos_d": -0.4 }],
			[0.3, { "quadril": Vector3(0, 0.03, 0), "tronco": Vector3(0.12, 0.2, 0), "cabeca": Vector3(0.2, 0, -0.1), "mao_d": Vector3(0.4, 2.1, -0.05), "mao_e": Vector3(-0.2, 1.58, -0.06), "dedos_d": -0.6 }],
			[0.6, { "quadril": Vector3(0, -0.18, 0), "tronco": Vector3(-0.15, -0.2, 0), "cabeca": Vector3(-0.2, 0, 0.1), "mao_e": Vector3(-0.4, 1.7, -0.2), "mao_d": Vector3(0.4, 1.65, -0.2), "dedos_d": -0.4 }],
			[0.9, { "quadril": Vector3(0, 0.03, 0), "tronco": Vector3(0.12, -0.2, 0), "cabeca": Vector3(0.2, 0, 0.1), "mao_e": Vector3(-0.45, 2.1, -0.05), "mao_d": Vector3(0.45, 2.1, -0.05), "dedos_d": -0.6, "dedos_e": -0.6 }],
		],
	},
	"ronin": {
		# Cai agachado com a mao no punho; levanta sem pressa e so entao tira a espada.
		&"entrada": [
			[0.0, { "tronco": Vector3(-0.3, 0.3, 0), "mao_d": Vector3(-0.1, 1.01, -0.42), "mao_e": Vector3(-0.27, 0.93, -0.2), "pe_e": Vector3(-0.2, 0.45, -0.2), "pe_d": Vector3(0.2, 0.25, 0.2), "dedos_d": 1.0 }],
			[0.36, { "quadril": Vector3(0, -0.46, 0), "tronco": Vector3(-0.65, 0.5, 0), "cabeca": Vector3(-0.25, 0, 0), "mao_d": Vector3(-0.12, 0.57, -0.41), "mao_e": Vector3(-0.27, 0.52, -0.22), "pe_e": Vector3(-0.35, 0.12, 0.35), "pe_d": Vector3(0.35, 0.12, -0.4), "dedos_d": 1.0 }],
			[0.8, { "quadril": Vector3(0, -0.06, 0), "tronco": Vector3(-0.05, 0.5, 0), "cabeca": Vector3(-0.1, -0.35, 0), "mao_d": Vector3(-0.12, 1.02, -0.41), "mao_e": Vector3(-0.27, 0.93, -0.2), "dedos_d": 1.0 }],
			[1.05, { "tronco": Vector3(0.05, -0.55, 0), "cabeca": Vector3(0.05, 0.45, 0), "mao_d": Vector3(0.75, 1.2, -0.35), "mao_e": Vector3(-0.32, 0.95, -0.05), "pe_e": Vector3(-0.22, 0.12, -0.25), "dedos_d": 1.0 }],
		],
		# Espada na bainha e um bocejo.
		&"provocacao": [
			[0.0, { "tronco": Vector3(0.05, 0.2, 0), "mao_d": Vector3(-0.12, 1.01, -0.41), "mao_e": Vector3(-0.27, 0.93, -0.2), "dedos_d": 1.0 }],
			[0.2, { "quadril": Vector3(0.04, -0.03, 0.03), "tronco": Vector3(0.28, -0.15, 0.05), "cabeca": Vector3(0.35, 0.1, 0.15), "mao_d": Vector3(0.12, 1.27, -0.22), "mao_e": Vector3(-0.32, 0.9, 0.05), "dedos_d": -0.4 }],
			[0.62, { "quadril": Vector3(0.04, -0.05, 0), "tronco": Vector3(-0.05, -0.2, 0), "cabeca": Vector3(0.0, 0.1, -0.1), "mao_d": Vector3(0.24, 1.1, -0.38), "mao_e": Vector3(-0.32, 0.9, 0.05), "dedos_d": 0.4 }],
		],
		# Espada guardada, uma reverencia.
		&"vitoria": [
			[0.0, { "tronco": Vector3(-0.08, 0.1, 0), "cabeca": Vector3(0.05, 0, 0), "mao_d": Vector3(0.27, 0.86, -0.1), "mao_e": Vector3(-0.32, 0.92, -0.1), "pe_e": Vector3(-0.14, 0.12, -0.03), "pe_d": Vector3(0.14, 0.12, 0.03), "dedos_d": 0.1 }],
			[0.6, { "quadril": Vector3(0, -0.02, 0.08), "tronco": Vector3(-0.55, 0.1, 0), "cabeca": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.27, 0.84, -0.22), "mao_e": Vector3(-0.32, 0.9, -0.15), "pe_e": Vector3(-0.14, 0.12, -0.03), "pe_d": Vector3(0.14, 0.12, 0.03), "dedos_d": 0.1 }],
		],
	},
	"campea": {
		# Cai de pe com os dois pes, bate no cinturao e abre os bracos para a plateia.
		&"entrada": [
			[0.0, { "tronco": Vector3(-0.3, 0, 0), "mao_e": Vector3(-0.8, 1.8, 0.0), "mao_d": Vector3(0.8, 1.8, 0.0), "pe_e": Vector3(-0.22, 0.4, -0.25), "pe_d": Vector3(0.22, 0.4, -0.25), "punho_e": 1.2, "punho_d": 1.2 }],
			[0.36, { "quadril": Vector3(0, -0.46, 0.05), "tronco": Vector3(-0.6, 0, 0), "cabeca": Vector3(0.45, 0, 0), "mao_e": Vector3(-0.6, 0.55, -0.35), "mao_d": Vector3(0.6, 0.55, -0.35), "pe_e": Vector3(-0.42, 0.12, -0.12), "pe_d": Vector3(0.42, 0.12, 0.05), "punho_e": 1.3, "punho_d": 1.3 }],
			[0.8, { "tronco": Vector3(0.05, 0, 0), "cabeca": Vector3(0.05, 0, 0), "mao_e": Vector3(-0.22, 0.98, -0.32), "mao_d": Vector3(0.22, 0.98, -0.32), "pe_e": Vector3(-0.28, 0.12, -0.05), "pe_d": Vector3(0.28, 0.12, 0.05) }],
			[1.15, { "tronco": Vector3(0.22, 0, 0), "cabeca": Vector3(0.2, 0, 0), "mao_e": Vector3(-0.72, 1.72, -0.1), "mao_d": Vector3(0.72, 1.72, -0.1), "pe_e": Vector3(-0.28, 0.12, -0.05), "pe_d": Vector3(0.28, 0.12, 0.05), "punho_e": 1.2, "punho_d": 1.2 }],
		],
		# Mao na orelha: nao estou ouvindo.
		&"provocacao": [
			[0.0, { "tronco": Vector3(-0.05, 0.4, 0), "cabeca": Vector3(0, -0.3, 0.1), "mao_d": Vector3(0.3, 1.52, -0.06), "mao_e": Vector3(-0.4, 0.92, 0.0), "dedos_d": -0.5, "pe_e": Vector3(-0.26, 0.12, -0.15), "pe_d": Vector3(0.26, 0.12, 0.15) }],
			[0.45, { "quadril": Vector3(0.06, -0.12, 0), "tronco": Vector3(-0.2, 0.75, -0.12), "cabeca": Vector3(0, -0.5, 0.2), "mao_d": Vector3(0.27, 1.45, -0.18), "mao_e": Vector3(-0.42, 0.92, 0.05), "dedos_d": -0.5, "pe_e": Vector3(-0.26, 0.12, -0.15), "pe_d": Vector3(0.26, 0.12, 0.15) }],
		],
		# O cinturao no alto, com as duas maos.
		&"vitoria": [
			[0.0, { "quadril": Vector3(0, 0.02, 0), "tronco": Vector3(0.15, 0, 0), "cabeca": Vector3(0.25, 0, 0), "mao_e": Vector3(-0.24, 2.12, -0.12), "mao_d": Vector3(0.24, 2.12, -0.12), "pe_e": Vector3(-0.3, 0.12, -0.05), "pe_d": Vector3(0.3, 0.12, 0.05), "dedos_e": 0.7, "dedos_d": 0.7 }],
			[0.6, { "quadril": Vector3(0, -0.1, 0), "tronco": Vector3(0.05, 0.3, 0), "cabeca": Vector3(0.15, -0.1, 0), "mao_e": Vector3(-0.24, 1.98, -0.25), "mao_d": Vector3(0.24, 1.98, -0.25), "pe_e": Vector3(-0.3, 0.12, -0.05), "pe_d": Vector3(0.3, 0.12, 0.05), "dedos_e": 0.7, "dedos_d": 0.7 }],
		],
	},
	"medica": {
		# Pousa ereta, no meio da fumaca, ergue a seringa contra a luz e da um peteleco nela.
		&"entrada": [
			[0.0, { "tronco": Vector3(-0.15, 0, 0), "mao_e": Vector3(-0.6, 1.3, 0.15), "mao_d": Vector3(0.6, 1.3, 0.15), "pe_e": Vector3(-0.14, 0.35, -0.1), "pe_d": Vector3(0.14, 0.2, 0.1) }],
			[0.36, { "quadril": Vector3(0, -0.24, 0), "tronco": Vector3(-0.4, 0.15, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_e": Vector3(-0.6, 0.8, 0.2), "mao_d": Vector3(0.55, 0.85, 0.15), "pe_e": Vector3(-0.2, 0.12, -0.2), "pe_d": Vector3(0.22, 0.12, 0.15) }],
			[0.75, { "tronco": Vector3(0.08, -0.25, 0), "cabeca": Vector3(0.12, 0.1, 0.15), "mao_d": Vector3(0.2, 1.5, -0.45), "mao_e": Vector3(-0.42, 0.95, 0.1), "dedos_d": 0.8, "pe_e": Vector3(-0.14, 0.12, -0.1), "pe_d": Vector3(0.18, 0.12, 0.1) }],
			[1.05, { "tronco": Vector3(0.08, -0.25, 0), "cabeca": Vector3(0.12, 0.1, 0.15), "mao_d": Vector3(0.2, 1.5, -0.45), "mao_e": Vector3(0.02, 1.62, -0.45), "dedos_d": 0.8, "dedos_e": 0.6, "pe_e": Vector3(-0.14, 0.12, -0.1), "pe_d": Vector3(0.18, 0.12, 0.1) }],
			[1.15, { "tronco": Vector3(0.08, -0.25, 0), "cabeca": Vector3(0.12, 0.1, 0.15), "mao_d": Vector3(0.2, 1.5, -0.45), "mao_e": Vector3(0.1, 1.62, -0.48), "dedos_d": 0.8, "dedos_e": -0.5, "pe_e": Vector3(-0.14, 0.12, -0.1), "pe_d": Vector3(0.18, 0.12, 0.1) }],
		],
		# Chama com o dedo: proximo paciente. A seringa ja esta na outra mao.
		&"provocacao": [
			[0.0, { "tronco": Vector3(0.05, 0.35, 0), "cabeca": Vector3(0.05, -0.3, 0.18), "mao_e": Vector3(-0.2, 1.3, -0.62), "mao_d": Vector3(0.42, 1.3, -0.1), "dedos_e": -0.4, "dedos_d": 0.8, "pe_e": Vector3(-0.14, 0.12, -0.2), "pe_d": Vector3(0.18, 0.12, 0.12) }],
			[0.28, { "tronco": Vector3(0.05, 0.35, 0), "cabeca": Vector3(0.1, -0.3, 0.18), "mao_e": Vector3(-0.2, 1.42, -0.48), "mao_d": Vector3(0.42, 1.3, -0.1), "dedos_e": 0.9, "dedos_d": 0.8, "pe_e": Vector3(-0.14, 0.12, -0.2), "pe_d": Vector3(0.18, 0.12, 0.12) }],
			[0.46, { "tronco": Vector3(0.05, 0.35, 0), "cabeca": Vector3(0.05, -0.3, 0.18), "mao_e": Vector3(-0.2, 1.3, -0.62), "mao_d": Vector3(0.42, 1.3, -0.1), "dedos_e": -0.4, "dedos_d": 0.8, "pe_e": Vector3(-0.14, 0.12, -0.2), "pe_d": Vector3(0.18, 0.12, 0.12) }],
			[0.64, { "tronco": Vector3(0.05, 0.35, 0), "cabeca": Vector3(0.1, -0.3, -0.12), "mao_e": Vector3(-0.2, 1.42, -0.48), "mao_d": Vector3(0.42, 1.3, -0.1), "dedos_e": 0.9, "dedos_d": 0.8, "pe_e": Vector3(-0.14, 0.12, -0.2), "pe_d": Vector3(0.18, 0.12, 0.12) }],
		],
		# Brinda com o frasco, a outra mao na cintura.
		&"vitoria": [
			[0.0, { "tronco": Vector3(0.06, -0.2, 0.05), "cabeca": Vector3(0.05, 0.15, 0.12), "mao_d": Vector3(0.3, 1.42, -0.48), "mao_e": Vector3(-0.4, 1.0, 0.05), "dedos_d": 0.7, "dedos_e": 0.5, "pe_e": Vector3(-0.12, 0.12, -0.12), "pe_d": Vector3(0.2, 0.12, 0.08) }],
			[0.6, { "tronco": Vector3(0.14, -0.2, 0.05), "cabeca": Vector3(0.18, 0.15, 0.12), "mao_d": Vector3(0.32, 1.82, -0.42), "mao_e": Vector3(-0.4, 1.0, 0.05), "dedos_d": 0.7, "dedos_e": 0.5, "pe_e": Vector3(-0.12, 0.12, -0.12), "pe_d": Vector3(0.2, 0.12, 0.08) }],
		],
	},
	"sucateiro": {
		# Cai pesado, da dois tapas na barriga e liga o ima no alto.
		&"entrada": [
			[0.0, { "tronco": Vector3(-0.1, 0, 0), "mao_e": Vector3(-0.8, 1.6, 0.1), "mao_d": Vector3(0.8, 1.6, 0.1), "pe_e": Vector3(-0.25, 0.3, -0.2), "pe_d": Vector3(0.27, 0.35, 0.1) }],
			[0.36, { "quadril": Vector3(0, -0.45, 0.05), "tronco": Vector3(-0.55, 0.2, 0), "cabeca": Vector3(0.4, 0, 0), "mao_e": Vector3(-0.75, 0.8, -0.1), "mao_d": Vector3(0.65, 0.6, -0.4), "pe_e": Vector3(-0.42, 0.12, -0.2), "pe_d": Vector3(0.44, 0.12, 0.15) }],
			[0.7, { "tronco": Vector3(0.2, 0.1, 0), "cabeca": Vector3(0.0, 0, 0), "mao_e": Vector3(-0.3, 1.1, -0.62), "mao_d": Vector3(0.6, 0.95, 0.05), "pe_e": Vector3(-0.3, 0.12, -0.05), "pe_d": Vector3(0.32, 0.12, 0.05), "dedos_e": -0.4 }],
			[0.82, { "tronco": Vector3(0.25, 0.1, 0), "cabeca": Vector3(0.0, 0, 0), "mao_e": Vector3(-0.14, 1.1, -0.47), "mao_d": Vector3(0.6, 0.95, 0.05), "pe_e": Vector3(-0.3, 0.12, -0.05), "pe_d": Vector3(0.32, 0.12, 0.05), "dedos_e": -0.4 }],
			[1.05, { "tronco": Vector3(0.12, -0.25, 0), "cabeca": Vector3(0.1, 0.2, 0), "mao_e": Vector3(-0.5, 0.98, 0.0), "mao_d": Vector3(0.45, 1.95, -0.2), "pe_e": Vector3(-0.3, 0.12, -0.05), "pe_d": Vector3(0.32, 0.12, 0.05), "dedos_e": 0.6 }],
		],
		# Alisa o bigode e balanca a cabeca: isso ai nao vale nada.
		&"provocacao": [
			[0.0, { "tronco": Vector3(0.12, 0.25, 0), "cabeca": Vector3(-0.05, -0.2, 0.08), "mao_e": Vector3(0.12, 1.2, -0.44), "mao_d": Vector3(0.6, 0.9, 0.05), "pe_e": Vector3(-0.28, 0.12, -0.1), "pe_d": Vector3(0.3, 0.12, 0.1), "dedos_e": 0.7 }],
			[0.24, { "tronco": Vector3(0.12, 0.25, 0), "cabeca": Vector3(-0.05, 0.05, -0.08), "mao_e": Vector3(-0.08, 1.22, -0.44), "mao_d": Vector3(0.6, 0.9, 0.05), "pe_e": Vector3(-0.28, 0.12, -0.1), "pe_d": Vector3(0.3, 0.12, 0.1), "dedos_e": 0.7 }],
			[0.46, { "tronco": Vector3(0.12, 0.25, 0), "cabeca": Vector3(-0.05, -0.4, 0.08), "mao_e": Vector3(-0.5, 1.3, -0.4), "mao_d": Vector3(0.6, 0.9, 0.05), "pe_e": Vector3(-0.28, 0.12, -0.1), "pe_d": Vector3(0.3, 0.12, 0.1), "dedos_e": -0.5 }],
		],
		# Gargalhada de mao na barriga, ima apoiado no ombro.
		&"vitoria": [
			[0.0, { "quadril": Vector3(0, -0.02, 0), "tronco": Vector3(0.1, 0.1, 0), "cabeca": Vector3(0.15, 0, 0), "mao_e": Vector3(-0.16, 1.08, -0.5), "mao_d": Vector3(0.52, 1.75, -0.2), "pe_e": Vector3(-0.3, 0.12, -0.05), "pe_d": Vector3(0.32, 0.12, 0.05), "dedos_e": -0.3 }],
			[0.6, { "quadril": Vector3(0, -0.08, 0.04), "tronco": Vector3(0.34, 0.1, 0), "cabeca": Vector3(0.4, 0, 0), "mao_e": Vector3(-0.16, 1.1, -0.5), "mao_d": Vector3(0.58, 1.95, -0.05), "pe_e": Vector3(-0.3, 0.12, -0.05), "pe_d": Vector3(0.32, 0.12, 0.05), "dedos_e": -0.3 }],
		],
	},
	"entregadora": {
		# Cai agachada, derrapa de lado e abre os bracos: cheguei.
		&"entrada": [
			[0.0, { "tronco": Vector3(-0.2, 0.3, 0), "mao_e": Vector3(-0.75, 1.55, 0.1), "mao_d": Vector3(0.75, 1.5, 0.1), "pe_e": Vector3(-0.2, 0.5, -0.2), "pe_d": Vector3(0.2, 0.3, 0.2) }],
			[0.36, { "quadril": Vector3(0, -0.46, 0.05), "tronco": Vector3(-0.6, 0.7, 0), "cabeca": Vector3(0.35, -0.5, 0), "mao_e": Vector3(-0.35, 0.3, -0.45), "mao_d": Vector3(0.75, 1.15, 0.3), "pe_e": Vector3(-0.3, 0.12, -0.2), "pe_d": Vector3(0.62, 0.12, 0.1) }],
			[0.85, { "quadril": Vector3(0, -0.04, 0), "tronco": Vector3(0.12, 0.25, 0), "cabeca": Vector3(0.1, -0.2, 0.12), "mao_e": Vector3(-0.68, 1.12, -0.2), "mao_d": Vector3(0.68, 1.12, -0.2), "pe_e": Vector3(-0.16, 0.12, -0.12), "pe_d": Vector3(0.2, 0.12, 0.12), "dedos_e": -0.6, "dedos_d": -0.6 }],
		],
		# Olha o pulso, bate dois dedos nele: esta atrasado.
		&"provocacao": [
			[0.0, { "tronco": Vector3(-0.05, -0.1, 0), "cabeca": Vector3(-0.35, 0.25, 0), "mao_e": Vector3(-0.1, 1.2, -0.42), "mao_d": Vector3(0.25, 1.38, -0.38), "dedos_e": 0.8 }],
			[0.25, { "tronco": Vector3(-0.05, -0.1, 0), "cabeca": Vector3(-0.4, 0.25, 0), "mao_e": Vector3(-0.1, 1.2, -0.42), "mao_d": Vector3(-0.02, 1.27, -0.45), "dedos_e": 0.8 }],
			[0.45, { "tronco": Vector3(-0.05, -0.1, 0), "cabeca": Vector3(-0.2, 0.2, 0.1), "mao_e": Vector3(-0.1, 1.2, -0.42), "mao_d": Vector3(0.22, 1.4, -0.38), "dedos_e": 0.8 }],
			[0.6, { "tronco": Vector3(0.05, -0.1, 0), "cabeca": Vector3(0.05, 0.1, 0.2), "mao_e": Vector3(-0.1, 1.2, -0.42), "mao_d": Vector3(-0.02, 1.27, -0.45), "dedos_e": 0.8 }],
		],
		# A caixa nas duas maos, estendida: assina aqui.
		&"vitoria": [
			[0.0, { "quadril": Vector3(0, -0.02, 0), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(0.1, 0, 0.12), "mao_e": Vector3(-0.2, 1.05, -0.4), "mao_d": Vector3(0.2, 1.05, -0.4), "pe_e": Vector3(-0.18, 0.12, -0.05), "pe_d": Vector3(0.18, 0.12, 0.08) }],
			[0.6, { "quadril": Vector3(0, -0.08, -0.05), "tronco": Vector3(-0.2, 0, 0), "cabeca": Vector3(0.2, 0, -0.12), "mao_e": Vector3(-0.2, 1.12, -0.66), "mao_d": Vector3(0.2, 1.12, -0.66), "pe_e": Vector3(-0.18, 0.12, -0.2), "pe_d": Vector3(0.18, 0.2, 0.3) }],
		],
	},
	"invocadora": {
		# Cai agachada, crava a lanca e levanta sem pressa.
		&"entrada": [
			[0.0, { "tronco": Vector3(-0.2, 0, 0), "mao_d": Vector3(0.55, 1.5, -0.1), "mao_e": Vector3(-0.7, 1.4, 0.1), "pe_e": Vector3(-0.2, 0.45, -0.2), "pe_d": Vector3(0.2, 0.25, 0.2), "dedos_d": 1.0 }],
			[0.36, { "quadril": Vector3(0, -0.45, 0), "tronco": Vector3(-0.6, 0.2, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.45, 1.1, -0.35), "mao_e": Vector3(-0.35, 0.25, -0.45), "pe_e": Vector3(-0.35, 0.12, -0.35), "pe_d": Vector3(0.35, 0.12, 0.35), "dedos_d": 1.0 }],
			[0.95, { "tronco": Vector3(0.05, -0.25, 0), "cabeca": Vector3(0.05, 0.25, 0), "mao_d": Vector3(0.48, 1.25, -0.3), "mao_e": Vector3(-0.32, 0.85, 0.05), "pe_e": Vector3(-0.2, 0.12, -0.12), "dedos_d": 1.0 }],
		],
		# Dois dedos na boca e um assobio; depois aponta o chao ao lado dela: aqui.
		&"provocacao": [
			[0.0, { "tronco": Vector3(0.1, -0.2, 0), "cabeca": Vector3(0.15, 0.1, 0), "mao_d": Vector3(0.08, 1.52, -0.26), "mao_e": Vector3(-0.35, 0.9, 0.05) }],
			[0.4, { "tronco": Vector3(0.18, -0.2, 0), "cabeca": Vector3(0.25, 0.1, 0), "mao_d": Vector3(0.08, 1.53, -0.26), "mao_e": Vector3(-0.35, 0.9, 0.05) }],
			[0.6, { "quadril": Vector3(0.03, -0.05, 0), "tronco": Vector3(-0.05, 0.3, 0), "cabeca": Vector3(0.05, -0.1, 0.1), "mao_d": Vector3(0.45, 0.72, -0.55), "mao_e": Vector3(-0.32, 0.85, 0.05), "punho_d": 1.1 }],
		],
		# Lanca no alto, e um passo de quem ja viu isso muitas vezes.
		&"vitoria": [
			[0.0, { "quadril": Vector3(0, 0.02, 0), "tronco": Vector3(0.15, -0.2, 0), "cabeca": Vector3(0.2, 0.1, 0), "mao_d": Vector3(0.45, 1.75, -0.1), "mao_e": Vector3(-0.32, 0.85, 0.05), "dedos_d": 1.0 }],
			[0.6, { "quadril": Vector3(0, -0.08, 0), "tronco": Vector3(0.05, -0.2, 0), "cabeca": Vector3(0.1, 0.1, 0.08), "mao_d": Vector3(0.48, 1.3, -0.3), "mao_e": Vector3(-0.32, 0.85, 0.05), "dedos_d": 1.0 }],
		],
	},
	"capoeirista": {
		# Cai agachado de mao no chao, puxa o berimbau e toca tres vezes.
		&"entrada": [
			[0.0, { "corpo": Vector3(0, 0, 0), "tronco": Vector3(-0.3, 0.2, 0), "mao_e": Vector3(-0.8, 1.5, 0.1), "mao_d": Vector3(0.8, 1.6, 0.1), "pe_e": Vector3(-0.25, 0.5, -0.3), "pe_d": Vector3(0.25, 0.3, 0.3) }],
			[0.36, { "quadril": Vector3(0, -0.48, 0.05), "tronco": Vector3(-0.6, 0.3, 0), "cabeca": Vector3(0.45, -0.1, 0), "mao_d": Vector3(0.25, 0.16, -0.55), "mao_e": Vector3(-0.75, 0.95, 0.25), "pe_e": Vector3(-0.3, 0.12, -0.25), "pe_d": Vector3(0.6, 0.12, 0.4), "dedos_d": -0.6 }],
			[0.75, { "tronco": Vector3(0.05, -0.2, 0), "cabeca": Vector3(-0.05, 0.1, 0.1), "mao_e": Vector3(-0.2, 1.02, -0.42), "mao_d": Vector3(0.45, 1.25, -0.4), "pe_e": Vector3(-0.22, 0.12, -0.15), "dedos_e": 1.0, "dedos_d": 1.0 }],
			[0.95, { "tronco": Vector3(0.0, 0.1, 0), "cabeca": Vector3(-0.1, 0.1, 0.15), "mao_e": Vector3(-0.2, 1.02, -0.42), "mao_d": Vector3(0.02, 1.3, -0.55), "pe_e": Vector3(-0.22, 0.12, -0.15), "dedos_e": 1.0, "dedos_d": 1.0 }],
			[1.05, { "tronco": Vector3(0.05, -0.2, 0), "cabeca": Vector3(0.0, 0.1, 0.1), "mao_e": Vector3(-0.2, 1.02, -0.42), "mao_d": Vector3(0.4, 1.25, -0.4), "pe_e": Vector3(-0.22, 0.12, -0.15), "dedos_e": 1.0, "dedos_d": 1.0 }],
			[1.18, { "tronco": Vector3(0.0, 0.1, 0), "cabeca": Vector3(-0.1, 0.1, 0.15), "mao_e": Vector3(-0.2, 1.02, -0.42), "mao_d": Vector3(0.02, 1.3, -0.55), "pe_e": Vector3(-0.22, 0.12, -0.15), "dedos_e": 1.0, "dedos_d": 1.0 }],
			[1.28, { "tronco": Vector3(0.12, -0.25, 0), "cabeca": Vector3(0.15, 0.15, 0.1), "mao_e": Vector3(-0.22, 1.05, -0.42), "mao_d": Vector3(0.6, 1.35, -0.2), "pe_e": Vector3(-0.22, 0.12, -0.15), "dedos_e": 1.0, "dedos_d": 1.0 }],
		],
		# Abre os bracos, vira as palmas e chama com as duas maos: vem jogar.
		&"provocacao": [
			[0.0, { "quadril": Vector3(-0.12, -0.18, 0), "tronco": Vector3(0.1, 0.3, 0), "cabeca": Vector3(0.1, -0.2, 0.15), "mao_e": Vector3(-0.75, 1.15, -0.3), "mao_d": Vector3(0.75, 1.15, -0.3), "pe_e": Vector3(-0.35, 0.12, -0.1), "pe_d": Vector3(0.32, 0.12, 0.2), "dedos_e": -0.6, "dedos_d": -0.6 }],
			[0.25, { "quadril": Vector3(0.12, -0.18, 0), "tronco": Vector3(0.1, -0.3, 0), "cabeca": Vector3(0.1, 0.2, -0.15), "mao_e": Vector3(-0.4, 1.35, -0.42), "mao_d": Vector3(0.4, 1.35, -0.42), "pe_e": Vector3(-0.35, 0.12, -0.1), "pe_d": Vector3(0.32, 0.12, 0.2), "dedos_e": 0.6, "dedos_d": 0.6 }],
			[0.42, { "quadril": Vector3(-0.12, -0.18, 0), "tronco": Vector3(0.1, 0.3, 0), "cabeca": Vector3(0.1, -0.2, 0.15), "mao_e": Vector3(-0.7, 1.15, -0.4), "mao_d": Vector3(0.7, 1.15, -0.4), "pe_e": Vector3(-0.35, 0.12, -0.1), "pe_d": Vector3(0.32, 0.12, 0.2), "dedos_e": -0.6, "dedos_d": -0.6 }],
			[0.6, { "quadril": Vector3(0.12, -0.18, 0), "tronco": Vector3(0.1, -0.3, 0), "cabeca": Vector3(0.2, 0.2, -0.15), "mao_e": Vector3(-0.4, 1.35, -0.42), "mao_d": Vector3(0.4, 1.35, -0.42), "pe_e": Vector3(-0.35, 0.12, -0.1), "pe_d": Vector3(0.32, 0.12, 0.2), "dedos_e": 0.6, "dedos_d": 0.6 }],
		],
		# Toca e balanca, de cabeca jogada para tras.
		&"vitoria": [
			[0.0, { "quadril": Vector3(-0.09, -0.08, 0), "tronco": Vector3(0.12, 0.05, 0.08), "cabeca": Vector3(0.2, 0.1, 0.18), "mao_e": Vector3(-0.2, 1.05, -0.42), "mao_d": Vector3(0.02, 1.3, -0.55), "pe_e": Vector3(-0.26, 0.12, -0.12), "dedos_e": 1.0, "dedos_d": 1.0 }],
			[0.3, { "quadril": Vector3(0.0, -0.02, 0), "tronco": Vector3(0.15, -0.2, 0), "cabeca": Vector3(0.25, 0.1, 0), "mao_e": Vector3(-0.2, 1.05, -0.42), "mao_d": Vector3(0.45, 1.3, -0.35), "pe_e": Vector3(-0.26, 0.12, -0.12), "dedos_e": 1.0, "dedos_d": 1.0 }],
			[0.6, { "quadril": Vector3(0.09, -0.08, 0), "tronco": Vector3(0.12, 0.05, -0.08), "cabeca": Vector3(0.2, 0.1, -0.18), "mao_e": Vector3(-0.2, 1.05, -0.42), "mao_d": Vector3(0.02, 1.3, -0.55), "pe_e": Vector3(-0.26, 0.12, -0.12), "dedos_e": 1.0, "dedos_d": 1.0 }],
			[0.9, { "quadril": Vector3(0.0, -0.02, 0), "tronco": Vector3(0.15, -0.2, 0), "cabeca": Vector3(0.25, 0.1, 0), "mao_e": Vector3(-0.2, 1.05, -0.42), "mao_d": Vector3(0.45, 1.3, -0.35), "pe_e": Vector3(-0.26, 0.12, -0.12), "dedos_e": 1.0, "dedos_d": 1.0 }],
		],
	},
	"maldita": {
		# Cai de qualquer jeito, levanta torta, puxa a coleira que aperta e larga os bracos.
		&"entrada": [
			[0, { "quadril": Vector3(0, 0, 0), "tronco": Vector3(-0.2, 0.4, 0.2), "cabeca": Vector3(0.3, 0, 0.2), "mao_e": Vector3(-0.7, 1.7, 0.1), "mao_d": Vector3(0.75, 1.4, 0.2), "pe_e": Vector3(-0.3, 0.5, -0.25), "pe_d": Vector3(0.2, 0.25, 0.3) }],
			[0.36, { "quadril": Vector3(0.05, -0.5, 0), "tronco": Vector3(-0.85, 0.25, 0.1), "cabeca": Vector3(-0.35, 0, 0.1), "mao_d": Vector3(0.35, 0.14, -0.45), "mao_e": Vector3(-0.55, 0.45, -0.35), "pe_e": Vector3(-0.35, 0.12, -0.35), "pe_d": Vector3(0.4, 0.12, 0.35), "dedos_d": -0.5 }],
			[0.75, { "quadril": Vector3(-0.06, -0.08, 0), "tronco": Vector3(-0.25, 0.2, -0.1), "cabeca": Vector3(-0.35, 0, -0.2), "mao_d": Vector3(0.38, 0.75, -0.12), "mao_e": Vector3(-0.36, 0.72, -0.1), "pe_e": Vector3(-0.2, 0.12, -0.12), "pe_d": Vector3(0.24, 0.12, 0.14) }],
			[1.05, { "quadril": Vector3(-0.06, -0.05, 0), "tronco": Vector3(0.08, 0.25, -0.08), "cabeca": Vector3(0.25, -0.15, 0.22), "mao_d": Vector3(0.1, 1.36, -0.24), "mao_e": Vector3(-0.34, 0.78, 0.02), "pe_e": Vector3(-0.2, 0.12, -0.12), "pe_d": Vector3(0.24, 0.12, 0.14), "dedos_d": 1.0 }],
			[1.35, { "quadril": Vector3(0.06, -0.06, 0), "tronco": Vector3(-0.05, -0.2, 0.08), "cabeca": Vector3(-0.05, 0.2, -0.15), "mao_d": Vector3(0.36, 0.76, 0.02), "mao_e": Vector3(-0.35, 0.78, 0.02), "pe_e": Vector3(-0.2, 0.12, -0.12), "pe_d": Vector3(0.24, 0.12, 0.14) }],
		],
		# Boceja com as costas da mao na boca; depois abana a mao: some daqui.
		&"provocacao": [
			[0, { "quadril": Vector3(-0.04, -0.03, 0), "tronco": Vector3(0.25, 0.15, 0.08), "cabeca": Vector3(0.4, 0, 0.15), "mao_d": Vector3(0.06, 1.52, -0.22), "mao_e": Vector3(-0.55, 1.75, 0.1), "dedos_d": 0.5, "dedos_e": -0.3 }],
			[0.34, { "quadril": Vector3(-0.04, -0.05, 0), "tronco": Vector3(0.05, 0.1, 0.05), "cabeca": Vector3(-0.05, -0.1, 0.2), "mao_d": Vector3(0.1, 1.42, -0.3), "mao_e": Vector3(-0.35, 0.85, 0.05), "dedos_d": 0.4 }],
			[0.48, { "quadril": Vector3(0.06, -0.05, 0), "tronco": Vector3(-0.05, -0.35, -0.05), "cabeca": Vector3(0.05, 0.3, -0.15), "mao_d": Vector3(0.35, 1.2, -0.65), "mao_e": Vector3(-0.32, 0.8, 0.08), "punho_d": 1.2, "dedos_d": -0.1 }],
			[0.62, { "quadril": Vector3(0.06, -0.05, 0), "tronco": Vector3(-0.05, -0.2, -0.05), "cabeca": Vector3(0.05, 0.2, -0.15), "mao_d": Vector3(0.62, 1.12, -0.5), "mao_e": Vector3(-0.32, 0.8, 0.08), "punho_d": 0.6, "dedos_d": -0.3 }],
			[0.76, { "quadril": Vector3(0.06, -0.05, 0), "tronco": Vector3(-0.05, -0.35, -0.05), "cabeca": Vector3(0.05, 0.3, -0.15), "mao_d": Vector3(0.35, 1.2, -0.65), "mao_e": Vector3(-0.32, 0.8, 0.08), "punho_d": 1.2, "dedos_d": -0.1 }],
		],
		# Curvada, rindo com as maos nos joelhos, e joga a cabeca para tras.
		&"vitoria": [
			[0, { "quadril": Vector3(0, -0.2, 0.05), "tronco": Vector3(-0.7, 0.05, 0.05), "cabeca": Vector3(-0.1, 0, 0.15), "mao_d": Vector3(0.2, 0.62, -0.25), "mao_e": Vector3(-0.2, 0.62, -0.25), "pe_e": Vector3(-0.24, 0.12, -0.1), "pe_d": Vector3(0.24, 0.12, 0.1), "dedos_d": 0.4, "dedos_e": 0.4 }],
			[0.3, { "quadril": Vector3(0, -0.23, 0.05), "tronco": Vector3(-0.76, -0.05, -0.05), "cabeca": Vector3(0.05, 0, -0.1), "mao_d": Vector3(0.2, 0.6, -0.25), "mao_e": Vector3(-0.2, 0.6, -0.25), "pe_e": Vector3(-0.24, 0.12, -0.1), "pe_d": Vector3(0.24, 0.12, 0.1), "dedos_d": 0.4, "dedos_e": 0.4 }],
			[0.6, { "quadril": Vector3(0, -0.02, -0.05), "tronco": Vector3(0.3, 0.1, 0.1), "cabeca": Vector3(0.45, 0, 0.2), "mao_d": Vector3(0.5, 0.95, -0.1), "mao_e": Vector3(-0.4, 0.8, 0.1), "pe_e": Vector3(-0.24, 0.12, -0.1), "pe_d": Vector3(0.24, 0.12, 0.1), "dedos_d": -0.3 }],
		],
	},
	"motoqueira": {
		# Cai montada, acelera com a frente no alto, larga a moto e estala a corrente no punho.
		&"entrada": [
			[0, PosesMotoqueira.EM_PE_NA_MOTO],
			[0.36, { "quadril": Vector3(0, -0.24, 0.32), "tronco": Vector3(-0.5, 0, 0), "cabeca": Vector3(-0.1, 0, 0), "mao_d": Vector3(0.355, 1.22, -0.34), "mao_e": Vector3(-0.355, 1.22, -0.34), "pe_d": Vector3(0.2, 0.28, -0.24), "pe_e": Vector3(-0.2, 0.28, -0.24), "dedos_d": 1.0, "dedos_e": 1.0 }],
			[0.52, PosesMotoqueira.EM_PE_NA_MOTO],
			[1.0, { "quadril": Vector3(0, -0.22, 0), "tronco": Vector3(-0.25, 0.4, 0), "cabeca": Vector3(0.1, -0.3, 0), "mao_d": Vector3(0.45, 0.85, -0.1), "mao_e": Vector3(-0.55, 1.1, -0.1), "pe_e": Vector3(-0.32, 0.12, -0.25), "pe_d": Vector3(0.32, 0.12, 0.25) }],
			[1.22, { "quadril": Vector3(0.05, -0.05, 0), "tronco": Vector3(0.05, -0.3, 0.05), "cabeca": Vector3(0.12, 0.2, -0.12), "mao_d": Vector3(0.14, 1.32, -0.46), "mao_e": Vector3(-0.1, 1.24, -0.46), "pe_e": Vector3(-0.26, 0.12, -0.14), "pe_d": Vector3(0.28, 0.12, 0.14), "dedos_d": 1.0, "dedos_e": 0.4 }],
		],
		# Torce um guidao que nao existe, duas vezes, e aponta o polegar para fora.
		&"provocacao": [
			[0, { "quadril": Vector3(0, -0.16, 0.04), "tronco": Vector3(-0.1, 0, 0), "cabeca": Vector3(0.1, 0, 0.1), "mao_d": Vector3(0.36, 1.2, -0.5), "mao_e": Vector3(-0.36, 1.2, -0.5), "pe_e": Vector3(-0.3, 0.12, -0.12), "pe_d": Vector3(0.3, 0.12, 0.12), "dedos_d": 1.0, "dedos_e": 1.0 }],
			[0.16, { "quadril": Vector3(0, -0.1, 0.08), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(0.2, 0, -0.1), "mao_d": Vector3(0.36, 1.32, -0.42), "mao_e": Vector3(-0.36, 1.32, -0.42), "pe_e": Vector3(-0.3, 0.12, -0.12), "pe_d": Vector3(0.3, 0.12, 0.12), "dedos_d": 1.0, "dedos_e": 1.0 }],
			[0.3, { "quadril": Vector3(0, -0.16, 0.04), "tronco": Vector3(-0.1, 0, 0), "cabeca": Vector3(0.1, 0, 0.1), "mao_d": Vector3(0.36, 1.2, -0.5), "mao_e": Vector3(-0.36, 1.2, -0.5), "pe_e": Vector3(-0.3, 0.12, -0.12), "pe_d": Vector3(0.3, 0.12, 0.12), "dedos_d": 1.0, "dedos_e": 1.0 }],
			[0.44, { "quadril": Vector3(0, -0.1, 0.08), "tronco": Vector3(0.1, 0, 0), "cabeca": Vector3(0.2, 0, -0.1), "mao_d": Vector3(0.36, 1.32, -0.42), "mao_e": Vector3(-0.36, 1.32, -0.42), "pe_e": Vector3(-0.3, 0.12, -0.12), "pe_d": Vector3(0.3, 0.12, 0.12), "dedos_d": 1.0, "dedos_e": 1.0 }],
			[0.62, { "quadril": Vector3(0.06, -0.04, 0), "tronco": Vector3(0.1, -0.35, 0.05), "cabeca": Vector3(0.1, 0.35, -0.2), "mao_d": Vector3(0.62, 1.5, 0.1), "mao_e": Vector3(-0.32, 0.85, 0.0), "pe_e": Vector3(-0.26, 0.12, -0.14), "pe_d": Vector3(0.28, 0.12, 0.14), "dedos_d": 1.0 }],
		],
		# Sentada na moto, acelera e ergue o punho da corrente.
		&"vitoria": [
			[0, { "quadril": Vector3(0, -0.155, 0.3), "tronco": Vector3(0.05, 0.1, 0.05), "cabeca": Vector3(0.15, 0, 0.1), "mao_d": Vector3(0.42, 2.02, 0.15), "mao_e": Vector3(-0.355, 1.22, -0.34), "pe_d": Vector3(0.2, 0.28, -0.24), "pe_e": Vector3(-0.42, 0.13, -0.05), "dedos_d": 1.0, "dedos_e": 1.0 }],
			[0.6, { "quadril": Vector3(0, -0.155, 0.3), "tronco": Vector3(-0.08, 0.2, -0.03), "cabeca": Vector3(0.05, 0, -0.1), "mao_d": Vector3(0.52, 1.8, 0.1), "mao_e": Vector3(-0.355, 1.22, -0.34), "pe_d": Vector3(0.2, 0.28, -0.24), "pe_e": Vector3(-0.42, 0.13, -0.05), "dedos_d": 1.0, "dedos_e": 1.0 }],
		],
	},
	"vocalista": {
		# Cai de joelho com o ferro fincado, levanta devagar e solta a voz.
		&"entrada": [
			[0, { "tronco": Vector3(-0.2, 0, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_d": Vector3(0.7, 1.7, 0.1), "mao_e": Vector3(-0.42, 1.45, -0.42), "pe_e": Vector3(-0.2, 0.4, -0.1), "pe_d": Vector3(0.2, 0.25, 0.2), "dedos_e": 1.0 }],
			[0.36, { "quadril": Vector3(0, -0.52, 0.05), "tronco": Vector3(-0.75, 0, 0), "cabeca": Vector3(-0.45, 0, 0), "mao_d": Vector3(0.45, 0.14, -0.4), "mao_e": Vector3(-0.42, 1.05, -0.42), "pe_e": Vector3(-0.35, 0.12, -0.35), "pe_d": Vector3(0.36, 0.12, 0.42), "dedos_e": 1.0 }],
			[0.8, { "quadril": Vector3(0, -0.04, 0.04), "tronco": Vector3(-0.05, 0.1, 0), "cabeca": Vector3(-0.3, 0, 0), "mao_d": Vector3(0.42, 0.85, 0.0), "mao_e": Vector3(-0.42, 1.25, -0.42), "pe_e": Vector3(-0.24, 0.12, -0.14), "pe_d": Vector3(0.26, 0.12, 0.14), "dedos_e": 1.0 }],
			[1.05, { "quadril": Vector3(0, -0.1, 0.06), "tronco": Vector3(0.35, 0.05, 0), "cabeca": Vector3(0.45, 0, 0), "mao_d": Vector3(0.85, 1.35, 0.0), "mao_e": Vector3(-0.42, 1.25, -0.42), "pe_e": Vector3(-0.3, 0.12, -0.2), "pe_d": Vector3(0.32, 0.12, 0.2), "dedos_e": 1.0, "dedos_d": -0.5 }],
		],
		# Mao em concha na orelha, e chama com os dedos: nao ouviu nada.
		&"provocacao": [
			[0, { "quadril": Vector3(0.05, -0.05, 0), "tronco": Vector3(-0.15, -0.35, 0.1), "cabeca": Vector3(0.05, 0.5, 0.15), "mao_d": Vector3(0.24, 1.66, -0.1), "mao_e": Vector3(-0.4, 0.95, -0.15), "pe_e": Vector3(-0.24, 0.12, -0.12), "pe_d": Vector3(0.26, 0.12, 0.12), "dedos_d": 0.35 }],
			[0.42, { "quadril": Vector3(0, -0.02, 0.03), "tronco": Vector3(0.15, 0.2, 0), "cabeca": Vector3(0.1, -0.2, 0), "mao_d": Vector3(0.35, 1.3, -0.7), "mao_e": Vector3(-0.35, 1.3, -0.7), "pe_e": Vector3(-0.26, 0.12, -0.12), "pe_d": Vector3(0.28, 0.12, 0.12), "punho_d": -1.0, "punho_e": -1.0, "dedos_d": -0.3, "dedos_e": -0.3 }],
			[0.62, { "quadril": Vector3(0, -0.04, 0.03), "tronco": Vector3(0.2, 0.2, 0), "cabeca": Vector3(0.15, -0.2, 0), "mao_d": Vector3(0.42, 1.62, -0.4), "mao_e": Vector3(-0.42, 1.62, -0.4), "pe_e": Vector3(-0.26, 0.12, -0.12), "pe_d": Vector3(0.28, 0.12, 0.12), "punho_d": -1.0, "punho_e": -1.0, "dedos_d": 0.8, "dedos_e": 0.8 }],
		],
		# Uma mao no ferro, a outra no alto, batendo cabeca devagar.
		&"vitoria": [
			[0, { "quadril": Vector3(0, -0.02, 0.04), "tronco": Vector3(0.25, 0.1, 0), "cabeca": Vector3(0.45, 0, 0), "mao_d": Vector3(0.5, 2.1, -0.05), "mao_e": Vector3(-0.42, 1.25, -0.42), "pe_e": Vector3(-0.28, 0.12, -0.14), "pe_d": Vector3(0.3, 0.12, 0.14), "dedos_e": 1.0, "dedos_d": 0.4 }],
			[0.6, { "quadril": Vector3(0, -0.14, 0.04), "tronco": Vector3(-0.35, 0.1, 0), "cabeca": Vector3(-0.4, 0, 0), "mao_d": Vector3(0.45, 1.95, -0.3), "mao_e": Vector3(-0.42, 1.2, -0.42), "pe_e": Vector3(-0.28, 0.12, -0.14), "pe_d": Vector3(0.3, 0.12, 0.14), "dedos_e": 1.0, "dedos_d": 0.4 }],
		],
	},
	# A mesma mulher, mas quem esta de pe e a fera.
	"maldita_fera": {
		# So para constar: ela sempre chega como gente.
		&"entrada": [
			[0, { "quadril": Vector3(0, -0.3, 0), "tronco": Vector3(-0.8, 0, 0), "cabeca": Vector3(0.6, 0, 0), "mao_d": Vector3(0.45, 0.35, -0.45), "mao_e": Vector3(-0.45, 0.35, -0.45), "boca": 0.3 }],
		],
		# Bate as garras no chao e ruge de lado.
		&"provocacao": [
			[0, { "quadril": Vector3(0, -0.4, 0), "tronco": Vector3(-0.9, 0.3, 0), "cabeca": Vector3(0.75, -0.3, 0.2), "mao_d": Vector3(0.4, 0.18, -0.6), "mao_e": Vector3(-0.6, 0.6, -0.3), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 0.3 }],
			[0.22, { "quadril": Vector3(0, -0.4, 0), "tronco": Vector3(-0.9, -0.3, 0), "cabeca": Vector3(0.75, 0.3, -0.2), "mao_d": Vector3(0.6, 0.6, -0.3), "mao_e": Vector3(-0.4, 0.18, -0.6), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 0.4 }],
			[0.44, { "quadril": Vector3(0, -0.18, 0), "tronco": Vector3(-0.35, 0, 0.1), "cabeca": Vector3(0.7, 0.2, 0.35), "mao_d": Vector3(0.8, 0.85, -0.15), "mao_e": Vector3(-0.8, 0.85, -0.15), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 1.0 }],
		],
		# Ruge para cima, de bracos abertos.
		&"vitoria": [
			[0, { "quadril": Vector3(0, -0.36, 0), "tronco": Vector3(-0.85, 0, 0), "cabeca": Vector3(0.3, 0, 0), "mao_d": Vector3(0.6, 0.6, -0.3), "mao_e": Vector3(-0.6, 0.6, -0.3), "pe_e": Vector3(-0.36, 0.12, -0.2), "pe_d": Vector3(0.36, 0.12, 0.2), "dedos_d": 0.7, "dedos_e": 0.7, "boca": 0.2 }],
			[0.4, { "quadril": Vector3(0, -0.05, 0), "tronco": Vector3(0.45, 0, 0), "cabeca": Vector3(0.85, 0, 0), "mao_d": Vector3(0.95, 1.1, 0.1), "mao_e": Vector3(-0.95, 1.1, 0.1), "pe_e": Vector3(-0.38, 0.12, -0.2), "pe_d": Vector3(0.38, 0.12, 0.2), "dedos_d": -0.5, "dedos_e": -0.5, "boca": 1.0 }],
		],
	},
}


static func pose(kit: String, cena: StringName, t: float) -> Dictionary:
	var quadros: Array = TABELA.get(kit, TABELA["elementos"])[cena]
	if cena == VITORIA:
		t = fmod(maxf(t, 0.0), VOLTA)
	var agora: Dictionary = quadros[0][1]
	for q: Array in quadros:
		if t >= q[0]:
			agora = q[1]
	var p := Poses.completa(agora)
	if kit == "tinta" and cena == ENTRADA:
		# Mortal ao pular para fora da tinta.
		p.corpo = Vector3(-TAU * clampf((t - EMERGE) / SALTO, 0.0, 1.0), 0, 0)
	return p


## Altura do corpo acima do chao.
static func altura(kit: String, cena: StringName, t: float) -> float:
	if cena != ENTRADA:
		return 0.0
	if kit == "tinta":
		var k := clampf((t - EMERGE) / SALTO, 0.0, 1.0)
		return 4.0 * 0.95 * k * (1.0 - k)
	return ALTO * maxf(0.0, 1.0 - t / QUEDA)


static func aparece(kit: String, cena: StringName, t: float) -> bool:
	return cena != ENTRADA or (t >= EMERGE if kit == "tinta" else t >= 0.0)


## Arma que ele segura na cena, ou vazio.
static func arma(kit: String, cena: StringName) -> String:
	if cena not in [ENTRADA, VITORIA]:
		return ""
	return { "arsenal": "marreta", "invocadora": "lanca" }.get(kit, "")


## Quem tem espada a guarda enquanto provoca e comemora, e entra com a mao no punho.
static func na_bainha(cena: StringName, t: float) -> bool:
	return cena in [PROVOCACAO, VITORIA] or (cena == ENTRADA and t < 1.05)
