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
##
## Os moveis tambem sao itens, mas vem do FurnitureCatalog; baus, bancadas e a
## semente de arvore vem do PlaceableCatalog; colheitas e sementes das culturas
## novas (2026-12-22) vem do CropData (a cenoura continua aqui em ITEMS); pratos
## e o valor de comer cru vem do CookingConfig (2026-12-23).

const CropData := preload("res://scripts/farming/crop_data.gd")

const CARROT: StringName = &"carrot"
## Semente de cenoura: plantar (a mao ou pelo totem) gasta 1.
const CARROT_SEEDS: StringName = &"carrot_seeds"
## Totem de plantacao: feito na bancada; fincado no chao, cria um campo 5x5 (ver farm_totem.gd).
const FARM_TOTEM: StringName = &"farm_totem"
## Adubos (2026-12-23): na barra, F num lote arado e vazio. O simples sai da
## bancada; o forte, da venda do Lauro. Efeito em FarmingConfig.
const FERTILIZER: StringName = &"fertilizer"
const FERTILIZER_RICH: StringName = &"fertilizer_rich"
## Racao dos Lumons de criacao: vai nos cochos (Ranch).
const FEED: StringName = &"feed"
## Pocao: devolve vida ao monstro parceiro (mochila, tela de monstros e batalha).
const POTION: StringName = &"potion"
## Coco (2026-12-22): cai dos coqueiros da praia; usar na mochila devolve energia.
const COCONUT: StringName = &"coconut"
## Ovo de Haxe (2026-12-22): um por Haxe a cada manha, nos ninhos do galinheiro.
const HAXE_EGG: StringName = &"haxe_egg"
## Leite de Terrabell (2026-12-22): um por Terrabell a cada manha, no celeiro.
const TERRABELL_MILK: StringName = &"terrabell_milk"
## Materiais de construcao (2026-12-20): caem de arvores e pedras quebradas.
const WOOD: StringName = &"wood"
const STONE: StringName = &"stone"
## Minerios (2026-12-21): o ferreiro pede nas melhorias. So' virao das cavernas,
## que ainda nao existem; por enquanto nada no jogo os entrega.
const COPPER_ORE: StringName = &"copper_ore"
const EMERALD_ORE: StringName = &"emerald_ore"
const OBSIDIAN_ORE: StringName = &"obsidian_ore"
## Ferramentas (2026-12-20): ficam no bau da cabana; usadas pela barra com F.
## Machado so' corta arvores, picareta so' quebra pedras, regador so' rega,
## enxada so' ara o chao e foice so' colhe.
const AXE: StringName = &"axe"
const PICKAXE: StringName = &"pickaxe"
const WATERING_CAN: StringName = &"watering_can"
const HOE: StringName = &"hoe"
const SICKLE: StringName = &"sickle"
## Vara de pesca (2026-12-23): presente do Anselmo; F de frente para a agua.
const FISHING_ROD: StringName = &"fishing_rod"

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
		"display_name": "Totem de plantação",
		"icon": "res://assets/farming/farm_totem_icon.png",
		"sell_price": 0,
		"buy_price": 600,
		## "usable": a mochila mostra o botao "Usar" para este item.
		"usable": true,
	},
	FERTILIZER: {
		"display_name": "Adubo simples",
		"icon": "res://art/farming/sprites/fertilizer.png",
		"sell_price": 0,
		"usable": true,
	},
	FERTILIZER_RICH: {
		"display_name": "Adubo forte",
		"icon": "res://art/farming/sprites/fertilizer_rich.png",
		"sell_price": 0,
		"buy_price": 40,
		"usable": true,
	},
	FEED: {
		"display_name": "Ração",
		"icon": "res://art/farming/sprites/feed.png",
		"sell_price": 0,
		"buy_price": 10,
	},
	COCONUT: {
		"display_name": "Coco",
		"icon": "res://art/beach/coconut.png",
		"sell_price": 8,
		"usable": true,
	},
	HAXE_EGG: {
		"display_name": "Ovo de Haxe",
		"icon": "res://art/coop/sprites/egg.png",
		"sell_price": 25,
	},
	TERRABELL_MILK: {
		"display_name": "Leite de Terrabell",
		"icon": "res://art/barn/sprites/milk.png",
		"sell_price": 45,
	},
	POTION: {
		"display_name": "Poção",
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
	COPPER_ORE: {
		"display_name": "Cobre",
		"icon": "res://assets/items/copper_ore.png",
		"sell_price": 8,
		"buy_price": 40,
	},
	EMERALD_ORE: {
		"display_name": "Esmeralda",
		"icon": "res://assets/items/emerald_ore.png",
		"sell_price": 25,
		"buy_price": 120,
	},
	OBSIDIAN_ORE: {
		"display_name": "Obsidiana",
		"icon": "res://assets/items/obsidian_ore.png",
		"sell_price": 25,
		"buy_price": 120,
	},
	## "tool": acao da ferramenta (ver ToolSwing); "stack": maximo por espaco.
	AXE: {
		"display_name": "Machado",
		"icon": "res://assets/items/axe.png",
		"sell_price": 0,
		"tool": &"axe",
		"stack": 1,
	},
	PICKAXE: {
		"display_name": "Picareta",
		"icon": "res://assets/items/pickaxe.png",
		"sell_price": 0,
		"tool": &"pickaxe",
		"stack": 1,
	},
	WATERING_CAN: {
		"display_name": "Regador",
		"icon": "res://assets/items/watering_can.png",
		"sell_price": 0,
		"tool": &"watering_can",
		"stack": 1,
	},
	HOE: {
		"display_name": "Enxada",
		"icon": "res://assets/items/hoe.png",
		"sell_price": 0,
		"tool": &"hoe",
		"stack": 1,
	},
	SICKLE: {
		"display_name": "Foice",
		"icon": "res://assets/items/sickle.png",
		"sell_price": 0,
		"tool": &"sickle",
		"stack": 1,
	},
	FISHING_ROD: {
		"display_name": "Vara de pesca",
		"icon": "res://art/fishing/sprites/fishing_rod.png",
		"sell_price": 0,
		"tool": &"fishing_rod",
		"stack": 1,
	},
}

