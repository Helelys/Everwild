extends SceneTree
## Validacao automatizada da Etapa 10: mochila de 30 espacos e telas no estilo
## caderno de madeira (mochila e monstros capturados), mais a noite escura.
##
## Cobre: 30 espacos, pilha ate' 99 que transborda para o espaco seguinte,
## mochila cheia aceitando so' o que cabe (add_item devolve o que entrou),
## space_for, remocao a partir das ultimas pilhas, totais por item (venda e
## bau), espacos de um item e mochila sem itens; a tela da mochila mostra 30
## espacos, numero da pilha, linha de detalhe e resumo; a tela de monstros
## mostra 5 espacos, ficha da criatura selecionada e troca de aba; e a luz
## das 22:00 e' bem mais escura que a do dia.
##
## Uso: godot --headless --path . --script res://tools/validate_stage10.gd

const ItemData = preload("res://scripts/inventory/item_data.gd")
const InventoryPanelScene := preload("res://scenes/ui/inventory_panel.tscn")
const SoulPanelScene := preload("res://scenes/ui/soul_panel.tscn")
const DAY_CYCLE := "res://assets/data/day_cycle.tres"
## Uma pilha cheia mais um pouco (transborda para o 2o espaco).
const OVERFLOW_AMOUNT := 120
## Brilho maximo aceito para a luz das 22:00 (a noite antiga ficava em 0.66).
const NIGHT_MAX_VALUE := 0.5

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== Validação da Etapa 10 (mochila e monstros) ===")
	_check_inventory_slots()
	await _check_inventory_panel()
	await _check_soul_panel()
	_check_night()
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d FALHA(S)" % _failures)
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _check_inventory_slots() -> void:
	var bag := Inventory.new()
	_check(bag.capacity == 30 and Inventory.MAX_STACK == 99 and bag.get_used_slots() == 0,
		"mochila nova: 30 espacos vazios, pilha máxima 99")
	_check(bag.add_item(ItemData.CARROT, OVERFLOW_AMOUNT) == OVERFLOW_AMOUNT,
		"adiciona %d cenouras de uma vez" % OVERFLOW_AMOUNT)
	var first = bag.get_slot(0)
	var second = bag.get_slot(1)
	_check(first != null and int(first["count"]) == 99 and second != null
		and int(second["count"]) == OVERFLOW_AMOUNT - 99 and bag.get_used_slots() == 2,
		"pilha enche em 99 e o resto vai para o espaco seguinte")
	_check(bag.get_count(ItemData.CARROT) == OVERFLOW_AMOUNT and bag.get_items().size() == 1
		and int(bag.get_items()[0]["count"]) == OVERFLOW_AMOUNT,
		"total por item soma as pilhas (venda e baú usam o total)")
	_check(bag.add_item(ItemData.CARROT, 5) == 5 and int(bag.get_slot(1)["count"]) == OVERFLOW_AMOUNT - 99 + 5
		and bag.get_used_slots() == 2,
		"novos itens completam a pilha incompleta antes de abrir espaco")
	_check(bag.remove_item(ItemData.CARROT, 30) and int(bag.get_slot(0)["count"]) == 95
		and bag.get_slot(1) == null and bag.get_used_slots() == 1,
		"remoção tira das últimas pilhas e libera o espaco vazio")
	_check(not bag.remove_item(ItemData.CARROT, 1000) and bag.get_count(ItemData.CARROT) == 95,
		"remover mais do que existe não altera nada")
	bag.clear()
	_check(bag.get_used_slots() == 0 and bag.get_total_items() == 0, "clear esvazia todos os espacos")
	var full_amount: int = 30 * 99
	_check(bag.add_item(ItemData.CARROT, full_amount + 10) == full_amount and bag.is_full()
		and bag.space_for(ItemData.CARROT) == 0,
		"mochila cheia: entram só 30 x 99 itens e sobra espaco 0")
	_check(bag.add_item(ItemData.CARROT, 1) == 0, "mochila cheia recusa mais itens (devolve 0)")
	bag.remove_item(ItemData.CARROT, 50)
	_check(bag.space_for(ItemData.CARROT) == 50, "space_for conta o que cabe nas pilhas incompletas")
	_check(bag.add_item(&"pedra_inexistente", 1) == 0, "item fora do catálogo não entra")
	bag.free()


