class_name SomLuta
extends Node
## Sons e tremor de camera a partir dos eventos.

const VOZES := 24
const NOMES := ["impacto_leve", "impacto_pesado", "defesa", "defesa_perfeita", "muro", "dash", "pulo", "vento", "gongo",
		"fogo", "agua", "terra", "especial", "negado",
		"spray", "estouro", "mergulho", "tiro", "jato", "engate", "tirinho", "carregou", "corrente",
		"carta", "sombra", "corte", "rola", "parou", "azar", "pressa", "cura", "buraco", "roubo", "queda",
		"lanca", "sino", "lobo", "urso", "mordida", "patada", "assobio", "fera",
		"grave", "scratch", "caixa", "batida", "mudo", "drop",
		"saque", "aparo", "meialua", "milcortes", "bainha",
		"agarra", "couro", "corrida", "pisao", "cravada", "plateia", "sineta",
		"neon", "fita", "bipes", "pino", "volta", "zunido", "interfone", "buzina",
		"seringa", "vidro", "gas", "batimento", "ferveu", "valvula", "peteleco",
		"porta", "lataria", "ima", "chapas", "chapa", "prensa", "guincho",
		"berimbau", "palmas", "atabaque", "varre", "perna", "quebrou",
		"parry_abre", "parry_erra", "ritmo",
		"apostador_eco", "apostador_punho", "apostador_garra", "apostador_braco", "apostador_gancho", "apostador_baralho", "apostador_mergulho",
		"arsenal_coronha", "arsenal_giro", "arsenal_queima_roupa", "arsenal_racha", "arsenal_chave", "arsenal_pistolas", "arsenal_coice",
		"ronin_luz", "ronin_relampago", "ronin_estocada", "ronin_silencio", "ronin_lua", "ronin_cruz", "ronin_ponta",
		"campea_cotovelo", "campea_tapao", "campea_cabeca", "campea_ombro", "campea_alto", "campea_tapas", "campea_voador",
		"sucateiro_fechado", "sucateiro_cabecada", "sucateiro_sucata", "sucateiro_motor", "sucateiro_guindaste", "sucateiro_calota", "sucateiro_queda",
		"elementos_fogo", "elementos_agua", "elementos_pedra", "elementos_punho", "elementos_coluna", "elementos_vento", "elementos_cometa",
		"tinta_tapas", "tinta_mao", "tinta_pincel", "tinta_carimbo", "tinta_jato", "tinta_cores", "tinta_gota",
		"invocadora_lanca", "invocadora_mordida", "invocadora_patada", "invocadora_patas", "invocadora_chifres", "invocadora_garras", "invocadora_perna",
		"dj_tapas", "dj_disco", "dj_grave", "dj_caixa", "dj_volume", "dj_notas", "dj_voador",
		"entregadora_rodas", "entregadora_piao", "entregadora_mochila", "entregadora_atropelo", "entregadora_rampa", "entregadora_pedalada", "entregadora_patins",
		"medica_bisturi", "medica_injecao", "medica_gas", "medica_choque", "medica_seringa", "medica_tres", "medica_agulha",
		"capoeirista_giros", "capoeirista_volta", "capoeirista_pes", "capoeirista_mortal", "capoeirista_bananeira", "capoeirista_parafuso", "capoeirista_calcanhar",
		"rasgo", "coice", "surto", "voltar", "bote", "uivo", "boca_abre", "boca_fecha",
		"maldita_unhadas", "maldita_chicotada", "maldita_casaco", "maldita_cabecada", "maldita_bota", "maldita_arranhao", "maldita_salto",
		"maldita_fera_despedaca", "maldita_fera_mandibula", "maldita_fera_garras", "maldita_fera_esmaga", "maldita_fera_chifrada", "maldita_fera_rasante", "maldita_fera_queda",
		"arrancada", "cavalo_de_pau", "laco_gira", "laco", "empinada", "roda_cai", "roda_segura", "globo_cai", "globo_roda",
		"motoqueira_roda", "motoqueira_pneu", "motoqueira_guidao", "motoqueira_correntada", "motoqueira_escapamento", "motoqueira_helice", "motoqueira_do_ceu",
		"gutural", "pedestal", "pedestal_finca", "pedestal_volta", "pedestal_mao", "sangria", "muro_abre", "muro_corre", "muro_bate", "microfonia",
		"vocalista_bate_cabeca", "vocalista_refrao", "vocalista_cabo", "vocalista_breakdown", "vocalista_gancho", "vocalista_cabo_solto", "vocalista_palco"]
