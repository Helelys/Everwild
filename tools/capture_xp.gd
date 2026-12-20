extends SceneTree
## Capturas do sistema de XP e ataques (Etapa 14). Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_xp.gd
## Grava em production/qa/evidence/: xp_ataques_lista.png (lista de ataques),
## xp_super_eficaz.png (Brasa contra Grama) e xp_subiu_nivel.png (vitoria com
## subida de nivel e ataque novo).

const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const OUT_DIR := "res://production/qa/evidence/"

var _battle


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	# Nivel 5 quase no 6: a vitoria sobe de nivel e ensina Fumaca.
	GameState.set_monster_level(5)
	GameState.add_monster_xp(LumonProgression.xp_to_next(5) - 5)
	_battle = (load(BATTLE_SCENE_PATH) as PackedScene).instantiate()
	_battle.set("opponent_id", MonsterCatalog.SYLVARN_ID)
	_battle.set("opponent_level", 4)
	_battle.set_action_delay(0.4)
	root.add_child(_battle)
	await _wait(1.2)
	var manager: BattleManager = _battle.get_manager()
	while not manager.is_player_turn() or _battle.is_resolving():
		await process_frame
	_battle.open_moves()
	await _wait(0.4)
	await _capture("xp_ataques_lista.png")
	_battle.use_move(1)
	while _battle.is_resolving():
		await process_frame
	await _wait(0.6)
	await _capture("xp_super_eficaz.png")
	manager.get_opponent().take_damage(manager.get_opponent().hp - 1)
	_battle.call("_on_attack_pressed")
	await _wait(0.2)
	if _battle.is_moves_open():
		_battle.use_move(0)
	await _wait(1.4)
	await _capture("xp_subiu_nivel.png")
	quit(0)


func _capture(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path(OUT_DIR + file_name))
	print("Captura: ", OUT_DIR + file_name, " ", image.get_size())


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout
