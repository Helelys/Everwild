extends SceneTree
## Etapa 86 (2026-12-28): andares da caverna refeitos do zero (planta desenhada
## a' mao + recheio sorteado).
##   godot --headless --path . --script res://tools/validate_stage86.gd

const CONFIG := preload("res://assets/data/cave.tres")
## Sementes por planta (cada uma nos dois espelhos).
const SEEDS := 12

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, text: String) -> void:
	print("%s %s" % ["[OK]" if ok else "[FALHA]", text])
	_failures += int(not ok)


func _run() -> void:
	_check_blueprints()
	_check_floors()
	_check_order()
	await _check_scene()
	print("TODAS AS VERIFICACOES PASSARAM" if _failures == 0 else "FALHARAM: %d" % _failures)
	quit(int(_failures > 0))


func _check_blueprints() -> void:
	var bad: Array[String] = []
	for id in CaveBlueprints.ids():
		var rows := CaveBlueprints.rows(id)
		var text := "".join(rows)
		for row in rows:
			if row.length() != rows[0].length():
				bad.append("%s torta" % id)
		if text.count("S") != 1 or not text.contains("E") or not text.replace("#", "").replace(".", "") \
				.replace("o", "").replace("S", "").replace("E", "").is_empty():
			bad.append("%s com letras erradas" % id)
		for y in rows.size():
			for x in rows[y].length():
				if rows[y][x] != "E":
					continue
				for d in range(-1, 2):
					if x + d < 0 or x + d >= rows[y].length() or rows[y][x + d] == "#" or (y > 0 and rows[y - 1][x + d] != "#"):
						bad.append("%s: saida sem paredao reto" % id)
	_check(bad.is_empty() and CaveBlueprints.ids().size() >= 15, "%d plantas bem desenhadas %s" % [CaveBlueprints.ids().size(), bad])


func _check_floors() -> void:
	var wrong := {}
	var count := 0
	var worst := 0
	var near_sum := 0.0
	var near_count := 0
	var shapes := {}
	for id in CaveBlueprints.ids():
		for i in SEEDS * 2:
			var floor_number := 1 + (count * 7) % CONFIG.floors
			var start := Time.get_ticks_usec()
			var layout := CaveLayout.build(id, i % 2 == 1, floor_number, 300 + i, CONFIG)
			worst = maxi(worst, Time.get_ticks_usec() - start)
			count += 1
			shapes[hash(layout["open"])] = true
			for problem in _problems(layout):
				wrong[problem] = "%s:%d:%d%s" % [floor_number, 300 + i, 0, ":" + String(id)]
			var ores: Array = layout["rocks"].filter(func(rock: Dictionary) -> bool: return rock["ore"] != &"")
			for ore: Dictionary in ores:
				var best := INF
				for other: Dictionary in ores:
					if other != ore:
						best = minf(best, (other["pos"] as Vector2).distance_to(ore["pos"]) / 16.0)
				if best < INF:
					near_sum += best
					near_count += 1
	for problem: String in ["preso", "parede fina", "passagem estreita", "diagonal", "saida", "chave", "caminho", "encostadas",
			"pedra fora do chao", "poucos minerios", "chegada"]:
		_check(not wrong.has(problem), "%d andares sem problema: %s %s" % [count, problem, wrong.get(problem, "")])
	_check(shapes.size() == count, "nenhum contorno repetido (%d diferentes)" % shapes.size())
	_check(near_sum / near_count < 5.0, "minério em veios: vizinho a %.1f casas em média" % (near_sum / near_count))
	_check(worst < 400000, "o andar mais lento levou %d ms" % (worst / 1000))


