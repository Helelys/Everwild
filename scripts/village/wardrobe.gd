class_name Wardrobe
extends RefCounted
## Guarda-roupa do protagonista (2026-12-27): o que ja' e' dele, a compra no
## atelie e a troca. As roupas compradas ficam em GameState, pelo id; a que esta'
## no corpo, em PlayerProfile.look.

const NO_COINS := "Faltam moedas."
const OWNED := "Essa já é sua."


static func ids() -> Array[StringName]:
	return PlayerLook.BODY_IDS


static func price(id: StringName) -> int:
	return int(OutfitConfig.shared().outfit(id).get("price", 0))


## True se a roupa e' do jogador (as do comeco sao sempre).
static func owns(id: StringName) -> bool:
	return ids().has(id) and (ids().find(id) < PlayerLook.STARTER_BODIES or GameState.has_outfit(id))


## Por que nao da' para comprar agora ("" = pode).
static func blocker(id: StringName, economy: Economy) -> String:
	if owns(id):
		return OWNED
	if economy == null or economy.get_coins() < price(id):
		return NO_COINS
	return ""


## Compra a roupa. {performed, message}.
static func buy(id: StringName, economy: Economy) -> Dictionary:
	var reason := blocker(id, economy) if ids().has(id) else "Essa roupa não existe."
	if not reason.is_empty():
		return {"performed": false, "message": reason}
	economy.remove_coins(price(id))
	GameState.add_outfit(id)
	return {"performed": true, "message": "%s: agora é sua!" % OutfitConfig.shared().outfit(id)["name"]}


## Veste a roupa e as cores de `look`. Pele e cabelo ficam como estao.
static func wear(look: PlayerLook) -> bool:
	if not owns(ids()[look.body]):
		return false
	var worn := PlayerProfile.look
	worn.body = look.body
	for group: StringName in PlayerLook.CLOTHES_GROUPS:
		worn.colors[group] = look.colors[group]
	return true


## True se `look` e' o que o jogador esta' vestindo.
static func is_worn(look: PlayerLook) -> bool:
	return look.to_dict() == PlayerProfile.look.to_dict()
