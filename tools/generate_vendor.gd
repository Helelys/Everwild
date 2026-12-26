extends SceneTree
## Folha e SpriteFrames da mascate da praca e da Aurora (2026-12-23).
## Uso: godot --headless --path . --script res://tools/generate_vendor.gd [-- <id> <pasta em art/>]
##      (rode, depois --import, e rode de novo para gravar os quadros)

const TownArt := preload("res://tools/town_art.gd")
const PLAYER_SHEET := "res://assets/characters/player/player_sheet.png"
const TEMPLATE := "res://assets/characters/npc/dalva_frames.tres"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var id := StringName(args[0]) if args.size() > 1 else &"mascate"
	var folder := args[1] if args.size() > 1 else "village"
	var sheet := "res://art/%s/%s_sheet.png" % [folder, id]
	var target := "res://art/%s/%s_frames.tres" % [folder, id]
	var player := Image.load_from_file(ProjectSettings.globalize_path(PLAYER_SHEET))
	TownArt.npc_sheet(player, id).save_png(ProjectSettings.globalize_path(sheet))
	# Pixel fino: o desenho atual vem de generate_fine_characters.gd.
	var fine := ResourceLoader.exists(target) and FineSprite.is_fine(load(target) as SpriteFrames)
	if ResourceLoader.exists(sheet) and not fine:
		var frames := (load(TEMPLATE) as SpriteFrames).duplicate(true) as SpriteFrames
		for anim in frames.get_animation_names():
			for i in frames.get_frame_count(anim):
				var atlas := (frames.get_frame_texture(anim, i) as AtlasTexture).duplicate() as AtlasTexture
				atlas.atlas = load(sheet) as Texture2D
				frames.set_frame(anim, i, atlas, frames.get_frame_duration(anim, i))
		print(target, " ", error_string(ResourceSaver.save(frames, target)))
	quit()
