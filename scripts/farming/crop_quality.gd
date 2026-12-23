class_name CropQuality
extends RefCounted
## Qualidade da colheita (2026-12-23): normal, prata ou ouro. Cada qualidade e'
## um item proprio (carrot, carrot_silver, carrot_gold): assim mochila, baus,
## barra e jogo salvo nao precisam saber dela. Quem aceita qualquer qualidade
## (panela, racao) usa count() e take(). Valores em FarmingConfig.

const NORMAL: StringName = &""
const SILVER: StringName = &"silver"
const GOLD: StringName = &"gold"
const ALL: Array[StringName] = [NORMAL, SILVER, GOLD]
const NAMES := {SILVER: "prata", GOLD: "ouro"}
const ICON_DIR := "res://art/crops/quality/"

## Sorte fixa (0..1) para os testes: 1 = sempre normal, 0 = sempre ouro. Negativo sorteia.
static var fixed_roll: float = -1.0
static var _rng := RandomNumberGenerator.new()


## Item de uma colheita com a qualidade pedida.
static func item_for(crop: StringName, quality: StringName) -> StringName:
	return crop if quality == NORMAL else StringName("%s_%s" % [crop, quality])


static func quality_of(item: StringName) -> StringName:
	for quality: StringName in [SILVER, GOLD]:
		if String(item).ends_with("_" + quality):
			return quality
	return NORMAL


## Item sem a qualidade (carrot_gold -> carrot); os outros itens voltam iguais.
static func base_of(item: StringName) -> StringName:
	var quality := quality_of(item)
	return item if quality == NORMAL else StringName(String(item).trim_suffix("_" + quality))


## Sorteia a qualidade de um pe' colhido no lote com `fertilizer` (&"" = sem adubo).
static func roll(fertilizer: StringName) -> StringName:
	var config := FarmingConfig.shared()
	return roll_chance(config.fertilizers.get(fertilizer, config.base_chance))


## Sorteia com a chance de prata (x) e de ouro (y) dada (lote ou vara de pesca).
static func roll_chance(chance: Vector2) -> StringName:
	var luck := fixed_roll if fixed_roll >= 0.0 else _rng.randf()
	if luck < chance.y:
		return GOLD
	return SILVER if luck < chance.x + chance.y else NORMAL


static func price_factor(quality: StringName) -> float:
	var config := FarmingConfig.shared()
	return {SILVER: config.silver_price, GOLD: config.gold_price}.get(quality, 1.0)


static func food_factor(quality: StringName) -> float:
	var config := FarmingConfig.shared()
	return {SILVER: config.silver_food, GOLD: config.gold_food}.get(quality, 1.0)


# ------------------------------------------------- "qualquer qualidade serve"

## Quantos ha' na mochila, somando as qualidades.
static func count(inventory: Inventory, item: StringName) -> int:
	var total := 0
	for quality in ALL:
		total += inventory.get_count(item_for(item, quality))
	return total


## Tira `amount`, das qualidades mais baixas primeiro. Devolve o que saiu
## ({item: quantidade}, para devolver se algo der errado); {} se faltar.
static func take(inventory: Inventory, item: StringName, amount: int = 1) -> Dictionary:
	var taken := {}
	if amount <= 0 or count(inventory, item) < amount:
		return taken
	for quality in ALL:
		var id := item_for(item, quality)
		var part := mini(amount, inventory.get_count(id))
		if part > 0:
			inventory.remove_item(id, part)
			taken[id] = part
			amount -= part
	return taken


static func give_back(inventory: Inventory, taken: Dictionary) -> void:
	for id: StringName in taken:
		inventory.add_item(id, int(taken[id]))
