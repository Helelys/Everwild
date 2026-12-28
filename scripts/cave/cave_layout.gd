class_name CaveLayout
extends RefCounted
## Gerador dos andares da caverna, refeito do zero em 2026-12-28: so' dados, sem
## nos. A forma vem de uma planta desenhada a' mao (CaveBlueprints), como nas
## minas dos jogos de fazenda; o sorteio cuida do recheio.
##
## generate(andar, semente, config, evitar) devolve um Dictionary:
##   "floor", "seed"           o pedido;
##   "blueprint", "flip"       planta usada e se foi espelhada;
##   "size"     Vector2i       tamanho em casas (16 px);
##   "open"     PackedByteArray 1 = chao aberto (indice y * largura + x);
##   "spawn"    Vector2        onde o jogador surge (px), olhando para cima;
##   "down"     Vector2        centro da escada de chegada (px);
##   "exit"     Vector2        pe' do arco da escada de subida (px);
##   "exit_cell" Vector2i      casa de chao em frente ao arco;
##   "path"     Dictionary     casas do caminho principal (chegada -> saida),
##                             onde so' cai pedra pequena;
##   "rocks"    Array          pedras: {"pos" (pe', px), "row", "col", "ore",
##                             "variant", "key", "sleeper", "level", "cells"};
##   "blocked"  Dictionary     casas ocupadas pela escada (sem pedras).
##
## Passos: (1) planta, espelho e pilares sorteados; (2) cantos arredondados casa
## a casa; (3) veios de minerio juntos, longe da chegada; (4) pedras em montes,
## com as grandes encostadas nas paredes; (5) chave e Lumons dormindo.

const T := 16
## Casas por letra da planta, e letras de rocha somadas em volta dela.
const SCALE := 2
const MARGIN := 2
## Altura do paredao visto de frente (casas); acima dele aparece a rocha.
const FACE := 2
## Rocha com menos casas que isto (pilares) nao e' entalhada.
const THICK := 6
## Quanto (px) o pe' do paredao avanca sobre o chao.
const FACE_FOOT := 3
## Pedras de rochedo (linha >= 4) nunca guardam a chave nem fecham caminho.
const UNBREAKABLE_ROW := 4
## Linhas que a picareta comum quebra com 1 golpe: so' elas guardam a chave.
const KEY_ROWS: Array[int] = [1, 2]
const SLEEPER_ROWS: Array[int] = [2, 3]
## Colunas de cada linha de pedra por cor: cada monte usa uma cor so'.
const GRAY: StringName = &"gray"
const STONES: Dictionary = {
	GRAY: [[1, 2, 3, 4], [1, 2, 5], [1], [1], [1]],
	&"earth": [[5, 6, 7], [3, 4], [2, 3], [2, 3], [2]],
	&"blue": [[8], [6, 7], [4, 5], [4], [3]],
	&"lilac": [[9], [8], [6], [5], [4]],
}
const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]

static var _widths: Dictionary = {}


## Andar completo. O mesmo pedido da' sempre o mesmo andar. `avoid` = planta que
## nao pode sair (a do andar anterior, para nunca repetir em seguida).
static func generate(floor_number: int, seed_value: int, config: CaveConfig, avoid: StringName = &"") -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var ids := CaveBlueprints.ids()
	ids.erase(avoid)
	return build(ids[rng.randi_range(0, ids.size() - 1)], rng.randf() < 0.5, floor_number, seed_value, config)


