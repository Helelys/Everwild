class_name VillageProjects
extends RefCounted
## Regras dos projetos da vila (2026-12-23), sem estado de cena: o que cada um
## pede, as entregas aos poucos e a obra que fica pronta na manha seguinte. O
## progresso fica em GameState (vai para o jogo salvo); a vila e a praia
## (VillageYard) e o quadro (projects_panel.gd) so' mostram.

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")

const COIN_ICON := "res://art/ui/fine/coin.png"
const RUBY_ICON := "res://art/ui/fine/ruby.png"

const PIER: StringName = &"pier"
const GREENHOUSE: StringName = &"greenhouse"
const RESEARCH: StringName = &"research"
const FESTIVAL: StringName = &"festival"

## LOCKED = espera outros projetos; BUILDING = tudo entregue, pronto de manha.
enum Stage { LOCKED, OPEN, BUILDING, DONE }


static func stage(id: StringName) -> Stage:
	var saved := int(GameState.get_village_project(id).get("stage", Stage.LOCKED))
	if saved >= Stage.BUILDING:
		return saved as Stage
	for other: StringName in VillageConfig.shared().project(id)["requires"]:
		if not is_done(other):
			return Stage.LOCKED
	return Stage.OPEN


static func is_done(id: StringName) -> bool:
	return int(GameState.get_village_project(id).get("stage", Stage.LOCKED)) == Stage.DONE


static func needs(id: StringName) -> Array:
	return VillageConfig.shared().project(id)["needs"]


## Quanto ja' foi entregue do pedido `index`.
static func delivered(id: StringName, index: int) -> int:
	var given: Array = GameState.get_village_project(id).get("given", [])
	return mini(int(given[index]), int(needs(id)[index]["amount"])) if index < given.size() else 0


static func remaining(id: StringName, index: int) -> int:
	return int(needs(id)[index]["amount"]) - delivered(id, index)


## Nome do pedido na lista do quadro.
static func need_icon(need: Dictionary) -> Texture2D:
	match need["kind"]:
		VillageConfig.KIND_COINS:
			return load(COIN_ICON)
		VillageConfig.KIND_RUBY:
			return load(RUBY_ICON)
		VillageConfig.KIND_ITEM:
			return ItemData.icon(need["item"])
		VillageConfig.KIND_FISH:
			return ItemData.icon(&"sardine")
		VillageConfig.KIND_DISH:
			return ItemData.icon(&"trout_potatoes" if need.has("min_energy") else &"baked_potato")
	return ItemData.icon(CropQuality.item_for(&"carrot", need["quality"]))


## Nome do pedido.
static func need_name(need: Dictionary) -> String:
	match need["kind"]:
		VillageConfig.KIND_COINS:
			return "Moedas"
		VillageConfig.KIND_ITEM:
			return ItemData.display_name(need["item"])
		VillageConfig.KIND_FISH:
			return "Peixes"
		VillageConfig.KIND_DISH:
			return "Pratos fortes" if need.has("min_energy") else "Pratos"
		VillageConfig.KIND_RUBY:
			return "Rubis de alma"
	return {CropQuality.SILVER: "Colheitas de prata ou ouro", CropQuality.GOLD: "Colheitas de ouro"} \
		.get(need["quality"], "Colheitas")


## Itens da mochila que servem para o pedido, do primeiro a sair ao ultimo:
## a qualidade mais baixa antes, e nela o mais barato.
static func matching_items(need: Dictionary, inventory: Inventory) -> Array[StringName]:
	var out: Array[StringName] = []
	if inventory == null:
		return out
	for slot in inventory.get_slots():
		if slot != null and not StringName(slot["id"]) in out and _accepts(need, slot["id"]):
			out.append(StringName(slot["id"]))
	out.sort_custom(func(a: StringName, b: StringName) -> bool:
		var rank_a := CropQuality.ALL.find(CropQuality.quality_of(a))
		var rank_b := CropQuality.ALL.find(CropQuality.quality_of(b))
		return rank_a < rank_b if rank_a != rank_b else ItemData.sell_price(a) < ItemData.sell_price(b))
	return out


static func _accepts(need: Dictionary, item: StringName) -> bool:
	match need["kind"]:
		VillageConfig.KIND_ITEM:
			return item == need["item"]
		VillageConfig.KIND_CROP:
			return CropQuality.base_of(item) in CropData.ids() \
				and CropQuality.ALL.find(CropQuality.quality_of(item)) >= CropQuality.ALL.find(need["quality"])
		VillageConfig.KIND_FISH:
			return not FishingConfig.shared().get_fish(CropQuality.base_of(item)).is_empty()
		VillageConfig.KIND_DISH:
			return item in CookingConfig.shared().recipe_ids() \
				and int(CookingConfig.shared().dish(item).get("energy", 0)) >= int(need.get("min_energy", 0))
	return false


