extends SceneTree
## Etapa 55 (2026-12-26): a floresta em pixel fino (chao, mato alto, plantas,
## pedras, lago, sitio do Tiao, altar e pagina), sem mudar caminhos nem colisoes.
##   godot --headless --path . --script res://tools/validate_stage55.gd

const FINE := "res://art/farm/"
const ART := "res://art/forest/"
const OLD_GRASS := "res://assets/environment/grass/forest_grass.png"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	GameState.clear_selection()
	GameState.reset_progress()
	PlayerProfile.reset()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	await _physics(8)
	while MainQuest.step() != MainQuest.Step.PAGE:
		MainQuest.advance()
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.FOREST_ID, &"from_farm")
	await _physics(6)
	var forest := regions.get_current_instance() as RegionBase
	_check(forest.fine_art, "a floresta está marcada como refeita")
	_check_ground(forest)
	_check_plants(forest)
	_check_objects(forest)
	main.queue_free()
	await _physics(2)
	print("TODOS OS TESTES PASSARAM" if _failures == 0 else "%d TESTES FALHARAM" % _failures)
	quit(mini(_failures, 1))


func _check_ground(forest: RegionBase) -> void:
	var size := forest.get_map_rect().size
	var ok := true
	for layer: String in ["DirtOverlay", "GrassOverlay", "TallGrass"]:
		var sprite := forest.get_node(layer) as Sprite2D
		ok = ok and sprite.texture.get_size() * sprite.scale == size and sprite.texture.resource_path.begins_with(ART)
	_check(ok, "terra, grama e mato alto cobrem o mapa, com 2 pixels por pixel do mundo")
	_check(not (forest.get_node("Decor") as CanvasItem).visible, "os enfeites antigos (tiles) não aparecem por baixo dos novos")
	var before := (load(OLD_GRASS) as Texture2D).get_image()
	var same := 0
	var total := 0
	for y in range(4, int(size.y), 8):
		for x in range(4, int(size.x), 8):
			total += 1
			var grass := StepSurface.at(forest, &"forest", forest.to_global(Vector2(x, y))) == StepSurface.GRASS
			same += int(grass == (before.get_pixel(x, y).a > 0.5))
	_check(float(same) / total > 0.97, "trilhas no mesmo lugar (%.1f%%)" % (100.0 * same / total))


func _check_plants(forest: RegionBase) -> void:
	var counts := {"Pine_": 0, "Bush_": 0, "BushForest_": 0, "Tree_": 0, "TreeBig_": 0}
	var ok := true
	var rocks := 0
	for child in forest.get_entities().get_children():
		var sprite := child.get_node_or_null("Sprite") as Sprite2D
		if sprite == null:
			continue
		if child is WorldRock:
			rocks += 1
			ok = ok and _is_dressed(sprite, FINE)
		for kind: String in counts:
			if String(child.name).begins_with(kind):
				counts[kind] += 1
				ok = ok and _is_dressed(sprite, FINE)
	_check(ok and rocks > 50 and counts.values().min() > 40, "todas as plantas e pedras usam o desenho novo (%s, %d pedras)" % [counts, rocks])
	var shade := true
	for sprite: Sprite2D in forest.get_node("Shadows").get_children():
		shade = shade and _is_dressed(sprite, FINE)
	_check(shade, "as sombras das copas usam o desenho novo")


func _check_objects(forest: RegionBase) -> void:
	var water := forest.get_node("Pond/Water") as AnimatedSprite2D
	var frames := water.sprite_frames
	var pond := water.scale == FineSprite.SCALE and frames.get_frame_count(&"default") == 5
	for i in frames.get_frame_count(&"default"):
		pond = pond and frames.get_frame_texture(&"default", i).resource_path.begins_with(ART)
	_check(pond, "o lago tem os 5 quadros novos")
	var yard := true
	for thing: String in ["FenceBack", "FenceFront", "FenceLeft", "FenceRight", "Cart", "Sign"]:
		yard = yard and _is_dressed(forest.get_node("Entities/RancherYard/%s/Sprite" % thing) as Sprite2D, ART)
	_check(yard, "cercas, carroça e placa do Tião no desenho novo")
	var altar := MainQuestYard.altar_of(forest)
	var page := MainQuestYard.page_of(forest)
	_check(altar != null and _is_dressed(altar.get_node("Sprite") as Sprite2D, FINE), "o altar do guardião está no desenho novo")
	_check(page != null and _is_dressed(page.get_node("Sprite") as Sprite2D, FINE), "a página do diário está no desenho novo")
	for id: String in ["stone", "fire"]:
		_check(not FineNature.path_for("res://art/heart/sprites/altar_%s.png" % id).is_empty(), "altar de %s já desenhado" % id)


func _is_dressed(sprite: Sprite2D, folder: String) -> bool:
	return sprite.texture.resource_path.begins_with(folder) and sprite.scale.abs() == FineSprite.SCALE and sprite.global_scale.x > 0.0


func _physics(count: int) -> void:
	for i in count:
		await physics_frame