## Andar com a planta escolhida (generate sorteia; testes e fotos escolhem).
static func build(blueprint: StringName, flip: bool, floor_number: int, seed_value: int, config: CaveConfig) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, blueprint, flip])
	var plan := _read_plan(CaveBlueprints.rows(blueprint, flip), config, rng)
	var size: Vector2i = plan["size"]
	var open: PackedByteArray = plan["open"]
	var start: Vector2i = plan["start"]
	var exits: Array[Vector2i] = plan["exits"]
	var exit_cell := exits[rng.randi_range(0, exits.size() - 1)]
	var spawn_cell := start + Vector2i.UP
	_bend_walls(open, size, plan["fixed"], config, rng)
	_round_corners(open, size, plan["fixed"], config, rng)
	var blocked := {}
	for dy in SCALE:
		for dx in SCALE:
			blocked[start + Vector2i(dx, dy)] = true
	var down := Vector2(start * T) + Vector2.ONE * T
	var layout := {
		"floor": floor_number, "seed": seed_value, "blueprint": blueprint, "flip": flip,
		"size": size, "open": open, "blocked": blocked,
		"spawn": down + Vector2(0, -22), "down": down,
		"exit": Vector2((exit_cell.x + 1) * T, exit_cell.y * T + FACE_FOOT), "exit_cell": exit_cell,
	}
	layout["path"] = _main_path(open, size, spawn_cell, exit_cell, blocked)
	layout["rocks"] = Rocks.new(layout, spawn_cell, config, rng).place_all()
	return layout


static func is_open(layout: Dictionary, cell: Vector2i) -> bool:
	return _open_at(layout["open"], layout["size"], cell)


## Rocha vista de frente: ate' FACE casas acima do chao.
static func is_face(layout: Dictionary, cell: Vector2i) -> bool:
	if is_open(layout, cell):
		return false
	for i in range(1, FACE + 1):
		if is_open(layout, cell + Vector2i(0, i)):
			return true
	return false


## Casa (16 px) de um ponto em pixels.
static func cell_of(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x / T), floori(point.y / T))


# --------------------------------------------------------------- planta

static func _read_plan(rows: PackedStringArray, config: CaveConfig, rng: RandomNumberGenerator) -> Dictionary:
	var inner := Vector2i(rows[0].length(), rows.size())
	var size := (inner + Vector2i.ONE * MARGIN * 2) * SCALE
	var open := PackedByteArray()
	open.resize(size.x * size.y)
	var start := Vector2i.ZERO
	var exits: Array[Vector2i] = []
	var fixed := {}
	var pillars := {}
	for y in inner.y:
		for x in inner.x:
			var at := Vector2i(x, y)
			var letter := rows[y][x]
			var cell := (at + Vector2i.ONE * MARGIN) * SCALE
			var solid := letter == "#"
			if letter == "o":
				# O bloco inteiro usa o sorteio da sua primeira letra.
				if pillars.has(at + Vector2i.LEFT):
					pillars[at] = pillars[at + Vector2i.LEFT]
				elif pillars.has(at + Vector2i.UP):
					pillars[at] = pillars[at + Vector2i.UP]
				else:
					pillars[at] = rng.randf() < config.pillar_chance
				solid = pillars[at]
			elif letter == "S":
				start = cell
			elif letter == "E":
				exits.append(cell)
			if letter == "S" or letter == "E":
				for dy in range(-FACE - 1, 4):
					for dx in range(-3, SCALE + 3):
						fixed[cell + Vector2i(dx, dy)] = true
			for dy in SCALE:
				for dx in SCALE:
					open[(cell.y + dy) * size.x + cell.x + dx] = 0 if solid else 1
	return {"size": size, "open": open, "start": start, "exits": exits, "fixed": fixed}


## Paredes retas demais ganham reentrancias de uma casa de fundo.
static func _bend_walls(open: PackedByteArray, size: Vector2i, fixed: Dictionary, config: CaveConfig,
		rng: RandomNumberGenerator) -> void:
	for i in roundi(size.x * size.y * config.bend_density):
		var cell := Vector2i(rng.randi_range(1, size.x - 2), rng.randi_range(1, size.y - 2))
		var side := SIDES[rng.randi_range(0, 3)]
		var along := Vector2i(absi(side.y), absi(side.x))
		var cells: Array[Vector2i] = []
		for n in rng.randi_range(config.bend_length.x, config.bend_length.y):
			var at := cell + along * n
			if fixed.has(at) or _open_at(open, size, at) or not _open_at(open, size, at + side) \
					or not _can_carve(open, size, at, false):
				cells.clear()
				break
			cells.append(at)
		_reshape(open, size, cells, 1)


