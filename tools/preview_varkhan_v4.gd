extends SceneTree
## Previas do conceito Varkhan V4 (so' docs/art_v4/, nada no jogo).
##   godot --headless --path . --script res://tools/preview_varkhan_v4.gd

const Art := preload("res://tools/varkhan_v4_art.gd")
const V3 := preload("res://tools/varkhan_v3_art.gd")
const Palette := preload("res://scripts/art/palette.gd")
const OUT := "res://docs/art_v4/"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var a: Image = Art.idle(0)
	_save(_zoom(_panel(a), 8), "varkhan_v4_idle_8x.png")
	_save(a, "varkhan_v4_idle.png")
	# protagonista | V3 | V4 (4x)
	var base := Image.create_empty(16 + 64 + 64 + 32, 80, false, Image.FORMAT_RGBA8)
	base.fill(Palette.UI_FILL)
	var player := Image.load_from_file(ProjectSettings.globalize_path("res://assets/characters/player/player_sheet.png"))
	base.blend_rect(player.get_region(Rect2i(0, 0, 16, 24)), Rect2i(0, 0, 16, 24), Vector2i(8, 42))
	base.blend_rect(V3.frame(0, 0), Rect2i(0, 0, 64, 64), Vector2i(32, 8))
	base.blend_rect(a, Rect2i(0, 0, 64, 64), Vector2i(104, 8))
	_save(_zoom(base, 4), "varkhan_v4_compare.png")
	# respiracao (2 quadros) 4x
	var br := Image.create_empty(136, 72, false, Image.FORMAT_RGBA8)
	br.fill(Palette.UI_FILL)
	br.blend_rect(Art.idle(0), Rect2i(0, 0, 64, 64), Vector2i(4, 4))
	br.blend_rect(Art.idle(1), Rect2i(0, 0, 64, 64), Vector2i(68, 4))
	_save(_zoom(br, 4), "varkhan_v4_breath.png")
	quit(0)


func _panel(img: Image) -> Image:
	var out := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	out.fill(Palette.UI_FILL)
	out.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	return out


func _zoom(img: Image, k: int) -> Image:
	var out: Image = img.duplicate()
	out.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
	return out


func _save(img: Image, name: String) -> void:
	img.save_png(ProjectSettings.globalize_path(OUT + name))
	print("Gerado: ", OUT + name)
