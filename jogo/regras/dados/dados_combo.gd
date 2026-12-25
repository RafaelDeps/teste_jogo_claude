class_name DadosCombo
extends Resource
## Um comando da lista de um lutador e o golpe proprio que ele solta. Escrita em contracts/commands.md da 011.

enum Papel { NENHUM, SOBE, DESCE }

const NO_AR := "ar: "
const PAUSA := "..."
const TOQUES := { "L": Comando.Acao.LEVE, "P": Comando.Acao.PESADO }
const LETRAS_DO_TITULO := 18
const MINIMO := 2
const MAXIMO := 6

@export var titulo := ""
@export var comando := ""
@export var golpe: DadosAssinatura
@export var papel := Papel.NENHUM


static func no_ar(texto: String) -> bool:
	return texto.begins_with(NO_AR)


## Um par por toque: a acao e se ha pausa antes dela. Vazio se estiver mal escrito.
static func ler(texto: String) -> Array:
	var toques := []
	var pausa := false
	for parte in texto.trim_prefix(NO_AR).split(" "):
		if parte == PAUSA and not pausa and not toques.is_empty():
			pausa = true
		elif TOQUES.has(parte):
			toques.append([TOQUES[parte], pausa])
			pausa = false
		else:
			return []
	return toques if not pausa and toques.size() >= MINIMO and toques.size() <= MAXIMO else []


func toques() -> Array:
	return ler(comando)


func validar() -> PackedStringArray:
	var p := PackedStringArray()
	if titulo.is_empty() or titulo.length() > LETRAS_DO_TITULO:
		p.append("titulo do combo vazio ou comprido: %s" % titulo)
	if toques().is_empty():
		p.append("comando mal escrito: %s" % comando)
	if golpe == null:
		p.append("combo sem golpe: %s" % comando)
	else:
		p.append_array(golpe.validar())
	if (papel == Papel.SOBE and no_ar(comando)) or (papel == Papel.DESCE and not no_ar(comando)):
		p.append("papel no lugar errado: %s" % comando)
	return p
