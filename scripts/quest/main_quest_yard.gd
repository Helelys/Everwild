class_name MainQuestYard
extends RefCounted
## Mostra a missao principal no mapa (2026-12-23): a arvore de pedra no sitio,
## a pagina perdida do diario, os altares dos Guardioes e as pedras de minerio
## do Guardiao de Pedra. As cenas das regioes nao mudam; main.gd chama
## refresh() ao entrar na regiao e a cada etapa. As regras ficam em MainQuest.

const Palette := preload("res://scripts/art/palette.gd")
const ART := "res://art/heart/sprites/%s.png"
const ROCK_SCENE := preload("res://scenes/world/props/rock.tscn")

const TREE_NODE := "HeartTree"
const PAGE_NODE := "DiaryPage"
const ALTAR_NODE := "GuardianAltar"
const STAGE_META: StringName = &"heart_stage"
## Capitulo do Guardiao que dorme no altar.
const CHAPTER_META: StringName = &"heart_chapter"
const ORE_NAME := "HeartOre"

## Pe' da arvore: ao lado do caminho da cabana. As pedrinhas do mapa que
## ficariam escondidas atras da copa saem.
const TREE_AT := Vector2(335, 332)
const HIDDEN_AREA := Rect2(292, 236, 86, 100)
const CABIN_PAGE_AT := Vector2(204, 128)
## Copa florida por cima do chao: a pagina e os altares sao menores.
const PROMPT_SIZE := Vector2(40, 12)
## Por cima da nevoa do cemiterio (z 20).
const PROMPT_Z := 21
## Pedras de minerio: distancia das bordas, do jogador e da arvore (px).
const ORE_MARGIN := 48.0
const ORE_CLEAR := 48.0
const ORE_TRIES := 60
const ROCK_CLEAR := 44.0
## Chance de cada minerio (o resto e' cobre).
const OBSIDIAN_CHANCE := 0.1
const EMERALD_CHANCE := 0.3
## Fundo do desenho em pixel fino (px do mundo): conta a sombra debaixo do altar.
const FINE_FOOT := 4.0


## Atualiza a regiao.
static func refresh(region: RegionBase, region_id: StringName) -> void:
	if region_id == RegionCatalog.FARM_ID:
		_refresh_tree(region)
	_refresh_page(region, region_id)
	_refresh_altar(region, region_id)


static func tree_of(region: Node) -> InteractSpot:
	return region.get_node_or_null("Entities/" + TREE_NODE) as InteractSpot


static func page_of(region: Node) -> InteractSpot:
	return region.get_node_or_null("Entities/" + PAGE_NODE) as InteractSpot


static func altar_of(region: Node) -> InteractSpot:
	return region.get_node_or_null("Entities/" + ALTAR_NODE) as InteractSpot


# ------------------------------------------------------------------- arvore

## Desenho da arvore: quantos galhos ja' floresceram (5 = o coracao acordou).
static func tree_stage() -> int:
	return MainQuest.awakened_count() + (1 if MainQuest.is_done() else 0)


static func _refresh_tree(region: RegionBase) -> void:
	var tree := tree_of(region)
	if tree == null:
		tree = make_spot(region, TREE_NODE, InteractSpot.KIND_HEART_TREE, TREE_AT, load(ART % "tree_0"), Rect2(-17, -11, 34, 11))
		tree.interact_range = 36.0
		for child in region.get_entities().get_children():
			if child is WorldRock and HIDDEN_AREA.has_point((child as Node2D).position):
				region.get_entities().remove_child(child)
				child.queue_free()
	if tree.get_meta(STAGE_META, -1) != tree_stage():
		tree.set_meta(STAGE_META, tree_stage())
		show_tree(tree, tree_stage())


## Troca o desenho da arvore (a cena do galho florindo chama direto).
static func show_tree(tree: InteractSpot, stage: int) -> void:
	var sprite := tree.get_node(^"Sprite") as Sprite2D
	var path := ART % ("tree_%d" % stage)
	if FineNature.applies_to(tree) and FineNature.dress(sprite, path, 2.0):
		return
	sprite.texture = load(path)
	sprite.scale = Vector2.ONE
	sprite.offset = Vector2(0, 2.0 - sprite.texture.get_height() * 0.5)


# ------------------------------------------------------------------- pagina