## Quantas gravacoes cada som repetido tem; o resto tem uma.
const VERSOES := { "impacto_leve": 4, "impacto_pesado": 3, "vento": 3, "defesa": 3, "spray": 3, "tirinho": 3, "dash": 2, "pulo": 2, "carta": 3 }
## Som de cada poder ao sair, ou ao nascer na arena.
const DO_PODER := { &"fogo": "fogo", &"agua": "agua", &"mergulho": "mergulho", &"marreta": "jato", &"torreta": "engate", &"lobo": "sino", &"urso": "sino", &"scratch": "scratch", &"investida": "corrida", &"rastro": "neon", &"encomenda": "vento", &"seringa": "seringa", &"frasco": "vento", &"porta": "porta", &"ima": "ima",
		&"rasteira": "varre", &"au": "perna", &"au_chute": "perna", &"meia_lua": "perna",
		&"coice": "coice", &"uivo": "uivo",
		&"arrancada": "arrancada", &"cavalo_de_pau": "cavalo_de_pau", &"laco": "laco_gira", &"empinada": "empinada",
		&"gutural": "gutural", &"pedestal": "pedestal", &"sangria": "sangria" }
const AO_NASCER := { &"terra_subiu": "terra", &"rajada": "spray", &"escopeta": "tiro", &"tiro_torreta": "tirinho", &"borbulha": "mergulho", &"cartas": "carta", &"corte": "corte",
		&"dado": "rola", &"buraco_negro": "buraco",
		&"lanca_osso": "lanca", &"lobo": "lobo", &"urso": "urso", &"mordida_lobo": "mordida", &"patada_urso": "patada", &"fera_unica": "fera",
		&"grave": "grave", &"batida_caixa": "batida", &"caixa_som": "caixa", &"drop": "drop",
		&"saque": "saque", &"contra_corte": "aparo", &"crescente": "meialua", &"mil_cortes": "milcortes",
		&"pisao": "dash",
		&"grudou": "fita", &"caiu": "bipes", &"atalho": "pino", &"retorno": "volta", &"expressa": "zunido",
		&"fumaca": "vidro", &"injetou": "batimento", &"gas": "gas", &"estourou": "ferveu",
		&"porta": "lataria", &"sucata_volta": "lataria", &"chapas": "chapas",
		&"roda": "berimbau", &"quebrou": "quebrou",
		&"rasgo": "rasgo", &"virou_fera": "surto", &"voltou_a_si": "voltar", &"bote": "bote", &"fome": "boca_abre", &"rosnou": "mordida",
		&"laco": "laco", &"roda_segurou": "roda_segura", &"globo_fechou": "globo_cai",
		&"pedestal_fincou": "pedestal_finca", &"volta_pedestal": "pedestal_volta", &"pedestal_na_mao": "pedestal_mao", &"muro_corre": "muro_corre", &"muro_bateu": "muro_bate" }
## Som extra quando o poder toca alguem.
const NO_CONTATO := { &"cartas": "sombra", &"corte": "sombra", &"leque_dado": "sombra", &"buraco_negro": "sombra", &"arremesso": "plateia" }
## O que se ouve quando o numero age. O 6 tem o som do buraco nascendo, e o 5 o da explosao.
const DO_NUMERO := { 1: "azar", 2: "pressa", 3: "cura", 4: "carta" }

var _sons := {}
var _ultima := {}
var _vozes: Array[AudioStreamPlayer] = []
var _vez := 0
## Quadro em que cada som saiu: varios iguais juntos, como seis dados caindo, valem por um.
var _quadro := {}


func _ready() -> void:
	for nome: String in NOMES:
		var todas: Array[AudioStreamWAV] = []
		for i: int in VERSOES.get(nome, 1):
			todas.append(load("res://arte/sons/%s%s.wav" % [nome, "_%d" % (i + 1) if i else ""]))
		_sons[nome] = todas
	for i in VOZES:
		var v := AudioStreamPlayer.new()
		add_child(v)
		_vozes.append(v)


