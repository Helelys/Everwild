extends SceneTree
## Regrava so' a folha do protagonista (tools/player_art.gd), sem tocar nos
## outros PNGs do gerador. Uso:
##   godot --headless --path . --script res://tools/generate_player.gd

const PlayerArt := preload("res://tools/player_art.gd")
const SHEET_PATH := "res://assets/characters/player/player_sheet.png"
const PREVIEW_PATH := "res://tools/_preview/character_sheet_preview.png"


func _initialize() -> void:
	var sheet: Image = PlayerArt.build_sheet()
	var err := sheet.save_png(ProjectSettings.globalize_path(SHEET_PATH))
	var preview := sheet.duplicate() as Image
	preview.resize(sheet.get_width() * 6, sheet.get_height() * 6, Image.INTERPOLATE_NEAREST)
	preview.save_png(ProjectSettings.globalize_path(PREVIEW_PATH))
	print("player_sheet.png: ", error_string(err))
	quit(0 if err == OK else 1)
