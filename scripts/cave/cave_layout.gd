class_name CaveLayout
extends RefCounted
## Gerador dos andares da caverna (2026-12-21): so' dados, sem nos.
##
## generate(andar, semente, config) devolve um Dictionary com tudo que
## CaveFloor precisa para montar o andar:
##   "size"     Vector2i       tamanho em celulas (16 px);
##   "open"     PackedByteArray 1 = chao aberto (indice y * largura + x);
##   "spawn"    Vector2        onde o jogador surge (px), olhando para cima;
##   "down"     Vector2        centro da escada de chegada (px), que leva de
##                             volta a' entrada da caverna;
##   "exit"     Vector2        pe' do arco da escada de subida (px);
##   "walls"    Array          pecas de parede: {"piece", "pos" (pe' esquerdo,
##                             px), "region" (Rect2i da imagem), "flip"};
##   "rocks"    Array          pedras: {"pos" (pe', px), "row", "col", "ore",
##                             "variant", "key", "sleeper" (id do Lumon dormindo
##                             disfarcado de pedra; &"" = pedra de verdade),
##                             "level" (nivel dele), "cells"};
##   "blocked"  Dictionary     celulas ocupadas por escadas (sem pedras).
##
## Passos: (1) uma caminhada aleatoria abre o caminho numa grade grossa (2x2
## celulas), sempre ligado, da chegada (embaixo) ate' o alto do mapa; (2) na
## grade fina, paredes finas demais para a arte viram chao (pelo menos 4
## celulas na vertical e na horizontal); (3) a saida fica no paredao mais
## longe da chegada; (4) pedras espalhadas: as que a picareta comum nao quebra
## so' entram onde nao fecham caminho; a chave fica numa pedra de 1 golpe.

const T := 16
const WALL_DIR := "res://assets/environment/cave/walls/"
const STAIRS_UP_PATH := "res://assets/environment/cave/stairs_up.png"
const STAIRS_DOWN_SIZE := Vector2i(32, 26)
const STRIPS: Array[String] = ["1_1", "1_2", "1_3", "1_4", "4_1", "4_2", "4_3", "4_4"]
const PILLARS: Array[String] = ["3_1", "3_2", "3_3", "3_4", "3_5"]
## Borda de rocha macica em volta do mapa (celulas da grade grossa).
const MARGIN := 2
## Espessura minima de parede entre dois chaos (celulas).
const MIN_WALL := 4
## O pe' das pecas de cima encosta 3 px no chao; o alto das de baixo cobre
## 10 px do chao (as pedras aparecem na frente do jogador).
const TOP_FOOT := 3
const BOTTOM_OVERLAP := 10
## Pilares avancam 3 px no chao.
const SIDE_OVERLAP := 3
## Pedras de rochedo (linha >= 4) nunca guardam a chave nem fecham caminho.
const UNBREAKABLE_ROW := 4
## Linhas que a picareta comum quebra com 1 golpe: so' elas guardam a chave
## (2026-12-22).
const KEY_ROWS: Array[int] = [1, 2]
## Sorteios por andar ate' sair um com saida, e o passo entre as sementes.
const MAX_ATTEMPTS := 20
const SEED_STEP := 104729

static var _sizes: Dictionary = {}


## Andar completo. Em cerca de 1 a cada 300 sementes nao sobra lugar para o arco
## da saida: sorteia de novo com a semente seguinte (o mesmo pedido da' sempre o
## mesmo andar; "seed" guarda a semente usada).
static func generate(floor_number: int, seed_value: int, config: CaveConfig) -> Dictionary:
	for attempt in MAX_ATTEMPTS:
		var layout := _attempt(floor_number, seed_value + attempt * SEED_STEP, config)
		if not layout.is_empty():
			return layout
	push_error("CaveLayout: nenhum andar com saida a partir da semente %d." % seed_value)
	return {}


