class_name Inventory
extends Node
## Inventario do jogador (mochila) e dos baus: espacos fixos com pilhas.
##
## Cada espaco guarda um item e uma quantidade (ate MAX_STACK). Ao adicionar,
## completa primeiro as pilhas do mesmo item e depois ocupa espacos vazios; o
## que nao cabe fica de fora (add_item devolve quanto entrou). Ao remover, tira
## das ultimas pilhas primeiro. Independente da agricultura: recebe ids e
## quantidades genericos e avisa a interface pelo sinal "changed". O catalogo
## (nomes, icones, precos) fica em item_data.gd.

const ItemData = preload("res://scripts/inventory/item_data.gd")

## Espacos da mochila (3 fileiras de 10).
const DEFAULT_CAPACITY: int = 30
## Quantidade maxima de um mesmo item num espaco.
const MAX_STACK: int = 99

## Emitido sempre que algum espaco muda (ou o inventario e' limpo).
signal changed

## Quantidade de espacos. Mudar a capacidade esvazia o inventario.
@export var capacity: int = DEFAULT_CAPACITY:
	set(value):
		capacity = maxi(1, value)
		_slots.clear()
		_slots.resize(capacity)

## Espacos: null (vazio) ou {"id": StringName, "count": int}.
var _slots: Array = []


func _init() -> void:
	_slots.resize(capacity)


## Adiciona itens e devolve quantos entraram (0 se invalido ou sem espaco).
## Com a mochila quase cheia pode entrar so' parte da quantidade pedida.
func add_item(item_id: StringName, amount: int = 1) -> int:
	if amount <= 0 or not ItemData.has_item(item_id):
		push_warning("Inventário: item inválido (%s x%d)." % [item_id, amount])
		return 0
	var left: int = amount
	var stack: int = mini(MAX_STACK, ItemData.max_stack(item_id))
	for index in _slots.size():
		var slot = _slots[index]
		if left > 0 and slot != null and slot["id"] == item_id and int(slot["count"]) < stack:
			var put: int = mini(left, stack - int(slot["count"]))
			slot["count"] = int(slot["count"]) + put
			left -= put
	for index in _slots.size():
		if left > 0 and _slots[index] == null:
			var put: int = mini(left, stack)
			_slots[index] = {"id": item_id, "count": put}
			left -= put
	var added: int = amount - left
	if added > 0:
		changed.emit()
	return added


## Quantos itens deste tipo ainda cabem (pilhas incompletas + espacos vazios).
func space_for(item_id: StringName) -> int:
	if not ItemData.has_item(item_id):
		return 0
	var room := 0
	var stack: int = mini(MAX_STACK, ItemData.max_stack(item_id))
	for slot in _slots:
		if slot == null:
			room += stack
		elif slot["id"] == item_id:
			room += maxi(0, stack - int(slot["count"]))
	return room


## Troca o conteudo de dois espacos (organizar a mochila e a barra).
func swap_slots(a: int, b: int) -> bool:
	if a == b or a < 0 or b < 0 or a >= _slots.size() or b >= _slots.size():
		return false
	var held = _slots[a]
	_slots[a] = _slots[b]
	_slots[b] = held
	changed.emit()
	return true


## Remove itens. Devolve false (sem alteracoes) se nao houver estoque suficiente.
func remove_item(item_id: StringName, amount: int = 1) -> bool:
	if not can_remove(item_id, amount):
		return false
	var left: int = amount
	for index in range(_slots.size() - 1, -1, -1):
		var slot = _slots[index]
		if left > 0 and slot != null and slot["id"] == item_id:
			var take: int = mini(left, int(slot["count"]))
			slot["count"] = int(slot["count"]) - take
			left -= take
			if int(slot["count"]) <= 0:
				_slots[index] = null
	changed.emit()
	return true


func can_remove(item_id: StringName, amount: int) -> bool:
	return amount > 0 and get_count(item_id) >= amount


## Total de um item somando todas as pilhas.
func get_count(item_id: StringName) -> int:
	var total := 0
	for slot in _slots:
		if slot != null and slot["id"] == item_id:
			total += int(slot["count"])
	return total


func has_item(item_id: StringName) -> bool:
	return get_count(item_id) > 0


## Totais por item na ordem do catalogo: [{"id": StringName, "count": int}].
## Usado pela venda e pelo bau, que trabalham com o total de cada item.
func get_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for item_id: StringName in ItemData.item_ids():
		var count: int = get_count(item_id)
		if count > 0:
			items.append({"id": item_id, "count": count})
	return items


## Copia dos espacos, na ordem: null ou {"id", "count"} (segura para modificar).
func get_slots() -> Array:
	var copy: Array = []
	for slot in _slots:
		copy.append(null if slot == null else (slot as Dictionary).duplicate())
	return copy


## Espaco especifico (null se vazio ou indice invalido).
func get_slot(index: int):
	if index < 0 or index >= _slots.size() or _slots[index] == null:
		return null
	return (_slots[index] as Dictionary).duplicate()


## Primeiro espaco vazio (-1 = mochila cheia).
func first_empty_slot() -> int:
	return _slots.find(null)


## Tira itens de um espaco especifico (o movel que esta na mao).
func take_from_slot(index: int, amount: int = 1) -> bool:
	if get_slot(index) == null or amount <= 0 or int(_slots[index]["count"]) < amount:
		return false
	_slots[index]["count"] = int(_slots[index]["count"]) - amount
	if int(_slots[index]["count"]) <= 0:
		_slots[index] = null
	changed.emit()
	return true


## Quantidade de espacos ocupados.
func get_used_slots() -> int:
	var used := 0
	for slot in _slots:
		if slot != null:
			used += 1
	return used


func is_full() -> bool:
	return get_used_slots() >= capacity


func get_total_items() -> int:
	var total := 0
	for slot in _slots:
		if slot != null:
			total += int(slot["count"])
	return total


func clear() -> void:
	if get_used_slots() == 0:
		return
	for index in _slots.size():
		_slots[index] = null
	changed.emit()


## Espacos para o jogo salvo: [{"id", "count"} ou null], na ordem.
func to_save() -> Array:
	var out: Array = []
	for slot: Variant in _slots:
		out.append(null if slot == null else {"id": String(slot["id"]), "count": int(slot["count"])})
	return out


## Troca o conteudo pelo do jogo salvo (itens que nao existem mais somem).
func load_save(saved: Array) -> void:
	for index in _slots.size():
		_slots[index] = null
	for index in mini(saved.size(), _slots.size()):
		var slot: Variant = saved[index]
		if slot is Dictionary and ItemData.has_item(StringName(str(slot.get("id", "")))):
			_slots[index] = {"id": StringName(str(slot["id"])), "count": maxi(1, int(slot.get("count", 1)))}
	changed.emit()
