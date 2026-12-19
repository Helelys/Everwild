extends SceneTree
## Capturas da nova interface de batalha (tela 640x360). Executar SEM --headless:
##   godot --path . --script res://tools/capture_battle_ui.gd [-- <adversario>]
## Grava em production/qa/evidence/: battle_ui_start.png, battle_ui_turn.png
## (depois de um ataque e da resposta do adversario) e battle_ui_end.png (vitoria).

const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const OUT_DIR := "res://production/qa/evidence/"

var _battle


var _prefix: String = ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var opponent: StringName = MonsterCatalog.KAEDRON_ID
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		opponent = StringName(args[0])
	# 2o argumento opcional: prefixo dos arquivos (ex.: "varkhan_inimigo_").
	if args.size() > 1:
		_prefix = args[1]
	# 3o argumento opcional: criatura do jogador (padrao: Varkhan).
	var player_id: StringName = MonsterCatalog.VARKHAN_ID
	if args.size() > 2:
		player_id = StringName(args[2])
	GameState.clear_selection()
	GameState.confirm_monster_selection(player_id)
	_battle = (load(BATTLE_SCENE_PATH) as PackedScene).instantiate()
	_battle.set("opponent_id", opponent)
	_battle.set_action_delay(0.4)
	root.add_child(_battle)
	await _wait(1.2)
	await _capture("battle_ui_start.png")
	var attack := _battle.get_node("ActionPanel/AttackButton") as Button
	attack.pressed.emit()
	while _battle.is_resolving():
		await process_frame
	await _wait(0.8)
	await _capture("battle_ui_turn.png")
	var manager: BattleManager = _battle.get_manager()
	manager.get_opponent().take_damage(manager.get_opponent().hp - 1)
	attack.pressed.emit()
	await _wait(1.2)
	await _capture("battle_ui_end.png")
	quit(0)


func _capture(file_name: String) -> void:
	file_name = _prefix + file_name
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path(OUT_DIR + file_name))
	print("Captura: ", OUT_DIR + file_name, " ", image.get_size())


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout
