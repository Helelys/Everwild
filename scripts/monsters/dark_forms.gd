class_name DarkForms
extends RefCounted
## Versoes Dark dos Lumons (2026-12-27): o Lumon de sempre com o elemento dele
## mais Dark, que so' aparece a' noite na area onde o original vive.
##
## Cada versao e' uma especie propria (id "<original>_dark"), montada aqui a
## partir do .tres do original: mesmos atributos, outro nome, outra descricao,
## segundo elemento e arte em art/<id>_dark/. Assim rubi, equipe, jogo salvo,
## Lumonario e batalha funcionam sem nenhum caso especial.
## Adicionar uma: entrada em FORMS + art_src/lumons/<id>_dark.mjs + um lugar na
## tabela da noite da area (RegionCatalog) ou na caverna (CaveConfig).

const SUFFIX := "_dark"
## original -> {text: descricao, moves: {nivel: golpe}}. `moves` troca, na lista
## do original, o golpe daquele nivel por um Dark.
const FORMS := {
	&"ravok": {"text": "Quando a lua some, o bambu dele brilha roxo. Continua guloso, mas agora rosna para quem chega perto.",
		"moves": {4: &"shadow_bite", 16: &"dark_howl", 35: &"crescent_cut"}},
	&"elarion": {"text": "As pétalas só abrem no escuro. O perfume é doce e dá sono em quem respira fundo.",
		"moves": {4: &"shadow_orb", 16: &"dark_howl", 45: &"void_burst"}},
	&"tidepuff": {"text": "Engoliu a água mais funda e nunca mais clareou. Infla sem fazer barulho nenhum.",
		"moves": {4: &"shadow_bite", 16: &"dark_howl", 45: &"eclipse_fury"}},
	&"marinix": {"text": "Sobe à tona nas noites sem estrela. Os pescadores apagam a lanterna quando a veem.",
		"moves": {4: &"shadow_orb", 16: &"dark_howl", 45: &"void_burst"}},
	&"rokthar": {"text": "Rocha queimada por dentro, coberta de um musgo que arde em roxo. De dia ninguém o acha.",
		"moves": {4: &"shadow_bite", 16: &"dark_howl", 45: &"eclipse_fury"}},
	&"veydrak": {"text": "Os cristais beberam a noite da caverna. A foice corta até a luz do lampião.",
		"moves": {4: &"dark_claw", 16: &"dark_veil", 45: &"eclipse_fury"}},
	&"caldrak": {"text": "A lava dele esfriou e virou outra coisa: um fogo da meia-noite que não esquenta, só consome.",
		"moves": {4: &"shadow_bite", 9: &"dark_howl", 45: &"eclipse_fury"}},
	&"zarveth": {"text": "A juba acende violeta quando o sol se põe. O rastro continua queimando até amanhecer.",
		"moves": {4: &"black_flame", 9: &"dark_howl", 35: &"midnight_blaze"}},
}


## Ids das versoes Dark, na ordem de FORMS.
static func ids() -> Array[StringName]:
	var result: Array[StringName] = []
	for base: StringName in FORMS:
		result.append(id_of(base))
	return result


## Id da versao Dark de um Lumon (&"" se ele nao tem uma).
static func id_of(base: StringName) -> StringName:
	return StringName(String(base) + SUFFIX) if FORMS.has(base) else &""


static func is_dark(id: StringName) -> bool:
	return base_of(id) != id


## O Lumon original de uma versao Dark; qualquer outro id volta igual.
static func base_of(id: StringName) -> StringName:
	var text := String(id)
	if not text.ends_with(SUFFIX):
		return id
	var base := StringName(text.trim_suffix(SUFFIX))
	return base if FORMS.has(base) else id


## Monta a especie a partir da original (que nao muda).
static func build(id: StringName, original: MonsterData) -> MonsterData:
	var data := original.duplicate() as MonsterData
	data.id = id
	data.display_name = "%s Dark" % original.display_name
	data.has_secondary_element = true
	data.secondary_element = MonsterData.Element.DARK
	data.description = String(FORMS[base_of(id)]["text"])
	data.variants = []
	data.sprite = load("res://art/%s/%s_portrait.png" % [id, id]) as Texture2D
	return data


## Lista de golpes: a do original com os golpes Dark no lugar dos marcados.
static func learnset(id: StringName, original: Array) -> Array:
	var moves: Dictionary = FORMS[base_of(id)]["moves"]
	var result := original.duplicate(true)
	for entry: Array in result:
		entry[1] = moves.get(int(entry[0]), entry[1])
	return result