func _check_inventory_panel() -> void:
	var bag := Inventory.new()
	root.add_child(bag)
	var panel := InventoryPanelScene.instantiate()
	root.add_child(panel)
	await process_frame
	panel.call("bind", bag)
	panel.call("open")
	await process_frame
	var grid := panel.get_node_or_null("Frame/ItemsGrid") as GridContainer
	_check(grid != null and grid.get_child_count() == 30 and grid.columns == 10,
		"tela da mochila: 30 espacos em fileiras de 10")
	var empty := panel.get_node_or_null("Frame/EmptyLabel") as Label
	_check(empty != null and empty.visible and int(panel.call("get_slot_count")) == 0,
		"mochila vazia mostra o aviso")
	bag.add_item(ItemData.CARROT, OVERFLOW_AMOUNT)
	await process_frame
	var count_1 := panel.get_node("Frame/ItemsGrid/Slot_1/Count") as Label
	var count_2 := panel.get_node("Frame/ItemsGrid/Slot_2/Count") as Label
	var icon_3 := panel.get_node("Frame/ItemsGrid/Slot_3/Icon") as TextureRect
	_check(count_1.text == "99" and count_2.text == str(OVERFLOW_AMOUNT - 99) and icon_3.texture == null,
		"espacos mostram 99 e %d; o terceiro continua vazio" % (OVERFLOW_AMOUNT - 99))
	_check(int(panel.call("get_displayed_count", ItemData.CARROT)) == OVERFLOW_AMOUNT and not empty.visible,
		"quantidade exibida soma as pilhas e o aviso some")
	bag.remove_item(ItemData.CARROT, OVERFLOW_AMOUNT - 1)
	await process_frame
	_check(count_1.text.is_empty() and int(panel.call("get_displayed_count", ItemData.CARROT)) == 1,
		"pilha de 1 não mostra número (como no Stardew)")
	panel.call("set_summary", 4, 250, "2/5")
	_check((panel.get_node("Frame/DayLabel") as Label).text == "Primavera 4"
		and (panel.get_node("Frame/CoinsLabel") as Label).text == "250 moedas"
		and (panel.get_node("Frame/SoulsLabel") as Label).text == "Lumons: 2/5",
		"resumo mostra dia, moedas e monstros capturados")
	_check(panel.get_node_or_null("Frame/Tab_bag") != null and panel.get_node_or_null("Frame/Tab_monsters") != null
		and panel.get_node_or_null("Frame/CloseButton") != null,
		"abas Mochila e Monstros e botão de fechar presentes")
	var asked: Array[StringName] = []
	panel.connect(&"tab_requested", func(tab: StringName) -> void: asked.append(tab))
	(panel.get_node("Frame/Tab_monsters") as Button).pressed.emit()
	_check(asked == [&"monsters"], "aba Monstros pede a troca de tela")
	(panel.get_node("Frame/CloseButton") as Button).pressed.emit()
	_check(not panel.call("is_open"), "botão X fecha a mochila")
	panel.queue_free()
	bag.queue_free()
	await process_frame


func _check_soul_panel() -> void:
	var souls := SoulInventory.new()
	var panel := SoulPanelScene.instantiate()
	root.add_child(panel)
	await process_frame
	panel.call("bind", souls)
	panel.call("open")
	await process_frame
	_check(int(panel.call("get_slot_count")) == 5 and panel.call("get_capacity_text") == "0/5"
		and (panel.get_node("Frame/EmptyLabel") as Label).visible,
		"tela de monstros: 5 espacos, 0/5 e aviso de nenhum capturado")
	souls.add_soul(MonsterCatalog.NERITH_ID)
	souls.add_soul(MonsterCatalog.VARKHAN_ID)
	await process_frame
	_check(panel.call("get_capacity_text") == "2/5" and panel.call("get_selected_name") == "Nerith",
		"com 2 capturados a ficha mostra o primeiro (Nerith)")
	var element := panel.get_node("Frame/ElementLabel") as Label
	var stats := panel.get_node("Frame/StatsLabel") as Label
	_check(element.text == "Água" and stats.text.begins_with("HP 22"),
		"ficha mostra elemento e atributos da Nerith")
	panel.call("select_slot", 1)
	await process_frame
	_check(panel.call("get_selected_name") == "Varkhan" and element.text == "Fogo",
		"selecionar o 2o espaco mostra a ficha do Varkhan")
	var sprite := panel.get_node("Frame/Portrait/Sprite") as TextureRect
	_check(sprite.texture != null and sprite.size == LumonArt.size_of(sprite.texture),
		"retrato da ficha em tamanho real (sem esticar)")
	var names: Array = panel.call("get_slot_names")
	_check(names.size() == 5 and names[0] == "Nerith" and names[1] == "Varkhan" and names[2] == "",
		"nomes dos espacos na ordem de captura")
	var asked: Array[StringName] = []
	panel.connect(&"tab_requested", func(tab: StringName) -> void: asked.append(tab))
	(panel.get_node("Frame/Tab_bag") as Button).pressed.emit()
	_check(asked == [&"bag"], "aba Mochila pede a troca de tela")
	panel.queue_free()
	await process_frame


func _check_night() -> void:
	var config := load(DAY_CYCLE) as DayCycleConfig
	var clock := DayClock.new()
	clock.config = config
	var late: Color = clock.tint_at(22 * 60)
	var noon: Color = clock.tint_at(12 * 60)
	_check(late.v <= NIGHT_MAX_VALUE and noon.v >= 0.99,
		"noite das 22:00 bem escura (brilho %.2f) e meio-dia claro" % late.v)
	clock.free()
