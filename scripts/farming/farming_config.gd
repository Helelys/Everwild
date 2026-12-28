class_name FarmingConfig
extends Resource
## Valores da fazenda (2026-12-23), em res://assets/data/farming.tres: chance e
## valor da colheita prata/ouro, o que cada adubo faz e o pacote de racao. As
## regras ficam em CropQuality (colheita) e Ranch (racao).

const PATH := "res://assets/data/farming.tres"

@export_group("Qualidade")
## Chance de prata (x) e de ouro (y) sem adubo; o resto sai normal.
@export var base_chance: Vector2 = Vector2(0.15, 0.05)
## Item do adubo -> Vector2(chance de prata, chance de ouro).
@export var fertilizers: Dictionary = {}
## Preco de venda em relacao ao da colheita normal.
@export var silver_price: float = 1.25
@export var gold_price: float = 1.5
## Energia e vida de comer cru em relacao a' colheita normal.
@export var silver_food: float = 1.25
@export var gold_food: float = 1.5

@export_group("Irrigadores")
## Item do irrigador -> quantos blocos ele rega em volta, para todos os lados
## (1 = 3x3, 2 = 5x5, 3 = 7x7).
@export var sprinkler_reach: Dictionary = {}

@export_group("Ração")
## Racoes em cada compra do fazendeiro.
@export var feed_pack: int = 5

static var _shared: FarmingConfig


## A configuracao do jogo (lida uma vez).
static func shared() -> FarmingConfig:
	if _shared == null:
		_shared = load(PATH) as FarmingConfig
	return _shared
