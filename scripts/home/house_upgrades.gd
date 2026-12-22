class_name HouseUpgrades
extends RefCounted
## Reforma da casa do jogador (2026-12-21): o nivel atual (GameState), o
## proximo, o preco e a reforma em si. A marceneira Dalva abre o painel
## (scripts/ui/house_upgrade_panel.gd); a casa por fora (house_exterior.gd) e
## por dentro (cabin_interior.gd) leem o nivel e se refazem ao serem avisadas
## pelo grupo VIEWS_GROUP.

## Quem mostra a casa e precisa se refazer depois de uma reforma.
const VIEWS_GROUP: StringName = &"house_views"
const REFRESH_METHOD: StringName = &"refresh_house"
const CONFIG_PATH := "res://assets/data/house_upgrades.tres"

static var _config: HouseUpgradeConfig


static func config() -> HouseUpgradeConfig:
	if _config == null:
		_config = load(CONFIG_PATH) as HouseUpgradeConfig
	return _config


static func level() -> int:
	return GameState.get_house_level()


static func max_level() -> int:
	return config().max_level()


static func is_maxed() -> bool:
	return level() >= max_level()


## Nome do nivel (0 = cabana).
static func level_name(value: int) -> String:
	var names := config().level_names
	return names[clampi(value, 0, names.size() - 1)]


## Preco da proxima reforma (0 se ja' esta' no maximo).
static func next_cost() -> int:
	return 0 if is_maxed() else config().costs[level() + 1]


## O que a proxima reforma traz ("" no maximo).
static func next_description() -> String:
	return "" if is_maxed() else config().descriptions[level() + 1]


## Motivo para nao reformar agora ("" = pode).
static func blocker(economy: Economy) -> String:
	if is_maxed():
		return "Sua casa ja' esta' no maior tamanho."
	if economy == null or economy.get_coins() < next_cost():
		return "Faltam moedas: a reforma custa %d." % next_cost()
	return ""


## Faz a proxima reforma: cobra, sobe o nivel e avisa quem mostra a casa.
## A primeira e' de graca e fica pronta na hora (TEMPORARIO, ver config).
static func upgrade(economy: Economy, tree: SceneTree = null) -> Dictionary:
	var reason := blocker(economy)
	if not reason.is_empty():
		return {"performed": false, "message": reason}
	var cost := next_cost()
	if cost > 0 and not economy.remove_coins(cost):
		return {"performed": false, "message": "Faltam moedas: a reforma custa %d." % cost}
	GameState.set_house_level(level() + 1)
	if tree != null:
		tree.call_group(VIEWS_GROUP, REFRESH_METHOD)
	return {"performed": true, "message": "Reforma pronta! Sua casa agora e' o nivel %s." % level_name(level())}
