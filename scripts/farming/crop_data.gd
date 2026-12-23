extends RefCounted
## Dados centralizados das culturas: estagios, quadros do sprite, tempos,
## estacoes e precos.
##
## Fica separado de plot.gd para que o crescimento possa mudar sem alterar a
## maquina de estados do lote.
##
## 2026-12-22: 12 culturas, 3 por estacao (decisoes em
## docs/decisions/2026-12-22-culturas-estacoes.md). Cada cultura tem:
##   - "seasons": estacoes em que cresce (fora delas murcha e nao pode ser plantada);
##   - "stage_durations": dias regados para sair da semente e do broto;
##   - "regrow": dias regados para dar de novo depois de colher (0 = so' uma vez);
##   - "sell": preco da colheita; "seed_price": preco do pacote de sementes;
##   - "art": pasta da arte (<art>/<id>_stages.png, _icon.png e _seeds.png).
## Item da colheita = id da cultura; item das sementes = "<id>_seeds".

enum Stage { SEED, GROWING, MATURE }

const CARROT: StringName = &"carrot"
const POTATO: StringName = &"potato"
const STRAWBERRY: StringName = &"strawberry"
const TOMATO: StringName = &"tomato"
const CORN: StringName = &"corn"
const MELON: StringName = &"melon"
const PUMPKIN: StringName = &"pumpkin"
const EGGPLANT: StringName = &"eggplant"
const GRAPE: StringName = &"grape"
const TURNIP: StringName = &"turnip"
const KALE: StringName = &"kale"
const RED_CABBAGE: StringName = &"red_cabbage"

const ART_DIR := "res://art/crops/sprites/"
## Planta seca (lote que murchou na troca de estacao).
const WITHERED_TEXTURE := "res://art/crops/sprites/withered.png"
const SEED_SUFFIX := "_seeds"

## Quadro de cada estagio nas folhas de estagios (3 quadros de 16x24).
const STAGE_FRAMES := {Stage.SEED: 0, Stage.GROWING: 1, Stage.MATURE: 2}

const CROPS := {
	CARROT: {"display_name": "Cenoura", "seed_name": "Sementes de cenoura", "seasons": [&"spring"],
		"stage_durations": {Stage.SEED: 1.0, Stage.GROWING: 2.0}, "regrow": 0, "sell": 20, "seed_price": 10,
		"stages": "res://assets/farming/crop_stages.png", "icon": "res://assets/farming/harvest_carrot.png",
		"seed_icon": "res://assets/farming/seeds_carrot.png"},
	POTATO: {"display_name": "Batata", "seed_name": "Sementes de batata", "seasons": [&"spring"],
		"stage_durations": {Stage.SEED: 2.0, Stage.GROWING: 4.0}, "regrow": 0, "sell": 40, "seed_price": 20},
	STRAWBERRY: {"display_name": "Morango", "seed_name": "Sementes de morango", "seasons": [&"spring"],
		"stage_durations": {Stage.SEED: 3.0, Stage.GROWING: 5.0}, "regrow": 4, "sell": 30, "seed_price": 50},
	TOMATO: {"display_name": "Tomate", "seed_name": "Sementes de tomate", "seasons": [&"summer"],
		"stage_durations": {Stage.SEED: 3.0, Stage.GROWING: 5.0}, "regrow": 4, "sell": 30, "seed_price": 40},
	CORN: {"display_name": "Milho", "seed_name": "Sementes de milho", "seasons": [&"summer"],
		"stage_durations": {Stage.SEED: 4.0, Stage.GROWING: 6.0}, "regrow": 0, "sell": 60, "seed_price": 30},
	MELON: {"display_name": "Melão", "seed_name": "Sementes de melão", "seasons": [&"summer"],
		"stage_durations": {Stage.SEED: 4.0, Stage.GROWING: 8.0}, "regrow": 0, "sell": 120, "seed_price": 60},
	PUMPKIN: {"display_name": "Abóbora", "seed_name": "Sementes de abóbora", "seasons": [&"autumn"],
		"stage_durations": {Stage.SEED: 5.0, Stage.GROWING: 8.0}, "regrow": 0, "sell": 150, "seed_price": 70},
	EGGPLANT: {"display_name": "Berinjela", "seed_name": "Sementes de berinjela", "seasons": [&"autumn"],
		"stage_durations": {Stage.SEED: 2.0, Stage.GROWING: 3.0}, "regrow": 5, "sell": 25, "seed_price": 20},
	GRAPE: {"display_name": "Uva", "seed_name": "Sementes de uva", "seasons": [&"autumn"],
		"stage_durations": {Stage.SEED: 3.0, Stage.GROWING: 7.0}, "regrow": 3, "sell": 35, "seed_price": 50},
	TURNIP: {"display_name": "Nabo", "seed_name": "Sementes de nabo", "seasons": [&"winter"],
		"stage_durations": {Stage.SEED: 1.0, Stage.GROWING: 3.0}, "regrow": 0, "sell": 30, "seed_price": 15},
	KALE: {"display_name": "Couve", "seed_name": "Sementes de couve", "seasons": [&"winter"],
		"stage_durations": {Stage.SEED: 2.0, Stage.GROWING: 4.0}, "regrow": 0, "sell": 50, "seed_price": 25},
	RED_CABBAGE: {"display_name": "Repolho-roxo", "seed_name": "Sementes de repolho-roxo", "seasons": [&"winter"],
		"stage_durations": {Stage.SEED: 3.0, Stage.GROWING: 6.0}, "regrow": 0, "sell": 110, "seed_price": 50},
}


