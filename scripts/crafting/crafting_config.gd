class_name CraftingConfig
extends Resource
## Receitas do craft (valores em res://assets/data/crafting.tres).
##
## Cada receita: "item" (id do catalogo), "cost" ({id: quantidade}) e "table"
## (true = so' na bancada de trabalho).

const ItemData := preload("res://scripts/inventory/item_data.gd")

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


static func has_materials(inventory: Inventory, recipe: Dictionary) -> bool:
	var cost: Dictionary = recipe.get("cost", {})
	for id: StringName in cost:
		if inventory.get_count(id) < int(cost[id]):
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
	for id: StringName in cost:
		inventory.remove_item(id, int(cost[id]))
	if inventory.add_item(item_id, 1) < 1:
		for id: StringName in cost:
			inventory.add_item(id, int(cost[id]))
		return {"performed": false, "message": "Mochila cheia! Libere um espaco."}
	return {"performed": true, "message": "%s na mochila!" % ItemData.display_name(item_id)}