static func _refresh_page(region: RegionBase, region_id: StringName) -> void:
	var at := Vector2.ZERO
	if MainQuest.step() == MainQuest.Step.DIARY and region_id == RegionCatalog.CABIN_ID:
		at = CABIN_PAGE_AT
	elif MainQuest.step() == MainQuest.Step.PAGE and region_id == MainQuest.chapter_data()["page_region"]:
		at = MainQuest.chapter_data()["page_at"]
	var page := page_of(region)
	if page != null and page.position != at:
		region.get_entities().remove_child(page)
		page.queue_free()
		page = null
	if page != null or at == Vector2.ZERO:
		return
	page = make_spot(region, PAGE_NODE, InteractSpot.KIND_DIARY_PAGE, at, load(ART % "page"), Rect2())
	page.interact_range = 24.0
	_dress(page, "page")
	# Balanca devagar para chamar a atencao.
	var sprite := page.get_node(^"Sprite") as Sprite2D
	var tween := page.create_tween().set_loops()
	tween.tween_property(sprite, "position:y", -4.0, 0.7).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "position:y", 0.0, 0.7).set_trans(Tween.TRANS_SINE)


# ------------------------------------------------------------------- altares

static func _refresh_altar(region: RegionBase, region_id: StringName) -> void:
	if altar_of(region) != null and not altar_of(region).is_queued_for_deletion():
		return
	var chapters := MainQuestConfig.shared().chapters
	for index in chapters.size():
		var data := chapters[index]
		if data["guardian_region"] != region_id:
			continue
		var at: Vector2 = data["altar_at"]
		if int(data["floor"]) > 0:
			var cave := region as CaveFloor
			if cave == null or cave.get_floor() != int(data["floor"]):
				continue
			at = cave_altar_spot(cave)
		if at == Vector2.ZERO:
			continue
		var altar := make_spot(region, ALTAR_NODE, InteractSpot.KIND_GUARDIAN, at, load(ART % ("altar_%s" % data["id"])), Rect2(-15, -9, 30, 9))
		altar.set_meta(CHAPTER_META, index)
		_dress(altar, "altar_%s" % data["id"])


## Desenho em pixel fino do altar ou da pagina, nas regioes ja' redesenhadas.
static func _dress(spot: InteractSpot, art: String) -> void:
	if FineNature.applies_to(spot):
		FineNature.dress(spot.get_node(^"Sprite") as Sprite2D, ART % art, FINE_FOOT)


## Pedras sorteadas em cima do altar ou da pagina saem do caminho.
static func clear_rocks(region: RegionBase) -> void:
	for spot: Node2D in [altar_of(region), page_of(region)]:
		if spot == null:
			continue
		for child in region.get_entities().get_children():
			if child is WorldRock and (child as Node2D).position.distance_to(spot.position) < ROCK_CLEAR:
				region.get_entities().remove_child(child)
				child.queue_free()


## Lugar do altar num andar sorteado: o ponto mais perto da chegada (a pelo
## menos 4 casas dela e das escadas) com chao livre em volta, para nunca fechar
## o caminho. As pedras de cima dele saem, menos a da chave.
static func cave_altar_spot(cave: CaveFloor) -> Vector2:
	var layout := cave.get_layout()
	var size: Vector2i = layout["size"]
	var spawn := CaveLayout.cell_of(layout["spawn"])
	var stairs: Array[Vector2i] = [spawn, CaveLayout.cell_of(layout["down"]), CaveLayout.cell_of(layout["exit"])]
	var key := cave.get_key_rock()
	var best := Vector2i(-1, -1)
	var best_distance := INF
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			var distance := Vector2(cell - spawn).length()
			if distance >= best_distance or not _is_clear(layout, cell):
				continue
			var near := func(other: Vector2i) -> bool: return Vector2(cell - other).length() < 4.0
			if stairs.any(near) or (key != null and near.call(CaveLayout.cell_of(key.position))):
				continue
			best = cell
			best_distance = distance
	if best.x < 0:
		return Vector2.ZERO
	var at := Vector2(best) * 16.0 + Vector2(8, 14)
	var area := Rect2(at - Vector2(40, 34), Vector2(80, 56))
	for child in cave.get_entities().get_children():
		if child is WorldRock and child != key and area.has_point((child as Node2D).position):
			cave.get_entities().remove_child(child)
			child.queue_free()
	return at


## 5 x 3 casas de chao aberto em volta de `cell`.
static func _is_clear(layout: Dictionary, cell: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-2, 3):
			if not CaveLayout.is_open(layout, cell + Vector2i(dx, dy)):
				return false
	return true


# ------------------------------------------------------- recompensas na fazenda

## Guardiao da Agua: rega os lotes perto da arvore. Devolve quantos.
static func water_near_tree(field: Node) -> int:
	if field == null or not MainQuest.is_awake(MainQuest.WATER):
		return 0
	var center := Vector2i(floori(TREE_AT.x / 16.0), floori((TREE_AT.y - 8.0) / 16.0))
	var radius := MainQuestConfig.shared().water_radius
	var count := 0
	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			var plot: Node = field.call("get_plot_at", center + Vector2i(x, y))
			if plot != null and not bool(plot.get("watered")) and bool(plot.call("water").get("performed", false)):
				count += 1
	return count