## Um sorteio so'; vazio quando nao ha' lugar para a saida.
static func _attempt(floor_number: int, seed_value: int, config: CaveConfig) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var cw := rng.randi_range(config.min_size.x / 2, config.max_size.x / 2)
	var ch := rng.randi_range(config.min_size.y / 2, config.max_size.y / 2)
	var coarse := _walk(cw, ch, config, rng)
	var size := Vector2i(cw * 2, ch * 2)
	var open := PackedByteArray()
	open.resize(size.x * size.y)
	for y in size.y:
		for x in size.x:
			open[y * size.x + x] = coarse["grid"][(y / 2) * cw + x / 2]
	var start: Vector2i = coarse["start"]
	# Chegada: camara de 3x2 celulas grossas embaixo; a escada fica no meio.
	var down := Vector2(float(start.x * 2 + 1) * T, float(start.y * 2 + 1) * T)
	var spawn_cell := Vector2i(start.x * 2, start.y * 2 - 1)
	for i in 2:
		_thicken(open, size)
		_keep_reachable(open, size, spawn_cell)
	var blocked := {}
	for dy: int in [0, 1]:
		for dx: int in [0, 1]:
			blocked[Vector2i(start.x * 2 + dx, start.y * 2 + dy)] = true
	var spawn := down + Vector2(0, -22)
	var exit := _pick_exit(open, size, spawn_cell, rng)
	if exit.is_empty():
		return {}
	var layout := {
		"floor": floor_number, "seed": seed_value, "size": size, "open": open,
		"spawn": spawn, "down": down, "exit": exit["foot"], "blocked": blocked,
	}
	layout["walls"] = _walls(open, size, exit, rng)
	layout["rocks"] = _rocks(layout, spawn_cell, Vector2i(exit["cell"]), config, rng)
	return layout


static func is_open(layout: Dictionary, cell: Vector2i) -> bool:
	return _open_at(layout["open"], layout["size"], cell)


## Celula (16 px) de um ponto em pixels.
static func cell_of(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x / T), floori(point.y / T))


# ------------------------------------------------------------ caminhada

static func _walk(cw: int, ch: int, config: CaveConfig, rng: RandomNumberGenerator) -> Dictionary:
	var grid := PackedByteArray()
	grid.resize(cw * ch)
	var lo := Vector2i(MARGIN, MARGIN)
	var hi := Vector2i(cw - 1 - MARGIN, ch - 1 - MARGIN)
	var start := Vector2i(rng.randi_range(cw / 2 - 2, cw / 2 + 2), hi.y)
	var carve := func(p: Vector2i) -> int:
		if p.x < lo.x or p.y < lo.y or p.x > hi.x or p.y > hi.y or grid[p.y * cw + p.x] == 1:
			return 0
		grid[p.y * cw + p.x] = 1
		return 1
	var opened := 0
	for dx: int in [-1, 0, 1]:
		for dy: int in [-1, 0]:
			opened += int(carve.call(start + Vector2i(dx, dy)))
	var target := int((hi.x - lo.x + 1) * (hi.y - lo.y + 1) * config.open_ratio)
	var pos := start + Vector2i(0, -1)
	var top_reached := false
	var steps := 0
	while (opened < target or not top_reached) and steps < 40000:
		steps += 1
		var up := 0.36 if not top_reached else 0.22
		var r := rng.randf()
		var dir := Vector2i.UP
		if r >= up:
			r -= up
			var down := 0.16
			if r < down:
				dir = Vector2i.DOWN
			else:
				dir = Vector2i.LEFT if rng.randf() < 0.5 else Vector2i.RIGHT
		pos = Vector2i(clampi(pos.x + dir.x, lo.x, hi.x), clampi(pos.y + dir.y, lo.y, hi.y))
		opened += int(carve.call(pos))
		if rng.randf() < 0.1:
			for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i(1, 1)]:
				opened += int(carve.call(pos + d))
		if pos.y == lo.y:
			top_reached = true
	# Saida: abre 4 celulas grossas no alto do mapa (o arco precisa de espaco).
	var tops: Array[int] = []
	for x in range(lo.x, hi.x + 1):
		if grid[lo.y * cw + x] == 1:
			tops.append(x)
	var far := tops[0]
	for x in tops:
		if absi(x - start.x) > absi(far - start.x):
			far = x
	far = clampi(far, lo.x + 1, hi.x - 2)
	for dx: int in [-1, 0, 1, 2]:
		for dy: int in [0, 1]:
			carve.call(Vector2i(far + dx, lo.y + dy))
	# Cantos so' na diagonal fecham a passagem: abre um dos lados.
	for y in range(lo.y, hi.y):
		for x in range(lo.x, hi.x):
			var a := grid[y * cw + x]
			var b := grid[y * cw + x + 1]
			var c := grid[(y + 1) * cw + x]
			var d := grid[(y + 1) * cw + x + 1]
			if a == 1 and d == 1 and b == 0 and c == 0:
				grid[y * cw + x + 1] = 1
			elif b == 1 and c == 1 and a == 0 and d == 0:
				grid[y * cw + x] = 1
	return {"grid": grid, "start": start}


