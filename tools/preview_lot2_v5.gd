extends SceneTree
## Previa dos conceitos do Lote 2 V5 ao lado do Varkhan V5 (pose parada):
## docs/art_v5/lot2_lineup_6x.png e lot2_lineup_2x.png.
##   godot --headless --path . --script res://tools/preview_lot2_v5.gd

const Lot2 := preload("res://tools/lot2_v5_art.gd")
const V5 := preload("res://tools/varkhan_v5_art.gd")
const Palette := preload("res://scripts/art/palette.gd")


func _initialize() -> void:
	var bodies: Array[Image] = [V5.draw({})]
	for id: StringName in Lot2.IDS:
		bodies.append(Lot2.draw(id, {}))
	var w: int = 64 * bodies.size() + 8 * (bodies.size() + 1)
	var line := Image.create_empty(w, 76, false, Image.FORMAT_RGBA8)
	line.fill(Palette.GRASS_BASE)
	for i in bodies.size():
		var x: int = 8 + i * 72
		line.fill_rect(Rect2i(x + 6, 58, 52, 4), Palette.DIRT_BASE)
		line.fill_rect(Rect2i(x + 14, 58, 36, 2), Palette.DIRT_SHADOW)
		line.blend_rect(bodies[i], Rect2i(0, 0, 64, 64), Vector2i(x, 2))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/art_v5"))
	for s: int in [2, 6]:
		var out: Image = line.duplicate() as Image
		out.resize(w * s, 76 * s, Image.INTERPOLATE_NEAREST)
		out.save_png(ProjectSettings.globalize_path("res://docs/art_v5/lot2_lineup_%dx.png" % s))
	print("Gerado: docs/art_v5/lot2_lineup_*.png")
	quit(0)