## Quanto o jogador tem agora do que o pedido aceita.
static func owned(need: Dictionary, inventory: Inventory, economy: Economy) -> int:
	match need["kind"]:
		VillageConfig.KIND_COINS:
			return economy.get_coins() if economy != null else 0
		VillageConfig.KIND_RUBY:
			return GameState.get_soul_inventory().count()
	var total := 0
	for item in matching_items(need, inventory):
		total += inventory.get_count(item)
	return total


## Quanto vai no proximo clique (0 = nada para entregar agora).
static func next_amount(id: StringName, index: int, inventory: Inventory, economy: Economy) -> int:
	var need: Dictionary = needs(id)[index]
	return mini(mini(int(need["step"]), remaining(id, index)), owned(need, inventory, economy))


## Motivo para nao entregar agora ("" = pode).
static func blocker(id: StringName, index: int, inventory: Inventory, economy: Economy) -> String:
	if stage(id) != Stage.OPEN:
		return "Este projeto não está recebendo entregas."
	if remaining(id, index) <= 0:
		return "Já está completo."
	if next_amount(id, index, inventory, economy) <= 0:
		return "Você não tem o que entregar."
	return ""


## Entrega um tanto do pedido `index` (`ruby`: de quem e' o rubi, so' nos
## pedidos de rubi). Devolve {performed, message, finished}: finished = era a
## ultima entrega, e a obra comeca.
static func deliver(id: StringName, index: int, inventory: Inventory, economy: Economy, ruby: StringName = &"") -> Dictionary:
	var reason := blocker(id, index, inventory, economy)
	if not reason.is_empty():
		return _result(false, reason)
	var need: Dictionary = needs(id)[index]
	var taken := take(need, next_amount(id, index, inventory, economy), inventory, economy, ruby)
	if int(taken["amount"]) <= 0:
		return _result(false, taken["what"])
	_add(id, index, int(taken["amount"]))
	if not _is_complete(id):
		return _result(true, "Entregue: %s." % taken["what"])
	var data := GameState.get_village_project(id)
	data["stage"] = Stage.BUILDING
	GameState.set_village_project(id, data)
	return _result(true, "Tudo entregue! Fica pronto amanhã de manhã.", true)


## Tira `amount` do que o pedido aceita. Devolve {amount, what}: o que saiu, ou
## amount 0 e o motivo. Tambem usado pela missao principal (MainQuest).
static func take(need: Dictionary, amount: int, inventory: Inventory, economy: Economy, ruby: StringName = &"") -> Dictionary:
	var what := "%d %s" % [amount, need_name(need).to_lower()]
	match need["kind"]:
		VillageConfig.KIND_COINS:
			if not economy.remove_coins(amount):
				return {"amount": 0, "what": "Faltam moedas."}
		VillageConfig.KIND_RUBY:
			amount = 1
			if not GameState.get_soul_inventory().remove_soul(ruby):
				return {"amount": 0, "what": "Escolha um rubi."}
			what = "o rubi de %s" % MonsterCatalog.get_monster(ruby).display_name
		_:
			var names: Array[String] = []
			var left := amount
			for item in matching_items(need, inventory):
				var part := mini(left, inventory.get_count(item))
				if part > 0 and inventory.remove_item(item, part):
					names.append("%d %s" % [part, ItemData.display_name(item)])
					left -= part
			what = ", ".join(names)
	return {"amount": amount, "what": what}


## Fim do dia: as obras ficam prontas. Devolve os ids das que terminaram.
static func advance_day() -> Array[StringName]:
	var out: Array[StringName] = []
	for id in VillageConfig.shared().ids():
		if stage(id) == Stage.BUILDING:
			finish(id)
			out.append(id)
	return out


## Deixa o projeto pronto (fim do dia; tambem os testes).
static func finish(id: StringName) -> void:
	var data := GameState.get_village_project(id)
	data["stage"] = Stage.DONE
	GameState.set_village_project(id, data)


# ----------------------------------------------------------- o que eles liberam

## Nivel do Lumon que a Iara desperta.
static func awaken_level() -> int:
	var config := VillageConfig.shared()
	return config.awaken_level_upgraded if is_done(RESEARCH) else config.awaken_level


static func _add(id: StringName, index: int, amount: int) -> void:
	var data := GameState.get_village_project(id)
	var given: Array = data.get("given", [])
	while given.size() < needs(id).size():
		given.append(0)
	given[index] = int(given[index]) + amount
	data["given"] = given
	GameState.set_village_project(id, data)


static func _is_complete(id: StringName) -> bool:
	for index in needs(id).size():
		if remaining(id, index) > 0:
			return false
	return true


static func _result(performed: bool, message: String, finished: bool = false) -> Dictionary:
	return {"performed": performed, "message": message, "finished": finished}