# ------------------------------------------------------------- limpeza

static func _open_at(open: PackedByteArray, size: Vector2i, cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
		return false
	return open[cell.y * size.x + cell.x] == 1


## Paredes mais finas que MIN_WALL entre dois chaos viram chao.
static func _thicken(open: PackedByteArray, size: Vector2i) -> void:
	for pass_index in 4:
		var changed := false
		for axis in 2:
			var lines := size.x if axis == 0 else size.y
			var length := size.y if axis == 0 else size.x
			for line in lines:
				var run_start := -1
				var seen_open := false
				for i in length:
					var cell := Vector2i(line, i) if axis == 0 else Vector2i(i, line)
					if _open_at(open, size, cell):
						if seen_open and run_start >= 0 and i - run_start < MIN_WALL:
							for j in range(run_start, i):
								var fill := Vector2i(line, j) if axis == 0 else Vector2i(j, line)
								open[fill.y * size.x + fill.x] = 1
							changed = true
						seen_open = true
						run_start = -1
					elif run_start < 0:
						run_start = i
		if not changed:
			return


## Chao que nao se liga a' chegada vira rocha.
static func _keep_reachable(open: PackedByteArray, size: Vector2i, from: Vector2i) -> void:
	var seen := _flood(open, size, from, {})
	for y in size.y:
		for x in size.x:
			if open[y * size.x + x] == 1 and not seen.has(Vector2i(x, y)):
				open[y * size.x + x] = 0


## Celulas de chao alcancaveis a partir de `from`, sem passar por `blocked`.
static func _flood(open: PackedByteArray, size: Vector2i, from: Vector2i, blocked: Dictionary) -> Dictionary:
	var seen := {}
	if not _open_at(open, size, from):
		return seen
	var queue: Array[Vector2i] = [from]
	seen[from] = 0
	var next := 0
	while next < queue.size():
		var p := queue[next]
		next += 1
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var n := p + d
			if seen.has(n) or blocked.has(n) or not _open_at(open, size, n):
				continue
			seen[n] = int(seen[p]) + 1
			queue.append(n)
	return seen


# ---------------------------------------------------------------- saida

## Trecho de paredao de cima (chao com rocha logo acima) com espaco para o
## arco, o mais longe da chegada: {"cell", "foot", "span" (px x0, x1)}.
static func _pick_exit(open: PackedByteArray, size: Vector2i, from: Vector2i, rng: RandomNumberGenerator) -> Dictionary:
	var dist := _flood(open, size, from, {})
	var arch_w := _size_of(STAIRS_UP_PATH).x / 2
	var need := ceili(float(arch_w) / T)
	var best := {}
	var best_d := -1
	for y in size.y:
		var x := 0
		while x < size.x:
			if not _is_top_edge(open, size, Vector2i(x, y)):
				x += 1
				continue
			var x0 := x
			while x < size.x and _is_top_edge(open, size, Vector2i(x, y)):
				x += 1
			var length := x - x0
			if length < need:
				continue
			var mid := Vector2i(x0 + length / 2, y)
			# Na frente do arco o chao fica livre (sem parede lateral avancando).
			var clear := true
			for dy in range(1, 4):
				for dx in range(-need / 2, need - need / 2):
					clear = clear and _open_at(open, size, mid + Vector2i(dx, dy))
			if not clear:
				continue
			var d := int(dist.get(mid, -1))
			if d > best_d:
				best_d = d
				var cx := float(x0 * T) + float(length * T) * 0.5
				best = {"cell": mid, "foot": Vector2(roundf(cx), float(y * T + TOP_FOOT)),
					"span": Vector2(cx - arch_w * 0.5, cx + arch_w * 0.5)}
	return best


static func _is_top_edge(open: PackedByteArray, size: Vector2i, cell: Vector2i) -> bool:
	return _open_at(open, size, cell) and not _open_at(open, size, cell + Vector2i.UP)


# -------------------------------------------------------------- paredes

static func _walls(open: PackedByteArray, size: Vector2i, exit: Dictionary, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	var exit_cell: Vector2i = exit["cell"]
	var span: Vector2 = exit["span"]
	for y in size.y:
		for run: Vector2i in _runs(open, size, y, Vector2i.UP):
			var x0 := float(run.x * T) - 2.0
			var x1 := float((run.y + 1) * T) + 2.0
			var foot := float(y * T + TOP_FOOT)
			if y == exit_cell.y and exit_cell.x >= run.x and exit_cell.x <= run.y:
				_strip_segment(out, x0, span.x + 4.0, foot, rng)
				_strip_segment(out, span.y - 4.0, x1, foot, rng)
			else:
				_strip_segment(out, x0, x1, foot, rng)
		for run: Vector2i in _runs(open, size, y, Vector2i.DOWN):
			var foot := float((y + 1) * T)
			var piece_h := _size_of(_wall_path(STRIPS[0])).y
			_strip_segment(out, float(run.x * T) - 2.0, float((run.y + 1) * T) + 2.0,
				foot + piece_h - BOTTOM_OVERLAP, rng)
	for x in size.x:
		for side: int in [-1, 1]:
			for run: Vector2i in _column_runs(open, size, x, side):
				_pillar_column(out, x, run, side, rng)
	return out


## Trechos [x0, x1] da linha `y` com chao e rocha do lado `dir` (cima/baixo).
static func _runs(open: PackedByteArray, size: Vector2i, y: int, dir: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var x := 0
	while x < size.x:
		var cell := Vector2i(x, y)
		if not (_open_at(open, size, cell) and not _open_at(open, size, cell + dir)):
			x += 1
			continue
		var x0 := x
		while x < size.x and _open_at(open, size, Vector2i(x, y)) and not _open_at(open, size, Vector2i(x, y) + dir):
			x += 1
		out.append(Vector2i(x0, x - 1))
	return out


## Trechos [y0, y1] da coluna `x` com chao e rocha do lado `side` (-1 = esq.).
static func _column_runs(open: PackedByteArray, size: Vector2i, x: int, side: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var y := 0
	var dir := Vector2i(side, 0)
	while y < size.y:
		if not (_open_at(open, size, Vector2i(x, y)) and not _open_at(open, size, Vector2i(x, y) + dir)):
			y += 1
			continue
		var y0 := y
		while y < size.y and _open_at(open, size, Vector2i(x, y)) and not _open_at(open, size, Vector2i(x, y) + dir):
			y += 1
		out.append(Vector2i(y0, y - 1))
	return out


## Pecas de paredao lado a lado de x0 a x1 (px), cortadas no fim do trecho.
static func _strip_segment(out: Array, x0: float, x1: float, foot: float, rng: RandomNumberGenerator) -> void:
	var x := x0
	while x < x1 - 1.0:
		var piece := STRIPS[rng.randi_range(0, STRIPS.size() - 1)]
		var size := _size_of(_wall_path(piece))
		var width := mini(size.x, ceili(x1 - x))
		var from := 0 if width == size.x else rng.randi_range(0, size.x - width)
		out.append({"piece": piece, "pos": Vector2(roundf(x), foot), "region": Rect2i(from, 0, width, size.y),
			"flip": false})
		if width < size.x:
			return
		x += width - 14


## Pilares empilhados do pe' (embaixo) para cima ao longo da parede lateral.
static func _pillar_column(out: Array, x: int, run: Vector2i, side: int, rng: RandomNumberGenerator) -> void:
	var y := run.y
	while true:
		var piece := PILLARS[rng.randi_range(0, PILLARS.size() - 1)]
		var size := _size_of(_wall_path(piece))
		var px := float(x * T + SIDE_OVERLAP - size.x) if side < 0 else float((x + 1) * T - SIDE_OVERLAP)
		out.append({"piece": piece, "pos": Vector2(px, float((y + 1) * T + 2)), "region": Rect2i(Vector2i.ZERO, size),
			"flip": side > 0})
		if y <= run.x:
			return
		y = maxi(run.x, y - 2)


# --------------------------------------------------------------- pedras

static func _rocks(layout: Dictionary, spawn_cell: Vector2i, exit_cell: Vector2i, config: CaveConfig,
		rng: RandomNumberGenerator) -> Array:
	var open: PackedByteArray = layout["open"]
	var size: Vector2i = layout["size"]
	var floor_number: int = layout["floor"]
	var blocked: Dictionary = layout["blocked"]
	var reach := _flood(open, size, spawn_cell, blocked)
	var free: Array[Vector2i] = []
	for cell: Vector2i in reach:
		if _near(cell, spawn_cell, config.clear_radius) or _near(cell, exit_cell, config.clear_radius) \
				or _near(cell, exit_cell + Vector2i(0, 2), config.clear_radius):
			continue
		free.append(cell)
	free.sort()
	var specs: Array[Dictionary] = []
	var ores := CaveRules.ores_for(floor_number, config)
	var variants := CaveRules.variants_for(floor_number, config)
	var ore_count := rng.randi_range(config.ore_min, config.ore_max) if not ores.is_empty() else 0
	for i in ore_count:
		var variant := variants[rng.randi_range(0, variants.size() - 1)]
		if variants.size() == CaveRules.ALL_VARIANTS.size():
			variant = _weighted(config.ore_variant_weights, rng) + 1
		specs.append({"ore": ores[rng.randi_range(0, ores.size() - 1)], "variant": variant,
			"row": CaveRules.row_for_variant(variant), "col": 1})
	var stones := maxi(6, int(reach.size() * config.rock_density) - ore_count)
	for i in stones:
		var row := _weighted(config.stone_row_weights, rng) + 1
		specs.append({"ore": &"", "variant": 0, "row": row,
			"col": rng.randi_range(1, WorldRock.ROW_COUNTS[row - 1])})
	var taken := blocked.duplicate()
	var hard := blocked.duplicate()
	var rocks: Array = []
	for spec in specs:
		var placed := _place(spec, free, taken, hard, open, size, spawn_cell, exit_cell, rng)
		if not placed.is_empty():
			rocks.append(placed)
	# A chave: numa pedra que quebra com 1 golpe da picareta comum.
	var candidates: Array[int] = []
	for i in rocks.size():
		if int(rocks[i]["row"]) in KEY_ROWS:
			candidates.append(i)
	var guard := 0
	while candidates.is_empty() and guard < 20:
		guard += 1
		var extra := _place({"ore": &"", "variant": 0, "row": 2, "col": rng.randi_range(1, WorldRock.ROW_COUNTS[1])},
			free, taken, hard, open, size, spawn_cell, exit_cell, rng)
		if not extra.is_empty():
			rocks.append(extra)
			candidates.append(rocks.size() - 1)
	if not candidates.is_empty():
		rocks[candidates[rng.randi_range(0, candidates.size() - 1)]]["key"] = true
	# Lumons dormindo: pedras comuns pequenas/medias que nao sao a da chave.
	# Rokthar nos andares de baixo (1 ou 2), Draknid nos altos (1 ou 2) e
	# Veydrak, raro, em qualquer andar.
	var sleepers: Array[int] = []
	for i in rocks.size():
		if int(rocks[i]["row"]) in [2, 3] and StringName(rocks[i]["ore"]) == &"" and not bool(rocks[i]["key"]):
			sleepers.append(i)
	var spread := config.rokthar_level_spread
	if CaveRules.has_rokthar(floor_number, config):
		var want := rng.randi_range(config.rokthar_min, config.rokthar_max)
		guard = 0
		while sleepers.size() < want and guard < 20:
			guard += 1
			var extra := _place({"ore": &"", "variant": 0, "row": 3, "col": rng.randi_range(1, WorldRock.ROW_COUNTS[2])},
				free, taken, hard, open, size, spawn_cell, exit_cell, rng)
			if not extra.is_empty():
				rocks.append(extra)
				sleepers.append(rocks.size() - 1)
		var base := CaveRules.rokthar_level(floor_number, config)
		for n in mini(want, sleepers.size()):
			var pick: int = sleepers.pop_at(rng.randi_range(0, sleepers.size() - 1))
			rocks[pick]["sleeper"] = MonsterCatalog.ROKTHAR_ID
			rocks[pick]["level"] = _wild_level(base, spread, config, rng)
	if CaveRules.has_draknid(floor_number, config):
		var want := rng.randi_range(config.draknid_min, config.draknid_max)
		guard = 0
		while sleepers.size() < want + 1 and guard < 20:
			guard += 1
			var extra := _place({"ore": &"", "variant": 0, "row": 3, "col": rng.randi_range(1, WorldRock.ROW_COUNTS[2])},
				free, taken, hard, open, size, spawn_cell, exit_cell, rng)
			if not extra.is_empty():
				rocks.append(extra)
				sleepers.append(rocks.size() - 1)
		var base := CaveRules.draknid_level(floor_number, config)
		for n in mini(want, sleepers.size()):
			var pick: int = sleepers.pop_at(rng.randi_range(0, sleepers.size() - 1))
			rocks[pick]["sleeper"] = MonsterCatalog.DRAKNID_ID
			rocks[pick]["level"] = _wild_level(base, spread, config, rng)
	if rng.randf() < config.veydrak_chance and not sleepers.is_empty():
		var pick: int = sleepers.pop_at(rng.randi_range(0, sleepers.size() - 1))
		rocks[pick]["sleeper"] = MonsterCatalog.VEYDRAK_ID
		rocks[pick]["level"] = _wild_level(CaveRules.veydrak_level(floor_number, config), spread, config, rng)
	return rocks


static func _wild_level(base: int, spread: int, config: CaveConfig, rng: RandomNumberGenerator) -> int:
	return clampi(base + rng.randi_range(-spread, spread), config.wild_levels.x, config.wild_levels.y)


static func _near(a: Vector2i, b: Vector2i, radius: int) -> bool:
	return absi(a.x - b.x) <= radius and absi(a.y - b.y) <= radius


static func _weighted(weights: PackedFloat32Array, rng: RandomNumberGenerator) -> int:
	var total := 0.0
	for w in weights:
		total += w
	var r := rng.randf() * total
	for i in weights.size():
		r -= weights[i]
		if r < 0.0:
			return i
	return weights.size() - 1


static func _place(spec: Dictionary, free: Array[Vector2i], taken: Dictionary, hard: Dictionary,
		open: PackedByteArray, size: Vector2i, spawn_cell: Vector2i, exit_cell: Vector2i,
		rng: RandomNumberGenerator) -> Dictionary:
	var path := rock_texture(spec)
	var width := _size_of(path).x
	var row: int = spec["row"]
	var cols := maxi(1, ceili(maxf(8.0, width - 6.0) / T))
	var rows := 2 if WorldRock.DEPTHS[row - 1] > 15.0 else 1
	var unbreakable := row >= UNBREAKABLE_ROW
	if free.is_empty():
		return {}
	for attempt in 30:
		var at := free[rng.randi_range(0, free.size() - 1)]
		var cells: Array[Vector2i] = []
		var ok := true
		for dy in rows:
			for dx in cols:
				var c := at + Vector2i(dx, -dy)
				if taken.has(c) or not _open_at(open, size, c):
					ok = false
					break
				cells.append(c)
			if not ok:
				break
		if not ok:
			continue
		if unbreakable:
			for c in cells:
				hard[c] = true
			if not _all_reachable(open, size, hard, spawn_cell, exit_cell):
				for c in cells:
					hard.erase(c)
				continue
		# Folga de uma celula em volta (as pedras nao se encostam).
		for dy in range(-rows, 2):
			for dx in range(-1, cols + 1):
				taken[at + Vector2i(dx, dy)] = true
		var foot := Vector2(float(at.x * T) + cols * T * 0.5, float((at.y + 1) * T - 2))
		var rock := spec.duplicate()
		rock["pos"] = foot
		rock["cells"] = cells
		rock["key"] = false
		rock["sleeper"] = &""
		rock["level"] = 0
		return rock
	return {}


## Todo chao fora dos rochedos continua ligado a' chegada (e a' saida).
static func _all_reachable(open: PackedByteArray, size: Vector2i, hard: Dictionary, from: Vector2i,
		exit_cell: Vector2i) -> bool:
	var seen := _flood(open, size, from, hard)
	if not seen.has(exit_cell):
		return false
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if open[y * size.x + x] == 1 and not hard.has(c) and not seen.has(c):
				return false
	return true


## Imagem da pedra: minerio (variante) ou pedra comum (linha/coluna).
static func rock_texture(spec: Dictionary) -> String:
	if StringName(spec.get("ore", &"")) != &"":
		return OreCatalog.texture_path(spec["ore"], int(spec["variant"]))
	return WorldRock.TEXTURE_PATH % [int(spec["row"]), int(spec["col"])]


static func _wall_path(piece: String) -> String:
	return "%swall_%s.png" % [WALL_DIR, piece]


static func wall_texture(piece: String) -> String:
	return _wall_path(piece)


static func _size_of(path: String) -> Vector2i:
	if not _sizes.has(path):
		var texture := load(path) as Texture2D
		_sizes[path] = Vector2i(texture.get_size()) if texture != null else Vector2i(16, 16)
	return _sizes[path]
