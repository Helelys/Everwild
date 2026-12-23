class_name Ranch
extends RefCounted
## Regras dos predios de criacao (2026-12-22), sem estado de cena: quantos
## produtos esperam em cada um e a producao de cada manha. A contagem fica em
## GameState (vai para o jogo salvo); a sala (RanchInterior) so' mostra.

const COOP: StringName = &"coop"
const BARN: StringName = &"barn"
const HOUSES := {
	COOP: "res://assets/data/coop.tres",
	BARN: "res://assets/data/barn.tres",
}


static func config(house: StringName) -> RanchConfig:
	return load(HOUSES[house]) as RanchConfig


## Produtos de uma manha, se couberem.
static func daily(house: StringName) -> int:
	return config(house).lumons * config(house).products_per_lumon


## Produtos esperando. Antes da primeira noite ja' ha' os do dia.
static func stock(house: StringName) -> int:
	var saved := GameState.get_ranch_stock(house)
	return mini(daily(house), config(house).slots) if saved < 0 else saved


## Uma manha nova em todos os predios.
static func advance_day() -> void:
	for house: StringName in HOUSES:
		var before := stock(house)
		GameState.set_ranch_stock(house, maxi(before, mini(before + daily(house), config(house).slots)))


## Poe os produtos na mochila; os que nao cabem ficam. Devolve quantos foram.
static func collect(house: StringName, inventory: Inventory) -> int:
	var waiting := stock(house)
	if waiting <= 0:
		return 0
	var added := inventory.add_item(config(house).product, waiting)
	GameState.set_ranch_stock(house, waiting - added)
	return added
