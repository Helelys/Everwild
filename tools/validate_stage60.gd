extends SceneTree
## Etapa 60 (2026-12-26): caverna em pixel fino, sem mudar o sorteio dos
## andares, as colisoes, as escadas nem a chave.
##   godot --headless --path . --script res://tools/validate_stage60.gd

const FINE := "res://art/farm/"
const OLD := "res://assets/environment/cave/"
const CONFIG := preload("res://assets/data/cave.tres")
## Andar com pedra, com cobre e com os tres minerios.
const FLOORS: Array[int] = [2, 12, 48]
const SEED := 77

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	_check_sizes()
	var cave := (load(RegionCatalog.CAVE_SCENE_PATH) as PackedScene).instantiate() as CaveFloor
	root.add_child(cave)
	_check(cave.fine_art, "a caverna usa o pixel fino")
	for floor_number in FLOORS:
		cave.build(floor_number, SEED)
		await _physics(2)
		_check_floor(cave, floor_number)
	_check_stairs(cave)
	cave.queue_free()
	await _physics(2)
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


## O sorteio mede as pecas antigas: as novas precisam ter o mesmo tamanho no mundo.
func _check_sizes() -> void:
	var wrong: Array[String] = []
	for item: String in ["stairs_up.png", "stairs_down.png", "key.png"]:
		_compare(item, FINE + "cave/" + item, wrong)
	_check(wrong.is_empty(), "peças novas do tamanho das antigas %s" % [wrong])


func _compare(old: String, fine: String, wrong: Array[String]) -> void:
	var before := load(OLD + old) as Texture2D
	var after := load(fine) as Texture2D if ResourceLoader.exists(fine) else null
	if after == null or after.get_size() * FineSprite.SCALE != before.get_size():
		wrong.append(fine.get_file())


func _check_floor(cave: CaveFloor, floor_number: int) -> void:
	var layout := cave.get_layout()
	var tag := "andar %d: " % floor_number
	_check(layout == CaveLayout.generate(floor_number, SEED, CONFIG), tag + "a mesma semente dá o mesmo andar")
	var ground := cave.get_ground()
	var walls := cave.get_node("Walls") as TileMapLayer
	_check(not ground.visible and not walls.visible and walls.collision_enabled, tag + "camadas antigas só com a colisão")
	var size: Vector2i = layout["size"]
	_check(cave.get_map_rect().size == Vector2(size * 16), tag + "mapa do mesmo tamanho")
	var old: Array[String] = []
	for sprite: Sprite2D in cave.find_children("*", "Sprite2D", true, false):
		if sprite.is_queued_for_deletion() or sprite.texture == null:
			continue
		if not sprite.texture.resource_path.begins_with(FINE) or sprite.global_scale.abs() != FineSprite.SCALE:
			old.append("%s: %s" % [sprite.get_parent().name, sprite.texture.resource_path.get_file()])
	_check(old.is_empty(), tag + "nenhum desenho antigo %s" % [old.slice(0, 4)])
	# Toda pedra da beirada nasce em rocha, nunca solta no chao.
	var rim := CaveWalls.rim(layout)
	_check(rim.size() > 100 and rim.all(func(stone: Dictionary) -> bool:
		return not CaveLayout.is_open(layout, CaveLayout.cell_of(stone["pos"] - Vector2(0, CaveWalls.FOOT)))),
		tag + "beirada de pedras em cima da rocha (%d)" % rim.size())
	var details := CaveGround.pick_details(layout, CONFIG)
	var clear := not details.is_empty() and details == CaveGround.pick_details(layout, CONFIG)
	var ores := CaveRules.ores_for(floor_number, CONFIG)
	for detail: Dictionary in details:
		clear = clear and CaveLayout.is_open(layout, detail["cell"]) and not (layout["blocked"] as Dictionary).has(detail["cell"])
		for ore: StringName in CaveGround.SHARDS:
			clear = clear and (int(detail["frame"]) != CaveGround.SHARDS[ore] or ore in ores)
	_check(clear, tag + "detalhes só no chão livre, com lascas do minério certo (%d)" % details.size())


func _check_stairs(cave: CaveFloor) -> void:
	var up := cave.get_up_stairs()
	var sprite := up.get_node("Sprite") as Sprite2D
	_check(up.locked and sprite.frame == 1, "a escada começa com o portão fechado")
	cave.reveal_key(cave.get_layout()["spawn"]).pick()
	_check(not up.locked and sprite.frame == 0, "a chave abre o portão")


func _physics(count: int) -> void:
	for i in count:
		await physics_frame
