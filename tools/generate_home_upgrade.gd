extends SceneTree
## Grava as imagens da reforma da casa e da marcenaria (2026-12-21):
##   godot --headless --path . --script res://tools/generate_home_upgrade.gd -- art
##   godot --headless --path . --import
##   godot --headless --path . --script res://tools/generate_town.gd -- scenes carpentry town dalva workbench lumber_rack
## As fachadas e os comodos novos sao desenhados em tools/home_upgrade_art.gd;
## a marcenaria, a marceneira e os moveis da oficina entram nas cenas da vila
## pelo tools/generate_town.gd (BUILDINGS, NPCS, PAINTED_ROOMS, ROOM_PROPS).

const Art := preload("res://tools/home_upgrade_art.gd")
const TownArt := preload("res://tools/town_art.gd")

const PLAYER_SHEET := "res://assets/characters/player/player_sheet.png"
const NPC_DIR := "res://assets/characters/npc/"
const TOWN_DIR := "res://assets/town/"
const OBJECTS_DIR := "res://assets/objects/"

var _failures := 0


func _initialize() -> void:
	var phase: String = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else ""
	if phase != "art":
		push_error("Use -- art")
		quit(1)
		return
	_save(Art.house(), OBJECTS_DIR + "house_level1.png")
	_save(Art.manor(), OBJECTS_DIR + "house_level2.png")
	_save(Art.room_east(), OBJECTS_DIR + "cabin_room_east.png")
	_save(Art.room_west(), OBJECTS_DIR + "cabin_room_west.png")
	_save(Art.carpentry_facade(), TOWN_DIR + "carpentry.png")
	_save(Art.carpentry_room(), TOWN_DIR + "carpentry_room.png")
	_save(Art.workbench(), TOWN_DIR + "workbench.png")
	_save(Art.lumber_rack(), TOWN_DIR + "lumber_rack.png")
	var sheet := Image.load_from_file(ProjectSettings.globalize_path(PLAYER_SHEET))
	_save(TownArt.npc_sheet(sheet, &"dalva"), NPC_DIR + "dalva_sheet.png")
	quit(1 if _failures > 0 else 0)


func _save(img: Image, path: String) -> void:
	var err := img.save_png(ProjectSettings.globalize_path(path))
	if err != OK:
		push_error("Falhou ao gravar %s (%d)" % [path, err])
		_failures += 1
	else:
		print("%s: OK" % path)