func reagir(e: Evento, camera: CameraLuta) -> void:
	match e.tipo:
		Evento.Tipo.ACERTO:
			var forte := e.forca >= 50.0
			_tocar("impacto_pesado" if forte else "impacto_leve", 0.0 if forte else -4.0)
			camera.tremer(clampf(0.25 + e.forca / 160.0, 0.0, 0.95))
			if NO_CONTATO.has(e.nome):
				_tocar(NO_CONTATO[e.nome], -5.0)
		Evento.Tipo.DEFENDIDO:
			# Habilidade passa pela defesa: o baque junto avisa que doeu.
			_tocar("defesa", -2.0 if e.forca > 0.0 else -5.0)
			if e.forca > 0.0:
				_tocar("impacto_leve", -7.0)
			camera.tremer(0.35 if e.forca > 0.0 else 0.2)
		Evento.Tipo.PARRY_ABRIU:
			_tocar("parry_abre", -4.0)
		Evento.Tipo.PARRY_ERROU:
			_tocar("parry_erra", -5.0)
		Evento.Tipo.DEFESA_PERFEITA:
			_tocar("defesa_perfeita", 2.0)
			_tocar("impacto_pesado", -5.0)
			camera.tremer(0.75)
		Evento.Tipo.BATEU_NO_MURO:
			_tocar("muro", 1.0)
			camera.tremer(1.0)
		Evento.Tipo.DASH:
			_tocar("dash", -6.0)
		Evento.Tipo.CORRENTE:
			_tocar("corrente", -3.0)
		Evento.Tipo.PULO:
			_tocar("pulo", -10.0)
		Evento.Tipo.GOLPE_INICIOU:
			# Golpe de combo tem som proprio, que ja traz o aviso e a pancada.
			if _sons.has(String(e.nome)):
				_tocar(String(e.nome), -2.0)
			else:
				_tocar("vento", -9.0)
		Evento.Tipo.RITMO_ABRIU:
			if e.quem == 0:
				_tocar("ritmo", -8.0)
		Evento.Tipo.PODER_SAIU:
			if DO_PODER.has(e.nome):
				_tocar(DO_PODER[e.nome], -3.0)
		Evento.Tipo.EFEITO_NASCEU:
			if AO_NASCER.has(e.nome):
				_tocar(AO_NASCER[e.nome], -10.0 if e.nome in [&"tiro_torreta", &"rajada"] else (-6.0 if e.nome == &"cartas" else 0.0))
			if e.nome == &"grudou":
				_tocar("bipes", -4.0)
			elif e.nome == &"fumaca":
				_tocar("gas", -9.0)
			elif e.nome == &"ginga":
				_tocar("atabaque", -14.0 + 2.0 * e.forca)
			elif e.nome == &"quebrou":
				camera.tremer(0.6)
			elif e.nome == &"globo_fechou":
				_tocar("globo_roda", -2.0)
				camera.tremer(1.0)
			if e.nome == &"muro_bateu":
				_tocar("plateia", -5.0)
				camera.tremer(1.0)
			elif e.nome == &"muro_corre":
				camera.tremer(0.5)
			if e.nome in [&"terra_subiu", &"escopeta", &"grave", &"estourou", &"uivo"]:
				camera.tremer(0.5)
			elif e.nome in [&"drop", &"virou_fera"]:
				camera.tremer(0.9)
		Evento.Tipo.EFEITO_ACABOU:
			if e.nome in [&"lata", &"torreta", &"explosao_sombra", &"caixa_som", &"encomenda"] or (e.nome == &"explosao_tinta" and randf() < 0.3):
				_tocar("estouro", 0.0)
				camera.tremer(0.6)
			elif e.nome in [&"pisao", &"cravada", &"prensa"]:
				_tocar(e.nome, 0.0)
				camera.tremer(0.7 if e.nome == &"pisao" else 1.0)
			elif e.nome == &"fome":
				_tocar("boca_fecha", 0.0)
				camera.tremer(1.0)
			elif e.nome == &"sangria":
				camera.tremer(0.6)
			elif e.nome == &"empinada":
				_tocar("roda_cai", 0.0)
				camera.tremer(0.8)
			elif e.nome == &"roda":
				_tocar("atabaque", 0.0)
				_tocar("perna", -2.0)
				camera.tremer(0.35)
		Evento.Tipo.CUROU:
			_tocar("cura", -13.0 if e.nome == &"fumaca" else -4.0)
		Evento.Tipo.AGARROU:
			_tocar("agarra", 0.0)
			camera.tremer(0.35)
		Evento.Tipo.AGUENTOU:
			_tocar("chapa" if e.nome == &"chapa" else "couro", 0.0)
		Evento.Tipo.DADO_PAROU:
			_tocar("parou", -4.0)
		Evento.Tipo.DADO_RESOLVEU:
			if DO_NUMERO.has(int(e.forca)):
				_tocar(DO_NUMERO[int(e.forca)], -2.0)
		Evento.Tipo.TROCA_QUENTE:
			_tocar("engate", 2.0)
		Evento.Tipo.PROVOCOU:
			_tocar("carregou", -3.0)
		Evento.Tipo.PROVOCACAO_FALHOU:
			_tocar("negado", -6.0)
		Evento.Tipo.PODER_NEGADO:
			if e.quem == 0:
				_tocar("negado", -8.0)
		Evento.Tipo.ESPECIAL_SAIU:
			_tocar({ &"roubo": "roubo", &"drop": "mudo", &"mil_cortes": "bainha", &"cravada": "sineta", &"expressa": "interfone", &"overdose": "valvula", &"prensa": "guincho", &"roda": "palmas", &"globo": "arrancada", &"muro": "muro_abre" }.get(e.nome, "especial"), 1.0)
			if e.nome == &"fera_unica":
				_tocar("assobio", 0.0)
			elif e.nome == &"cravada":
				_tocar("plateia", 1.0)
		Evento.Tipo.CAIU:
			_tocar("queda", 0.0)
		Evento.Tipo.ROUND_COMECOU, Evento.Tipo.ROUND_ACABOU:
			_tocar("gongo", -2.0)


