extends RefCounted
## Fixture dos validadores antigos (etapas 2, 3, 4 e 6): a fazenda nao tem mais
## lotes prontos (o jogador cria o campo com o totem), mas esses testes conferem
## a mecanica dos lotes numa grade 4x3 a partir de (33, 25). Esta fixture recria
## essa grade em chao normal e poe sementes na mochila ligada ao canteiro, ja'
## que plantar a mao agora gasta 1 semente.

const ItemData := preload("res://scripts/inventory/item_data.gd")

const ORIGIN := Vector2i(33, 25)
const COLUMNS := 4
const ROWS := 3
const SEEDS := 99


static func seed_legacy_grid(field: Node) -> void:
	if field == null:
		return
	for row in ROWS:
		for column in COLUMNS:
			field.call("add_plot", ORIGIN + Vector2i(column, row), false)
	var inventory = field.get("_inventory")
	if inventory != null and inventory.get_count(ItemData.CARROT_SEEDS) < SEEDS:
		inventory.add_item(ItemData.CARROT_SEEDS, SEEDS - inventory.get_count(ItemData.CARROT_SEEDS))
