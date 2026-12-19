class_name Inventory
extends Node
## Inventario do jogador: armazena quantidades de itens por id.
##
## Independente da agricultura: recebe ids/quantidades genericos e avisa a
## interface pelo sinal "changed". O catalogo (nomes, icones, precos) fica em
## item_data.gd; novas categorias de itens so precisam existir no catalogo.

const ItemData = preload("res://scripts/inventory/item_data.gd")

## Emitido sempre que a quantidade de algum item muda (ou o inventario e' limpo).
signal changed

var _counts: Dictionary = {}     # StringName -> int (somente quantidades > 0)


## Adiciona itens e devolve quantos foram adicionados (0 se invalido).
func add_item(item_id: StringName, amount: int = 1) -> int:
	if amount <= 0 or not ItemData.has_item(item_id):
		push_warning("Inventario: item invalido (%s x%d)." % [item_id, amount])
		return 0
	_counts[item_id] = get_count(item_id) + amount
	changed.emit()
	return amount


## Remove itens. Devolve false (sem alteracoes) se nao houver estoque suficiente.
func remove_item(item_id: StringName, amount: int = 1) -> bool:
	if not can_remove(item_id, amount):
		return false
	var remaining: int = get_count(item_id) - amount
	if remaining > 0:
		_counts[item_id] = remaining
	else:
		_counts.erase(item_id)
	changed.emit()
	return true


func can_remove(item_id: StringName, amount: int) -> bool:
	return amount > 0 and get_count(item_id) >= amount


func get_count(item_id: StringName) -> int:
	return int(_counts.get(item_id, 0))


func has_item(item_id: StringName) -> bool:
	return get_count(item_id) > 0


## Itens armazenados na ordem do catalogo: [{"id": StringName, "count": int}].
func get_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for item_id: StringName in ItemData.item_ids():
		var count: int = get_count(item_id)
		if count > 0:
			items.append({"id": item_id, "count": count})
	return items


func get_total_items() -> int:
	var total := 0
	for count: int in _counts.values():
		total += count
	return total


func clear() -> void:
	if _counts.is_empty():
		return
	_counts.clear()
	changed.emit()