extends SceneTree
## Etapa 56 (2026-12-26): a vila em pixel fino (chao, praca, paredao, predios,
## fonte, postes e projetos), sem mudar caminhos, portas nem colisoes.
##   godot --headless --path . --script res://tools/validate_stage56.gd

const FINE := "res://art/farm/"
const ART := "res://art/town/"
const BUILDINGS := {"Shop": &"shop", "Smithy": &"smithy", "Hospital": &"hospital", "FurnitureShop": &"furniture_shop",
	"Carpentry": &"carpentry", "Tavern": &"tavern", "HouseA": &"house_a", "HouseB": &"house_b", "HouseC": &"house_c", "Atelier": &"atelier"}
const PROJECTS: Array[StringName] = [VillageProjects.GREENHOUSE, VillageProjects.RESEARCH, VillageProjects.FESTIVAL]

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
	var regions := main.get_node("Regions") as RegionManager
	regions.change_region(RegionCatalog.TOWN_ID, &"from_farm")
	await _physics(6)
	var town := regions.get_current_instance() as RegionBase
	_check(town.fine_art, "a vila está marcada como refeita")
	_check_ground(town)
	_check_buildings(town)
	_check_objects(town)
	await _check_projects(town)
	GameState.reset_progress()
	main.queue_free()
	await _physics(2)
	print("TODOS OS TESTES PASSARAM" if _failures == 0 else "%d TESTES FALHARAM" % _failures)
	quit(mini(_failures, 1))


func _check_ground(town: RegionBase) -> void:
	var size := town.get_map_rect().size
	var ok := true
	for layer: String in ["DirtOverlay", "GrassOverlay", "CliffsOverlay"]:
		var sprite := town.get_node(layer) as Sprite2D
		ok = ok and sprite.texture.get_size() * sprite.scale == size and sprite.texture.resource_path.begins_with(ART)
	_check(ok, "terra, grama e paredão cobrem o mapa, com 2 pixels por pixel do mundo")
	var plaza := town.get_node("PlazaFloor") as Sprite2D
	_check(plaza.scale == FineSprite.SCALE and plaza.texture.get_size() * plaza.scale == Vector2(288, 208), "a praça tem o mesmo tamanho")
	var cliffs := town.get_node("Cliffs") as TileMapLayer
	_check(not cliffs.visible and cliffs.collision_enabled and not (town.get_node("Decor") as CanvasItem).visible,
		"paredão antigo só como colisão e enfeites antigos escondidos")
	# Meio de cada rua: pisa em terra (ou na pedra da praca); longe delas, grama.
	var roads: Array[Rect2i] = town.get_node("GrassOverlay").get_meta(&"road_rects", town.get_meta(&"road_rects", [] as Array[Rect2i]))
	var streets := not roads.is_empty()
	for rect in roads:
		streets = streets and StepSurface.at(town, &"town", town.to_global(Vector2(rect.position * 16) + Vector2(rect.size * 8))) != StepSurface.GRASS
	_check(streets, "as %d ruas continuam no lugar" % roads.size())
	_check(StepSurface.at(town, &"town", town.to_global(Vector2(400, 260))) == StepSurface.STONE, "passo de pedra na praça")
	_check(StepSurface.at(town, &"town", town.to_global(Vector2(330, 480))) == StepSurface.GRASS, "passo de grama no gramado")


func _check_buildings(town: RegionBase) -> void:
	for id: String in BUILDINGS:
		var house := town.get_entities().get_node(id)
		var sprite := house.get_node("Sprite") as Sprite2D
		var door := house.get_node("Door")
		var foot := (sprite.offset.y + sprite.texture.get_height() * 0.5) * sprite.scale.y
		_check(_is_dressed(sprite, FINE) and absf(foot) <= 0.5 and StringName(door.get("target_region")) == BUILDINGS[id],
			"%s: desenho novo, pé no lugar e a mesma porta" % id)


func _check_objects(town: RegionBase) -> void:
	var counts := {"Lamp_": 0, "Tree": 0, "Bush_": 0, "Well": 0, "Bench_": 0}
	var ok := true
	for child in town.get_entities().get_children():
		var sprite := child.get_node_or_null("Sprite") as Sprite2D
		for kind: String in counts:
			if String(child.name).begins_with(kind):
				counts[kind] += 1
				ok = ok and sprite != null and _is_dressed(sprite, FINE)
				if not ok:
					print("  sem desenho novo: ", child.name)
	_check(ok and counts.values().min() > 0, "postes, árvores, arbustos, poço e bancos no desenho novo (%s)" % counts)
	var lamp := town.get_entities().get_node("Lamp_01") as LampPost
	var post := lamp.get_node("Sprite") as Sprite2D
	lamp.set_lit(true, true)
	_check(lamp.is_lit() and post.hframes == 2 and post.frame == LampPost.FRAME_ON, "o poste acende com o desenho novo")
	lamp.set_lit(false, true)
	var water := town.get_entities().get_node("Fountain/Sprite") as AnimatedSprite2D
	var frames := water.sprite_frames
	var fine := water.scale == FineSprite.SCALE and frames.get_frame_count(&"default") == 5
	for i in frames.get_frame_count(&"default"):
		fine = fine and frames.get_frame_texture(&"default", i).get_size() == Vector2(160, 192)
	_check(fine and water.is_playing(), "a fonte tem os 5 quadros novos")
	_check(_is_dressed(town.get_entities().get_node("ProjectBoard/Sprite") as Sprite2D, FINE + "village/"), "o quadro da praça no desenho novo")


func _check_projects(town: RegionBase) -> void:
	for stage: VillageProjects.Stage in [VillageProjects.Stage.BUILDING, VillageProjects.Stage.DONE]:
		for id in PROJECTS:
			GameState.set_village_project(id, {"stage": stage})
		VillageYard.refresh(town, RegionCatalog.TOWN_ID)
		await _physics(2)
		var ok := true
		var total := 0
		for id in PROJECTS:
			for node in VillageYard.nodes_of(town, id):
				var sprite := (node if node is Sprite2D else node.get_node_or_null("Sprite")) as Sprite2D
				if sprite != null:
					total += 1
					ok = ok and _is_dressed(sprite, FINE + "village/")
		_check(ok and total >= 3, "projetos da vila (%s) no desenho novo: %d peças" % ["em obra" if stage == VillageProjects.Stage.BUILDING else "prontos", total])


func _is_dressed(sprite: Sprite2D, folder: String) -> bool:
	return sprite.texture.resource_path.begins_with(folder) and sprite.scale.abs() == FineSprite.SCALE and sprite.global_scale.x > 0.0


func _physics(count: int) -> void:
	for i in count:
		await physics_frame
