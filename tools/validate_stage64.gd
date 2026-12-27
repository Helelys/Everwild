extends SceneTree
## Etapa 64 (2026-12-26): cidade da abertura e onibus em pixel fino.
##   godot --headless --path . --script res://tools/validate_stage64.gd

const FINE := "res://art/city/"

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	var city := (load(RegionCatalog.CITY_SCENE_PATH) as PackedScene).instantiate() as RegionBase
	root.add_child(city)
	await process_frame
	var backdrop := city.get_node("Backdrop") as Sprite2D
	_check(city.fine_art and backdrop.texture.resource_path.begins_with(FINE), "cidade com a arte nova")
	_check(backdrop.texture.get_size() * backdrop.scale == city.get_map_rect().size, "o desenho cobre a cidade toda")
	for id: String in ["Neon", "Steam"]:
		var sprite := city.get_node(id) as AnimatedSprite2D
		_check(sprite.is_playing() and sprite.sprite_frames.get_frame_count(&"default") > 1 and sprite.scale == FineSprite.SCALE, "%s se mexe" % id)
	city.free()
	await _check_bus()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


## Na abertura de verdade: o onibus chega, do tamanho certo e na rua.
func _check_bus() -> void:
	GameState.clear_selection()
	PlayerProfile.reset()
	PlayerProfile.player_name = "Bia"
	PlayerProfile.intro_pending = true
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	var ui := main.get_node("GameUI")
	var bus: Sprite2D = null
	Engine.time_scale = 4.0
	for i in 2400:
		await process_frame
		if bool(ui.call("is_dialog_open")):
			(ui.call("get_dialog_box") as Node).call("advance")
		bus = main.find_child("Cutscene_bus", true, false) as Sprite2D
		if bus != null and bus.global_position.is_equal_approx(IntroCutscene.BUS_STOP):
			break
	Engine.time_scale = 1.0
	_check(bus != null and bus.global_position.is_equal_approx(IntroCutscene.BUS_STOP), "o ônibus para no ponto")
	if bus != null:
		var size := bus.texture.get_size() * bus.scale
		_check(bus.texture.resource_path == FINE + "bus.png" and size.x > 84.0 and size.x < 94.0 and bus.scale == FineSprite.SCALE,
			"ônibus em pixel fino, do tamanho antigo %s" % size)
	main.queue_free()
	await process_frame
