class_name FriendChallenge
extends RefCounted
## Desafio da semana (2026-12-28): cada jovem da vila enfrenta o jogador uma vez
## por semana, sempre com os mesmos tres Lumons (VillagerData.challenge_team).
##
## So' regras: a batalha e' a de sempre (battle_scene.challenge) e o progresso
## mora em GameState.friend_record(). Vencer da' um coracao; perder, nada.


## Ja' lutaram nesta semana?
static func fought_this_week(id: StringName, day: int) -> bool:
	return int(GameState.friend_record(id).get("desafio", -1)) == Friendship.week_of(day)


## Venceu o desafio desta semana?
static func won_this_week(id: StringName, day: int) -> bool:
	return fought_this_week(id, day) and bool(GameState.friend_record(id).get("desafio_venceu", false))


static func is_available(id: StringName, day: int) -> bool:
	return Friendship.has(id) and GameState.get_team_size() > 0 and not fought_this_week(id, day)


## A luta comecou: gasta o desafio da semana.
static func begin(id: StringName, day: int) -> void:
	var record := GameState.friend_record(id)
	record["desafio"] = Friendship.week_of(day)
	record["desafio_venceu"] = false


## Fim da luta. Na vitoria devolve o coracao (Friendship.win_heart); senao, {}.
static func finish(id: StringName, won: bool) -> Dictionary:
	if not won:
		return {}
	GameState.friend_record(id)["desafio_venceu"] = true
	return Friendship.win_heart(id)


## A equipe de `id` para lutar agora: [{"id", "level"}]. O nivel de cada um e' o de
## um Lumon da equipe do jogador, sorteado.
static func roll_team(id: StringName, player_team: Array[LumonInstance], rng: RandomNumberGenerator) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for species in YouthYard.data_of(id).challenge_team:
		out.append({"id": species, "level": player_team[rng.randi_range(0, player_team.size() - 1)].level})
	return out
