extends SceneTree
## Batalha real com o conceito Varkhan V4 injetado em memoria (nada no jogo muda).
## So' a pose parada existe ainda: as 5 animacoes usam a respiracao de 2 quadros.
## Executar SEM --headless: godot --path . --script res://tools/capture_varkhan_v4.gd [-- v5]
## (com "v5" usa o conceito chibi de tools/varkhan_v5_art.gd e grava em docs/art_v5/).

var Art = preload("res://tools/varkhan_v4_art.gd")
var OUT := "res://docs/art_v4/"

var _battle


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if "v5" in OS.get_cmdline_user_args():
		Art = load("res://tools/varkhan_v5_art.gd")
		OUT = "res://docs/art_v5/"
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	_battle = (load("res://scenes/combat/battle_scene.tscn") as PackedScene).instantiate()
	_battle.set("opponent_id", MonsterCatalog.KAEDRON_ID)
	_battle._frames_cache[_battle.ANIM_SETS[MonsterCatalog.VARKHAN_ID]] = _frames()
	root.add_child(_battle)
	process_frame.connect(func() -> void:
		var anim := _battle.get_node("PlayerPanel/PlayerAnim") as AnimatedSprite2D
		anim.scale = Vector2.ONE)
	await create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT + "battle_idle.png"))
	var crop: Image = img.get_region(Rect2i(0, 120, 330, 150))
	crop.resize(660, 300, Image.INTERPOLATE_NEAREST)
	crop.save_png(ProjectSettings.globalize_path(OUT + "battle_idle_2x.png"))
	print("Capturas: battle_idle.png, battle_idle_2x.png em " + OUT + "")
	quit(0)


func _frames() -> SpriteFrames:
	var t0 := ImageTexture.create_from_image(Art.idle(0))
	var t1 := ImageTexture.create_from_image(Art.idle(1))
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for name: StringName in [&"idle", &"attack", &"hit", &"defeat", &"entrance"]:
		frames.add_animation(name)
		frames.set_animation_speed(name, 3.0)
		frames.set_animation_loop(name, name == &"idle")
		frames.add_frame(name, t0)
		frames.add_frame(name, t1)
	return frames
