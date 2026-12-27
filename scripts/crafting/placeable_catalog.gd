class_name PlaceableCatalog
extends RefCounted
## Itens que saem da mochila para o chao (2026-12-21): baus, bancadas de
## trabalho, a semente de arvore e os irrigadores (2026-12-22). Tambem sao itens do inventario (item_data.gd
## junta este catalogo ao dele). Quem coloca e recolhe e' o PlaceablePlacer; os
## precos em materiais ficam em assets/data/crafting.tres.

const KIND_CHEST: StringName = &"chest"
const KIND_WORKBENCH: StringName = &"workbench"
const KIND_SAPLING: StringName = &"sapling"
const KIND_SPRINKLER: StringName = &"sprinkler"
## Planta de predio (2026-12-22): vira obra na fazenda (Ranch, RanchYard).
const KIND_BUILDING: StringName = &"building"
## Caminho de pedra (2026-12-23): chao da fazenda, da' para andar por cima.
const KIND_PATH: StringName = &"path"
const PATH_DIR := "res://art/paths/"
## Desenho dos irrigadores (o mesmo serve de icone).
const SPRINKLER_DIR := "res://art/sprinklers/sprites/"

const TREE_SEED: StringName = &"tree_seed"
const DIR := "res://assets/objects/crafting/"
const SCENES := {
	KIND_CHEST: "res://scenes/objects/chest.tscn",
	KIND_WORKBENCH: "res://scenes/objects/workbench.tscn",
	KIND_SAPLING: "res://scenes/world/props/sapling.tscn",
	KIND_SPRINKLER: "res://scenes/objects/sprinkler.tscn",
	KIND_PATH: "res://scenes/objects/stone_path.tscn",
}
## Casas da grade ocupadas por tipo (largura x altura).
const CELLS := {KIND_CHEST: Vector2i(1, 1), KIND_WORKBENCH: Vector2i(2, 1), KIND_SAPLING: Vector2i(1, 1),
	KIND_SPRINKLER: Vector2i(1, 1), KIND_PATH: Vector2i(1, 1)}
## Desenho no chao em pixel fino (2026-12-26); na mochila fica o icone.
const FINE_ART := {
	&"chest_wood": "res://art/farm/chests/chest_wood.png",
	&"chest_stone": "res://art/farm/chests/chest_stone.png",
	&"chest_copper": "res://art/farm/chests/chest_copper.png",
	&"chest_emerald": "res://art/farm/chests/chest_emerald.png",
	&"chest_obsidian": "res://art/farm/chests/chest_obsidian.png",
	&"workbench_wood": "res://art/farm/benches/workbench_wood.png",
	&"workbench_stone": "res://art/farm/benches/workbench_stone.png",
	&"workbench_copper": "res://art/farm/benches/workbench_copper.png",
	&"workbench_emerald": "res://art/farm/benches/workbench_emerald.png",
	&"workbench_obsidian": "res://art/farm/benches/workbench_obsidian.png",
	TREE_SEED: "res://art/farm/props/sapling.png",
	&"sprinkler_copper": "res://art/farm/tools/sprinkler_copper.png",
	&"sprinkler_emerald": "res://art/farm/tools/sprinkler_emerald.png",
	&"sprinkler_obsidian": "res://art/farm/tools/sprinkler_obsidian.png",
}
## Quadros lado a lado no desenho (bau fechado/aberto; muda em tres fases).
const FRAMES := {KIND_CHEST: 2, KIND_WORKBENCH: 1, KIND_SAPLING: 3, KIND_SPRINKLER: 1}

