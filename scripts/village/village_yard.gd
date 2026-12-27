class_name VillageYard
extends RefCounted
## Mostra os projetos da vila no mapa (2026-12-23): o quadro da praca, os
## canteiros de obra e o que ficou pronto na vila e na praia, conforme
## VillageProjects. As cenas das regioes nao mudam; main.gd chama refresh() ao
## entrar na regiao e quando uma obra comeca.

const Palette := preload("res://scripts/art/palette.gd")
const ART := "res://art/village/sprites/%s.png"
const DOOR_SCENE := "res://scenes/world/door.tscn"
const NPC_SCENE := "res://scenes/characters/npc.tscn"
const VENDOR_FRAMES := "res://art/village/mascate_frames.tres"

const BOARD_NODE := "ProjectBoard"
const VENDOR_NODE := "Mascate"
const GREENHOUSE_SPAWN := "from_greenhouse"
const PROJECT_META: StringName = &"village_project"
const STAGE_META: StringName = &"village_stage"

## Lugares (px, pe' do objeto). Vila:
const BOARD_AT := Vector2(429, 298)
## Curto: a um passo dali o E ja' e' do banco da praca.
const BOARD_RANGE := 20.0
const GREENHOUSE_AT := Vector2(770, 672)
const CRYSTAL_AT := Vector2(852, 534)
const STALL_AT := Vector2(596, 238)
const VENDOR_AT := Vector2(596, 268)
const ARCH_AT := Vector2(512, 456)
const POTS: Array[Vector2] = [Vector2(470, 458), Vector2(554, 458), Vector2(484, 270), Vector2(540, 270)]
## Bandeirinhas (desenho, canto de cima a' esquerda): entre os postes do norte e
## dos postes do sul ate' o arco.
const BUNTINGS := [["bunting", Vector2(400, 230)], ["bunting_south", Vector2(416, 398)], ["bunting_south", Vector2(546, 398)]]
## Praia: canto de cima do pier (72 x 148).
const PIER_AT := Vector2(500, 520)
## Onde o mar era fechado: o muro que passa por este ponto da' lugar aos do pier.
const PIER_GATE := Vector2(536, 640)
const SEA_RIGHT := 1136.0
const SEA_BOTTOM := 718.0
## Mar da praia com o recorte do pier, e a agua funda em volta da plataforma.
const BEACH_SHORE: PackedVector2Array = [Vector2(0, 556), Vector2(154, 556), Vector2(154, 640), Vector2(182, 640), Vector2(182, 556),
	Vector2(520, 556), Vector2(520, 600), Vector2(440, 600), Vector2(440, 703), Vector2(632, 703), Vector2(632, 600),
	Vector2(552, 600), Vector2(552, 556), Vector2(1120, 556), Vector2(1120, 704), Vector2(0, 704)]
const PIER_SHORE: PackedVector2Array = [Vector2(440, 600), Vector2(520, 600), Vector2(520, 616), Vector2(504, 616), Vector2(504, 664),
	Vector2(568, 664), Vector2(568, 616), Vector2(552, 616), Vector2(552, 600), Vector2(632, 600), Vector2(632, 704), Vector2(440, 704)]


## Atualiza a regiao. Devolve true se algo mudou no mapa.
static func refresh(region: RegionBase, region_id: StringName) -> bool:
	match region_id:
		RegionCatalog.TOWN_ID:
			var changed := _add_board(region)
			for id: StringName in [VillageProjects.GREENHOUSE, VillageProjects.RESEARCH, VillageProjects.FESTIVAL]:
				changed = _refresh_project(region, id) or changed
			return changed
		RegionCatalog.BEACH_ID:
			return _refresh_project(region, VillageProjects.PIER)
	return false


## Nos que um projeto pos na regiao.
static func nodes_of(region: RegionBase, id: StringName) -> Array[Node]:
	var out: Array[Node] = []
	for parent: Node in [region, region.get_entities(), region.get_node(RegionBase.SPAWNS_NODE)]:
		for child in parent.get_children():
			if child.get_meta(PROJECT_META, &"") == id:
				out.append(child)
	return out


