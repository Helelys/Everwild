class_name CaveGround
extends Node2D
## Chao de um andar da caverna em pixel fino (2026-12-26): piso continuo,
## rocha macica em volta, sombra no pe' das paredes e detalhes soltos
## (cogumelos, ossos, musgo, lascas do minerio do andar). E' so' desenho: a
## colisao e o tamanho do mapa continuam nas camadas Ground e Walls. Arte de
## art_src/scenery/cave.mjs.

const DIR := "res://art/farm/cave/"
const FLOOR := preload(DIR + "floor.png")
const ROCK := preload(DIR + "rock.png")
const SHADE_TOP := preload(DIR + "shade_top.png")
const SHADE_SIDE := preload(DIR + "shade_side.png")
const DETAILS := preload(DIR + "details.png")
const T := 16
## Pixels de arte por pixel do mundo.
const FINE := 2.0
## Lado (px de arte) de um quadro de details.png, e os quadros de cada tipo.
const DETAIL_SIZE := 32
const COMMON: Array[int] = [0, 1, 5, 6, 7, 7, 8, 8, 9]
const SHARDS := {OreCatalog.COPPER: 2, OreCatalog.EMERALD: 3, OreCatalog.OBSIDIAN: 4}
## Chance de detalhe por celula de chao, e de ele ser uma lasca de minerio.
const DETAIL_CHANCE := 0.045
const SHARD_CHANCE := 0.4

var _layout: Dictionary = {}
var _details: Array[Dictionary] = []
var _rim: Array[Dictionary] = []


## Mostra o andar `layout` (CaveLayout.generate). O sorteio dos detalhes tem a
## propria semente, entao nao mexe no do andar.
func show_layout(layout: Dictionary, config: CaveConfig) -> void:
	_layout = layout
	_details = pick_details(layout, config)
	_rim = CaveWalls.rim(layout)
	self_modulate = CaveRules.rock_tint(int(layout["floor"]), config)
	queue_redraw()


## Detalhes do andar: {"cell", "frame", "flip"}; longe de escadas e pedras.
static func pick_details(layout: Dictionary, config: CaveConfig) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(layout["seed"]) + 2
	var taken: Dictionary = (layout["blocked"] as Dictionary).duplicate()
	for rock: Dictionary in layout["rocks"]:
		var foot := CaveLayout.cell_of(rock["pos"])
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				taken[foot + Vector2i(dx, dy)] = true
	var ores := CaveRules.ores_for(int(layout["floor"]), config)
	var size: Vector2i = layout["size"]
	var out: Array[Dictionary] = []
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			var roll := rng.randf()
			if roll > DETAIL_CHANCE or taken.has(cell) or not CaveLayout.is_open(layout, cell):
				continue
			var frame := COMMON[rng.randi_range(0, COMMON.size() - 1)]
			if not ores.is_empty() and rng.randf() < SHARD_CHANCE:
				frame = SHARDS[ores[rng.randi_range(0, ores.size() - 1)]]
			out.append({"cell": cell, "frame": frame})
	return out


func _draw() -> void:
	if _layout.is_empty():
		return
	var size: Vector2i = _layout["size"]
	# Tudo em pixels de arte: metade do tamanho no mundo.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE / FINE)
	var step := T * int(FINE)
	for y in size.y:
		for x in size.x:
			var open := CaveLayout.is_open(_layout, Vector2i(x, y))
			_tile(FLOOR if open else ROCK, Vector2i(x, y) * step, step)
	for detail: Dictionary in _details:
		var at := Vector2(detail["cell"] * step)
		draw_texture_rect_region(DETAILS, Rect2(at, Vector2.ONE * DETAIL_SIZE),
			Rect2(int(detail["frame"]) * DETAIL_SIZE, 0, DETAIL_SIZE, DETAIL_SIZE))
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			if CaveLayout.is_open(_layout, cell):
				_shade(cell, step)
	CaveWalls.draw(self, _rim)


## Pedaco `at` de uma textura sem emenda.
func _tile(texture: Texture2D, at: Vector2i, step: int) -> void:
	var side := texture.get_width()
	draw_texture_rect_region(texture, Rect2(at, Vector2i(step, step)),
		Rect2(posmod(at.x, side), posmod(at.y, side), step, step))


## Sombra das paredes vizinhas sobre a celula de chao.
func _shade(cell: Vector2i, step: int) -> void:
	var at := Vector2(cell * step)
	if not CaveLayout.is_open(_layout, cell + Vector2i.UP):
		draw_texture(SHADE_TOP, at)
	if not CaveLayout.is_open(_layout, cell + Vector2i.LEFT):
		draw_texture(SHADE_SIDE, at)
	if not CaveLayout.is_open(_layout, cell + Vector2i.RIGHT):
		var size := SHADE_SIDE.get_size()
		draw_texture_rect(SHADE_SIDE, Rect2(at + Vector2(step - size.x, 0), Vector2(-size.x, size.y)), false)
