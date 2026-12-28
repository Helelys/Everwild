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
## Totens sem lotes (2026-12-28, WorkTotem): escavacao (Pedra) e batalha (Fogo).
const TOTEM_DIG: StringName = &"totem_dig"
const TOTEM_BATTLE: StringName = &"totem_battle"
const TOTEMS: Array[StringName] = [FARM_TOTEM, TOTEM_DIG, TOTEM_BATTLE]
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
## Presentes (2026-12-27): o Lauro vende; quem gosta do que fica em VillagerData.
const VINYL: StringName = &"vinyl"
const COFFEE: StringName = &"coffee"
const TEA: StringName = &"tea"
const CANDY: StringName = &"candy"
const HONEY: StringName = &"honey"
const FABRIC: StringName = &"fabric"
const PEARL: StringName = &"pearl"
const SHELL: StringName = &"shell"
const ROPE: StringName = &"rope"
const SKETCH_KIT: StringName = &"sketch_kit"
const HARMONICA: StringName = &"harmonica"
const PINK_FLOWERS: StringName = &"pink_flowers"
const WINE: StringName = &"wine"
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

## Icones (2026-12-26): um por item, com o nome do item (art_src/scenery/icons.mjs).
const ICON_DIR := "res://art/icons/"

const ITEMS := {
	CARROT: {
		"display_name": "Cenoura",
		"sell_price": 45,
	},
	CARROT_SEEDS: {
		"display_name": "Sementes de cenoura",
		"sell_price": 0,
		"buy_price": 10,
	},
	FARM_TOTEM: {
		"display_name": "Totem de plantação",
		"sell_price": 0,
		"buy_price": 600,
		## "usable": a mochila mostra o botao "Usar" para este item.
		"usable": true,
	},
	TOTEM_DIG: {
		"display_name": "Totem de escavação",
		"sell_price": 0,
		"usable": true,
	},
	TOTEM_BATTLE: {
		"display_name": "Totem de batalha",
		"sell_price": 0,
		"usable": true,
	},
	FERTILIZER: {
		"display_name": "Adubo simples",
		"sell_price": 0,
		"usable": true,
	},
	FERTILIZER_RICH: {
		"display_name": "Adubo forte",
		"sell_price": 0,
		"buy_price": 40,
		"usable": true,
	},
	FEED: {
		"display_name": "Ração",
		"sell_price": 0,
		"buy_price": 10,
	},
	COCONUT: {
		"display_name": "Coco",
		"sell_price": 8,
		"usable": true,
	},
	HAXE_EGG: {
		"display_name": "Ovo de Haxe",
		"sell_price": 50,
	},
	TERRABELL_MILK: {
		"display_name": "Leite de Terrabell",
		"sell_price": 100,
	},
	POTION: {
		"display_name": "Poção",
		"sell_price": 0,
		"buy_price": 30,
		"usable": true,
		"heal": 20,
	},
	WOOD: {
		"display_name": "Madeira",
		"sell_price": 2,
	},
	STONE: {
		"display_name": "Pedra",
		"sell_price": 1,
	},
	COPPER_ORE: {
		"display_name": "Cobre",
		"sell_price": 8,
		"buy_price": 40,
	},
	EMERALD_ORE: {
		"display_name": "Esmeralda",
		"sell_price": 25,
		"buy_price": 120,
	},
	OBSIDIAN_ORE: {
		"display_name": "Obsidiana",
		"sell_price": 25,
		"buy_price": 120,
	},
	VINYL: {
		"display_name": "Disco de rock",
		"sell_price": 0,
		"buy_price": 80,
	},
	COFFEE: {
		"display_name": "Café",
		"sell_price": 0,
		"buy_price": 25,
	},
	TEA: {
		"display_name": "Chá",
		"sell_price": 0,
		"buy_price": 20,
	},
	CANDY: {
		"display_name": "Doces",
		"sell_price": 0,
		"buy_price": 30,
	},
	HONEY: {
		"display_name": "Mel",
		"sell_price": 0,
		"buy_price": 40,
	},
	FABRIC: {
		"display_name": "Tecido",
		"sell_price": 0,
		"buy_price": 60,
	},
	PEARL: {
		"display_name": "Pérola",
		"sell_price": 0,
		"buy_price": 150,
	},
	SHELL: {
		"display_name": "Concha",
		"sell_price": 0,
		"buy_price": 20,
	},
	ROPE: {
		"display_name": "Corda",
		"sell_price": 0,
		"buy_price": 25,
	},
	SKETCH_KIT: {
		"display_name": "Lápis e papel",
		"sell_price": 0,
		"buy_price": 35,
	},
	HARMONICA: {
		"display_name": "Gaita",
		"sell_price": 0,
		"buy_price": 90,
	},
	PINK_FLOWERS: {
		"display_name": "Flores rosas",
		"sell_price": 0,
		"buy_price": 20,
	},
	WINE: {
		"display_name": "Vinho",
		"sell_price": 0,
		"buy_price": 40,
	},
	## "tool": acao da ferramenta (ver ToolSwing); "stack": maximo por espaco.
	AXE: {
		"display_name": "Machado",
		"sell_price": 0,
		"tool": &"axe",
		"stack": 1,
	},
	PICKAXE: {
		"display_name": "Picareta",
		"sell_price": 0,
		"tool": &"pickaxe",
		"stack": 1,
	},
	WATERING_CAN: {
		"display_name": "Regador",
		"sell_price": 0,
		"tool": &"watering_can",
		"stack": 1,
	},
	HOE: {
		"display_name": "Enxada",
		"sell_price": 0,
		"tool": &"hoe",
		"stack": 1,
	},
	SICKLE: {
		"display_name": "Foice",
		"sell_price": 0,
		"tool": &"sickle",
		"stack": 1,
	},
	FISHING_ROD: {
		"display_name": "Vara de pesca",
		"sell_price": 0,
		"tool": &"fishing_rod",
		"stack": 1,
	},
}

## Presentes a venda na loja do Lauro, na ordem da lista.
const GIFTS: Array[StringName] = [VINYL, COFFEE, TEA, CANDY, HONEY, FABRIC, PEARL, SHELL, ROPE, SKETCH_KIT, HARMONICA, PINK_FLOWERS, WINE]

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
	return "%s%s.png" % [ICON_DIR, item_id] if has_item(item_id) else ""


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