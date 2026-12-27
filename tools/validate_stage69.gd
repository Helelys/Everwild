extends SceneTree
## Etapa 69 (2026-12-27): efeitos em pixel fino (FineFx): batalha, ferramentas e pesca.
##   godot --headless --path . --script res://tools/validate_stage69.gd

const TOOLS: Array[StringName] = [ToolFx.KIND_WOOD, ToolFx.KIND_STONE, ToolFx.KIND_DIRT, ToolFx.KIND_LEAF, ToolFx.KIND_WATER]

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	_check_sheets()
	await _check_battle()
	await _check_tools()
	_check_snap()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


## Quadros vazios ou encostados na borda da celula (o vizinho apareceria junto).
func _bad_cells(texture: Texture2D, cell: Vector2i) -> Array[Vector2i]:
	var img := texture.get_image()
	var bad: Array[Vector2i] = []
	for y in img.get_height() / cell.y:
		for x in img.get_width() / cell.x:
			var used := img.get_region(Rect2i(Vector2i(x, y) * cell, cell)).get_used_rect()
			if not used.has_area() or used.position.x < 1 or used.end.x > cell.x - 1 or used.position.y < 0 or used.end.y > cell.y:
				bad.append(Vector2i(x, y))
	return bad


func _check_sheets() -> void:
	var stages := (FineFx.STAGES.size() + 1) * 2
	_check(FineFx.PARTICLES.get_size() == Vector2(stages, FineFx.Kind.size()) * FineFx.CELL, "uma linha de partículas por material")
	_check(FineFx.SHOTS.get_size() == Vector2(FineFx.SHOT_FRAMES, MonsterData.Element.size()) * FineFx.SHOT_CELL, "um projétil por elemento")
	_check(FineFx.RIPPLE.get_size() == Vector2(FineFx.RIPPLE_CELL.x * FineFx.RIPPLE_FRAMES, FineFx.RIPPLE_CELL.y), "a onda tem 6 quadros")
	for sheet: Array in [["partículas", FineFx.PARTICLES, Vector2i(16, 16)], ["projéteis", FineFx.SHOTS, Vector2i(48, 48)],
			["ondas", FineFx.RIPPLE, Vector2i(48, 24)]]:
		var bad := _bad_cells(sheet[1], sheet[2])
		_check(bad.is_empty(), "%s: nenhum quadro vazio ou cortado %s" % [sheet[0], bad])


func _check_battle() -> void:
	var fx := BattleFx.new()
	root.add_child(fx)
	await process_frame
	_check(fx.material == FineBox.MATERIAL, "os efeitos da batalha são nítidos em qualquer janela")
	var rows := {}
	for element: MonsterData.Element in MonsterData.Element.values():
		_check(BattleFx.KITS.has(element) and BattleFx.SHOT_ROWS.has(element), "elemento %d tem partícula e projétil" % element)
		rows[BattleFx.SHOT_ROWS.get(element)] = true
		fx.shoot(Vector2.ZERO, Vector2(100, -40), element, 0.05)
		fx.burst(Vector2(100, 0), element)
	_check(rows.size() == MonsterData.Element.size(), "cada elemento usa o seu projétil")
	fx.dust(Vector2.ZERO)
	fx.aura(Vector2.ZERO, [Color.WHITE])
	fx.ring(Vector2.ZERO, Color.WHITE)
	await process_frame
	_check(not fx.is_idle(), "os efeitos aparecem")
	for i in 60:
		fx.call("_process", 0.05)
	_check(fx.is_idle(), "e somem sozinhos")
	fx.queue_free()


func _check_tools() -> void:
	for kind in TOOLS:
		var fx := ToolFx.spawn(root, Vector2(50, 50), kind)
		await process_frame
		_check(is_instance_valid(fx) and (fx.get("_parts") as Array).size() >= 7, "ferramenta %s solta partículas" % kind)
		fx.call("_process", ToolFx.LIFETIME)
		await process_frame
		_check(not is_instance_valid(fx), "%s some sozinho" % kind)


func _check_snap() -> void:
	_check(FineFx.snap(Vector2(3.2, 7.8)) == Vector2(3.0, 8.0) and FineFx.snap(Vector2(1.4, 0.6)) == Vector2(1.5, 0.5),
		"os efeitos encaixam na grade de meio pixel")
	_check(Fishing.BOBBER.get_size() == Vector2(12, 16), "a boia tem o dobro do detalhe")
