class_name Gathering
extends RefCounted
## Corte de arvores e quebra de pedras (2026-12-20): regras sem estado de cena.
##
## Uma arvore ou pedra e' reconhecida pela cena de onde veio (tree.tscn,
## rock.tscn...). Os golpes que ela ja' levou ficam como meta no proprio no,
## entao nada precisa ser registrado antes. O que e' quebrado some de vez
## (nao renasce). main.gd chama hit() no impacto do golpe e cria os itens
## que caem (ItemDrop).

const ItemData := preload("res://scripts/inventory/item_data.gd")

const KIND_WOOD: StringName = &"wood"
const KIND_STONE: StringName = &"stone"
const WOOD_SCENES := [
	"res://scenes/world/props/tree.tscn",
	"res://scenes/world/props/tree_big.tscn",
	"res://scenes/world/props/pine.tscn",
]
const STONE_SCENES := [
	"res://scenes/world/props/rock.tscn",
	"res://scenes/world/props/rock_mossy.tscn",
]
const HITS_META: StringName = &"gather_hits"
const BROKEN_META: StringName = &"gather_broken"


## &"wood", &"stone" ou &"" (nao e' coletavel).
static func kind_of(node: Node) -> StringName:
	if node == null or not is_instance_valid(node) or node.has_meta(BROKEN_META):
		return &""
	var path := node.scene_file_path
	if path in WOOD_SCENES:
		return KIND_WOOD
	if path in STONE_SCENES:
		return KIND_STONE
	return &""


## Golpes necessarios para `kind`.
static func hits_needed(kind: StringName, config: GatheringConfig) -> int:
	return maxi(1, config.tree_hits if kind == KIND_WOOD else config.rock_hits)


## Item que cai de `kind` (madeira ou pedra).
static func item_for(kind: StringName) -> StringName:
	return ItemData.WOOD if kind == KIND_WOOD else ItemData.STONE


## Golpes que `node` ja' levou.
static func hits_taken(node: Node) -> int:
	return int(node.get_meta(HITS_META, 0))


## Registra um golpe. Devolve {"kind", "hits", "needed", "broken"}.
static func hit(node: Node, config: GatheringConfig) -> Dictionary:
	var kind := kind_of(node)
	if kind == &"":
		return {"kind": &"", "hits": 0, "needed": 0, "broken": false}
	var hits := hits_taken(node) + 1
	var needed := hits_needed(kind, config)
	node.set_meta(HITS_META, hits)
	var broken := hits >= needed
	if broken:
		node.set_meta(BROKEN_META, true)
	return {"kind": kind, "hits": hits, "needed": needed, "broken": broken}


## Quantos itens caem ao quebrar `kind`.
static func roll_drop_count(kind: StringName, config: GatheringConfig, rng: RandomNumberGenerator) -> int:
	if kind == KIND_WOOD:
		return rng.randi_range(config.wood_min, maxi(config.wood_min, config.wood_max))
	return rng.randi_range(config.stone_min, maxi(config.stone_min, config.stone_max))
