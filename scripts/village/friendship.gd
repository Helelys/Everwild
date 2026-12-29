class_name Friendship
extends RefCounted
## Amizade com os jovens da vila (2026-12-27): pontos, niveis, presentes, cenas
## e o laco escolhido no fim (amizade ou romance, com quantos quiser).
##
## So' regras: o progresso mora em GameState.friend_record() (e no jogo salvo), os
## numeros em FriendshipConfig e o que cada um gosta e vive em VillagerData.
## A amizade nunca cai sozinha. Ela para no nivel da proxima cena ate' o
## jogador vive-la, entao presentes nao pulam a historia.

const ItemData := preload("res://scripts/inventory/item_data.gd")
const LOVED: StringName = &"loved"
const LIKED: StringName = &"liked"
const COMMON: StringName = &"common"
const HATED: StringName = &"hated"
const BOND_NONE: StringName = &""
const BOND_FRIEND: StringName = &"amizade"
const BOND_ROMANCE: StringName = &"romance"
## Por que nao da' para presentear agora.
const BLOCK_WEEK: StringName = &"week"
const BLOCK_STORY: StringName = &"story"
const BLOCK_FULL: StringName = &"full"


## Quem pode virar amizade ou romance (todos os jovens, menos o Valentim).
static func ids() -> Array[StringName]:
	return YouthYard.IDS.filter(func(id: StringName) -> bool: return YouthYard.data_of(id).befriendable)


static func has(id: StringName) -> bool:
	return YouthYard.has(id) and YouthYard.data_of(id).befriendable


# ------------------------------------------------------------- pontos e niveis

static func points(id: StringName) -> int:
	return int(GameState.friend_record(id).get("pontos", 0))


static func level(id: StringName) -> int:
	return points(id) / _config().points_per_level


## Pontos dentro do nivel atual, de 0 a 1 (cheio quando espera uma cena).
static func level_progress(id: StringName) -> float:
	if points(id) >= cap(id):
		return 1.0
	return float(points(id) % _config().points_per_level) / _config().points_per_level


## Ate' onde a amizade pode ir antes da proxima cena.
static func cap(id: StringName) -> int:
	var lived := scenes_lived(id)
	var gates := _config().scene_levels
	return (gates[lived] if lived < gates.size() else _config().max_level) * _config().points_per_level


## Uma cena ja' vivida nao se perde: a amizade nao desce do nivel dela.
static func floor_points(id: StringName) -> int:
	var lived := scenes_lived(id)
	return _config().scene_levels[lived - 1] * _config().points_per_level if lived > 0 else 0


## Soma pontos dentro dos limites. Devolve quanto mudou de verdade.
static func add_points(id: StringName, amount: int) -> int:
	var before := points(id)
	var after := clampi(before + amount, floor_points(id), cap(id))
	GameState.friend_record(id)["pontos"] = after
	return after - before


## Ganha um coracao inteiro (um nivel). O que passa da proxima cena fica guardado
## e entra quando ela for vivida; no nivel maximo nao ha' o que ganhar.
## Devolve {"gained", "kept"} em pontos.
static func win_heart(id: StringName) -> Dictionary:
	var heart := _config().points_per_level
	var gained := add_points(id, heart)
	var kept := heart - gained if scenes_lived(id) < _config().scene_levels.size() else 0
	if kept > 0:
		GameState.friend_record(id)["guardado"] = kept_points(id) + kept
	return {"gained": gained, "kept": kept}


## Pontos ganhos em desafios que esperam a proxima cena.
static func kept_points(id: StringName) -> int:
	return int(GameState.friend_record(id).get("guardado", 0))


static func talked_today(id: StringName, day: int) -> bool:
	return int(GameState.friend_record(id).get("conversa", 0)) == day


## Primeira conversa do dia. Devolve os pontos ganhos (0 = ja' conversou hoje).
static func talk(id: StringName, day: int) -> int:
	var record := GameState.friend_record(id)
	if talked_today(id, day):
		return 0
	record["conversa"] = day
	return add_points(id, _config().talk)


# ------------------------------------------------------------------- presentes

## Ferramentas, sementes, moveis e o que se finca no chao nao sao presente.
static func is_giftable(item: StringName) -> bool:
	return ItemData.has_item(item) and ItemData.max_stack(item) > 1 and not ItemData.CropData.is_seed(item) \
		and not FurnitureCatalog.has_piece(item) and not PlaceableCatalog.has_placeable(item) and not item in ItemData.TOTEMS


## O que `id` acha do item. Prata e ouro valem como o item comum.
static func taste(id: StringName, item: StringName) -> StringName:
	var data := YouthYard.data_of(id)
	var base := _plain(item)
	if data.hates.has(base):
		return HATED
	if data.loves.has(base):
		return LOVED
	return LIKED if data.likes.has(base) else COMMON


