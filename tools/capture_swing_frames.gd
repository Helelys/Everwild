extends SceneTree
## Captura de dentro do jogo os quadros do golpe com o corpo inteiro: uma
## grade com os 5 tempos (colunas) nas 4 direcoes (linhas), para machadinho e
## picareta. Executar SEM --headless:
##   godot --path . --resolution 1920x1080 --script res://tools/capture_swing_frames.gd
## Grava production/qa/evidence/golpe_machadinho_quadros.png e
## golpe_picareta_quadros.png.

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUT_DIR := "res://production/qa/evidence/"
const DIRECTIONS := ["down", "left", "right", "up"]
const CELL := Vector2i(260, 300)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var main: Node = (load(MAIN_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(main)
	for i in 8:
		await physics_frame
	main.get_node("GameUI").close_panels()
	var regions = main.get_node("Regions")
	regions.change_region(RegionCatalog.FARM_ID, &"from_cabin")
	var player: Node2D = regions.get_player()
	# Clareira do ponto inicial, longe de arvores.
	player.global_position = Vector2(25 * 16 + 8, 19 * 16 + 8)
	for i in 12:
		await physics_frame
	var sprite: AnimatedSprite2D = player.get_node("Sprite")
	for tool: String in ["axe", "pickaxe", "watering_can"]:
		var grid := Image.create(CELL.x * 5, CELL.y * DIRECTIONS.size(), false, Image.FORMAT_RGBA8)
		for d in DIRECTIONS.size():
			sprite.play(StringName("%s_%s" % [tool, DIRECTIONS[d]]))
			sprite.pause()
			for f in 5:
				sprite.frame = f
				await process_frame
				await process_frame
				await RenderingServer.frame_post_draw
				var shot := root.get_viewport().get_texture().get_image()
				var center := Vector2i(player.get_global_transform_with_canvas().origin * \
					(Vector2(shot.get_size()) / root.get_viewport().get_visible_rect().size))
				var rect := Rect2i(center.x - CELL.x / 2, center.y - CELL.y + 70, CELL.x, CELL.y)
				grid.blit_rect(shot, rect, Vector2i(f * CELL.x, d * CELL.y))
		var out := OUT_DIR + "golpe_%s_quadros.png" % {"axe": "machadinho", "pickaxe": "picareta", "watering_can": "regador"}[tool]
		grid.save_png(ProjectSettings.globalize_path(out))
		print("Captura: ", out)
	main.queue_free()
	quit(0)