static func has_crop(crop_id: StringName) -> bool:
	return CROPS.has(crop_id)


## Todas as culturas, na ordem do ano.
static func ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in CROPS:
		out.append(id)
	return out


static func display_name(crop_id: StringName) -> String:
	return _crop(crop_id).get("display_name", "Cultura")


static func harvest_item(crop_id: StringName) -> StringName:
	return crop_id if CROPS.has(crop_id) else &""


static func harvest_amount(crop_id: StringName) -> int:
	return 1 if CROPS.has(crop_id) else 0


static func seed_item(crop_id: StringName) -> StringName:
	return StringName(String(crop_id) + SEED_SUFFIX) if CROPS.has(crop_id) else &""


## Cultura de um item de sementes (&"" se o item nao for semente).
static func crop_for_seed(item_id: StringName) -> StringName:
	var text := String(item_id)
	if not text.ends_with(SEED_SUFFIX):
		return &""
	var crop := StringName(text.trim_suffix(SEED_SUFFIX))
	return crop if CROPS.has(crop) else &""


static func is_seed(item_id: StringName) -> bool:
	return crop_for_seed(item_id) != &""


static func seasons_of(crop_id: StringName) -> Array:
	return _crop(crop_id).get("seasons", [])


static func grows_in(crop_id: StringName, season: StringName) -> bool:
	return season in seasons_of(crop_id)


## Culturas que crescem em `season`.
static func for_season(season: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in CROPS:
		if grows_in(id, season):
			out.append(id)
	return out


## Dias regados para dar de novo depois de colher (0 = a planta sai do lote).
static func regrow_days(crop_id: StringName) -> int:
	return int(_crop(crop_id).get("regrow", 0))


## Dias regados do plantio ate' a colheita.
static func total_days(crop_id: StringName) -> int:
	var total := 0.0
	for stage: int in _crop(crop_id).get("stage_durations", {}):
		total += float(_crop(crop_id)["stage_durations"][stage])
	return int(total)


static func stage_frame(_crop_id: StringName, stage: int) -> int:
	return STAGE_FRAMES.get(stage, 0)


static func stage_duration(crop_id: StringName, stage: int) -> float:
	var durations: Dictionary = _crop(crop_id).get("stage_durations", {})
	return durations.get(stage, 0.0)


static func stages_texture_path(crop_id: StringName) -> String:
	return _crop(crop_id).get("stages", ART_DIR + String(crop_id) + "_stages.png")


static func icon_path(crop_id: StringName) -> String:
	return _crop(crop_id).get("icon", ART_DIR + String(crop_id) + "_icon.png")


static func seed_icon_path(crop_id: StringName) -> String:
	return _crop(crop_id).get("seed_icon", ART_DIR + String(crop_id) + "_seeds.png")


## Entrada no formato de ItemData.ITEMS para a colheita (com a qualidade, CropQuality) ou as sementes ({} se nao for de cultura).
static func item_entry(item_id: StringName) -> Dictionary:
	var base := CropQuality.base_of(item_id)
	if CROPS.has(base):
		var quality := CropQuality.quality_of(item_id)
		if quality == CropQuality.NORMAL:
			return {"display_name": display_name(base), "icon": icon_path(base), "sell_price": int(CROPS[base]["sell"])}
		return {"display_name": "%s (%s)" % [display_name(base), CropQuality.NAMES[quality]],
			"icon": "%s%s.png" % [CropQuality.ICON_DIR, item_id],
			"sell_price": roundi(int(CROPS[base]["sell"]) * CropQuality.price_factor(quality))}
	var crop := crop_for_seed(item_id)
	if crop == &"":
		return {}
	return {"display_name": String(CROPS[crop]["seed_name"]), "icon": seed_icon_path(crop), "sell_price": 0,
		"buy_price": int(CROPS[crop]["seed_price"])}


static func _crop(crop_id: StringName) -> Dictionary:
	return CROPS.get(crop_id, CROPS[CARROT])
