class_name LumonJobs
extends RefCounted
## Ajudantes e expedicoes (2026-12-28): o jogador entrega o rubi de um Lumon no
## quadro da fazenda. Cada tarefa e cada lugar tem uma vaga; enquanto ocupa a
## vaga, o rubi fica fora do bau de almas. Sem estado de cena: as vagas ficam em
## GameState (get_jobs) e os numeros em LumonWorkConfig.
##
## Vaga: {"id": especie, "look": aparencia, "back": ja' voltou (expedicao),
## "stock": {item: quantidade} esperando o jogador}.

const ItemData := preload("res://scripts/inventory/item_data.gd")
const CAVE := preload("res://assets/data/cave.tres")

const GATHER: StringName = &"gather"
const CARRY: StringName = &"carry"
const RANCH: StringName = &"ranch"
const TASKS: Array[StringName] = [GATHER, CARRY, RANCH]
const TASK_NAMES := {GATHER: "Juntar materiais", CARRY: "Levar a colheita", RANCH: "Cuidar dos animais"}


static func trips() -> Array[StringName]:
	var ids: Array[StringName] = []
	for data in LumonWorkConfig.shared().trips:
		ids.append(data["id"])
	return ids


static func is_trip(job: StringName) -> bool:
	return not TASKS.has(job)


static func job_name(job: StringName) -> String:
	return LumonWorkConfig.shared().trip(job)["name"] if is_trip(job) else TASK_NAMES[job]


## O que a vaga faz, em uma linha.
static func job_text(job: StringName) -> String:
	var config := LumonWorkConfig.shared()
	match job:
		GATHER:
			return "%d madeiras e %d pedras por dia" % [config.gather_daily[ItemData.WOOD], config.gather_daily[ItemData.STONE]]
		CARRY:
			return "Dos totens para a caixa de vendas"
		RANCH:
			return "Põe a sua ração e recolhe os produtos"
	return config.trip(job)["text"]


static func worker(job: StringName) -> StringName:
	return StringName(GameState.get_job(job).get("id", &""))


static func look(job: StringName) -> int:
	return int(GameState.get_job(job).get("look", 0))


static func is_busy(job: StringName) -> bool:
	return worker(job) != &""


## Expedicao: o Lumon esta' fora (volta de manha).
static func is_away(job: StringName) -> bool:
	return is_trip(job) and is_busy(job) and not bool(GameState.get_job(job).get("back", false))


static func stock(job: StringName) -> Dictionary:
	return (GameState.get_job(job).get("stock", {}) as Dictionary).duplicate()


