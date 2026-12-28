class_name Couple
extends RefCounted
## Vida de casal (2026-12-27): encontros e visitas a' fazenda de quem o jogador namora.
##
## So' regras, como Friendship: o progresso mora em GameState.friend_record() e os
## numeros em FriendshipConfig (grupo Namoro); encontros e visitas de cada um, em
## VillagerData. Nada aqui pune: quem nao convida ou nao atende a visita nao perde nada.

## Lugar da rotina de quem veio visitar (NpcSchedule.region_of -> fazenda).
const FARM_VISIT: StringName = NpcSchedule.FARM_VISIT


static func is_partner(id: StringName) -> bool:
	return Friendship.has(id) and Friendship.bond(id) == Friendship.BOND_ROMANCE


# -------------------------------------------------------------------- encontros

## Ja' sairam juntos nesta semana?
static func dated_this_week(id: StringName, day: int) -> bool:
	return int(GameState.friend_record(id).get("encontro", -1)) == Friendship.week_of(day)


## O encontro para convidar agora ({} se nao ha'): dos que cabem nesta hora, o
## que os dois menos repetiram.
static func date_now(id: StringName, day: int, minute: int) -> Dictionary:
	if not is_partner(id) or dated_this_week(id, day):
		return {}
	var best := {}
	var fewest := 0
	for date in YouthYard.data_of(id).dates:
		if minute < int(date["from"]) or minute >= int(date["to"]):
			continue
		var times := times_dated(id, date["title"])
		if best.is_empty() or times < fewest:
			best = date
			fewest = times
	return best


static func times_dated(id: StringName, title: String) -> int:
	return int((GameState.friend_record(id).get("encontros", {}) as Dictionary).get(title, 0))


static func live_date(id: StringName, title: String, day: int) -> void:
	var record := GameState.friend_record(id)
	record["encontro"] = Friendship.week_of(day)
	(record.get_or_add("encontros", {}) as Dictionary)[title] = times_dated(id, title) + 1


# ---------------------------------------------------------------------- visitas

## Quem visita a fazenda neste dia (&"" = ninguem). Os pares se revezam.
static func visitor(day: int) -> StringName:
	var every := _config().visit_every_days
	var pairs := Friendship.partners()
	return &"" if pairs.is_empty() or day % every != 0 else pairs[(day / every) % pairs.size()]


static func is_visiting(id: StringName, day: int, minute: int) -> bool:
	return minute >= _config().visit_from and minute < _config().visit_to and visitor(day) == id


## A visita de hoje ainda nao foi recebida?
static func visit_pending(id: StringName, day: int) -> bool:
	return visitor(day) == id and int(GameState.friend_record(id).get("visita", 0)) != day


## A visita de agora: "lines", "item" e "amount".
static func visit_of(id: StringName) -> Dictionary:
	var visits := YouthYard.data_of(id).visits
	return visits[int(GameState.friend_record(id).get("visitas", 0)) % visits.size()]


static func receive_visit(id: StringName, day: int) -> void:
	var record := GameState.friend_record(id)
	record["visita"] = day
	record["visitas"] = int(record.get("visitas", 0)) + 1


## Proximo dia, a partir de `day`, em que `id` vem (0 = nao vem).
static func next_visit(id: StringName, day: int) -> int:
	var span := _config().visit_every_days * Friendship.partners().size()
	for ahead in range(day, day + span + 1):
		if visitor(ahead) == id:
			return ahead
	return 0


static func _config() -> FriendshipConfig:
	return FriendshipConfig.shared()
