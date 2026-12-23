class_name CookingConfig
extends Resource
## Dados da comida (2026-12-23), em res://assets/data/cooking.tres: quanto vale
## comer cru, os pratos do fogao e o prato favorito de cada Lumon. As regras
## (cozinhar, comer, dar) ficam em Cooking; aqui so' ha' consulta, sem depender
## do catalogo de itens (que le esta classe).
##
## Cada prato: "id", "name", "mix" (ingredientes, um por espaco da panela, pode
## repetir), "kitchen" (true = so' na cozinha do Casarao), "energy", "heal",
## "xp", "stat" (atributo do bonus, &"" = nenhum) e "sell".

const PATH := "res://assets/data/cooking.tres"
const ICON_DIR := "res://art/food/sprites/"

## Comida crua: id do item -> Vector2i(energia para voce, vida para o Lumon).
@export var raw: Dictionary = {}
@export var dishes: Array[Dictionary] = []
## O que sai da panela quando a mistura nao e' receita nenhuma.
@export var failed_dish: StringName = &"mush"
## Especie -> prato favorito.
@export var favorites: Dictionary = {}
## Quanto o prato favorito rende (cura, XP e bonus multiplicados).
@export var favorite_multiplier: float = 1.5
## Bonus de atributo dos pratos (0.1 = +10%), ate' dormir.
@export var stat_bonus: float = 0.1
## Espacos da panela.
@export var pan_size: int = 3
## Taverna (2026-12-23): receitas a' venda por dia e o preco de cada uma (o preco
## de venda do prato vezes este fator, arredondado para dezenas).
@export var recipes_per_day: int = 5
@export var recipe_price_factor: float = 4.0

static var _shared: CookingConfig
var _by_id: Dictionary = {}


## A configuracao do jogo (lida uma vez).
static func shared() -> CookingConfig:
	if _shared == null:
		_shared = load(PATH) as CookingConfig
	return _shared


## Prato pelo id ({} se nao for prato).
func dish(id: StringName) -> Dictionary:
	if _by_id.is_empty():
		for entry in dishes:
			_by_id[StringName(entry["id"])] = entry
	return _by_id.get(id, {})


## Ids dos pratos, na ordem (inclui a mistura que deu errado).
func dish_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for entry in dishes:
		out.append(StringName(entry["id"]))
	return out


## Pratos com receita (sem a mistura que deu errado).
func recipe_ids() -> Array[StringName]:
	return dish_ids().filter(func(id: StringName) -> bool: return id != failed_dish)


func is_dish(id: StringName) -> bool:
	return not dish(id).is_empty()


## Da' para comer: colheita crua, coco ou prato.
func is_food(id: StringName) -> bool:
	return is_raw(id) or is_dish(id)


## Vai na panela: tudo o que algum prato usa.
func is_ingredient(id: StringName) -> bool:
	for entry in dishes:
		if id in (entry["mix"] as Array):
			return true
	return false


func energy_of(id: StringName) -> int:
	return roundi(_raw_value(id).x) if is_raw(id) else int(dish(id).get("energy", 0))


func heal_of(id: StringName) -> int:
	return roundi(_raw_value(id).y) if is_raw(id) else int(dish(id).get("heal", 0))


## Comida crua, de qualquer qualidade.
func is_raw(id: StringName) -> bool:
	return raw.has(CropQuality.base_of(id))


## (energia, vida) de comer cru; prata e ouro rendem mais.
func _raw_value(id: StringName) -> Vector2:
	return Vector2(raw[CropQuality.base_of(id)] as Vector2i) * CropQuality.food_factor(CropQuality.quality_of(id))


func xp_of(id: StringName) -> int:
	return int(dish(id).get("xp", 0))


func stat_of(id: StringName) -> StringName:
	return StringName(dish(id).get("stat", &""))


func favorite_of(species: StringName) -> StringName:
	return StringName(favorites.get(species, &""))


## Prato feito com exatamente estes ingredientes, em qualquer ordem (&"" se nenhum).
func match_mix(mix: Array[StringName]) -> StringName:
	for entry in dishes:
		var recipe: Array = entry["mix"]
		if not recipe.is_empty() and recipe.size() == mix.size() and _missing(recipe, mix) == 0:
			return StringName(entry["id"])
	return &""


## True se dois dos tres ingredientes de um prato estao certos (a dica do "quase").
func is_close(mix: Array[StringName]) -> bool:
	for entry in dishes:
		var recipe: Array = entry["mix"]
		if recipe.size() > 2 and _missing(recipe, mix) == 1:
			return true
	return false


## Entrada no catalogo de itens ({} se nao for prato).
func item_entry(id: StringName) -> Dictionary:
	var entry := dish(id)
	if entry.is_empty():
		return {}
	return {"display_name": entry["name"], "icon": "%s%s.png" % [ICON_DIR, id],
		"sell_price": int(entry["sell"]), "usable": true}


## Quantos ingredientes da receita faltam na mistura.
static func _missing(recipe: Array, mix: Array[StringName]) -> int:
	var left := mix.duplicate()
	var missing := 0
	for id: StringName in recipe:
		var at := left.find(id)
		if at < 0:
			missing += 1
		else:
			left.remove_at(at)
	return missing
