extends SceneTree
## Etapa 65 (2026-12-26): icones da mochila em pixel fino.
##   godot --headless --path . --script res://tools/validate_stage65.gd

const ItemData := preload("res://scripts/inventory/item_data.gd")
const FINE_SIZE := Vector2(32, 32)

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	_check_catalog()
	await _check_screens()
	await _check_ground()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _check_catalog() -> void:
	var missing: Array[StringName] = []
	var cut: Array[StringName] = []
	var seen := {}
	var twins: Array[String] = []
	for id: StringName in ItemData.item_ids():
		if not ResourceLoader.exists(ItemData.icon_path(id)) or ItemData.icon(id).get_size() != FINE_SIZE:
			missing.append(id)
			continue
		var image := ItemData.icon(id).get_image()
		var used := image.get_used_rect()
		if used.size.x < 10 or used.size.y < 10:
			cut.append(id)
		var key := image.get_data().hex_encode().md5_text()
		if seen.has(key):
			twins.append("%s = %s" % [id, seen[key]])
		seen[key] = id
	_check(missing.is_empty(), "os %d itens têm ícone de 32x32 %s" % [ItemData.item_ids().size(), missing])
	_check(cut.is_empty(), "nenhum ícone vazio ou pequeno demais %s" % [cut])
	_check(twins.is_empty(), "nenhum ícone repetido %s" % [twins])
	_check(ItemData.icon(&"nada_disso") == null, "item que não existe não tem ícone")


func _is_dressed(rect: TextureRect) -> bool:
	return rect.size == ItemIcon.SIZE and rect.material == ItemIcon.MATERIAL \
		and rect.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR and rect.expand_mode == TextureRect.EXPAND_IGNORE_SIZE


## Todo icone de item em qualquer tela tem 16x16 e a mesma nitidez.
func _check_screens() -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(&"varkhan")
	var main := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	for i in 20:
		await process_frame
	var inventory := main.get("_inventory") as Inventory
	for id: StringName in [&"carrot", &"axe", &"potion", &"sardine_gold", &"wood"]:
		inventory.add_item(id, 3)
	var ui := main.get_node("GameUI")
	for method: String in ["toggle_inventory", "open_inventory", "open_backpack"]:
		if ui.has_method(method):
			ui.call(method)
			break
	for i in 10:
		await process_frame
	var wrong: Array[String] = []
	var count := 0
	for rect: TextureRect in main.find_children("*", "TextureRect", true, false):
		if ItemIcon.is_item(rect.texture):
			count += 1
			if not _is_dressed(rect):
				wrong.append(String(rect.get_path()))
	_check(count >= 10, "a mochila e a barra mostram os ícones (%d)" % count)
	_check(wrong.is_empty(), "todos com 16x16 e nítidos %s" % [wrong])
	var row := OfferRow.create("Row", ItemData.icon(&"feed"), Vector2(22, 22), Vector2(200, 24), "Comprar", func() -> void: pass)
	_check(_is_dressed(row.find_child("Icon", true, false) as TextureRect), "a linha de compra mostra o ícone com 16x16")
	row.free()
	main.queue_free()
	await process_frame


func _check_ground() -> void:
	var drop := ItemDrop.new()
	root.add_child(drop)
	drop.setup(ItemData.WOOD, Inventory.new(), null, GatheringConfig.new(), Vector2.ZERO, Vector2(8, 0))
	var sprite := drop.get_node("Icon") as Sprite2D
	_check(sprite.scale == FineSprite.SCALE and sprite.texture.get_size() == FINE_SIZE, "o item no chão usa o ícone em pixel fino")
	drop.free()
	await process_frame
