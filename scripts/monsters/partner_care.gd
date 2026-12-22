class_name PartnerCare
extends RefCounted
## Cuidados com o monstro parceiro fora da batalha: usar pocao da mochila e a
## cura completa do hospital. A vida fica em GameState (continua de uma batalha
## para a outra); aqui so' ficam as regras e as mensagens, para a mochila, a
## tela de monstros e o hospital usarem o mesmo caminho.

const ItemData := preload("res://scripts/inventory/item_data.gd")


## Usa 1 pocao da mochila no parceiro. Nao gasta a pocao se nao houver efeito.
static func use_potion(inventory: Inventory) -> Dictionary:
	var monster := GameState.get_selected_monster()
	if monster == null:
		return {"performed": false, "message": "Você ainda não tem um Lumon parceiro."}
	if inventory == null or inventory.get_count(ItemData.POTION) <= 0:
		return {"performed": false, "message": "Você não tem poções. Compre no hospital da cidade."}
	if GameState.is_monster_hp_full():
		return {"performed": false, "message": "%s já está com a vida cheia." % monster.display_name}
	inventory.remove_item(ItemData.POTION, 1)
	Achievements.unlock(&"first_potion")
	var healed := GameState.heal_monster(ItemData.heal_amount(ItemData.POTION))
	return {"performed": true, "healed": healed,
		"message": "%s recuperou %d de vida (%d/%d)." % [monster.display_name, healed,
			GameState.get_monster_hp(), GameState.get_monster_max_hp()]}


## Cura completa e gratis (enfermeira do hospital).
static func heal_at_hospital() -> Dictionary:
	var monster := GameState.get_selected_monster()
	if monster == null:
		return {"performed": false, "message": "Você ainda não tem um Lumon parceiro."}
	if GameState.is_monster_hp_full():
		return {"performed": false, "message": "%s já está em plena forma!" % monster.display_name}
	GameState.heal_monster_full()
	return {"performed": true, "message": "%s está curado e pronto para outra!" % monster.display_name}


## "HP 20/35" do parceiro (vazio sem monstro).
static func hp_text() -> String:
	if GameState.get_selected_monster() == null:
		return ""
	return "HP %d/%d" % [GameState.get_monster_hp(), GameState.get_monster_max_hp()]
