class_name SaveGame
extends RefCounted
## Jogo salvo em disco: 3 espacos em user://saves/slot_N.json (decisoes em
## docs/decisions/2026-12-22-salvamento.md).
##
## O arquivo guarda o estado estatico (GameState, PlayerProfile, Achievements)
## e o "mundo" que main.gd monta (mochila, moedas, relogio, energia,
## ferramentas e um retrato das regioes que mudam: fazenda e cabana).
##
## Fluxo: o menu chama start_new(slot) ou load_slot(slot) antes de abrir o
## jogo; main.gd le' pending_world no _ready e salva com write_slot() no fim de
## cada dia. A gravacao passa por um arquivo .tmp para um travamento no meio nao
## estragar o jogo salvo.

const SLOTS := 3
## 2 (2026-12-27): camas com tres casas de comprimento.
const VERSION := 2
const LONG_BEDS_VERSION := 2
## Marca no retrato de uma regiao salva com as camas curtas (main.gd arruma).
const SHORT_BEDS := "camas_curtas"
const DEFAULT_DIR := "user://saves"
## Regioes cujo conteudo muda e precisa ir para o arquivo.
const PERSISTENT_REGIONS: Array[StringName] = [&"farm", &"cabin", &"greenhouse"]
const ENTITIES := "Entities"
## Propriedades copiadas dos objetos do mapa (quando o objeto as tem).
const PROPS: Array[String] = ["piece_id", "orientation", "item_id", "days", "days_to_grow", "ore", "variant", "row", "col", "crop_id"]
const PLAYER_GROUP: StringName = &"player"
## Filhos que a reforma da casa recria sozinha (cabin_interior.gd).
const SKIP_PREFIX := "Wing_"

## Pasta dos espacos (os testes trocam por uma pasta propria).
static var base_dir: String = DEFAULT_DIR
## Espaco do jogo em andamento (-1 = nenhum: nada e' salvo).
static var current_slot: int = -1
## Mundo do jogo carregado, a aplicar por main.gd (vazio num jogo novo).
static var pending_world: Dictionary = {}


static func slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [base_dir, slot + 1]


static func has_slot(slot: int) -> bool:
	return FileAccess.file_exists(slot_path(slot)) or FileAccess.file_exists(slot_path(slot) + ".bak")


static func has_any() -> bool:
	for slot in SLOTS:
		if has_slot(slot):
			return true
	return false


## Resumo para a lista do menu: nome, fazenda, dia e moedas ({} sem jogo).
static func summary(slot: int) -> Dictionary:
	var data := read_slot(slot)
	return data.get("resumo", {}) as Dictionary if not data.is_empty() else {}


static func delete_slot(slot: int) -> void:
	for suffix: String in ["", ".tmp", ".bak"]:
		if FileAccess.file_exists(slot_path(slot) + suffix):
			DirAccess.remove_absolute(slot_path(slot) + suffix)


## Jogo novo no espaco `slot`: apaga o que havia e zera o progresso.
static func start_new(slot: int) -> void:
	delete_slot(slot)
	current_slot = slot
	pending_world = {}
	GameState.clear_selection()
	GameState.reset_progress()
	GameState.clear_souls()
	Achievements.reset()


## Carrega o espaco para continuar. False se nao ha jogo ou o arquivo nao abre.
static func load_slot(slot: int) -> bool:
	var data := read_slot(slot)
	if data.is_empty():
		return false
	PlayerProfile.load_save(data.get("perfil", {}) as Dictionary)
	GameState.load_save(data.get("jogo", {}) as Dictionary)
	Achievements.load_save(data.get("conquistas", []) as Array)
	pending_world = data.get("mundo", {}) as Dictionary
	if int(data.get("versao", 1)) < LONG_BEDS_VERSION:
		for snapshot: Variant in (pending_world.get("regioes", {}) as Dictionary).values():
			if snapshot is Dictionary:
				(snapshot as Dictionary)[SHORT_BEDS] = true
	current_slot = slot
	return true


