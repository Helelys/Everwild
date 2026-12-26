extends SceneTree
## Gera a folha de golpe do protagonista (tools/player_swing_art.gd) e
## acrescenta as animacoes das ferramentas (axe_*, hoe_*...) ao player_frames.tres, sem mexer
## nas animacoes de andar e parado. Em duas fases, porque a folha nova
## precisa ser importada antes de virar textura:
##   godot --headless --path . --script res://tools/generate_player_swing.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_player_swing.gd -- frames

const SwingArt := preload("res://tools/player_swing_art.gd")
const FRAMES_PATH := "res://assets/characters/player/player_frames.tres"
const PREVIEW_PATH := "res://tools/_preview/player_swing_preview.png"


func _initialize() -> void:
	var phase := "art"
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		phase = args[0]
	if phase == "art":
		var sheet: Image = SwingArt.build_sheet()
		sheet.save_png(ProjectSettings.globalize_path(SwingArt.SHEET_PATH))
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tools/_preview"))
		var preview := sheet.duplicate() as Image
		preview.resize(sheet.get_width() * 3, sheet.get_height() * 3, Image.INTERPOLATE_NEAREST)
		preview.save_png(ProjectSettings.globalize_path(PREVIEW_PATH))
		print("Folha de golpe gerada: ", SwingArt.SHEET_PATH)
	else:
		var frames := load(FRAMES_PATH) as SpriteFrames
		if FineSprite.is_fine(frames):
			print("player_frames.tres em pixel fino: use generate_fine_characters.gd")
			quit()
			return
		SwingArt.add_animations(frames, load(SwingArt.SHEET_PATH) as Texture2D)
		var err := ResourceSaver.save(frames, FRAMES_PATH)
		print("Animações de golpe no player_frames.tres: ", error_string(err))
	quit()