## Tira o ar de quadriculado: enche cantos do chao e lasca quinas da rocha, uma
## casa por vez, sem mexer perto das escadas nem afinar parede ou passagem.
static func _round_corners(open: PackedByteArray, size: Vector2i, fixed: Dictionary, config: CaveConfig,
		rng: RandomNumberGenerator) -> void:
	for chance: float in config.corner_chances:
		var fill: Array[Vector2i] = []
		var carve: Array[Vector2i] = []
		for y in range(1, size.y - 1):
			for x in range(1, size.x - 1):
				var cell := Vector2i(x, y)
				if fixed.has(cell):
					continue
				var here := _open_at(open, size, cell)
				for side: int in [-1, 1]:
					for vertical: int in [-1, 1]:
						if _open_at(open, size, cell + Vector2i(side, 0)) == here \
								or _open_at(open, size, cell + Vector2i(0, vertical)) == here or rng.randf() >= chance:
							continue
						if here:
							fill.append(cell)
						else:
							carve.append(cell)
		for cell in fill:
			# Sobra passagem de pelo menos 3 casas nos dois sentidos.
			if _is_corner(open, size, cell) and _run(open, size, cell, Vector2i.RIGHT) >= 4 \
					and _run(open, size, cell, Vector2i.DOWN) >= 4:
				_reshape(open, size, [cell], 0)
		for cell in carve:
			if _is_corner(open, size, cell) and _can_carve(open, size, cell, _open_at(open, size, cell + Vector2i.UP)):
				_reshape(open, size, [cell], 1)


## Troca as casas para `value` so' se a forma em volta continuar boa.
static func _reshape(open: PackedByteArray, size: Vector2i, cells: Array[Vector2i], value: int) -> void:
	for cell in cells:
		open[cell.y * size.x + cell.x] = value
	for cell in cells:
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				if not _is_sound(open, size, cell + Vector2i(dx, dy)):
					for back in cells:
						open[back.y * size.x + back.x] = 1 - value
					return


## Chao com 3 casas ou mais nos dois sentidos, rocha com altura para o paredao
## e 2 de largura, e nada que so' se toque pela ponta.
static func _is_sound(open: PackedByteArray, size: Vector2i, cell: Vector2i) -> bool:
	var here := _open_at(open, size, cell)
	if _run(open, size, cell, Vector2i.DOWN) < FACE + 1 or _run(open, size, cell, Vector2i.RIGHT) < (3 if here else 2):
		return false
	for corner: Vector2i in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
		if _open_at(open, size, cell + corner) == here and _open_at(open, size, cell + Vector2i(corner.x, 0)) != here \
				and _open_at(open, size, cell + Vector2i(0, corner.y)) != here:
			return false
	return true


## A rocha continua grossa sem esta casa: a que chega na borda do mapa e a de
## cima de um pilar (`top`) podem ficar com 3 casas, as outras com THICK - 1.
static func _can_carve(open: PackedByteArray, size: Vector2i, cell: Vector2i, top: bool) -> bool:
	for axis: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
		var last := cell
		var ends := 0
		for way: int in [-1, 1]:
			last = cell
			while Rect2i(Vector2i.ZERO, size).has_point(last) and not _open_at(open, size, last):
				last += axis * way
			ends += int(not Rect2i(Vector2i.ZERO, size).has_point(last))
		if _run(open, size, cell, axis) < (FACE + 2 if top or ends > 0 else THICK):
			return false
	return true


## Uma quina: um vizinho do outro tipo na horizontal e outro na vertical, e os
## opostos do mesmo tipo (a casa anterior da lista pode ter mudado isso).
static func _is_corner(open: PackedByteArray, size: Vector2i, cell: Vector2i) -> bool:
	return _open_at(open, size, cell + Vector2i.LEFT) != _open_at(open, size, cell + Vector2i.RIGHT) \
		and _open_at(open, size, cell + Vector2i.UP) != _open_at(open, size, cell + Vector2i.DOWN)


