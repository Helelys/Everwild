class_name FishingConfig
extends Resource
## Dados da pesca (2026-12-23), em res://assets/data/fishing.tres: os peixes de
## cada lugar, a chance de qualidade de cada vara e os tempos da fisgada. Quem
## pesca e' Fishing; aqui so' ha' consulta e sorteio, sem depender do catalogo
## de itens (que le esta classe).
##
## Cada peixe: "id", "name", "place" (FishingWater.place), "seasons" ([] = o ano
## todo), "time" (&"any", &"day" ou &"night"), "weight" (peso no sorteio) e "sell".

const PATH := "res://assets/data/fishing.tres"
const ICON_DIR := "res://art/fishing/sprites/"
const QUALITY_DIR := "res://art/fishing/quality/"
## Lugares que tambem tem os peixes de outro (o pier novo entra no mar da praia).
const ALSO := {&"pier": &"beach"}
## A noite comeca as 20:00, como nas janelas e na taverna.
const NIGHT_START := 1200

@export var fish: Array[Dictionary] = []
## Nivel da vara (0 = a do Anselmo) -> chance de prata (x) e de ouro (y).
@export var rod_quality: Array[Vector2] = []
## Energia de cada arremesso.
@export var energy: int = 2
## Segundos ate' o peixe morder (menor e maior) e para apertar F depois disso.
@export var wait_min: float = 2.0
@export var wait_max: float = 6.0
@export var bite_time: float = 1.2
## Distancia (px) do arremesso a' frente do jogador: a menor em que ha' agua vale.
@export var cast_min: int = 20
@export var cast_max: int = 52

static var _shared: FishingConfig
var _by_id: Dictionary = {}


## A configuracao do jogo (lida uma vez).
static func shared() -> FishingConfig:
	if _shared == null:
		_shared = load(PATH) as FishingConfig
	return _shared


## Peixe pelo id sem a qualidade ({} se nao for peixe).
func get_fish(id: StringName) -> Dictionary:
	if _by_id.is_empty():
		for entry in fish:
			_by_id[StringName(entry["id"])] = entry
	return _by_id.get(id, {})


## Ids dos peixes, na ordem.
func ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for entry in fish:
		out.append(StringName(entry["id"]))
	return out


## Peixes que mordem num lugar, estacao e minuto do dia.
func available(place: StringName, season: StringName, minute: int) -> Array[Dictionary]:
	var now: StringName = &"night" if minute >= NIGHT_START else &"day"
	var out: Array[Dictionary] = []
	for entry in fish:
		var seasons: Array = entry["seasons"]
		if entry["place"] in [place, ALSO.get(place, place)] and (seasons.is_empty() or season in seasons) and entry["time"] in [&"any", now]:
			out.append(entry)
	return out


## Sorteia um dos peixes pelo peso (&"" se nao houver nenhum).
func pick(options: Array[Dictionary], rng: RandomNumberGenerator) -> StringName:
	var total := 0.0
	for entry in options:
		total += float(entry["weight"])
	var luck := rng.randf() * total
	for entry in options:
		luck -= float(entry["weight"])
		if luck < 0.0:
			return StringName(entry["id"])
	return StringName(options.back()["id"]) if not options.is_empty() else &""


## Chance de prata e ouro da vara (acima do maximo vale a ultima).
func quality_of_rod(level: int) -> Vector2:
	return rod_quality[clampi(level, 0, rod_quality.size() - 1)]


## Entrada no catalogo de itens, com a qualidade ({} se nao for peixe).
func item_entry(item_id: StringName) -> Dictionary:
	var base := CropQuality.base_of(item_id)
	var entry := get_fish(base)
	if entry.is_empty():
		return {}
	var quality := CropQuality.quality_of(item_id)
	if quality == CropQuality.NORMAL:
		return {"display_name": entry["name"], "icon": "%s%s.png" % [ICON_DIR, base], "sell_price": int(entry["sell"])}
	return {"display_name": "%s (%s)" % [entry["name"], CropQuality.NAMES[quality]],
		"icon": "%s%s.png" % [QUALITY_DIR, item_id],
		"sell_price": roundi(int(entry["sell"]) * CropQuality.price_factor(quality))}
