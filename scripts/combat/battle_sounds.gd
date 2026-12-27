class_name BattleSounds
extends RefCounted
## Som de cada acao da batalha (2026-12-24), a partir do resultado devolvido
## por BattleManager: o golpe soa pelo elemento e a pancada, logo depois, pela
## vantagem (forte, normal, fraca).

const CASTS := {
	MonsterData.Element.NORMAL: &"cast_normal", MonsterData.Element.FIRE: &"cast_fire",
	MonsterData.Element.WATER: &"cast_water", MonsterData.Element.GRASS: &"cast_grass",
	MonsterData.Element.STONE: &"cast_stone", MonsterData.Element.GHOST: &"cast_ghost",
	MonsterData.Element.DARK: &"cast_dark",
}
## Entre o golpe, a pancada e a queda (s).
const HIT_DELAY := 0.16
const DOWN_DELAY := 0.42
const OUTCOME_DELAY := 0.9
const LEVEL_UP_DELAY := 2.2
## Golpes do adversario soam um pouco mais graves que os do jogador.
const ENEMY_PITCH := 0.88


static func play_result(result: Dictionary) -> void:
	var pitch := 1.0 if result.get("side", &"") == BattleManager.SIDE_PLAYER else ENEMY_PITCH
	var target: BattleMonster = result.get("target", null)
	match result.get("action", &""):
		BattleManager.ACTION_ATTACK:
			SfxPlayer.play(CASTS.get(MoveCatalog.move_element(result.get("move", MoveCatalog.TACKLE)), &"cast_normal"), 0.0, pitch)
			SfxPlayer.play_later(hit_sound(result), HIT_DELAY, 0.0, pitch)
			if target != null and target.is_defeated():
				SfxPlayer.play_later(&"lumon_down", DOWN_DELAY)
		BattleManager.ACTION_MOVE:
			match MoveCatalog.move_kind(result.get("move", &"")):
				MoveCatalog.Kind.HEAL:
					SfxPlayer.play(&"heal")
				MoveCatalog.Kind.WEAKEN:
					SfxPlayer.play(&"weaken", 0.0, pitch)
				_:
					SfxPlayer.play(&"guard", 0.0, pitch)
		BattleManager.ACTION_DEFEND:
			SfxPlayer.play(&"guard", 0.0, pitch)
		BattleManager.ACTION_SWITCH:
			SfxPlayer.play(&"lumon_in")
		BattleManager.ACTION_FLEE:
			SfxPlayer.play(&"flee" if bool(result.get("escaped", false)) else &"ui_error")


## Pancada pela vantagem elemental; quem se defendeu leva a fraca.
static func hit_sound(result: Dictionary) -> StringName:
	var advantage := float(result.get("effectiveness", 1.0))
	if advantage > 1.0:
		return &"hit_strong"
	return &"hit_weak" if advantage < 1.0 or bool(result.get("defended", false)) else &"hit"


static func play_outcome(outcome: int) -> void:
	if outcome == BattleManager.Outcome.PLAYER_VICTORY:
		SfxPlayer.play_later(&"victory", OUTCOME_DELAY)
	elif outcome == BattleManager.Outcome.PLAYER_DEFEAT:
		SfxPlayer.play_later(&"defeat", OUTCOME_DELAY)