## Casas seguidas do mesmo tipo que `cell`, para os dois lados do eixo.
static func _run(open: PackedByteArray, size: Vector2i, cell: Vector2i, axis: Vector2i) -> int:
	var kind := _open_at(open, size, cell)
	var count := 1
	for way: int in [-1, 1]:
		var at := cell + axis * way
		while Rect2i(Vector2i.ZERO, size).has_point(at) and _open_at(open, size, at) == kind:
			count += 1
			at += axis * way
	return count


static func _open_at(open: PackedByteArray, size: Vector2i, cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
		return false
	return open[cell.y * size.x + cell.x] == 1


# ------------------------------------------------------------- caminhos

## Passos de `from` ate' cada casa de chao, sem passar por `blocked`.
static func flood(open: PackedByteArray, size: Vector2i, from: Vector2i, blocked: Dictionary) -> Dictionary:
	var seen := {}
	if not _open_at(open, size, from):
		return seen
	var queue: Array[Vector2i] = [from]
	seen[from] = 0
	var next := 0
	while next < queue.size():
		var cell := queue[next]
		next += 1
		for d in SIDES:
			var n := cell + d
			if seen.has(n) or blocked.has(n) or not _open_at(open, size, n):
				continue
			seen[n] = int(seen[cell]) + 1
			queue.append(n)
	return seen


## Caminho mais curto ate' a saida, com uma casa de folga em volta.
static func _main_path(open: PackedByteArray, size: Vector2i, from: Vector2i, to: Vector2i, blocked: Dictionary) -> Dictionary:
	var steps := flood(open, size, from, blocked)
	var out := {}
	var at := to
	while steps.has(at):
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				if _open_at(open, size, at + Vector2i(dx, dy)):
					out[at + Vector2i(dx, dy)] = true
		if at == from:
			break
		for d in SIDES:
			if steps.has(at + d) and int(steps[at + d]) == int(steps[at]) - 1:
				at += d
				break
	return out


## Imagem da pedra: minerio (variante) ou pedra comum (linha/coluna).
static func rock_texture(spec: Dictionary) -> String:
	if StringName(spec.get("ore", &"")) != &"":
		return OreCatalog.texture_path(spec["ore"], int(spec["variant"]))
	return WorldRock.TEXTURE_PATH % [int(spec["row"]), int(spec["col"])]


static func rock_width(spec: Dictionary) -> int:
	var path := rock_texture(spec)
	if not _widths.has(path):
		_widths[path] = (load(path) as Texture2D).get_width()
	return _widths[path]


# --------------------------------------------------------------- pedras

## Recheio de um andar: cada pedra ocupa casas inteiras e nunca encosta noutra.
class Rocks:
	extends RefCounted

	var _open: PackedByteArray
	var _size: Vector2i
	var _floor: int
	var _path: Dictionary
	var _config: CaveConfig
	var _rng: RandomNumberGenerator
	var _spawn: Vector2i
	var _exit: Vector2i
	## Chao que pode receber pedra, e quantas casas ele fica da chegada.
	var _free: Array[Vector2i] = []
	var _steps: Dictionary
	var _taken: Dictionary
	## Casas que nem a picareta abre (escada e rochedos).
	var _hard: Dictionary
	var _rocks: Array = []

	func _init(layout: Dictionary, spawn: Vector2i, config: CaveConfig, rng: RandomNumberGenerator) -> void:
		_open = layout["open"]
		_size = layout["size"]
		_floor = layout["floor"]
		_path = layout["path"]
		_exit = layout["exit_cell"]
		_spawn = spawn
		_config = config
		_rng = rng
		_taken = (layout["blocked"] as Dictionary).duplicate()
		_hard = (layout["blocked"] as Dictionary).duplicate()
		_steps = CaveLayout.flood(_open, _size, _spawn, _hard)
		for cell: Vector2i in _steps:
			if not _near(cell, _spawn) and not _near(cell, _exit) and not _near(cell, _exit + Vector2i(1, 2)):
				_free.append(cell)
		_free.sort()

	func place_all() -> Array:
		var reach := _steps.size()
		var ores := _place_ores()
		var mood := _rng.randf_range(_config.density_range.x, _config.density_range.y)
		_place_stones(maxi(6, int(reach * mood) - ores))
		_hide_key()
		_hide_sleepers()
		return _rocks

	# Veios: o minerio do andar sai junto, em 2 ou 3 lugares longe da chegada.
	func _place_ores() -> int:
		var ores := CaveRules.ores_for(_floor, _config)
		if ores.is_empty():
			return 0
		var variants := CaveRules.variants_for(_floor, _config)
		var want := _rng.randi_range(_config.ore_min, _config.ore_max)
		var veins := _centers(_rng.randi_range(_config.vein_range.x, _config.vein_range.y), true)
		var placed := 0
		for i in want:
			var variant := variants[_rng.randi_range(0, variants.size() - 1)]
			if variants.size() == CaveRules.ALL_VARIANTS.size():
				variant = _weighted(_config.ore_variant_weights) + 1
			# Cada veio tem um minerio so', mesmo nos andares que misturam os tres.
			var vein := i % veins.size()
			var spec := {"ore": ores[(vein + _floor) % ores.size()], "variant": variant,
				"row": CaveRules.row_for_variant(variant), "col": 1}
			placed += int(_place_near(spec, veins[vein], _config.vein_radius) or _place_any(spec))
		return placed

	# Pedra comum: montes com chao livre entre eles, e algumas soltas.
	func _place_stones(count: int) -> void:
		var piles := _centers(maxi(2, roundi(count / float(_config.pile_size))), false)
		var second := CaveRules.stone_color(_floor, _config)
		for i in count:
			# Um monte cinza, um da cor do bloco, e assim por diante.
			var color := GRAY if (i % piles.size()) % 2 == 0 else second
			var spec := _stone(_weighted(_config.stone_row_weights) + 1, color)
			if _rng.randf() < _config.loose_chance or not _place_near(spec, piles[i % piles.size()], _config.pile_radius):
				_place_any(spec)

	func _hide_key() -> void:
		var options := _rocks.filter(func(rock: Dictionary) -> bool: return int(rock["row"]) in KEY_ROWS and rock["ore"] == &"")
		if options.is_empty() and _force(_stone(2)):
			options.append(_rocks.back())
		if options.is_empty():
			push_error("CaveLayout: andar %d sem pedra para a chave." % _floor)
			return
		options[_rng.randi_range(0, options.size() - 1)]["key"] = true

	# Lumons disfarcados de pedra comum pequena ou media (nunca a da chave).
	func _hide_sleepers() -> void:
		var c := _config
		if CaveRules.has_rokthar(_floor, c):
			_hide(MonsterCatalog.ROKTHAR_ID, _rng.randi_range(c.rokthar_min, c.rokthar_max), CaveRules.rokthar_level(_floor, c))
		if CaveRules.has_draknid(_floor, c):
			_hide(MonsterCatalog.DRAKNID_ID, _rng.randi_range(c.draknid_min, c.draknid_max), CaveRules.draknid_level(_floor, c))
		if _rng.randf() < c.veydrak_chance:
			_hide(MonsterCatalog.VEYDRAK_ID, 1, CaveRules.veydrak_level(_floor, c))

	func _hide(id: StringName, count: int, level: int) -> void:
		for i in count:
			var options := _rocks.filter(func(rock: Dictionary) -> bool:
				return int(rock["row"]) in SLEEPER_ROWS and rock["ore"] == &"" and not rock["key"] and rock["sleeper"] == &"")
			if options.is_empty() and _force(_stone(3)):
				options.append(_rocks.back())
			if options.is_empty():
				return
			var rock: Dictionary = options[_rng.randi_range(0, options.size() - 1)]
			var spread := _config.rokthar_level_spread
			rock["sleeper"] = id
			rock["level"] = clampi(level + _rng.randi_range(-spread, spread), _config.wild_levels.x, _config.wild_levels.y)

	func _stone(row: int, color: StringName = GRAY) -> Dictionary:
		var cols: Array = STONES[color][row - 1]
		return {"ore": &"", "variant": 0, "row": row, "col": cols[_rng.randi_range(0, cols.size() - 1)]}

	## Pontos espalhados: cada um e' o mais longe dos outros entre alguns
	## sorteados. `far` = na metade do andar mais longe da chegada.
	func _centers(count: int, far: bool) -> Array[Vector2i]:
		var options := _free
		if far:
			var limit := 0
			for cell in _free:
				limit = maxi(limit, int(_steps[cell]))
			options = _free.filter(func(cell: Vector2i) -> bool: return int(_steps[cell]) * 2 >= limit)
		var out: Array[Vector2i] = []
		for i in count:
			var best := options[_rng.randi_range(0, options.size() - 1)]
			var best_distance := -1.0
			for n in 8:
				var cell := options[_rng.randi_range(0, options.size() - 1)]
				var distance := INF
				for other in out:
					distance = minf(distance, Vector2(cell - other).length())
				if distance > best_distance:
					best = cell
					best_distance = distance
			out.append(best)
		return out

	func _place_near(spec: Dictionary, center: Vector2i, radius: int) -> bool:
		for i in 24:
			var at := center + Vector2i(_rng.randi_range(-radius, radius), _rng.randi_range(-radius, radius))
			if _steps.has(at) and not _near(at, _spawn) and not _near(at, _exit) and _put(spec, at):
				return true
		return false

	func _place_any(spec: Dictionary) -> bool:
		for i in 40:
			if _put(spec, _free[_rng.randi_range(0, _free.size() - 1)]):
				return true
		return false

	## Pedra obrigatoria (chave, Lumon): percorre todo o chao se preciso.
	func _force(spec: Dictionary) -> bool:
		return _place_any(spec) or _free.any(func(cell: Vector2i) -> bool: return _put(spec, cell))

	## Tenta por a pedra com o canto de baixo a' esquerda em `at`.
	func _put(spec: Dictionary, at: Vector2i) -> bool:
		var row: int = spec["row"]
		var cols := maxi(1, ceili(maxf(8.0, CaveLayout.rock_width(spec) - 6.0) / T))
		var rows := 2 if WorldRock.DEPTHS[row - 1] > 15.0 else 1
		var cells: Array[Vector2i] = []
		for dy in rows:
			for dx in cols:
				var cell := at + Vector2i(dx, -dy)
				if _taken.has(cell) or not CaveLayout._open_at(_open, _size, cell):
					return false
				# No caminho principal so' pedra de 1 golpe.
				if _path.has(cell) and not row in KEY_ROWS:
					return false
				cells.append(cell)
		if row >= UNBREAKABLE_ROW:
			if not _touches_wall(cells):
				return false
			for cell in cells:
				_hard[cell] = true
			if not _all_reachable():
				for cell in cells:
					_hard.erase(cell)
				return false
		for dy in range(-rows, 2):
			for dx in range(-1, cols + 1):
				_taken[at + Vector2i(dx, dy)] = true
		var rock := spec.duplicate()
		rock.merge({"pos": Vector2(at.x * T + cols * T * 0.5, (at.y + 1) * T - 2), "cells": cells, "key": false,
			"sleeper": &"", "level": 0})
		_rocks.append(rock)
		return true

	## Os rochedos ficam a ate' 2 casas de uma parede, nunca no meio da sala.
	func _touches_wall(cells: Array[Vector2i]) -> bool:
		for cell in cells:
			for d in SIDES:
				if not CaveLayout._open_at(_open, _size, cell + d) or not CaveLayout._open_at(_open, _size, cell + d * 2):
					return true
		return false

	## Nenhum pedaco de chao fica preso atras dos rochedos.
	func _all_reachable() -> bool:
		var seen := CaveLayout.flood(_open, _size, _spawn, _hard)
		if not seen.has(_exit):
			return false
		for cell: Vector2i in _steps:
			if not _hard.has(cell) and not seen.has(cell):
				return false
		return true

	func _near(a: Vector2i, b: Vector2i) -> bool:
		return absi(a.x - b.x) <= _config.clear_radius and absi(a.y - b.y) <= _config.clear_radius

	func _weighted(weights: PackedFloat32Array) -> int:
		var total := 0.0
		for w in weights:
			total += w
		var roll := _rng.randf() * total
		for i in weights.size():
			roll -= weights[i]
			if roll < 0.0:
				return i
		return weights.size() - 1