## True quando o jogo aberto veio de um espaco salvo (e ainda nao foi aplicado).
static func is_loading() -> bool:
	return not pending_world.is_empty()


static func read_slot(slot: int) -> Dictionary:
	for path: String in [slot_path(slot), slot_path(slot) + ".bak"]:
		if not FileAccess.file_exists(path):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			return parsed
	return {}


## Grava o espaco. `world` vem de main.gd; `day` e `coins` vao para o resumo.
static func write_slot(slot: int, world: Dictionary, day: int, coins: int) -> Error:
	if slot < 0 or slot >= SLOTS:
		return ERR_INVALID_PARAMETER
	DirAccess.make_dir_recursive_absolute(base_dir)
	var data := {
		"versao": VERSION,
		"resumo": {"nome": PlayerProfile.player_name, "fazenda": PlayerProfile.farm_name, "dia": day,
			"moedas": coins, "salvo_em": Time.get_datetime_string_from_system(false, true)},
		"perfil": PlayerProfile.to_save(),
		"jogo": GameState.to_save(),
		"conquistas": Achievements.to_save(),
		"mundo": world,
	}
	var path := slot_path(slot)
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(path + ".bak")
		DirAccess.rename_absolute(path, path + ".bak")
	var err := DirAccess.rename_absolute(path + ".tmp", path)
	if err == OK and FileAccess.file_exists(path + ".bak"):
		DirAccess.remove_absolute(path + ".bak")
	return err


# ------------------------------------------------------------------ regioes

## Retrato de uma regiao: objetos do mapa (colocados, mexidos, com estado),
## os do mapa original que sumiram (arvores cortadas, moveis recolhidos) e os
## lotes do canteiro.
static func snapshot_region(instance: Node, scene_path: String) -> Dictionary:
	var out := {}
	var entities := instance.get_node_or_null(ENTITIES)
	if entities != null:
		var baseline := baseline_entities(scene_path)
		var present := {}
		var objects: Array = []
		for child in entities.get_children():
			var authored := baseline.has(String(child.name))
			if not _tracked(child, authored):
				continue
			present[String(child.name)] = true
			objects.append(_entry(child, authored))
		var removed: Array = []
		for node_name: String in baseline:
			if bool(baseline[node_name]) and not present.has(node_name):
				removed.append(node_name)
		out["objetos"] = objects
		out["removidos"] = removed
	var field := instance.find_child("FarmingField", true, false)
	if field != null and field.has_method("save_plots"):
		out["lotes"] = field.call("save_plots")
	return out


## Aplica um retrato na regiao recem-criada. Totens sao montados por
## `make_totem` (main.gd), que sabe ligar o totem ao canteiro e a HUD.
static func restore_region(instance: Node, snapshot: Dictionary, make_totem: Callable) -> void:
	var entities := instance.get_node_or_null(ENTITIES)
	var field := instance.find_child("FarmingField", true, false)
	if field != null and field.has_method("load_plots") and snapshot.has("lotes"):
		field.call("load_plots", snapshot["lotes"] as Array)
	if entities == null:
		return
	for node_name: Variant in snapshot.get("removidos", []):
		var gone := entities.get_node_or_null(NodePath(str(node_name)))
		if gone != null and not gone.is_in_group(PLAYER_GROUP):
			entities.remove_child(gone)
			gone.free()
	for item: Variant in snapshot.get("objetos", []):
		if not item is Dictionary:
			continue
		var entry := item as Dictionary
		if entry.has("totem"):
			if make_totem.is_valid():
				make_totem.call(entry["totem"] as Dictionary)
			continue
		var node: Node2D = null
		if bool(entry.get("a", false)):
			node = entities.get_node_or_null(NodePath(str(entry.get("n", "")))) as Node2D
			if node == null:
				continue
			_apply(node, entry)
			if node.has_method("apply_piece"):
				node.call("apply_piece")
		else:
			var scene_path := str(entry.get("s", ""))
			var packed := load(scene_path) as PackedScene if ResourceLoader.exists(scene_path) else null
			if packed == null:
				continue
			node = packed.instantiate() as Node2D
			if node == null:
				continue
			node.name = str(entry.get("n", node.name))
			_apply(node, entry)
			entities.add_child(node, true)
		if entry.has("bau") and node.get("storage") is Inventory:
			(node.get("storage") as Inventory).load_save(entry["bau"] as Array)


