class_name Ranch
extends RefCounted
## Regras dos predios de criacao (2026-12-22), sem estado de cena: comprar a
## planta com a Dalva, erguer o predio na fazenda (pronto na manha seguinte),
## comprar os Lumons com o fazendeiro e a producao de cada manha. O estado fica
## em GameState (vai para o jogo salvo); a fazenda (RanchYard) e a sala
## (RanchInterior) so' mostram.

const ItemData := preload("res://scripts/inventory/item_data.gd")

const COOP: StringName = &"coop"
const BARN: StringName = &"barn"
const HOUSES := {
	COOP: "res://assets/data/coop.tres",
	BARN: "res://assets/data/barn.tres",
}
const PLAN_PREFIX := "plan_"

## Etapas de um predio.
enum Stage { NONE, PLAN, SITE, BUILT }


## Valores ja' lidos (sem guardar, cada consulta leria o arquivo de novo).
static var _configs: Dictionary = {}


static func config(house: StringName) -> RanchConfig:
	if not _configs.has(house):
		_configs[house] = load(HOUSES[house]) as RanchConfig
	return _configs[house]


# ------------------------------------------------------------- construcao

## Item da planta, que a Dalva entrega e o jogador coloca na fazenda.
static func plan_item(house: StringName) -> StringName:
	return StringName(PLAN_PREFIX + String(house))


## Predio da planta (&"" se o item nao for uma).
static func house_of_plan(item_id: StringName) -> StringName:
	var house := StringName(String(item_id).trim_prefix(PLAN_PREFIX))
	return house if String(item_id).begins_with(PLAN_PREFIX) and HOUSES.has(house) else &""


static func stage(house: StringName) -> Stage:
	return int(GameState.get_ranch(house).get("stage", Stage.NONE)) as Stage


static func is_built(house: StringName) -> bool:
	return stage(house) == Stage.BUILT


## Base do predio na fazenda (meio da parede da frente).
static func position_of(house: StringName) -> Vector2:
	var data := GameState.get_ranch(house)
	return Vector2(float(data.get("x", 0.0)), float(data.get("y", 0.0)))


## Motivo para nao comprar a planta agora ("" = pode).
static func plan_blocker(house: StringName, inventory: Inventory, economy: Economy) -> String:
	match stage(house):
		Stage.PLAN:
			return "A planta já está com você."
		Stage.SITE:
			return "Em obra: fica pronto de manhã."
		Stage.BUILT:
			return "Já construído."
	var data := config(house)
	if economy == null or economy.get_coins() < data.build_coins:
		return "Faltam moedas."
	if inventory.get_count(ItemData.WOOD) < data.build_wood:
		return "Falta madeira."
	if inventory.get_count(ItemData.STONE) < data.build_stone:
		return "Falta pedra."
	if inventory.space_for(plan_item(house)) < 1:
		return "Mochila cheia!"
	return ""


## Paga a obra e recebe a planta. Devolve {performed, message}.
static func buy_plan(house: StringName, inventory: Inventory, economy: Economy) -> Dictionary:
	var reason := plan_blocker(house, inventory, economy)
	if not reason.is_empty():
		return {"performed": false, "message": reason}
	var data := config(house)
	if data.build_coins > 0 and not economy.remove_coins(data.build_coins):
		return {"performed": false, "message": "Faltam moedas."}
	inventory.remove_item(ItemData.WOOD, data.build_wood)
	inventory.remove_item(ItemData.STONE, data.build_stone)
	inventory.add_item(plan_item(house), 1)
	GameState.set_ranch(house, {"stage": Stage.PLAN, "lumons": 0, "stock": 0})
	return {"performed": true, "message": "Planta na mochila! Escolha o lugar na sua fazenda."}


## O jogador escolheu o lugar: a obra comeca.
static func start_site(house: StringName, base: Vector2) -> void:
	GameState.set_ranch(house, {"stage": Stage.SITE, "x": base.x, "y": base.y, "lumons": 0, "stock": 0})


## Desistiu do lugar antes de ficar pronto: volta a ser planta.
static func cancel_site(house: StringName) -> void:
	GameState.set_ranch(house, {"stage": Stage.PLAN, "lumons": 0, "stock": 0})


# ---------------------------------------------------------------- moradores

static func lumons(house: StringName) -> int:
	return int(GameState.get_ranch(house).get("lumons", 0))


## Motivo para nao comprar um Lumon agora ("" = pode).
static func lumon_blocker(house: StringName, economy: Economy) -> String:
	var data := config(house)
	if not is_built(house):
		return "Você precisa de um %s." % data.house_name.to_lower()
	if lumons(house) >= data.capacity:
		return "%s cheio." % data.house_name
	if economy == null or economy.get_coins() < data.lumon_price:
		return "Faltam moedas."
	return ""


## Compra um Lumon: ele vai direto para o predio e produz na manha seguinte.
static func buy_lumon(house: StringName, economy: Economy) -> Dictionary:
	var reason := lumon_blocker(house, economy)
	var data := config(house)
	if reason.is_empty() and not economy.remove_coins(data.lumon_price):
		reason = "Faltam moedas."
	if not reason.is_empty():
		return {"performed": false, "message": reason}
	_change(house, "lumons", lumons(house) + 1)
	return {"performed": true, "message": "%s já está a caminho do seu %s!" % [data.lumon_name, data.house_name.to_lower()]}


# ---------------------------------------------------------------- producao

## Produtos de uma manha, com os moradores de agora.
static func daily(house: StringName) -> int:
	return lumons(house) * config(house).products_per_lumon


## Produtos esperando.
static func stock(house: StringName) -> int:
	return int(GameState.get_ranch(house).get("stock", 0))


## Uma manha nova: as obras ficam prontas e os moradores produzem, ate' encher.
static func advance_day() -> void:
	for house: StringName in HOUSES:
		match stage(house):
			Stage.SITE:
				_change(house, "stage", Stage.BUILT)
			Stage.BUILT:
				var before := stock(house)
				_change(house, "stock", maxi(before, mini(before + daily(house), config(house).slots)))


## Poe os produtos na mochila; os que nao cabem ficam. Devolve quantos foram.
static func collect(house: StringName, inventory: Inventory) -> int:
	var waiting := stock(house)
	if waiting <= 0:
		return 0
	var added := inventory.add_item(config(house).product, waiting)
	_change(house, "stock", waiting - added)
	return added


static func _change(house: StringName, key: String, value: int) -> void:
	var data := GameState.get_ranch(house)
	data[key] = value
	GameState.set_ranch(house, data)
