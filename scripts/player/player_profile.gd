class_name PlayerProfile
extends RefCounted
## Perfil do jogador escolhido na criacao de personagem (2026-12-21): nome,
## nome da fazenda, pronome e aparencia (PlayerLook). Fica num ConfigFile
## (user://profile.cfg): o proximo Novo Jogo abre a criacao ja' preenchida e o
## futuro save do jogo le' o mesmo arquivo.
##
## As falas do jogo passam por fmt(): {nome} e {fazenda} viram os nomes, e
## {ele|ela|elu} escolhe a forma do pronome (0 ele, 1 ela, 2 elu/neutro).

const DEFAULT_PATH := "user://profile.cfg"
const SECTION := "perfil"
const NAME_MAX := 16
const DEFAULT_NAME := "Ari"
const DEFAULT_FARM := "Recanto Verde"
const PRONOUN_HE := 0
const PRONOUN_SHE := 1
const PRONOUN_NEUTRAL := 2
const PRONOUN_NAMES: Array[String] = ["Ele", "Ela", "Elu"]
## Letras com acento viram a letra simples (o texto do jogo nao usa acentos).
const ACCENTS := {"a": "aáàâãä", "e": "eéèêë", "i": "iíìîï", "o": "oóòôõö", "u": "uúùûü", "c": "cç", "n": "nñ",
	"A": "AÁÀÂÃÄ", "E": "EÉÈÊË", "I": "IÍÌÎÏ", "O": "OÓÒÔÕÖ", "U": "UÚÙÛÜ", "C": "CÇ", "N": "NÑ"}

static var player_name: String = DEFAULT_NAME
static var farm_name: String = DEFAULT_FARM
static var pronoun: int = PRONOUN_HE
static var look: PlayerLook = PlayerLook.new()
## Ligado pela criacao de personagem: a cena do jogo toca a abertura uma vez.
static var intro_pending: bool = false

static var _choice_regex: RegEx


## Volta ao perfil padrao (sem tocar no arquivo).
static func reset() -> void:
	player_name = DEFAULT_NAME
	farm_name = DEFAULT_FARM
	pronoun = PRONOUN_HE
	look = PlayerLook.new()
	intro_pending = false


## Limpa um nome digitado: mantem letras (com acento), numeros, espaco, ' e -;
## tira simbolos e espacos repetidos e corta em NAME_MAX letras. Vazio continua vazio (a tela de criacao bloqueia).
static func clean_name(text: String) -> String:
	var out := ""
	for ch in text:
		var plain := ch
		for base: String in ACCENTS:
			if (ACCENTS[base] as String).contains(ch):
				plain = base
				break
		var code := plain.unicode_at(0)
		var ok := (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or (code >= 48 and code <= 57) \
				or plain == " " or plain == "'" or plain == "-"
		if ok and not (plain == " " and (out.is_empty() or out.ends_with(" "))):
			out += ch
	return out.strip_edges().left(NAME_MAX)


## Troca os marcadores de uma fala (ver o comentario da classe).
static func fmt(text: String) -> String:
	if _choice_regex == null:
		_choice_regex = RegEx.create_from_string("\\{([^{}|]*)\\|([^{}|]*)\\|([^{}|]*)\\}")
	var out := text
	for m: RegExMatch in _choice_regex.search_all(text):
		out = out.replace(m.get_string(), m.get_string(clampi(pronoun, 0, 2) + 1))
	return out.replace("{nome}", player_name).replace("{fazenda}", farm_name)


static func fmt_lines(lines: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for line in lines:
		out.append(fmt(line))
	return out


static func save_to(path: String = DEFAULT_PATH) -> Error:
	var config := ConfigFile.new()
	config.set_value(SECTION, "nome", player_name)
	config.set_value(SECTION, "fazenda", farm_name)
	config.set_value(SECTION, "pronome", pronoun)
	config.set_value(SECTION, "aparencia", look.to_dict())
	return config.save(path)


## Le' o perfil; sem arquivo (ou com erro) fica o padrao e devolve false.
static func load_from(path: String = DEFAULT_PATH) -> bool:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return false
	player_name = clean_name(str(config.get_value(SECTION, "nome", DEFAULT_NAME)))
	if player_name.is_empty():
		player_name = DEFAULT_NAME
	farm_name = clean_name(str(config.get_value(SECTION, "fazenda", DEFAULT_FARM)))
	if farm_name.is_empty():
		farm_name = DEFAULT_FARM
	pronoun = clampi(int(config.get_value(SECTION, "pronome", PRONOUN_HE)), 0, 2)
	look = PlayerLook.new()
	var data: Variant = config.get_value(SECTION, "aparencia", {})
	if data is Dictionary:
		look.from_dict(data)
	return true


## Perfil para o jogo salvo (o mesmo conteudo de profile.cfg).
static func to_save() -> Dictionary:
	return {"nome": player_name, "fazenda": farm_name, "pronome": pronoun, "aparencia": look.to_dict()}


static func load_save(data: Dictionary) -> void:
	player_name = clean_name(str(data.get("nome", DEFAULT_NAME)))
	if player_name.is_empty():
		player_name = DEFAULT_NAME
	farm_name = clean_name(str(data.get("fazenda", DEFAULT_FARM)))
	if farm_name.is_empty():
		farm_name = DEFAULT_FARM
	pronoun = clampi(int(data.get("pronome", PRONOUN_HE)), 0, 2)
	look = PlayerLook.new()
	var appearance: Variant = data.get("aparencia", {})
	if appearance is Dictionary:
		look.from_dict(appearance)
	intro_pending = false