static func _plain(item: StringName) -> StringName:
	return StringName(String(item).trim_suffix("_silver").trim_suffix("_gold"))


## Gostos que o jogador ja' descobriu: item -> opiniao (textos).
static func known_tastes(id: StringName) -> Dictionary:
	return GameState.friend_record(id).get("gostos", {})


static func gifts_this_week(id: StringName, day: int) -> int:
	var record := GameState.friend_record(id)
	return int(record.get("presentes", 0)) if int(record.get("semana", -1)) == week_of(day) else 0


## Motivo para nao presentear agora (&"" = pode).
static func gift_block(id: StringName, day: int) -> StringName:
	if points(id) >= cap(id):
		return BLOCK_FULL if scenes_lived(id) >= _config().scene_levels.size() else BLOCK_STORY
	return BLOCK_WEEK if gifts_this_week(id, day) >= _config().gifts_per_week else &""


## Entrega o presente (quem chama tira o item da mochila). {taste, points}.
static func give(id: StringName, item: StringName, day: int) -> Dictionary:
	var record := GameState.friend_record(id)
	record["presentes"] = gifts_this_week(id, day) + 1
	record["semana"] = week_of(day)
	var opinion := taste(id, item)
	var known: Dictionary = record.get_or_add("gostos", {})
	known[String(_plain(item))] = String(opinion)
	return {"taste": opinion, "points": add_points(id, _config().gift_points(opinion))}


# ----------------------------------------------------------------------- cenas

static func scenes_lived(id: StringName) -> int:
	return int(GameState.friend_record(id).get("cenas", 0))


## A amizade chegou no nivel da cena e espera por ela.
static func is_waiting(id: StringName) -> bool:
	return scenes_lived(id) < _config().scene_levels.size() and points(id) >= cap(id)


## A proxima cena, se ja' for a hora dela na amizade e estiver escrita ({} se nao).
static func next_scene(id: StringName) -> Dictionary:
	var scenes := YouthYard.data_of(id).scenes
	return scenes[scenes_lived(id)] if is_waiting(id) and scenes_lived(id) < scenes.size() else {}


## A cena que comeca ao falar com `id` neste lugar e hora ({} se nenhuma).
static func scene_here(id: StringName, region: StringName, minute: int) -> Dictionary:
	var scene := next_scene(id)
	if scene.is_empty() or StringName(scene["region"]) != region:
		return {}
	return scene if minute >= int(scene["from"]) and minute < int(scene["to"]) else {}


## Depois de viver a cena: o caminho para os niveis seguintes se abre.
static func live_scene(id: StringName, day: int) -> void:
	var record := GameState.friend_record(id)
	record["cenas"] = mini(scenes_lived(id) + 1, _config().scene_levels.size())
	record["conversa"] = day
	record["depois"] = day
	if kept_points(id) > 0:
		record["guardado"] = kept_points(id) - add_points(id, kept_points(id))


## Falas do primeiro encontro num dia depois da cena (vazio se nao ha').
static func take_after(id: StringName, day: int) -> PackedStringArray:
	var record := GameState.friend_record(id)
	var lived_on := int(record.get("depois", 0))
	if lived_on == 0 or day <= lived_on:
		return PackedStringArray()
	record["depois"] = 0
	return YouthYard.data_of(id).scenes[scenes_lived(id) - 1].get("after", PackedStringArray())


# ------------------------------------------------------------------------ laco

static func bond(id: StringName) -> StringName:
	return StringName(str(GameState.friend_record(id).get("laco", BOND_NONE)))


static func set_bond(id: StringName, value: StringName) -> void:
	GameState.friend_record(id)["laco"] = String(value)


## Viveu a ultima cena, mas ainda nao escolheu (ex.: fechou o jogo no meio).
static func must_choose(id: StringName) -> bool:
	return scenes_lived(id) >= _config().scene_levels.size() and bond(id) == BOND_NONE


## Com quem o jogador namora.
static func partners() -> Array[StringName]:
	return ids().filter(func(id: StringName) -> bool: return bond(id) == BOND_ROMANCE)


## Conversas a mais no rodizio do dia, conforme a proximidade.
static func extra_talks(id: StringName) -> Array[PackedStringArray]:
	var data := YouthYard.data_of(id)
	var out: Array[PackedStringArray] = []
	if level(id) >= _config().close_level:
		out.append_array(data.close)
	if bond(id) == BOND_FRIEND:
		out.append_array(data.friend)
	elif bond(id) == BOND_ROMANCE:
		out.append_array(data.romance)
		if partners().size() > 1:
			out.append_array(data.several)
	return out


## Semana do calendario (presentes e encontros contam por ela).
static func week_of(day: int) -> int:
	return (day - 1) / _config().week_days


static func _config() -> FriendshipConfig:
	return FriendshipConfig.shared()
