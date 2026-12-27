extends SceneTree
## Fotos dos cenarios de batalha. SEM --headless:
##   godot --path . --script res://tools/capture_battle_fields.gd -- <prefixo> [estilo...]

const BattleField := preload("res://scripts/combat/battle_field.gd")
const FOES := {
	BattleField.STYLE_FOREST: MonsterCatalog.SYLVARN_ID, BattleField.STYLE_BEACH: MonsterCatalog.NERITH_ID,
	BattleField.STYLE_CAVE: MonsterCatalog.ROKTHAR_ID, BattleField.STYLE_GROTTO: MonsterCatalog.NERITH_ID,
	BattleField.STYLE_VOLCANO: MonsterCatalog.KAEDRON_ID,
}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	for style: StringName in FOES:
		if args.size() > 1 and not args.slice(1).has(String(style)):
			continue
		var battle := (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
		battle.set("opponent_id", FOES[style])
		battle.set("field_style", style)
		root.add_child(battle)
		await create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s.png" % [args[0], style])
		battle.queue_free()
		await process_frame
	quit()
