extends SceneTree
## Capturas da batalha real com o Varkhan V3 (piloto), SEM alterar o jogo:
## a folha V3 vira um SpriteFrames em memoria, injetado no cache da cena de
## batalha, e o AnimatedSprite2D do Varkhan fica em escala 1.0 (64x64 nativo).
## Executar SEM --headless:
##   godot --path . --script res://tools/capture_varkhan_v3.gd
##
## Grava em docs/art_v3/: battle_v2_idle.png (como esta' hoje, para comparar),
## battle_v3_entrance/idle/attack/hit.png e battle_v3_panel_2x.png (paineis
## ampliados lado a lado: V2 x V3).

const Art := preload("res://tools/varkhan_v3_art.gd")
const Palette := preload("res://scripts/art/palette.gd")
const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const OUT_DIR := "res://docs/art_v3/"
const PANEL_RECT := Rect2i(16, 140, 240, 126)

var _battle
var _force_native := false
var _panels: Array[Image] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	process_frame.connect(_keep_native_scale)
	# 1) Como esta' hoje (V2 com escala 0.6667).
	await _open_battle(false)
	await _wait(1.0)
	await _capture("battle_v2_idle.png", true)
	await _close_battle()
	# 2) V3 em escala 1.0.
	await _open_battle(true)
	await _wait(0.2)
	await _capture("battle_v3_entrance.png", false)
	await _wait(0.8)
	await _capture("battle_v3_idle.png", true)
	var attack_button := _battle.get_node("ActionPanel/AttackButton") as Button
	attack_button.pressed.emit()
	await _wait(0.25)
	await _capture("battle_v3_attack.png", false)
	while _battle.is_resolving():
		await process_frame
	await _wait(0.1)
	await _capture("battle_v3_hit.png", false)
	await _close_battle()
	_save_panels()
	quit(0)


func _open_battle(use_v3: bool) -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var packed: PackedScene = load(BATTLE_SCENE_PATH) as PackedScene
	_battle = packed.instantiate()
	_battle.set("opponent_id", MonsterCatalog.KAEDRON_ID)
	_battle.set_action_delay(0.6)
	if use_v3:
		var path: String = _battle.ANIM_SETS[MonsterCatalog.VARKHAN_ID]
		_battle._frames_cache[path] = _v3_frames()
	_force_native = use_v3
	root.add_child(_battle)
	await _frames(3)


func _close_battle() -> void:
	_force_native = false
	_battle.queue_free()
	await _frames(3)


## O layout da cena reaplica 0.6667 a cada atualizacao; aqui o piloto fica em 1.0.
func _keep_native_scale() -> void:
	if not _force_native or _battle == null or not is_instance_valid(_battle):
		return
	var anim := _battle.get_node_or_null("PlayerPanel/PlayerAnim") as AnimatedSprite2D
	if anim != null:
		anim.scale = Vector2.ONE


func _v3_frames() -> SpriteFrames:
	var tex := ImageTexture.create_from_image(Art.sheet())
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for info: Dictionary in Art.ANIMATIONS:
		var name: StringName = info["name"]
		frames.add_animation(name)
		frames.set_animation_speed(name, float(info["fps"]))
		frames.set_animation_loop(name, bool(info["loop"]))
		for f in int(info["frames"]):
			var atlas := AtlasTexture.new()
			atlas.atlas = tex
			atlas.region = Rect2(f * Art.SIZE, int(info["row"]) * Art.SIZE, Art.SIZE, Art.SIZE)
			frames.add_frame(name, atlas, 1.0)
	return frames


func _capture(file_name: String, keep_panel: bool) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path(OUT_DIR + file_name))
	print("Captura: ", file_name, " ", image.get_size())
	if keep_panel:
		_panels.append(image.get_region(PANEL_RECT))


func _save_panels() -> void:
	if _panels.is_empty():
		return
	var w: int = PANEL_RECT.size.x
	var h: int = PANEL_RECT.size.y
	var out := Image.create_empty(w * _panels.size() + 8 * (_panels.size() - 1), h, false, Image.FORMAT_RGBA8)
	out.fill(Palette.UI_FILL)
	for i in _panels.size():
		out.blit_rect(_panels[i], Rect2i(0, 0, w, h), Vector2i(i * (w + 8), 0))
	out.resize(out.get_width() * 2, out.get_height() * 2, Image.INTERPOLATE_NEAREST)
	out.save_png(ProjectSettings.globalize_path(OUT_DIR + "battle_v3_panel_2x.png"))
	print("Painéis: battle_v3_panel_2x.png")


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout
