class_name WorkTotem
extends FarmTotem
## Totens sem plantacao (2026-12-28), com a mesma base do de plantacao (rubi,
## encaixe, painel, arrancar, salvar):
##   - escavacao: um Lumon de Pedra tira minerio toda manha, o do andar mais alto
##     que o jogador ja' alcancou na mina (fica guardado no totem);
##   - batalha: um Lumon de Fogo treina a equipe, que ganha XP toda manha.
## Numeros em LumonWorkConfig. Ocupam 3x3, sem lotes.

const DIG: StringName = &"dig"
const BATTLE: StringName = &"battle"
const TYPES := {
	DIG: {"item": ItemData.TOTEM_DIG, "title": "Totem de escavação", "elements": [MonsterData.Element.STONE],
		"needs": "de Pedra", "fx": ToolFx.KIND_STONE},
	BATTLE: {"item": ItemData.TOTEM_BATTLE, "title": "Totem de batalha", "elements": [MonsterData.Element.FIRE],
		"needs": "de Fogo", "fx": ToolFx.KIND_FIRE},
}
const WORK_RADIUS := 1
## Distancia do totem em que o Lumon trabalha.
const WORK_DISTANCE := 21.0

var type: StringName = DIG
## Quem subiu de nivel no ultimo treino (main.gd avisa de manha).
var last_grown: Array[String] = []


static func create(totem_type: StringName) -> WorkTotem:
	var totem := WorkTotem.new()
	totem.type = totem_type if TYPES.has(totem_type) else DIG
	totem._sprite.texture = load("res://art/farm/buildings/%s.png" % totem.item_id())
	return totem


func item_id() -> StringName:
	return TYPES[type]["item"]


func title() -> String:
	return TYPES[type]["title"]


func grows_crops() -> bool:
	return false


func accepted_elements() -> Array:
	return TYPES[type]["elements"]


func needs_text() -> String:
	return TYPES[type]["needs"]


func job_text(_monster: MonsterData) -> String:
	if type == BATTLE:
		return "Treina a sua equipe toda manhã."
	return "Escava toda manhã."


## O que ele rende por manha, em uma linha.
func yield_text() -> String:
	if type == BATTLE:
		return "Toda manhã: +%d%% do nível em XP para cada Lumon da equipe." % roundi(LumonWorkConfig.shared().battle_xp_share * 100.0)
	var ores := LumonJobs.mine_ores()
	if ores.is_empty():
		return "Só pedra: suba a mina até o andar %d para vir minério." % (LumonJobs.CAVE.stone_only_until + 1)
	return "Andar %d da mina: %s por dia." % [GameState.get_cave_best_floor(), LumonJobs.describe(ores)]


func field_cells() -> Array[Vector2i]:
	return []


func save_state() -> Dictionary:
	var data := super()
	data["tipo"] = String(type)
	return data


## O trabalho e' so' de manha: por o rubi nao rende na hora.
func work() -> Dictionary:
	return {"harvested": 0, "planted": 0, "watered": 0}


func advance_day() -> Dictionary:
	last_grown = []
	var config := LumonWorkConfig.shared()
	if has_soul() and accepts(get_monster()):
		if type == BATTLE:
			last_grown = LumonJobs.train_team(config.battle_xp_share, config.battle_xp_min)
		else:
			var found := LumonJobs.mine_ores()
			found[ItemData.STONE] = config.dig_stone
			for item: StringName in found:
				_harvest[item] = int(_harvest.get(item, 0)) + int(found[item])
			changed.emit()
	return work()


func _worker_spots() -> Array[Vector2]:
	var places: Array[Vector2] = []
	for i in 6:
		places.append(global_position + Vector2.from_angle(TAU * i / 6.0) * WORK_DISTANCE * Vector2(1.0, 0.75))
	return places


func _dress_worker(worker: MapLumon) -> void:
	worker.fx = TYPES[type]["fx"]
	worker.focus = global_position
