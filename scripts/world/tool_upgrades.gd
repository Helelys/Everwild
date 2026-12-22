class_name ToolUpgrades
extends RefCounted
## Melhorias das ferramentas feitas pelo ferreiro (2026-12-21): nivel de cada
## ferramenta na partida, custo do proximo nivel e a troca. Precos, materiais e
## efeitos ficam em res://assets/data/tool_upgrades.tres (ToolUpgradeConfig).
##
## Cada nivel troca valores de GatheringConfig (golpes, agua, rochedos, alcance):
## gathering() devolve as regras de coleta ja' com as melhorias.

const ItemData := preload("res://scripts/inventory/item_data.gd")

## Uma ferramenta subiu de nivel.
signal upgraded(item_id: StringName, level: int)

var _config: ToolUpgradeConfig
var _levels := {}


func _init(config: ToolUpgradeConfig) -> void:
	_config = config


## Ferramentas que podem ser melhoradas, na ordem do painel.
func tools() -> Array[StringName]:
	var ids: Array[StringName] = []
	for id: StringName in _config.tools:
		ids.append(id)
	return ids


## Nivel atual (0 = como veio do bau).
func level(item_id: StringName) -> int:
	return int(_levels.get(item_id, 0))


func max_level(item_id: StringName) -> int:
	return _steps(item_id).size()


func is_maxed(item_id: StringName) -> bool:
	return level(item_id) >= max_level(item_id)


## Proximo nivel: {"coins", "materials", "effect", "changes"}; {} se nao houver.
func next_step(item_id: StringName) -> Dictionary:
	return {} if is_maxed(item_id) else _steps(item_id)[level(item_id)]


## O que impede a melhoria agora ("" = pode melhorar).
func blocker(item_id: StringName, inventory: Inventory, economy: Economy) -> String:
	if not _config.tools.has(item_id) or inventory == null or economy == null:
		return "Isso eu não sei melhorar."
	if is_maxed(item_id):
		return "Essa já está no nível máximo."
	if inventory.get_count(item_id) <= 0:
		return "Traga a ferramenta na mochila."
	var step := next_step(item_id)
	var missing: Array[String] = []
	for material: StringName in step["materials"]:
		var lack := int(step["materials"][material]) - inventory.get_count(material)
		if lack > 0:
			missing.append("%d %s" % [lack, ItemData.display_name(material)])
	if not missing.is_empty():
		return "Falta: %s." % ", ".join(missing)
	if economy.get_coins() < int(step["coins"]):
		return "Faltam %d moedas." % (int(step["coins"]) - economy.get_coins())
	return ""


## Paga e sobe um nivel. Nada e' gasto quando falta algo.
## Devolve {"performed", "level", "message"}.
func upgrade(item_id: StringName, inventory: Inventory, economy: Economy) -> Dictionary:
	var reason := blocker(item_id, inventory, economy)
	if not reason.is_empty():
		return {"performed": false, "level": level(item_id), "message": reason}
	var step := next_step(item_id)
	if not economy.remove_coins(int(step["coins"])):
		return {"performed": false, "level": level(item_id), "message": "Moedas insuficientes."}
	# O nivel muda antes dos materiais sairem: quem escuta a mochila ja' ve o novo.
	_levels[item_id] = level(item_id) + 1
	for material: StringName in step["materials"]:
		inventory.remove_item(material, int(step["materials"][material]))
	upgraded.emit(item_id, level(item_id))
	return {"performed": true, "level": level(item_id),
		"message": "%s subiu de nível! %s." % [ItemData.display_name(item_id), step["effect"]]}


## Regras de coleta com as melhorias aplicadas (copia; `base` nao muda).
func gathering(base: GatheringConfig) -> GatheringConfig:
	var result := base.duplicate() as GatheringConfig
	for item_id: StringName in _levels:
		var steps := _steps(item_id)
		for i in level(item_id):
			var changes: Dictionary = steps[i]["changes"]
			for property: StringName in changes:
				result.set(property, changes[property])
	return result


func _steps(item_id: StringName) -> Array:
	return _config.tools.get(item_id, [])


## Niveis das ferramentas para o jogo salvo.
func to_save() -> Dictionary:
	var out := {}
	for id: StringName in _levels:
		out[String(id)] = int(_levels[id])
	return out


func load_save(data: Dictionary) -> void:
	_levels.clear()
	for id: Variant in data:
		_levels[StringName(str(id))] = clampi(int(data[id]), 0, max_level(StringName(str(id))))