func _problems(layout: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var open: PackedByteArray = layout["open"]
	var size: Vector2i = layout["size"]
	var spawn := CaveLayout.cell_of(layout["spawn"])
	var exit: Vector2i = layout["exit_cell"]
	var hard: Dictionary = (layout["blocked"] as Dictionary).duplicate()
	var taken := {}
	var keys := 0
	var ores := 0
	for rock: Dictionary in layout["rocks"]:
		keys += int(rock["key"])
		ores += int(rock["ore"] != &"")
		if rock["key"] and (not int(rock["row"]) in [1, 2] or rock["ore"] != &""):
			out.append("chave")
		for cell: Vector2i in rock["cells"]:
			if not CaveLayout.is_open(layout, cell) or layout["blocked"].has(cell):
				out.append("pedra fora do chao")
			if layout["path"].has(cell) and int(rock["row"]) > 2:
				out.append("caminho")
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if taken.has(cell + Vector2i(dx, dy)):
						out.append("encostadas")
			if int(rock["row"]) >= 4:
				hard[cell] = true
		for cell: Vector2i in rock["cells"]:
			taken[cell] = true
	if keys != 1:
		out.append("chave")
	if not CaveRules.ores_for(int(layout["floor"]), CONFIG).is_empty() and ores < CONFIG.ore_min:
		out.append("poucos minerios")
	if not CaveLayout.is_open(layout, spawn) or hard.has(spawn):
		out.append("chegada")
	var seen := CaveLayout.flood(open, size, spawn, hard)
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			if CaveLayout.is_open(layout, cell):
				if not hard.has(cell) and not seen.has(cell):
					out.append("preso")
				if CaveLayout._run(open, size, cell, Vector2i.RIGHT) < 3 or CaveLayout._run(open, size, cell, Vector2i.DOWN) < 3:
					out.append("passagem estreita")
			else:
				# Paredao inteiro (3 casas) entre dois chaos, e 2 de largura.
				if CaveLayout._run(open, size, cell, Vector2i.DOWN) < 3 or CaveLayout._run(open, size, cell, Vector2i.RIGHT) < 2:
					out.append("parede fina")
			if x + 1 < size.x and y + 1 < size.y:
				var a := CaveLayout.is_open(layout, cell)
				if a == CaveLayout.is_open(layout, cell + Vector2i.ONE) and a != CaveLayout.is_open(layout, cell + Vector2i.RIGHT) \
						and a != CaveLayout.is_open(layout, cell + Vector2i.DOWN):
					out.append("diagonal")
	# Arco: 6 casas de paredao reto, livres na frente, longe da chegada.
	for dx in range(-2, 4):
		for dy in range(1, 4):
			if CaveLayout.is_open(layout, exit + Vector2i(dx, -dy)):
				out.append("saida")
		if not CaveLayout.is_open(layout, exit + Vector2i(dx, 0)):
			out.append("saida")
	if not seen.has(exit) or int(seen[exit]) < 10:
		out.append("saida")
	return out


## Subindo os 50 andares: a planta nunca repete em seguida e todas aparecem.
func _check_order() -> void:
	var last := &""
	var repeated := false
	var used := {}
	for climb in 4:
		for floor_number in range(1, CONFIG.floors + 1, 5):
			for step in 5:
				var id := _pick(climb * 1000 + floor_number + step, last)
				repeated = repeated or id == last
				used[id] = true
				last = id
	_check(not repeated and used.size() == CaveBlueprints.ids().size(), "nenhuma planta seguida, todas aparecem (%d)" % used.size())
	var a := CaveLayout.generate(12, 9, CONFIG)
	_check(a == CaveLayout.generate(12, 9, CONFIG) and a["open"] != CaveLayout.generate(12, 10, CONFIG)["open"],
		"mesma semente, mesmo andar; outra semente, outro andar")


func _pick(seed_value: int, avoid: StringName) -> StringName:
	return CaveLayout.generate(1, seed_value, CONFIG, avoid)["blueprint"]


func _check_scene() -> void:
	var cave := (load(RegionCatalog.CAVE_SCENE_PATH) as PackedScene).instantiate() as CaveFloor
	root.add_child(cave)
	var ok := true
	var last := &""
	for i in 12:
		cave.prepare_entry(&"default")
		await physics_frame
		var id: StringName = cave.get_layout()["blueprint"]
		ok = ok and id != last
		last = id
	_check(ok, "no jogo, entrar em andares seguidos sempre troca a planta")
	# O chao aberto e' livre e a rocha segura o jogador.
	var walls := cave.get_node("Walls") as TileMapLayer
	var layout := cave.get_layout()
	var same := true
	for y in int(layout["size"].y):
		for x in int(layout["size"].x):
			var cell := Vector2i(x, y)
			same = same and (walls.get_cell_source_id(cell) == -1) == CaveLayout.is_open(layout, cell)
	_check(same, "a colisão é igual ao desenho")
	cave.queue_free()
	await physics_frame