## Nomes dos filhos de Entities na cena original -> se contam como "sumiu"
## (o jogador, que muda de regiao, nao conta).
static func baseline_entities(scene_path: String) -> Dictionary:
	var out := {}
	var packed := load(scene_path) as PackedScene if ResourceLoader.exists(scene_path) else null
	if packed == null:
		return out
	var state := packed.get_state()
	for index in state.get_node_count():
		var path := String(state.get_node_path(index)).trim_prefix("./")
		if not path.begins_with(ENTITIES + "/") or path.count("/") != 1:
			continue
		var node_name := path.get_slice("/", 1)
		var groups := state.get_node_groups(index)
		out[node_name] = not groups.has(String(PLAYER_GROUP)) and not node_name.begins_with("Npc")
	return out


static func _tracked(node: Node, authored: bool) -> bool:
	if not node is Node2D or node.is_queued_for_deletion() or node.is_in_group(PLAYER_GROUP):
		return false
	if node is ItemDrop or node is Npc or node is ToolFx or node is RanchBuilding or String(node.name).begins_with(SKIP_PREFIX):
		return false
	if node.has_meta(Gathering.BROKEN_META):
		return false
	if node is FarmTotem:
		return true
	return authored or not node.scene_file_path.is_empty()


static func _entry(node: Node, authored: bool) -> Dictionary:
	if node is FarmTotem:
		return {"n": String(node.name), "totem": (node as FarmTotem).save_state()}
	var entry := {"n": String(node.name), "a": authored, "s": node.scene_file_path,
		"x": (node as Node2D).position.x, "y": (node as Node2D).position.y}
	var props := {}
	for prop: String in PROPS:
		if prop in node:
			props[prop] = _pack(node.get(prop))
	entry["props"] = props
	var metas := {}
	for meta: StringName in node.get_meta_list():
		var packed: Variant = _pack(node.get_meta(meta))
		if packed != null:
			metas[String(meta)] = packed
	entry["meta"] = metas
	if node.get("storage") is Inventory:
		entry["bau"] = (node.get("storage") as Inventory).to_save()
	return entry


static func _apply(node: Node2D, entry: Dictionary) -> void:
	node.position = Vector2(float(entry.get("x", node.position.x)), float(entry.get("y", node.position.y)))
	var props: Variant = entry.get("props", {})
	if props is Dictionary:
		for prop: Variant in props:
			if str(prop) in node:
				node.set(str(prop), _unpack(props[prop]))
	var metas: Variant = entry.get("meta", {})
	if metas is Dictionary:
		for meta: Variant in metas:
			node.set_meta(StringName(str(meta)), _unpack(metas[meta]))


## Valor simples com o tipo marcado (JSON nao distingue StringName nem int).
static func _pack(value: Variant) -> Variant:
	match typeof(value):
		TYPE_STRING_NAME:
			return {"t": "n", "v": String(value)}
		TYPE_STRING:
			return {"t": "s", "v": value}
		TYPE_INT:
			return {"t": "i", "v": value}
		TYPE_FLOAT:
			return {"t": "f", "v": value}
		TYPE_BOOL:
			return {"t": "b", "v": value}
	return null


static func _unpack(packed: Variant) -> Variant:
	if not packed is Dictionary:
		return packed
	var value: Variant = (packed as Dictionary).get("v")
	match str((packed as Dictionary).get("t", "")):
		"n":
			return StringName(str(value))
		"s":
			return str(value)
		"i":
			return int(value)
		"f":
			return float(value)
		"b":
			return bool(value)
	return value
