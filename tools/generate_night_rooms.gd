extends SceneTree
## Versao de noite das salas pintadas (2026-12-23): sem sol no piso e com o ceu
## escuro nas janelas. NightRooms (scripts/world/night_rooms.gd) troca o fundo
## pelo de mesmo nome em res://art/night_rooms/.
## Uso: godot --headless --path . --script res://tools/generate_night_rooms.gd
##      (rode depois de mudar uma sala, e --import em seguida)

const Interior := preload("res://tools/interior_art.gd")
const Civic := preload("res://tools/civic_art.gd")
const FurnitureShop := preload("res://tools/furniture_shop_art.gd")
const HomeUpgrade := preload("res://tools/home_upgrade_art.gd")
const Cabin := preload("res://tools/cabin_art.gd")
const Tavern := preload("res://tools/tavern_art.gd")
const OUT := "res://art/night_rooms/"


func _initialize() -> void:
	Interior.night = true
	var atlas := Cabin.interior_atlas()
	var rooms := {
		"shop_room": Interior.shop_room(), "smithy_room": Interior.smithy_room(),
		"hospital_room": Civic.hospital_room(), "lab_room": Civic.lab_room(),
		"furniture_shop_room": FurnitureShop.room(), "carpentry_room": HomeUpgrade.carpentry_room(),
		"cabin_room": Cabin.room(), "cabin_room_east": HomeUpgrade.room_east(),
		"cabin_room_west": HomeUpgrade.room_west(), "tavern_room": Tavern.room(),
		"window_tile": atlas.get_region(Rect2i(Cabin.TILE_WALL_WINDOW * 16, 0, 16, 16)),
	}
	Interior.night = false
	var failures := 0
	for room: String in rooms:
		var err := (rooms[room] as Image).save_png(ProjectSettings.globalize_path(OUT + room + ".png"))
		print("%s: %s" % [room, error_string(err)])
		failures += int(err != OK)
	quit(1 if failures > 0 else 0)
