class_name Gathering
extends RefCounted
## Corte de arvores e quebra de pedras (2026-12-20): regras sem estado de cena.
##
## Uma arvore ou pedra e' reconhecida pela cena de onde veio (tree.tscn,
## rock.tscn...). Os golpes que ela ja' levou ficam como meta no proprio no,
## entao nada precisa ser registrado antes. O que e' quebrado some de vez
## (nao renasce). main.gd chama hit() no impacto do golpe e cria os itens
## que caem (ItemDrop).
##
## Pedras (2026-12-21): a linha da pedra (WorldRock.row) decide a regra.
## Linhas 1 (pedrinha), 2 e 3 quebram com a picareta; 4 e 5 so' com a picareta no nivel maximo do ferreiro.

const ItemData := preload("res://scripts/inventory/item_data.gd")

const KIND_WOOD: StringName = &"wood"
const KIND_STONE: StringName = &"stone"
## Arbusto (2026-12-28): o machado quebra na fazenda e nao cai nada.
const KIND_BUSH: StringName = &"bush"
const WOOD_SCENES := [
	"res://scenes/world/props/tree.tscn",
	"res://scenes/world/props/tree_big.tscn",
	"res://scenes/world/props/pine.tscn",
]
const STONE_SCENES := [
	"res://scenes/world/props/rock.tscn",
	"res://scenes/world/props/rock_mossy.tscn",
]
const BUSH_SCENE := "res://scenes/world/props/bush.tscn"
const HITS_META: StringName = &"gather_hits"
const BROKEN_META: StringName = &"gather_broken"


## &"wood", &"stone", &"bush" ou &"" (nao e' coletavel).
static func kind_of(node: Node) -> StringName:
	if node == null or not is_instance_valid(node) or node.has_meta(BROKEN_META):
		return &""
	var path := node.scene_file_path
	if path in WOOD_SCENES:
		return KIND_WOOD
	if path in STONE_SCENES:
		return KIND_STONE
	if path == BUSH_SCENE:
		return KIND_BUSH
	return &""


## Linha da pedra (1 a 5); 0 se nao for pedra.
static func rock_row(node: Node) -> int:
	return (node as WorldRock).row if node is WorldRock else 0


## Pedrinha (linha 1): quebra com a picareta tambem fora da fazenda.
static func is_pebble(node: Node) -> bool:
	return rock_row(node) == 1


## Rochedo duro demais: so' quebra se `config` ja' tiver a melhoria.
static func is_unbreakable(node: Node, config: GatheringConfig = null) -> bool:
	return rock_row(node) >= 4 and (config == null or not config.boulders_breakable)


## Golpes necessarios para quebrar `node`.
static func hits_needed(node: Node, config: GatheringConfig) -> int:
	if node.scene_file_path == BUSH_SCENE:
		return maxi(1, config.bush_hits)
	match rock_row(node):
		0:
			return maxi(1, config.tree_hits)
		1:
			return maxi(1, config.pebble_hits)
		3:
			return maxi(1, config.medium_rock_hits)
		4:
			return maxi(1, config.boulder_hits)
		5:
			return maxi(1, config.huge_boulder_hits)
	return maxi(1, config.small_rock_hits)


## Item que cai de `kind` (madeira ou pedra).
static func item_for(kind: StringName) -> StringName:
	return ItemData.WOOD if kind == KIND_WOOD else ItemData.STONE


## Minerio de cada mineral da caverna.
const ORE_ITEMS := {
	&"copper": ItemData.COPPER_ORE,
	&"emerald": ItemData.EMERALD_ORE,
	&"obsidian": ItemData.OBSIDIAN_ORE,
}


## Item que cai de `node`: o minerio dele, se for pedra de minerio; senao
## madeira ou pedra (item_for).
static func drop_item(node: Node, kind: StringName) -> StringName:
	if node is WorldRock and (node as WorldRock).ore != &"":
		return ORE_ITEMS.get((node as WorldRock).ore, ItemData.STONE)
	return item_for(kind)


## Golpes que `node` ja' levou.
static func hits_taken(node: Node) -> int:
	return int(node.get_meta(HITS_META, 0))


## Registra um golpe. Devolve {"kind", "hits", "needed", "broken"}. Rochedos
## (is_unbreakable) nao acumulam golpes nem quebram.
static func hit(node: Node, config: GatheringConfig) -> Dictionary:
	var kind := kind_of(node)
	if kind == &"":
		return {"kind": &"", "hits": 0, "needed": 0, "broken": false}
	if is_unbreakable(node, config):
		return {"kind": kind, "hits": 0, "needed": 0, "broken": false}
	var hits := hits_taken(node) + 1
	var needed := hits_needed(node, config)
	node.set_meta(HITS_META, hits)
	var broken := hits >= needed
	if broken:
		node.set_meta(BROKEN_META, true)
	return {"kind": kind, "hits": hits, "needed": needed, "broken": broken}


## Quantos itens caem ao quebrar `node`.
static func roll_drop_count(node: Node, config: GatheringConfig, rng: RandomNumberGenerator) -> int:
	if node.scene_file_path == BUSH_SCENE:
		return 0
	if node is WorldRock and (node as WorldRock).ore != &"":
		match rock_row(node):
			2:
				return config.ore_small_drop
			3:
				return config.ore_medium_drop
			4:
				return config.ore_large_drop
		return config.ore_giant_drop
	match rock_row(node):
		0:
			return rng.randi_range(config.wood_min, maxi(config.wood_min, config.wood_max))
		1:
			return config.pebble_stone
		2:
			return config.small_rock_stone
		3:
			return config.medium_rock_stone
		4:
			return config.boulder_stone
		5:
			return config.huge_boulder_stone
	return 0
