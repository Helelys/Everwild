extends SceneTree
## Previas do conceito Varkhan V5 (chibi) - so' docs/art_v5/, nada no jogo.
##   godot --headless --path . --script res://tools/preview_varkhan_v5.gd

const Art := preload("res://tools/varkhan_v5_art.gd")
const V4 := preload("res://tools/varkhan_v4_art.gd")
const Palette := preload("res://scripts/art/palette.gd")
const OUT := "res://docs/art_v5/"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var a: Image = Art.idle(0)
	a.save_png(ProjectSettings.globalize_path(OUT + "varkhan_v5_idle.png"))
	var big := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	big.fill(Palette.UI_FILL)
	big.blend_rect(a, Rect2i(0, 0, 64, 64), Vector2i.ZERO)
	_save(big, 8, "varkhan_v5_idle_8x.png")
	var base := Image.create_empty(16 + 64 + 64 + 32, 80, false, Image.FORMAT_RGBA8)
	base.fill(Palette.UI_FILL)
	var player := Image.load_from_file(ProjectSettings.globalize_path("res://assets/characters/player/player_sheet.png"))
	base.blend_rect(player.get_region(Rect2i(0, 0, 16, 24)), Rect2i(0, 0, 16, 24), Vector2i(8, 42))
	base.blend_rect(V4.idle(0), Rect2i(0, 0, 64, 64), Vector2i(32, 8))
	base.blend_rect(a, Rect2i(0, 0, 64, 64), Vector2i(104, 8))
	_save(base, 4, "varkhan_v5_compare.png")
	quit(0)


func _save(img: Image, k: int, name: String) -> void:
	img.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
	img.save_png(ProjectSettings.globalize_path(OUT + name))
	print("Gerado: ", OUT + name)