const NAMES := {
	&"chest_wood": "Baú de madeira", &"chest_stone": "Baú de pedra", &"chest_copper": "Baú de cobre",
	&"chest_emerald": "Baú de esmeralda", &"chest_obsidian": "Baú de obsidiana",
	&"workbench_wood": "Bancada de trabalho", &"workbench_stone": "Bancada de pedra",
	&"workbench_copper": "Bancada de cobre", &"workbench_emerald": "Bancada de esmeralda",
	&"workbench_obsidian": "Bancada de obsidiana", TREE_SEED: "Semente de árvore",
	&"sprinkler_copper": "Irrigador de cobre", &"sprinkler_emerald": "Irrigador de esmeralda",
	&"sprinkler_obsidian": "Irrigador de obsidiana",
	&"plan_coop": "Planta do galinheiro", &"plan_barn": "Planta do celeiro",
	&"path_stone_1": "Caminho de pedra redonda",
	&"path_stone_2": "Caminho de pedra miúda",
	&"path_stone_3": "Caminho de lajes",
	&"path_stone_4": "Caminho com musgo",
	&"path_stone_5": "Caminho de seixos",
	&"path_stone_6": "Caminho antigo",
}

## So' o mascate da praca vende (VillageConfig.vendor_stock).
const BUY_PRICES := {&"sprinkler_obsidian": 1500}


static func ids() -> Array:
	return NAMES.keys()


static func has_placeable(id: StringName) -> bool:
	return NAMES.has(id)


static func kind_of(id: StringName) -> StringName:
	if not NAMES.has(id):
		return &""
	if id == TREE_SEED:
		return KIND_SAPLING
	if String(id).begins_with("sprinkler_"):
		return KIND_SPRINKLER
	if String(id).begins_with("path_"):
		return KIND_PATH
	if Ranch.house_of_plan(id) != &"":
		return KIND_BUILDING
	return KIND_CHEST if String(id).begins_with("chest_") else KIND_WORKBENCH


## Entrada no formato de ItemData.ITEMS ({} se nao existir).
static func item(id: StringName) -> Dictionary:
	if not NAMES.has(id):
		return {}
	return {"display_name": NAMES[id], "sell_price": 0, "buy_price": int(BUY_PRICES.get(id, 0)), "usable": true}


static func texture(id: StringName) -> Texture2D:
	if kind_of(id) == KIND_PATH:
		return load("%s%s.png" % [PATH_DIR, id]) as Texture2D
	if kind_of(id) == KIND_SPRINKLER:
		return load("%s%s.png" % [SPRINKLER_DIR, id]) as Texture2D
	if kind_of(id) == KIND_BUILDING:
		return Ranch.config(Ranch.house_of_plan(id)).exterior
	return load("res://assets/environment/props/sapling.png" if id == TREE_SEED else "%s%s.png" % [DIR, id]) as Texture2D


static func cells(id: StringName) -> Vector2i:
	if kind_of(id) == KIND_BUILDING:
		return Ranch.config(Ranch.house_of_plan(id)).cells
	return CELLS[kind_of(id)]


## Area do chao (casas inteiras), relativa a base do objeto.
static func footprint(id: StringName) -> Rect2:
	var size := Vector2(cells(id) * PlacementGrid.CELL)
	return Rect2(Vector2(-size.x * 0.5, -size.y), size)


## Veste um Sprite2D com o objeto (tambem usado pela previa).
static func dress_sprite(sprite: Sprite2D, id: StringName) -> void:
	# O desenho do caminho tem 2x2 casas: a previa mostra uma casa so'.
	sprite.texture = load("%s%s_icon.png" % [PATH_DIR, id]) as Texture2D if kind_of(id) == KIND_PATH else texture(id)
	sprite.scale = Vector2.ONE
	if FINE_ART.has(id):
		sprite.texture = load(FINE_ART[id]) as Texture2D
		sprite.scale = FineSprite.SCALE
	sprite.hframes = FRAMES.get(kind_of(id), 1)
	sprite.frame = 0
	sprite.offset = Vector2(0, -sprite.texture.get_height() * 0.5)
	if kind_of(id) == KIND_BUILDING:
		# A fileira da frente fica livre: o predio comeca uma casa acima.
		sprite.scale = FineSprite.SCALE
		sprite.offset.y += (1.0 - RanchYard.FRONT.y) / sprite.scale.y