## Pilha maxima padrao (itens sem "stack").
const DEFAULT_STACK := 99


static func has_item(item_id: StringName) -> bool:
	return ITEMS.has(item_id) or not CropData.item_entry(item_id).is_empty() or FurnitureCatalog.has_piece(item_id) \
		or not FishingConfig.shared().item_entry(item_id).is_empty() or CookingConfig.shared().is_dish(item_id) or PlaceableCatalog.has_placeable(item_id)


## Ids na ordem de configuracao (usada pela interface).
static func item_ids() -> Array:
	var crops: Array = []
	for crop: StringName in CropData.ids():
		for id: StringName in [crop, CropQuality.item_for(crop, CropQuality.SILVER),
				CropQuality.item_for(crop, CropQuality.GOLD), CropData.seed_item(crop)]:
			if not ITEMS.has(id):
				crops.append(id)
	for fish in FishingConfig.shared().ids():
		for quality in CropQuality.ALL:
			crops.append(CropQuality.item_for(fish, quality))
	return ITEMS.keys() + crops + CookingConfig.shared().dish_ids() + PlaceableCatalog.ids() + FurnitureCatalog.ids()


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
	return bool(_item(item_id).get("usable", false)) or CookingConfig.shared().is_food(item_id)


## Acao de ferramenta do item (&"" se nao for ferramenta).
static func tool_of(item_id: StringName) -> StringName:
	return StringName(_item(item_id).get("tool", &""))


## Quantos deste item cabem num espaco da mochila (ferramentas: 1).
static func max_stack(item_id: StringName) -> int:
	return int(_item(item_id).get("stack", DEFAULT_STACK))


static func sell_price(item_id: StringName) -> int:
	return int(_item(item_id).get("sell_price", 0))


## Preco de compra nas lojas da cidade (0 = nao esta a venda).
static func buy_price(item_id: StringName) -> int:
	return int(_item(item_id).get("buy_price", 0))


## Energia que o item devolve ao jogador quando usado (0 = nenhuma).
static func energy_amount(item_id: StringName) -> int:
	return CookingConfig.shared().energy_of(item_id)


## Vida que o item devolve ao parceiro (0 = nao cura).
static func heal_amount(item_id: StringName) -> int:
	return int(_item(item_id).get("heal", 0))


static func _item(item_id: StringName) -> Dictionary:
	if ITEMS.has(item_id):
		return ITEMS[item_id]
	var crop := CropData.item_entry(item_id)
	if not crop.is_empty():
		return crop
	var fish := FishingConfig.shared().item_entry(item_id)
	if not fish.is_empty():
		return fish
	var dish := CookingConfig.shared().item_entry(item_id)
	if not dish.is_empty():
		return dish
	if PlaceableCatalog.has_placeable(item_id):
		return PlaceableCatalog.item(item_id)
	return FurnitureCatalog.item(item_id)