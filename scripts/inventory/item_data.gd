extends RefCounted
## Catalogo de itens do jogo (dados e precos configuraveis).
##
## O inventario guarda apenas ids/quantidades; nomes, icones e valor de venda
## ficam centralizados aqui. Novos itens (sementes, materiais, alimentos,
## rubis...) entram como novas entradas em ITEMS, sem alterar o inventario.
##
## "sell_price": preco unitario de venda na caixa de vendas. Itens sem preco
## (ou com 0) nao podem ser vendidos.

const CARROT: StringName = &"carrot"

const ITEMS := {
	CARROT: {
		"display_name": "Cenoura",
		"icon": "res://assets/farming/harvest_carrot.png",
		"sell_price": 20,
	},
}


static func has_item(item_id: StringName) -> bool:
	return ITEMS.has(item_id)


## Ids na ordem de configuracao (usada pela interface).
static func item_ids() -> Array:
	return ITEMS.keys()


static func display_name(item_id: StringName) -> String:
	return _item(item_id).get("display_name", "Item")


static func icon_path(item_id: StringName) -> String:
	return _item(item_id).get("icon", "")


static func icon(item_id: StringName) -> Texture2D:
	var path: String = icon_path(item_id)
	if path.is_empty():
		return null
	return load(path) as Texture2D


static func sell_price(item_id: StringName) -> int:
	return int(_item(item_id).get("sell_price", 0))


static func _item(item_id: StringName) -> Dictionary:
	return ITEMS.get(item_id, {})