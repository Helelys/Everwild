extends SceneTree
## Capturas da fazenda com o paredao de rocha e a caixa de vendas ao lado da
## casa (1920x1080):
##   godot --path . --resolution 1920x1080 --script res://tools/capture_farm_cliffs.gd
## Saida: production/qa/evidence/fazenda_paredao_*.png

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const OUT_DIR := "res://production/qa/evidence"
## Pontos (em px do mundo) onde o jogador fica em cada foto.
const SHOTS := {
	"fazenda_paredao_casa_caixa": Vector2(470, 150),
	"fazenda_paredao_canto_porteira": Vector2(880, 300),
	"fazenda_paredao_canto_sul": Vector2(100, 600),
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
	quit(0)


func _physics(n: int) -> void:
	for i in n:
		await physics_frame