static func _refresh_project(region: RegionBase, id: StringName) -> bool:
	var stage := VillageProjects.stage(id)
	var key := StringName("%s_%s" % [STAGE_META, id])
	if region.get_meta(key, -1) == stage:
		return false
	region.set_meta(key, stage)
	for node in nodes_of(region, id):
		node.get_parent().remove_child(node)
		node.queue_free()
	match id:
		VillageProjects.PIER:
			_build_pier(region, stage)
		VillageProjects.GREENHOUSE:
			_build_greenhouse(region, stage)
		VillageProjects.RESEARCH:
			if stage == VillageProjects.Stage.BUILDING:
				_prop(region, id, "site_small", CRYSTAL_AT, Vector2(30, 10))
			elif stage == VillageProjects.Stage.DONE:
				_prop(region, id, "crystal", CRYSTAL_AT, Vector2(24, 8))
		VillageProjects.FESTIVAL:
			_build_festival(region, stage)
	return true


# ------------------------------------------------------------------- vila

static func _add_board(region: RegionBase) -> bool:
	if region.get_entities().has_node(BOARD_NODE):
		return false
	var board := InteractSpot.new()
	board.name = BOARD_NODE
	board.kind = InteractSpot.KIND_PROJECTS
	board.collision_mask = 0
	board.interact_range = BOARD_RANGE
	board.position = BOARD_AT
	board.add_child(_sprite("board", region.fine_art))
	board.add_child(_shape(Rect2(-15, -8, 30, 8)))
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.text = "E"
	prompt.z_index = 2
	prompt.visible = false
	prompt.position = Vector2(-20, -52)
	prompt.size = Vector2(40, 12)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 8)
	prompt.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	prompt.add_theme_color_override("font_outline_color", Palette.INK_DARK)
	prompt.add_theme_constant_override("outline_size", 2)
	board.add_child(prompt)
	region.get_entities().add_child(board)
	return true


static func _build_greenhouse(region: RegionBase, stage: VillageProjects.Stage) -> void:
	var id := VillageProjects.GREENHOUSE
	if stage == VillageProjects.Stage.BUILDING:
		_prop(region, id, "site_greenhouse", GREENHOUSE_AT, Vector2(86, 34))
	elif stage == VillageProjects.Stage.DONE:
		var house := _prop(region, id, "greenhouse", GREENHOUSE_AT, Vector2(86, 34))
		house.name = "Greenhouse"
		var door := (load(DOOR_SCENE) as PackedScene).instantiate() as Node2D
		door.position = Vector2(0, 2)
		door.set("target_region", RegionCatalog.GREENHOUSE_ID)
		door.set("target_spawn", &"from_town")
		house.add_child(door)
		var marker := Marker2D.new()
		marker.name = GREENHOUSE_SPAWN
		marker.position = GREENHOUSE_AT + Vector2(0, 16)
		marker.rotation = PI * 0.5
		marker.set_meta(PROJECT_META, id)
		region.get_node(RegionBase.SPAWNS_NODE).add_child(marker)


static func _build_festival(region: RegionBase, stage: VillageProjects.Stage) -> void:
	var id := VillageProjects.FESTIVAL
	if stage == VillageProjects.Stage.BUILDING:
		_prop(region, id, "site_small", STALL_AT, Vector2(30, 10))
	if stage != VillageProjects.Stage.DONE:
		return
	_prop(region, id, "stall", STALL_AT, Vector2(48, 12))
	for at in POTS:
		_prop(region, id, "pot", at, Vector2(10, 5))
	# O arco so' bloqueia nos dois postes: passa-se por baixo dele.
	var arch := _prop(region, id, "arch", ARCH_AT, Vector2.ZERO)
	for x: float in [-34.0, 30.0]:
		arch.add_child(_shape(Rect2(x, -5, 4, 5)))
	for entry: Array in BUNTINGS:
		var flags := Sprite2D.new()
		flags.texture = load(ART % entry[0])
		var fine := FineNature.path_for(ART % entry[0]) if region.fine_art else ""
		if not fine.is_empty():
			flags.texture = load(fine)
			flags.scale = FineSprite.SCALE
		flags.centered = false
		flags.position = entry[1]
		flags.z_index = 1
		flags.set_meta(PROJECT_META, id)
		region.get_entities().add_child(flags)
	var vendor := (load(NPC_SCENE) as PackedScene).instantiate() as Npc
	vendor.name = VENDOR_NODE
	vendor.position = VENDOR_AT
	vendor.npc_name = "Mascate Zuri"
	vendor.lines = PackedStringArray(["Que festa bonita vocês fizeram! Vou armar a barraca por aqui.",
		"Trago coisas de longe. Dê uma olhada!"])
	vendor.service = Npc.SERVICE_SHOP
	vendor.service_title = "Barraca da Mascate Zuri"
	vendor.stock = VillageConfig.shared().vendor_stock.duplicate()
	vendor.frames = load(VENDOR_FRAMES)
	vendor.set_meta(PROJECT_META, id)
	region.get_entities().add_child(vendor)


