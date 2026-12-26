extends SceneTree
## Regrava so' a folha do protagonista (tools/player_art.gd), sem tocar nos
## outros PNGs do gerador. Uso (importar entre as fases):
##   godot --headless --path . --script res://tools/generate_player.gd
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_player.gd -- frames
## "frames" acrescenta as animacoes sit_* (sentado) ao player_frames.tres.

const PlayerArt := preload("res://tools/player_art.gd")
const SHEET_PATH := "res://assets/characters/player/player_sheet.png"
const FRAMES_PATH := "res://assets/characters/player/player_frames.tres"
const DIRECTIONS: Array[String] = ["down", "left", "right", "up"]
const PREVIEW_PATH := "res://tools/_preview/character_sheet_preview.png"


func _initialize() -> void:
	if OS.get_cmdline_user_args().has("frames"):
		quit(0 if _add_sitting() == OK else 1)
		return
	var sheet: Image = PlayerArt.build_sheet()
	var err := sheet.save_png(ProjectSettings.globalize_path(SHEET_PATH))
	var preview := sheet.duplicate() as Image
	preview.resize(sheet.get_width() * 6, sheet.get_height() * 6, Image.INTERPOLATE_NEAREST)
	preview.save_png(ProjectSettings.globalize_path(PREVIEW_PATH))
	print("player_sheet.png: ", error_string(err))
	quit(0 if err == OK else 1)


func _add_sitting() -> Error:
	if FineSprite.is_fine(load(FRAMES_PATH) as SpriteFrames):
		print("player_frames.tres em pixel fino: use generate_fine_characters.gd")
		return OK
	var frames := load(FRAMES_PATH) as SpriteFrames
	var sheet := load(SHEET_PATH) as Texture2D
	for i in DIRECTIONS.size():
		var anim := StringName("sit_" + DIRECTIONS[i])
		if frames.has_animation(anim):
			frames.remove_animation(anim)
		frames.add_animation(anim)
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(Vector2(i, PlayerArt.ROW_SIT) * Vector2(PlayerArt.FRAME_SIZE), PlayerArt.FRAME_SIZE)
		frames.add_frame(anim, atlas)
	var err := ResourceSaver.save(frames, FRAMES_PATH)
	print("Animações sit_* no player_frames.tres: ", error_string(err))
	return err
