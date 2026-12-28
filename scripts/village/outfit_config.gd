class_name OutfitConfig
extends Resource
## Roupas do protagonista (2026-12-27), em assets/data/outfits.tres. As duas
## primeiras sao as da criacao de personagem e ja' vem com o jogador; as outras
## se compram no atelie do Valentim. So' mudam a aparencia. Regras em Wardrobe;
## desenhos em art_src/characters/novo/protagonista.mjs.

const PATH := "res://assets/data/outfits.tres"

## Uma roupa por corpo de PlayerLook.BODY_IDS, na mesma ordem: "id", "name",
## "price" (0 = de todo mundo), "text", "top" e "bottom" (completam "Cor ...",
## ex.: "do casaco").
@export var outfits: Array[Dictionary] = []

static var _shared: OutfitConfig


static func shared() -> OutfitConfig:
	if _shared == null:
		_shared = load(PATH) as OutfitConfig
	return _shared


## Dados da roupa `id` ({} se nao existe).
func outfit(id: StringName) -> Dictionary:
	for entry in outfits:
		if entry["id"] == id:
			return entry
	return {}
