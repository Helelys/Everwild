class_name PartnerCare
extends RefCounted
## Cuidados com o monstro parceiro fora da batalha: usar pocao da mochila e a
## cura completa do hospital. A vida fica em GameState (continua de uma batalha
## para a outra); aqui so' ficam as regras e as mensagens, para a mochila, a
## tela de monstros e o hospital usarem o mesmo caminho.

const ItemData := preload("res://scripts/inventory/item_data.gd")


## Usa 1 pocao da mochila num Lumon da equipe (padrao: o parceiro). Nao gasta
## a pocao se nao houver efeito.
static func use_potion(inventory: Inventory, member: LumonInstance = null) -> Dictionary:
	if member == null:
		member = GameState.get_lead()
	if member == null or member.get_monster() == null:
		return {"performed": false, "message": "Você ainda não tem um Lumon parceiro."}
	var monster := member.get_monster()
	if inventory == null or inventory.get_count(ItemData.POTION) <= 0:
		return {"performed": false, "message": "Você não tem poções. Compre no hospital da cidade."}
	if member.is_hp_full():
		return {"performed": false, "message": "%s já está com a vida cheia." % monster.display_name}
	inventory.remove_item(ItemData.POTION, 1)
	Achievements.unlock(&"first_potion")
	var healed := member.heal(ItemData.heal_amount(ItemData.POTION))
	return {"performed": true, "healed": healed,
		"message": "%s recuperou %d de vida (%d/%d)." % [monster.display_name, healed,
			member.get_hp(), member.get_max_hp()]}


## Quantos Lumons (equipe e guardados no computador) estao sem a vida cheia.
static func wounded() -> int:
	return (GameState.get_team() + GameState.get_reserve()).filter(func(m: LumonInstance) -> bool: return not m.is_hp_full()).size()


## Cura completa e gratis (enfermeira do hospital): a equipe e os guardados.
static func heal_at_hospital() -> Dictionary:
	var monster := GameState.get_selected_monster()
	if monster == null:
		return {"performed": false, "message": "Você ainda não tem um Lumon parceiro."}
	var many := GameState.get_team().size() + GameState.get_reserve().size() > 1
	if wounded() == 0:
		return {"performed": false, "message": "Todos os seus Lumons já estão em plena forma!" if many
			else "%s já está em plena forma!" % monster.display_name}
	GameState.heal_monster_full()
	return {"performed": true, "message": "Todos os seus Lumons estão curados!" if many
		else "%s está curado e pronto para outra!" % monster.display_name}


## "HP 20/35" do parceiro (vazio sem monstro).
static func hp_text() -> String:
	if GameState.get_selected_monster() == null:
		return ""
	return "HP %d/%d" % [GameState.get_monster_hp(), GameState.get_monster_max_hp()]