# ------------------------------------------------------------------- praia

static func _build_pier(region: RegionBase, stage: VillageProjects.Stage) -> void:
	var id := VillageProjects.PIER
	var art := "pier_broken"
	if stage == VillageProjects.Stage.BUILDING:
		art = "pier_site"
	elif stage == VillageProjects.Stage.DONE:
		art = "pier_new"
	var pier := Sprite2D.new()
	pier.name = "PierProject"
	pier.texture = load(ART % art)
	var fine := FineNature.path_for(ART % art) if region.fine_art else ""
	if not fine.is_empty():
		pier.texture = load(fine)
		pier.scale = FineSprite.SCALE
	pier.centered = false
	pier.position = PIER_AT
	pier.set_meta(PROJECT_META, id)
	region.add_child(pier)
	region.move_child(pier, region.get_node("Pier").get_index() + 1)
	if stage != VillageProjects.Stage.DONE:
		return
	var bounds := region.get_entities().get_node("Bounds") as StaticBody2D
	for wall: CollisionShape2D in bounds.get_children():
		var size := (wall.shape as RectangleShape2D).size
		var area := Rect2(wall.position - size * 0.5, size)
		if not area.has_point(PIER_GATE):
			continue
		wall.disabled = true
		# Mar dos dois lados da passarela e em volta da plataforma.
		var deck := Rect2(521, area.position.y, 30, 56)
		var end := Rect2(506, deck.end.y, 60, 48)
		for piece: Rect2 in [_span(area.position.x, deck.position.x, deck.position.y, deck.end.y),
				_span(deck.end.x, SEA_RIGHT, deck.position.y, deck.end.y),
				_span(area.position.x, end.position.x, end.position.y, SEA_BOTTOM),
				_span(end.end.x, SEA_RIGHT, end.position.y, SEA_BOTTOM),
				_span(end.position.x, end.end.x, end.end.y, SEA_BOTTOM)]:
			bounds.add_child(_shape(piece))
		break
	(region.get_node("FishingWater") as FishingWater).shore = BEACH_SHORE
	var water := FishingWater.new()
	water.name = "PierWater"
	water.place = VillageProjects.PIER
	water.shore = PIER_SHORE
	water.set_meta(PROJECT_META, id)
	region.add_child(water)
	region.move_child(water, pier.get_index())


# ------------------------------------------------------------------- pecas

## Objeto com o pe' em `at`; `base` = tamanho da colisao (zero = nenhuma).
static func _prop(region: RegionBase, id: StringName, art: String, at: Vector2, base: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = "Village_%s" % art
	body.collision_mask = 0
	body.position = at
	body.set_meta(PROJECT_META, id)
	body.add_child(_sprite(art, region.fine_art))
	if base != Vector2.ZERO:
		body.add_child(_shape(Rect2(Vector2(-base.x * 0.5, -base.y), base)))
	region.get_entities().add_child(body, true)
	return body


## `fine`: a regiao ja' foi redesenhada (usa a arte nova, quando existe).
static func _sprite(art: String, fine: bool) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = load(ART % art)
	sprite.offset = Vector2(0, 1.0 - sprite.texture.get_height() * 0.5)
	if fine:
		FineNature.dress(sprite, ART % art, 1.0)
	return sprite


static func _shape(rect: Rect2) -> CollisionShape2D:
	var node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	node.shape = shape
	node.position = rect.get_center()
	return node


static func _span(left: float, right: float, top: float, bottom: float) -> Rect2:
	return Rect2(left, top, right - left, bottom - top)
