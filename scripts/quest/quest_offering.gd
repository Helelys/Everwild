class_name QuestOffering
extends RefCounted
## Oferenda de uma missao (2026-12-27): as contas do que falta e da entrega,
## iguais para a arvore de pedra (MainQuest) e a porta da cripta (FifthQuest).
## `needs` no formato de VillageConfig; `given` = quanto ja' foi de cada um.


static func delivered(needs: Array, given: Array, index: int) -> int:
	return mini(int(given[index]), int(needs[index]["amount"])) if index < given.size() else 0


static func remaining(needs: Array, given: Array, index: int) -> int:
	return int(needs[index]["amount"]) - delivered(needs, given, index)


## Quanto vai no proximo clique (0 = nada para entregar agora).
static func next_amount(needs: Array, given: Array, index: int, inventory: Inventory) -> int:
	var need: Dictionary = needs[index]
	return mini(mini(int(need["step"]), remaining(needs, given, index)), VillageProjects.owned(need, inventory, null))


## Motivo para nao entregar agora ("" = pode).
static func blocker(needs: Array, given: Array, index: int, inventory: Inventory) -> String:
	if remaining(needs, given, index) <= 0:
		return "Já está completo."
	if next_amount(needs, given, index, inventory) <= 0:
		return "Você não tem o que entregar."
	return ""


## Tira da mochila e soma em `given` (o proprio vetor muda). Devolve
## {what, finished}: o que foi e se nao falta mais nada.
static func give(needs: Array, given: Array, index: int, inventory: Inventory) -> Dictionary:
	var taken := VillageProjects.take(needs[index], next_amount(needs, given, index, inventory), inventory, null)
	while given.size() < needs.size():
		given.append(0)
	given[index] = int(given[index]) + int(taken["amount"])
	var finished := true
	for other in needs.size():
		finished = finished and remaining(needs, given, other) <= 0
	return {"what": taken["what"], "finished": finished}
