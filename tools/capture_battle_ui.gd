extends SceneTree
## Capturas da nova interface de batalha (tela 640x360). Executar SEM --headless:
##   godot --path . --script res://tools/capture_battle_ui.gd [-- <adversario>]
## Grava em production/qa/evidence/: battle_ui_start.png, battle_ui_moves.png (lista
## de golpes), battle_ui_turn.png (depois de um golpe e da resposta do adversario)
## e battle_ui_end.png (vitoria); com "fugir" no 4o argumento, battle_ui_flee.png.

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
	# 4o argumento opcional "fugir": captura a fuga em vez do ataque.
	if args.size() > 3 and args[3] == "fugir":
		_battle.flee()
		await _wait(1.2)
		await _capture("battle_ui_flee.png")
		quit(0)
		return
	# "Ataque" abre a lista de golpes (2026-12-20): captura a lista e usa o 2o.
	attack.pressed.emit()
	await _wait(0.4)
	await _capture("battle_ui_moves.png")
	_battle.use_move(1)
	await process_frame
	while _battle.is_resolving():
		await process_frame
	await _wait(0.8)
	await _capture("battle_ui_turn.png")
	var manager: BattleManager = _battle.get_manager()
	manager.get_opponent().take_damage(manager.get_opponent().hp - 1)
	_battle.use_move(0)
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
