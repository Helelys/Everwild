extends SceneTree
## Grava a arte da tela inicial (tools/title_art.gd) em assets/ui/title/.
##   godot --headless --path . --script res://tools/generate_title_art.gd
## Depois: godot --headless --path . --import

const TitleArt := preload("res://tools/title_art.gd")


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TitleArt.OUT_DIR))
	var files := {
		"sky": TitleArt.sky(),
		"aurora": TitleArt.aurora(),
		"landscape": TitleArt.landscape(),
		"waterfall": TitleArt.waterfall(),
		"foreground": TitleArt.foreground(),
		"cloud_big": TitleArt.cloud(120, 34, 61),
		"cloud_small": TitleArt.cloud(72, 22, 67),
		"crystal": TitleArt.crystal(),
		"crystal_glow": TitleArt.glow(40, Palette_.RUBY_LIGHT),
		"lantern_glow": TitleArt.glow(22, Palette_.GOLD_BRIGHT),
		"logo": TitleArt.logo(),
		"button": TitleArt.button(&"normal"),
		"button_hover": TitleArt.button(&"hover"),
		"button_disabled": TitleArt.button(&"disabled"),
		"icon_new": TitleArt.icon(&"new"),
		"icon_continue": TitleArt.icon(&"continue"),
		"icon_options": TitleArt.icon(&"options"),
		"icon_quit": TitleArt.icon(&"quit"),
		"pointer": TitleArt.pointer(),
	}
	for name: String in files:
		var img: Image = files[name]
		img.save_png(ProjectSettings.globalize_path(TitleArt.OUT_DIR + name + ".png"))
	# Previa: as camadas empilhadas, ampliada 2x.
	var preview := (files["sky"] as Image).duplicate() as Image
	for layer: String in ["aurora", "landscape", "foreground"]:
		var img: Image = files[layer]
		preview.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	preview.blend_rect(files["logo"], Rect2i(Vector2i.ZERO, (files["logo"] as Image).get_size()), Vector2i(20, 18))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tools/_preview"))
	preview.resize(1280, 720, Image.INTERPOLATE_NEAREST)
	preview.save_png(ProjectSettings.globalize_path("res://tools/_preview/title_preview.png"))
	print("Arte da tela inicial: %d arquivos" % files.size())
	quit()


const Palette_ := preload("res://scripts/art/palette.gd")
