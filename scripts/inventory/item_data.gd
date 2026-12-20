extends RefCounted
## Catalogo de itens do jogo (dados e precos configuraveis).
##
## O inventario guarda apenas ids/quantidades; nomes, icones e valor de venda
## ficam centralizados aqui. Novos itens (sementes, materiais, alimentos,
## rubis...) entram como novas entradas em ITEMS, sem alterar o inventario.
##
## "sell_price": preco unitario de venda na caixa de vendas. Itens sem preco
## (ou com 0) nao podem ser vendidos. "buy_price": preco nas lojas da cidade
## (0 = a loja nao vende). "heal": quanto de vida a pocao devolve ao parceiro.

const CARROT: StringName = &"carrot"
## Semente de cenoura: plantar (a mao ou pelo totem) gasta 1.
const CARROT_SEEDS: StringName = &"carrot_seeds"
## Totem de plantacao: fincado no chao, cria um campo 3x3 (ver farm_totem.gd).
const FARM_TOTEM: StringName = &"farm_totem"
## Pocao: devolve vida ao monstro parceiro (mochila, tela de monstros e batalha).
const POTION: StringName = &"potion"
## Materiais de construcao (2026-12-20): caem de arvores e pedras quebradas.
const WOOD: StringName = &"wood"
const STONE: StringName = &"stone"

const ITEMS := {
	CARROT: {
		"display_name": "Cenoura",
		"icon": "res://assets/farming/harvest_carrot.png",
		"sell_price": 20,
	},
	CARROT_SEEDS: {
		"display_name": "Sementes de cenoura",
		"icon": "res://assets/farming/seeds_carrot.png",
		"sell_price": 0,
		"buy_price": 10,
	},
	FARM_TOTEM: {
		"display_name": "Totem de plantacao",
		"icon": "res://assets/farming/farm_totem_icon.png",
		"sell_price": 0,
		## "usable": a mochila mostra o botao "Usar" para este item.
		"usable": true,
	},
	POTION: {
		"display_name": "Pocao",
		"icon": "res://assets/items/potion.png",
		"sell_price": 0,
		"buy_price": 30,
		"usable": true,
		"heal": 20,
	},
	WOOD: {
		"display_name": "Madeira",
		"icon": "res://assets/items/wood.png",
		"sell_price": 2,
	},
	STONE: {
		"display_name": "Pedra",
		"icon": "res://assets/items/stone.png",
		"sell_price": 1,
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


## True quando a mochila oferece "Usar" para o item (ex.: fincar o totem).
static func is_usable(item_id: StringName) -> bool:
	return bool(_item(item_id).get("usable", false))


static func sell_price(item_id: StringName) -> int:
	return int(_item(item_id).get("sell_price", 0))


## Preco de compra nas lojas da cidade (0 = nao esta a venda).
static func buy_price(item_id: StringName) -> int:
	return int(_item(item_id).get("buy_price", 0))


## Vida que o item devolve ao parceiro (0 = nao cura).
static func heal_amount(item_id: StringName) -> int:
	return int(_item(item_id).get("heal", 0))


static func _item(item_id: StringName) -> Dictionary:
	return ITEMS.get(item_id, {})