func versoes(nome: String) -> Array[AudioStreamWAV]:
	return _sons[nome]


## Uma das versoes, nunca a mesma da ultima vez.
func sortear(nome: String) -> AudioStreamWAV:
	var todas := versoes(nome)
	if todas.size() > 1:
		_ultima[nome] = (_ultima.get(nome, 0) + randi_range(1, todas.size() - 1)) % todas.size()
	return todas[_ultima.get(nome, 0)]


func _tocar(nome: String, volume: float) -> void:
	if _quadro.get(nome, -1) == Engine.get_process_frames():
		return
	_quadro[nome] = Engine.get_process_frames()
	var v := _vozes[_vez]
	_vez = (_vez + 1) % VOZES
	v.stream = sortear(nome)
	v.volume_db = volume
	v.pitch_scale = randf_range(0.96, 1.05)
	v.play()


## Barulho da entrada de cada um, no instante em que ele chega.
func entrar(boneco: LutadorVisao) -> void:
	if boneco.kit == "tinta":
		if boneco.passou(Cenas.ENTRADA, Cenas.EMERGE):
			_tocar("mergulho", 2.0)
	elif boneco.kit == "apostador":
		if boneco.passou(Cenas.ENTRADA, 0.0):
			_tocar("corrente", 1.0)
		elif boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("sombra", 1.0)
			_tocar("impacto_pesado", -4.0)
		elif boneco.passou(Cenas.ENTRADA, 1.35):
			_tocar("parou", -2.0)
	elif boneco.kit == "invocadora":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("patada", 1.0)
			_tocar("sino", -1.0)
	elif boneco.kit == "dj":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("grave", 2.0)
		elif boneco.passou(Cenas.ENTRADA, 0.85):
			_tocar("scratch", -2.0)
	elif boneco.kit == "ronin":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("terra", -6.0)
		elif boneco.passou(Cenas.ENTRADA, 1.05):
			_tocar("saque", -2.0)
	elif boneco.kit == "campea":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("pisao", 0.0)
		elif boneco.passou(Cenas.ENTRADA, 0.8):
			_tocar("sineta", -2.0)
		elif boneco.passou(Cenas.ENTRADA, 1.15):
			_tocar("plateia", 0.0)
	elif boneco.kit == "entregadora":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("neon", 0.0)
			_tocar("impacto_leve", -4.0)
		elif boneco.passou(Cenas.ENTRADA, 0.85):
			_tocar("buzina", -3.0)
	elif boneco.kit == "medica":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("gas", -3.0)
			_tocar("impacto_leve", -6.0)
		elif boneco.passou(Cenas.ENTRADA, 1.15):
			_tocar("peteleco", 0.0)
	elif boneco.kit == "sucateiro":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("pisao", -2.0)
			_tocar("lataria", 0.0)
		elif boneco.passou(Cenas.ENTRADA, 1.1):
			_tocar("ima", -2.0)
	elif boneco.kit == "capoeirista":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("varre", 0.0)
			_tocar("impacto_leve", -4.0)
		elif boneco.passou(Cenas.ENTRADA, 0.95):
			_tocar("berimbau", 1.0)
	elif boneco.kit == "maldita":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("terra", -4.0)
			_tocar("impacto_pesado", -3.0)
		elif boneco.passou(Cenas.ENTRADA, 1.05):
			_tocar("corrente", -5.0)
	elif boneco.kit == "motoqueira":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("roda_cai", 0.0)
			_tocar("empinada", -3.0)
		elif boneco.passou(Cenas.ENTRADA, 1.22):
			_tocar("laco", -5.0)
	elif boneco.kit == "vocalista":
		if boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
			_tocar("pedestal_finca", 1.0)
			_tocar("impacto_pesado", -5.0)
		elif boneco.passou(Cenas.ENTRADA, Cenas.GRITA - 0.3):
			_tocar("microfonia", -1.0)
	elif boneco.passou(Cenas.ENTRADA, Cenas.QUEDA):
		_tocar("terra", 1.0)
		_tocar("fogo" if boneco.kit == "elementos" else "impacto_pesado", 0.0)
