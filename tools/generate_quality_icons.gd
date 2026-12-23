extends SceneTree
## Icones das colheitas prata e ouro (2026-12-23): o icone da cultura com a
## estrela no canto de baixo a' esquerda (a quantidade fica no da direita).
## Uso: godot --headless --path . --script res://tools/generate_quality_icons.gd
##      (depois rode com --import)

const CropData := preload("res://scripts/farming/crop_data.gd")
const STAR := "res://art/farming/sprites/star_%s.png"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CropQuality.ICON_DIR))
	for crop in CropData.ids():
		for quality: StringName in [CropQuality.SILVER, CropQuality.GOLD]:
			var icon := _image(CropData.icon_path(crop))
			var star := _image(STAR % quality)
			icon.blend_rect(star, Rect2i(Vector2i.ZERO, star.get_size()), Vector2i(0, icon.get_height() - star.get_height()))
			icon.save_png(ProjectSettings.globalize_path("%s%s.png" % [CropQuality.ICON_DIR, CropQuality.item_for(crop, quality)]))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FishingConfig.QUALITY_DIR))
	for fish in FishingConfig.shared().ids():
		for quality: StringName in [CropQuality.SILVER, CropQuality.GOLD]:
			var icon := _image("%s%s.png" % [FishingConfig.ICON_DIR, fish])
			var star := _image(STAR % quality)
			icon.blend_rect(star, Rect2i(Vector2i.ZERO, star.get_size()), Vector2i(0, icon.get_height() - star.get_height()))
			icon.save_png(ProjectSettings.globalize_path("%s%s.png" % [FishingConfig.QUALITY_DIR, CropQuality.item_for(fish, quality)]))
	quit()


func _image(path: String) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	image.convert(Image.FORMAT_RGBA8)
	return image
