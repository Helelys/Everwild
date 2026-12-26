extends SceneTree
## Folha e SpriteFrames do fazendeiro Tiao (2026-12-22).
## Uso: godot --headless --path . --script res://tools/generate_rancher.gd
##      (rode, depois --import, e rode de novo para gravar os quadros)

const TownArt := preload("res://tools/town_art.gd")
const PLAYER_SHEET := "res://assets/characters/player/player_sheet.png"
const TEMPLATE := "res://assets/characters/npc/dalva_frames.tres"
const SHEET := "res://art/ranch/tiao_sheet.png"
const FRAMES := "res://art/ranch/tiao_frames.tres"


func _initialize() -> void:
	var player := Image.load_from_file(ProjectSettings.globalize_path(PLAYER_SHEET))
	TownArt.npc_sheet(player, &"tiao").save_png(ProjectSettings.globalize_path(SHEET))
	# Pixel fino: o desenho atual vem de generate_fine_characters.gd.
	if ResourceLoader.exists(SHEET) and not FineSprite.is_fine(load(FRAMES) as SpriteFrames):
		var frames := (load(TEMPLATE) as SpriteFrames).duplicate(true) as SpriteFrames
		for anim in frames.get_animation_names():
			for i in frames.get_frame_count(anim):
				var atlas := (frames.get_frame_texture(anim, i) as AtlasTexture).duplicate() as AtlasTexture
				atlas.atlas = load(SHEET) as Texture2D
				frames.set_frame(anim, i, atlas, frames.get_frame_duration(anim, i))
		print(FRAMES, " ", error_string(ResourceSaver.save(frames, FRAMES)))
	quit()
