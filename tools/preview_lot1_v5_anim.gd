extends SceneTree
## Previa das 5 animacoes do Lote 1 V5 (docs/art_v5/<id>_anim_3x.png): uma
## linha por animacao, quadros lado a lado sobre a grama da batalha, 3x.
##   godot --headless --path . --script res://tools/preview_lot1_v5_anim.gd

const Anim := preload("res://tools/chibi_anim.gd")
const Palette := preload("res://scripts/art/palette.gd")
const SCALE := 3


func _initialize() -> void:
	var fs: int = Anim.FRAME_SIZE
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/art_v5"))
	for id: StringName in Anim.IDS:
		var sheet := Image.create_empty(fs * Anim.SHEET_COLUMNS, fs * Anim.SHEET_ROWS, false, Image.FORMAT_RGBA8)
		sheet.fill(Palette.GRASS_BASE)
		for a in Anim.ANIMATIONS.size():
			for f in Anim.frame_count(a):
				var cell := Rect2i(f * fs, a * fs, fs, fs)
				sheet.fill_rect(Rect2i(cell.position + Vector2i(0, Anim.FEET_ROW + 1), Vector2i(fs, fs - Anim.FEET_ROW - 1)), Palette.DIRT_BASE)
				sheet.fill_rect(Rect2i(cell.position, Vector2i(fs, 1)), Palette.GRASS_DARK)
				sheet.fill_rect(Rect2i(cell.position, Vector2i(1, fs)), Palette.GRASS_DARK)
				sheet.blend_rect(Anim.frame(id, a, f), Rect2i(0, 0, fs, fs), cell.position)
		sheet.resize(sheet.get_width() * SCALE, sheet.get_height() * SCALE, Image.INTERPOLATE_NEAREST)
		var out := "res://docs/art_v5/%s_anim_3x.png" % id
		sheet.save_png(ProjectSettings.globalize_path(out))
		print("Gerado: ", out)
	quit(0)
