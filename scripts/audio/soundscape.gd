class_name Soundscape
extends RefCounted
## O que se ouve em cada lugar (2026-12-24): a lista de musicas, de dia e de
## noite, e o som de ambiente que toca por baixo. MusicPlayer.play_place le
## daqui; para mudar a trilha de um mapa, basta mexer na tabela.

## Listas de musicas usadas por varios lugares.
const NIGHT: Array[StringName] = [&"night_calm", &"night_stars"]
const HOME: Array[StringName] = [&"home", &"farm_afternoon"]
const HOME_NIGHT: Array[StringName] = [&"night_stars", &"home"]
const SHOP: Array[StringName] = [&"town_walk", &"home"]
const CAVE: Array[StringName] = [&"cave_echo", &"forest"]
## Batalhas comuns: cada uma comeca com um tema diferente da anterior.
const BATTLES: Array[StringName] = [&"battle", &"battle_wild", &"battle_dance"]

const HOUSE := {"day": HOME, "night": HOME_NIGHT, "ambience": &"hearth"}
const STORE := {"day": SHOP, "night": HOME_NIGHT}
const ANIMALS := {"day": HOME, "night": HOME_NIGHT}

## Regiao -> musicas de dia e de noite, ambiente de dia e de noite. Sem "night"
## (ou "ambience_night"), vale o mesmo o dia todo.
const PLACES := {
	&"farm": {"day": [&"farm_morning", &"farm", &"farm_afternoon"], "night": NIGHT, "ambience": &"birds", "ambience_night": &"crickets"},
	&"town": {"day": [&"town_day", &"town_walk"], "night": NIGHT, "ambience": &"birds", "ambience_night": &"crickets"},
	&"forest": {"day": [&"forest_deep", &"forest"], "night": [&"night_calm", &"forest"], "ambience": &"birds", "ambience_night": &"crickets"},
	&"beach": {"day": [&"beach_day", &"farm_afternoon"], "night": NIGHT, "ambience": &"waves"},
	&"tidal_grotto": {"day": CAVE, "ambience": &"cave_drips"},
	&"mountain": {"day": [&"mountain_wind", &"forest_deep"], "night": [&"night_stars", &"mountain_wind"], "ambience": &"wind"},
	&"cave": {"day": CAVE, "ambience": &"cave_drips"},
	&"volcano": {"day": [&"volcano_heart", &"cave_echo"], "ambience": &"lava"},
	&"cemetery": {"day": [&"graveyard", &"cave_echo"], "ambience": &"wind"},
	&"crypt": {"day": [&"cave_echo", &"graveyard"], "ambience": &"cave_drips"},
	&"city": {"day": [&"town_walk", &"mountain_wind"], "night": NIGHT, "ambience": &"wind"},
	&"tavern": {"day": [&"tavern", &"town_day"], "ambience": &"hearth"},
	&"cabin": HOUSE, &"house_a": HOUSE, &"house_b": HOUSE, &"house_c": HOUSE,
	&"shop": STORE, &"smithy": STORE, &"hospital": STORE, &"furniture_shop": STORE, &"atelier": STORE, &"carpentry": STORE,
	&"coop": ANIMALS, &"barn": ANIMALS, &"greenhouse": ANIMALS,
}


## Musicas do lugar agora (vazio para um lugar fora da tabela).
static func songs(place: StringName, night: bool) -> Array:
	var data: Dictionary = PLACES.get(place, {})
	return data.get("night" if night and data.has("night") else "day", [])


## Som de ambiente do lugar agora (&"" sem ambiente).
static func ambience(place: StringName, night: bool) -> StringName:
	var data: Dictionary = PLACES.get(place, {})
	return data.get("ambience_night" if night and data.has("ambience_night") else "ambience", &"")
