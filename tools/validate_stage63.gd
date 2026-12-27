extends SceneTree
## Etapa 63 (2026-12-26): cenarios de batalha em pixel fino, um por lugar.
##   godot --headless --path . --script res://tools/validate_stage63.gd

const BattleField := preload("res://scripts/combat/battle_field.gd")
const STYLES := {
	RegionCatalog.FOREST_ID: BattleField.STYLE_FOREST,
	RegionCatalog.BEACH_ID: BattleField.STYLE_BEACH,
	RegionCatalog.CAVE_ID: BattleField.STYLE_CAVE,
	RegionCatalog.TIDAL_GROTTO_ID: BattleField.STYLE_GROTTO,
	RegionCatalog.VOLCANO_ID: BattleField.STYLE_VOLCANO,
}
const PICTURE_SIZE := Vector2(1280, 720)

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	for region_id: StringName in STYLES:
		_check(BattleField.style_for(region_id) == STYLES[region_id], "%s luta no próprio cenário" % region_id)
	_check(BattleField.style_for(RegionCatalog.FARM_ID) == BattleField.STYLE_FOREST, "os outros lugares usam a clareira")
	for style: StringName in STYLES.values():
		await _check_style(style)
	await _check_real_battle()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _check_style(style: StringName) -> void:
	var field := BattleField.new()
	field.size = Vector2(640, 360)
	field.style = style
	root.add_child(field)
	await process_frame
	var picture: Texture2D = field.get_picture()
	_check(picture != null and picture.get_size() == PICTURE_SIZE and picture.resource_path == "res://art/battle/%s.png" % style,
		"%s: imagem cobre a tela em pixel fino" % style)
	var image := picture.get_image()
	if image.is_compressed():
		image.decompress()
	_check(image.detect_alpha() == Image.ALPHA_NONE, "%s: sem buraco na imagem" % style)
	var moving: bool = BattleField.MOVING.has(style)
	var frames: Array[Texture2D] = field.get_moving_frames()
	_check(field.is_processing() == moving and frames.size() == (int(BattleField.MOVING[style]["frames"]) if moving else 0),
		"%s: %s" % [style, "água ou lava com %d quadros" % frames.size() if moving else "cenário parado"])
	if moving:
		var inside := true
		for frame in frames:
			inside = inside and frame != null and Rect2(Vector2.ZERO, PICTURE_SIZE).encloses(Rect2(BattleField.MOVING[style]["at"], frame.get_size()))
		_check(inside, "%s: a parte que se mexe fica dentro da tela" % style)
		var before: int = field.get("_frame")
		field._process(1.0 / float(BattleField.MOVING[style]["fps"]) + 0.01)
		_check(field.get("_frame") != before, "%s: os quadros trocam" % style)
	field.queue_free()


## No jogo: a luta aberta na praia mostra a praia.
func _check_real_battle() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await process_frame
	(main.get_node("Regions") as RegionManager).change_region(RegionCatalog.BEACH_ID, &"default")
	for i in 4:
		await physics_frame
	main.call("_on_wild_encounter_requested", MonsterCatalog.NERITH_ID, 6)
	await process_frame
	var battle: Node = main.get("_battle")
	_check(battle != null and battle.get_node("Field").get("style") == BattleField.STYLE_BEACH, "luta na praia mostra a praia")
	main.queue_free()
	await process_frame