## Guardiao de Pedra: as pedras de minerio do dia. Uma vez por dia, ao chegar
## no sitio (com o mapa ativo, para achar lugar livre). Devolve quantas nasceram.
static func grow_ores(region: RegionBase, day: int, player_at: Vector2) -> int:
	if not MainQuest.is_awake(MainQuest.STONE):
		return 0
	var data := GameState.get_main_quest()
	if int(data.get("ore_day", 0)) >= day:
		return 0
	data["ore_day"] = day
	GameState.set_main_quest(data)
	var config := MainQuestConfig.shared()
	var left := mini(config.ore_per_day, config.ore_limit - farm_ores(region).size())
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([ORE_NAME, day])
	var field := region.find_child("FarmingField", true, false)
	var bounds := Rect2(Vector2.ZERO, _map_size(region)).grow(-ORE_MARGIN)
	var grown := 0
	for attempt in ORE_TRIES:
		if grown >= left:
			break
		var at := Vector2(rng.randf_range(bounds.position.x, bounds.end.x), rng.randf_range(bounds.position.y, bounds.end.y)).round()
		if not _is_free(region, field, at, player_at):
			continue
		var rock := ROCK_SCENE.instantiate() as WorldRock
		var roll := rng.randf()
		rock.ore = OreCatalog.OBSIDIAN if roll < OBSIDIAN_CHANCE else OreCatalog.EMERALD if roll < OBSIDIAN_CHANCE + EMERALD_CHANCE else OreCatalog.COPPER
		rock.variant = rng.randi_range(1, 4)
		rock.row = CaveRules.row_for_variant(rock.variant)
		rock.name = "%s_%d_%d" % [ORE_NAME, day, grown]
		rock.position = at
		region.get_entities().add_child(rock)
		grown += 1
	return grown


## Pedras de minerio que estao no sitio.
static func farm_ores(region: RegionBase) -> Array[WorldRock]:
	var out: Array[WorldRock] = []
	for child in region.get_entities().get_children():
		if child is WorldRock and (child as WorldRock).ore != &"" and not child.is_queued_for_deletion():
			out.append(child)
	return out


static func _map_size(region: RegionBase) -> Vector2:
	var size := Vector2.ZERO
	for layer in region.find_children("*", "TileMapLayer", true, false):
		var used := (layer as TileMapLayer).get_used_rect()
		size = size.max(Vector2(used.end) * 16.0)
	return size


static func _is_free(region: RegionBase, field: Node, at: Vector2, player_at: Vector2) -> bool:
	if at.distance_to(player_at) < ORE_CLEAR or at.distance_to(TREE_AT) < ORE_CLEAR * 1.5:
		return false
	for spawn in region.get_node(RegionBase.SPAWNS_NODE).get_children():
		if at.distance_to((spawn as Node2D).position) < ORE_CLEAR:
			return false
	if field != null:
		for y in range(-2, 2):
			for x in range(-2, 3):
				if field.call("get_plot_at", Vector2i(floori(at.x / 16.0) + x, floori(at.y / 16.0) + y)) != null:
					return false
	var shape := RectangleShape2D.new()
	shape.size = Vector2(48, 36)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, at + Vector2(0, -6))
	# As saidas do mapa (areas) tambem contam: nada nasce na passagem.
	query.collide_with_areas = true
	return region.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


# ------------------------------------------------------------------- pecas

## Objeto usavel criado na hora. `texture` null = sem desenho (uma porta que ja'
## esta' no mapa); `fine` = arte em pixel fino; `body` vazio = sem colisao.
static func make_spot(region: RegionBase, node_name: String, kind: StringName, at: Vector2, texture: Texture2D, body: Rect2, fine: bool = false) -> InteractSpot:
	var spot := InteractSpot.new()
	spot.name = node_name
	spot.kind = kind
	spot.collision_mask = 0
	spot.position = at
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = texture
	var height := 0.0 if texture == null else texture.get_height() * (FineSprite.SCALE.y if fine else 1.0)
	if fine:
		sprite.scale = FineSprite.SCALE
	if texture != null:
		sprite.offset = Vector2(0, (FINE_FOOT if fine else 2.0) - texture.get_height() * 0.5)
	spot.add_child(sprite)
	if body.has_area():
		var shape := RectangleShape2D.new()
		shape.size = body.size
		var collision := CollisionShape2D.new()
		collision.shape = shape
		collision.position = body.get_center()
		spot.add_child(collision)
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.text = "E"
	prompt.z_index = PROMPT_Z
	prompt.visible = false
	prompt.position = Vector2(-PROMPT_SIZE.x * 0.5, minf(-30.0, -height * (1.0 if fine else 0.45)))
	prompt.size = PROMPT_SIZE
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 8)
	prompt.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	prompt.add_theme_color_override("font_outline_color", Palette.INK_DARK)
	prompt.add_theme_constant_override("outline_size", 2)
	spot.add_child(prompt)
	region.get_entities().add_child(spot)
	return spot
