extends SceneTree
## Capturas da grama V3 (PNG por cima da terra) na fazenda e na cidade
## (1920x1080):
##   godot --path . --resolution 1920x1080 --script res://tools/capture_grass_v3.gd
## Saida: production/qa/evidence/grama_v3_*.png

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUT_DIR := "res://production/qa/evidence"
## Pontos (em px do mundo) onde o jogador fica em cada foto.
const SHOTS := {
	"grama_v3_fazenda_casa": Vector2(380, 230),
	"grama_v3_fazenda_trilha": Vector2(520, 380),
	"grama_v3_fazenda_roca": Vector2(520, 520),
}
## Na floresta, o jogador fica ao lado da mancha (os encontros ficam
## bloqueados durante as fotos).
const FOREST_SHOTS := {
	"grama_v3_floresta_capim_alto": Vector2(30 * 16 + 8, 24 * 16),
	"grama_v3_floresta_capim_dentro": Vector2(38 * 16 + 8, 33 * 16 + 8),
}
const TOWN_SHOTS := {
	"grama_v3_cidade_praca": Vector2(384, 400),
}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main: Node = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	await _physics(10)
	var regions = main.get_node("Regions")
	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	await _physics(4)
	var player = regions.get_player()
	for shot: String in SHOTS:
		player.global_position = SHOTS[shot]
		await _physics(2)
		for cam in player.find_children("*", "Camera2D", true, false):
			(cam as Camera2D).reset_smoothing()
		for i in 20:
			await physics_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s.png" % [OUT_DIR, shot]
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
		print("Captura: ", path)
	regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _physics(4)
	player = regions.get_player()
	for shot: String in TOWN_SHOTS:
		player.global_position = TOWN_SHOTS[shot]
		await _physics(2)
		for cam in player.find_children("*", "Camera2D", true, false):
			(cam as Camera2D).reset_smoothing()
		for i in 20:
			await physics_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s.png" % [OUT_DIR, shot]
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
		print("Captura: ", path)
	regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _physics(4)
	player = regions.get_player()
	var region: Node = regions.get_current_region() if regions.has_method("get_current_region") else null
	for enc in root.find_children("GrassEncounters", "", true, false):
		enc.call("set_blocked", true)
	for shot: String in FOREST_SHOTS:
		player.global_position = FOREST_SHOTS[shot]
		await _physics(2)
		for cam in player.find_children("*", "Camera2D", true, false):
			(cam as Camera2D).reset_smoothing()
		for i in 20:
			await physics_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s.png" % [OUT_DIR, shot]
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
		print("Captura: ", path)
	quit(0)


func _physics(n: int) -> void:
	for i in n:
		await physics_frame
