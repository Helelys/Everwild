class_name Cooking
extends RefCounted
## Regras da comida (2026-12-23): misturar na panela, comer e dar aos Lumons.
## Os valores vem de CookingConfig; as receitas e os favoritos descobertos e o
## bonus do dia ficam em GameState / LumonInstance. Os paineis so' mostram.

const ItemData := preload("res://scripts/inventory/item_data.gd")
const NEEDS_KITCHEN := "Essa mistura pede a cozinha do Casarão."
const STAT_NAMES := {&"hp": "HP", &"attack": "ATK", &"sp_attack": "ATK SP", &"speed": "SPD",
	&"sp_defense": "DEF SP", &"defense": "DEF"}


## Cozinha a mistura. Uma receita nova fica anotada. Mistura errada vira
## gororoba; a que pede a cozinha, ou sem lugar na mochila, nao gasta nada.
## Devolve {performed, message, dish, discovered}.
static func cook(inventory: Inventory, mix: Array[StringName], in_kitchen: bool) -> Dictionary:
	var config := CookingConfig.shared()
	if mix.is_empty():
		return _failure("Coloque ingredientes na panela.")
	if mix.size() == 1:
		return _failure("Um ingrediente só não dá um prato.")
	if not has_ingredients(inventory, mix):
		return _failure("Faltam ingredientes.")
	var id := config.match_mix(mix)
	if id != &"" and bool(config.dish(id).get("kitchen", false)) and not in_kitchen:
		return _failure(NEEDS_KITCHEN)
	var made := id if id != &"" else config.failed_dish
	var used: Array[Dictionary] = []
	for item: StringName in mix:
		used.append(CropQuality.take(inventory, item))
	if inventory.add_item(made, 1) < 1:
		for taken in used:
			CropQuality.give_back(inventory, taken)
		return _failure("Mochila cheia! Libere um espaço.")
	if id == &"":
		return {"performed": true, "dish": made, "discovered": false,
			"message": "Virou gororoba... mas foi quase!" if config.is_close(mix) else "Virou gororoba. Não combinou."}
	var discovered := GameState.learn_recipe(id)
	return {"performed": true, "dish": made, "discovered": discovered,
		"message": ("Receita nova: %s!" if discovered else "%s na mochila!") % ItemData.display_name(id)}


## True se a mochila tem todos os ingredientes (contando os repetidos). Na
## panela qualquer qualidade serve: as mais baixas vao primeiro.
static func has_ingredients(inventory: Inventory, mix: Array) -> bool:
	for id: StringName in mix:
		if CropQuality.count(inventory, id) < mix.count(id):
			return false
	return true


## Da' 1 comida a um Lumon: cura, XP e bonus ate' dormir; o prato favorito
## rende mais e passa a aparecer na ficha. Sem efeito nenhum, nao gasta.
## Devolve {performed, message, favorite, healed, xp}.
static func feed(inventory: Inventory, member: LumonInstance, id: StringName) -> Dictionary:
	var config := CookingConfig.shared()
	if member == null or member.get_monster() == null or not config.is_food(id) or inventory.get_count(id) < 1:
		return _failure("")
	var who := member.get_display_name()
	if not would_help(member, id):
		return _failure("%s não precisa disso agora." % who)
	inventory.remove_item(id, 1)
	var favorite := config.favorite_of(member.species_id) == id
	var rate := config.favorite_multiplier if favorite else 1.0
	var parts: Array[String] = []
	var stat := config.stat_of(id)
	if stat != &"":
		member.set_meal(stat, config.stat_bonus * rate)
		parts.append("%s +%d%% até dormir" % [STAT_NAMES[stat], roundi(config.stat_bonus * rate * 100.0)])
	var healed := member.heal(roundi(config.heal_of(id) * rate))
	if healed > 0:
		parts.push_front("vida +%d" % healed)
	var gained := GameState.add_member_xp(member, roundi(config.xp_of(id) * rate)) if config.xp_of(id) > 0 else {}
	if int(gained.get("xp", 0)) > 0:
		parts.append("XP +%d" % int(gained["xp"]))
		if int(gained.get("levels", 0)) > 0:
			parts.append("nível %d!" % member.level)
	if favorite:
		GameState.learn_favorite(member.species_id)
	return {"performed": true, "favorite": favorite, "healed": healed, "xp": int(gained.get("xp", 0)),
		"message": "%s: %s" % ["%s adorou, é o favorito" % who if favorite else who, ", ".join(parts)]}


## True se a comida faz algo por este Lumon agora.
static func would_help(member: LumonInstance, id: StringName) -> bool:
	var config := CookingConfig.shared()
	if config.heal_of(id) > 0 and not member.is_hp_full():
		return true
	if config.xp_of(id) > 0 and member.level < LumonProgression.max_level():
		return true
	var stat := config.stat_of(id)
	return stat != &"" and member.meal_stat != stat


## Efeito num Lumon, em uma linha: "Vida +40, ATK +10%".
static func effect_text(id: StringName) -> String:
	var config := CookingConfig.shared()
	var parts: Array[String] = []
	if config.heal_of(id) > 0:
		parts.append("Vida +%d" % config.heal_of(id))
	if config.xp_of(id) > 0:
		parts.append("XP +%d" % config.xp_of(id))
	var stat := config.stat_of(id)
	if stat != &"":
		parts.append("%s +%d%%" % [STAT_NAMES[stat], roundi(config.stat_bonus * 100.0)])
	return ", ".join(parts)


static func _failure(message: String) -> Dictionary:
	return {"performed": false, "message": message, "dish": &"", "discovered": false, "favorite": false}
