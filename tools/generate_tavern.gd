extends SceneTree
## Arte da taverna e folha do taverneiro Nilo (2026-12-23):
##   godot --headless --path . --script res://tools/generate_tavern.gd
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_tavern.gd   (quadros do Nilo)
##   godot --headless --path . --script res://tools/generate_town.gd -- scenes tavern tavern_counter tavern_hearth tavern_table_0 tavern_table_1 tavern_table_2 tavern_table_3 town
##   godot --headless --path . --script res://tools/generate_night_rooms.gd   (salao de noite)

const Art := preload("res://tools/tavern_art.gd")
const TownArt := preload("res://tools/town_art.gd")
const OUT := "res://art/tavern/"
const PLAYER_SHEET := "res://assets/characters/player/player_sheet.png"
const TEMPLATE := "res://assets/characters/npc/dalva_frames.tres"
const SHEET := OUT + "nilo_sheet.png"
const FRAMES := OUT + "nilo_frames.tres"


func _initialize() -> void:
	var player := Image.load_from_file(ProjectSettings.globalize_path(PLAYER_SHEET))
	var images := {"tavern": Art.facade(), "tavern_room": Art.room(), "tavern_counter": Art.counter(),
		"tavern_hearth": Art.hearth(), "emotes": Art.emotes(), "nilo_sheet": TownArt.npc_sheet(player, &"nilo")}
	for i in 4:
		images["tavern_table_%d" % i] = Art.table(i)
	for image: String in images:
		(images[image] as Image).save_png(ProjectSettings.globalize_path(OUT + image + ".png"))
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
