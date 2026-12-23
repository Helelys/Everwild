class_name CraftingConfig
extends Resource
## Receitas do craft (valores em res://assets/data/crafting.tres).
##
## Cada receita: "item" (id do catalogo), "cost" ({id: quantidade}), "table"
## (true = so' na bancada de trabalho) e "amount" (quantos saem; 1 se faltar).
## No custo, ANY_CROP aceita qualquer colheita: as mais baratas vao primeiro.

const ItemData := preload("res://scripts/inventory/item_data.gd")

const CropData := preload("res://scripts/farming/crop_data.gd")
const ANY_CROP: StringName = &"any_crop"

@export var recipes: Array[Dictionary] = []


## Receitas feitas a mao; com `at_table`, tambem as da bancada.
func available(at_table: bool) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for recipe in recipes:
		if at_table or not bool(recipe.get("table", false)):
			out.append(recipe)
	return out


## Receita de um item ({} se nao houver).
func recipe_for(item_id: StringName) -> Dictionary:
	for recipe in recipes:
		if StringName(recipe["item"]) == item_id:
			return recipe
	return {}


static func amount_of(recipe: Dictionary) -> int:
	return int(recipe.get("amount", 1))


## Quanto do material ha' na mochila.
static func owned(inventory: Inventory, material: StringName) -> int:
	if material != ANY_CROP:
		return inventory.get_count(material)
	var total := 0
	for crop in CropData.ids():
		total += CropQuality.count(inventory, crop)
	return total


## Colheitas da mochila, da mais barata para a mais cara.
static func cheapest_crops(inventory: Inventory) -> Array[StringName]:
	var out: Array[StringName] = []
	for crop in CropData.ids():
		for quality in CropQuality.ALL:
			var id := CropQuality.item_for(crop, quality)
			if inventory.get_count(id) > 0:
				out.append(id)
	out.sort_custom(func(a: StringName, b: StringName) -> bool: return ItemData.sell_price(a) < ItemData.sell_price(b))
	return out


## Gasta o material e anota em `spent` o que saiu.
static func _spend(inventory: Inventory, material: StringName, amount: int, spent: Dictionary) -> void:
	var sources: Array[StringName] = [material]
	if material == ANY_CROP:
		sources = cheapest_crops(inventory)
	for id in sources:
		var part := mini(amount, inventory.get_count(id))
		if part > 0:
			inventory.remove_item(id, part)
			spent[id] = part
			amount -= part


static func has_materials(inventory: Inventory, recipe: Dictionary) -> bool:
	var cost: Dictionary = recipe.get("cost", {})
	for id: StringName in cost:
		if owned(inventory, id) < int(cost[id]):
			return false
	return not cost.is_empty()


## Gasta os materiais e poe o item na mochila. Devolve {performed, message}.
## Se o item nao couber, nada e' gasto.
func craft(inventory: Inventory, item_id: StringName, at_table: bool) -> Dictionary:
	var recipe := recipe_for(item_id)
	if recipe.is_empty():
		return {"performed": false, "message": "Receita desconhecida."}
	if bool(recipe.get("table", false)) and not at_table:
		return {"performed": false, "message": "Isso só pode ser feito na bancada de trabalho."}
	if not has_materials(inventory, recipe):
		return {"performed": false, "message": "Faltam materiais."}
	var cost: Dictionary = recipe["cost"]
	var amount := amount_of(recipe)
	var spent := {}
	for id: StringName in cost:
		_spend(inventory, id, int(cost[id]), spent)
	if inventory.space_for(item_id) < amount:
		for id: StringName in spent:
			inventory.add_item(id, int(spent[id]))
		return {"performed": false, "message": "Mochila cheia! Libere um espaco."}
	inventory.add_item(item_id, amount)
	var made := ItemData.display_name(item_id) + (" x%d" % amount if amount > 1 else "")
	return {"performed": true, "message": "%s na mochila!" % made}