## "5 Madeira, 2 Poção".
static func describe(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: StringName in items:
		parts.append("%d %s" % [items[item], ItemData.display_name(item)])
	return ", ".join(parts)


## Motivo para nao entregar esse rubi agora ("" = pode).
static func blocker(job: StringName, ruby: StringName) -> String:
	if is_busy(job):
		return "Já tem um Lumon aqui."
	if is_trip(job) and bool(LumonWorkConfig.shared().trip(job)["cave"]) and GameState.get_cave_best_floor() < 1:
		return "Entre na caverna primeiro."
	if ruby == &"" or not GameState.get_soul_inventory().has_soul(ruby):
		return "Escolha um rubi à esquerda."
	return ""


static func assign(job: StringName, ruby: StringName) -> Dictionary:
	var reason := blocker(job, ruby)
	if not reason.is_empty():
		return _result(false, reason)
	var souls := GameState.get_soul_inventory()
	var variant := souls.variant_of(ruby)
	souls.remove_soul(ruby)
	# Uma vaga vazia ainda pode ter coisas do ajudante anterior.
	GameState.set_job(job, {"id": ruby, "look": variant, "back": false, "stock": stock(job)})
	var name := MonsterCatalog.get_monster(ruby).display_name
	return _result(true, "%s partiu! Volta amanhã de manhã." % name if is_trip(job) else "%s começou a trabalhar." % name)


## Passa para a mochila o que espera na vaga; o que nao cabe fica.
static func collect(job: StringName, inventory: Inventory) -> Dictionary:
	var left := stock(job)
	if left.is_empty():
		return _result(false, "Nada para pegar.")
	var got := {}
	for item: StringName in left.keys():
		var added := inventory.add_item(item, int(left[item]))
		if added > 0:
			got[item] = added
		left[item] = int(left[item]) - added
		if int(left[item]) <= 0:
			left.erase(item)
	var entry := GameState.get_job(job)
	entry["stock"] = left
	GameState.set_job(job, entry)
	if got.is_empty():
		return _result(false, "Mochila cheia!")
	return _result(true, "Pegou: %s.%s" % [describe(got), "" if left.is_empty() else " A mochila encheu."])


## Devolve o rubi ao bau (sai da expedicao no meio, sem trazer nada).
static func recall(job: StringName) -> Dictionary:
	if not is_busy(job):
		return _result(false, "Não há Lumon aqui.")
	var souls := GameState.get_soul_inventory()
	var ruby := worker(job)
	var name := MonsterCatalog.get_monster(ruby).display_name
	if souls.has_soul(ruby):
		return _result(false, "Você já tem um rubi de %s no baú." % name)
	if souls.is_full():
		return _result(false, "Seu baú de rubis está cheio.")
	souls.add_soul(ruby, look(job))
	GameState.set_job(job, {"stock": stock(job)})
	return _result(true, "%s voltou para o rubi." % name)


## Manda o mesmo Lumon outra vez (so' depois de esvaziar o que ele trouxe).
static func send_again(job: StringName, inventory: Inventory) -> Dictionary:
	if not is_trip(job) or not is_busy(job) or is_away(job):
		return _result(false, "Ele ainda não voltou.")
	var taken := collect(job, inventory)
	if not stock(job).is_empty():
		return _result(false, "Mochila cheia! Libere espaço antes.")
	var entry := GameState.get_job(job)
	entry["back"] = false
	GameState.set_job(job, entry)
	return _result(true, (String(taken["message"]) + " " if taken["performed"] else "") + "Partiu de novo!")


# ---------------------------------------------------------------- a noite

## Antes dos animais comerem: o ajudante enche os cochos com a racao da mochila.
static func feed_animals(inventory: Inventory) -> int:
	var given := 0
	if is_busy(RANCH):
		for house: StringName in Ranch.HOUSES:
			if Ranch.is_built(house):
				given += Ranch.fill_trough(house, inventory)
	return given


## Manha nova, depois dos totens e dos animais. `totems`: os FarmTotem da
## fazenda. Devolve frases curtas para o aviso da manha.
static func advance_day(day: int, economy: Economy, totems: Array) -> Array[String]:
	var news: Array[String] = []
	var config := LumonWorkConfig.shared()
	if is_busy(GATHER):
		_add_stock(GATHER, config.gather_daily)
	if is_busy(CARRY):
		var shipped := 0
		for totem: FarmTotem in totems:
			if totem.grows_crops():
				var harvest := totem.take_harvest()
				for item: StringName in harvest:
					shipped += economy.deposit(item, int(harvest[item]))
		if shipped > 0:
			Achievements.unlock(&"first_harvest")
			news.append("%d colheitas na caixa de vendas" % shipped)
	if is_busy(RANCH):
		for house: StringName in Ranch.HOUSES:
			var made := Ranch.take_stock(house)
			if made > 0:
				_add_stock(RANCH, {Ranch.config(house).product: made})
	for job in trips():
		if not is_away(job):
			continue
		_add_stock(job, roll_loot(job, worker(job), day))
		var entry := GameState.get_job(job)
		entry["back"] = true
		GameState.set_job(job, entry)
		train_team(config.trip_xp_share)
		news.append("%s voltou da expedição" % MonsterCatalog.get_monster(worker(job)).display_name)
	return news


## O que o Lumon traz do lugar nesse dia (sempre igual para o mesmo dia).
static func roll_loot(job: StringName, ruby: StringName, day: int) -> Dictionary:
	var config := LumonWorkConfig.shared()
	var data := config.trip(job)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s_%s_%d" % [job, ruby, day])
	var monster := MonsterCatalog.get_monster(ruby)
	var bonus := config.affinity if monster != null and monster.has_element(int(data["element"])) else 1.0
	var loot := {}
	for entry: Dictionary in data["loot"]:
		if rng.randf() < float(entry["chance"]):
			var item: StringName = entry["item"]
			loot[item] = int(loot.get(item, 0)) + ceili(rng.randi_range(entry["min"], entry["max"]) * bonus)
	if bool(data["cave"]):
		var ores := mine_ores()
		for item: StringName in ores:
			loot[item] = ceili(int(ores[item]) * bonus)
	return loot


## Minerio de uma manha de trabalho pelo andar mais alto que o jogador ja'
## alcancou: {item: quantidade}. Vazio antes do primeiro andar com minerio. Nos
## andares misturados do topo a quantidade se divide entre os tres.
static func mine_ores() -> Dictionary:
	var ores: Array[StringName] = []
	var floor_number := mini(GameState.get_cave_best_floor(), CAVE.floors)
	while floor_number >= 1 and ores.is_empty():
		ores = CaveRules.ores_for(floor_number, CAVE)
		floor_number -= 1
	var out := {}
	for ore in ores:
		out[Gathering.ORE_ITEMS[ore]] = ceili(float(LumonWorkConfig.shared().dig_ores[ore]) / ores.size())
	return out


## XP para toda a equipe: `share` do que falta para cada um passar de um nivel.
## Devolve os nomes de quem subiu.
static func train_team(share: float, least: int = 0) -> Array[String]:
	var grown: Array[String] = []
	for member in GameState.get_team():
		var amount := maxi(least, roundi(LumonProgression.xp_to_next(member.level) * share))
		if member.level < LumonProgression.max_level() and int(GameState.add_member_xp(member, amount)["levels"]) > 0:
			grown.append(member.get_display_name())
	return grown


static func _add_stock(job: StringName, items: Dictionary) -> void:
	var entry := GameState.get_job(job)
	var held := stock(job)
	for item: StringName in items:
		held[item] = int(held.get(item, 0)) + int(items[item])
	entry["stock"] = held
	GameState.set_job(job, entry)


static func _result(performed: bool, message: String) -> Dictionary:
	return {"performed": performed, "message": message}
