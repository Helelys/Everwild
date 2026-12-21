extends RefCounted
## Escolhe qual das 32 pedras V2 (WorldRock.row/col) cada pedra do mapa usa,
## sem mudar a posicao de nenhuma. Os rochedos (linhas 4 e 5) entram primeiro e
## so' onde ha' folga: nao tocam trilhas (`blocked_cells`) nem outras props e
## nao tapam nada atras deles. Sorteio com semente fixa.

const PREFIXES: Array[String] = ["Rock_", "RockMossy_", "Stone_"]
const TILE := 16
## Folga (px) em volta da base das pedras medias e dos rochedos.
const GAP := 7.0
const GAP_MEDIUM := 1.0
## Parte maxima de um rochedo que as copas (somadas) podem cobrir.
const MAX_COVER := 0.35

## Quantas pedras de cada linha (as que sobram viram pedrinhas da linha 1).
const FARM_QUOTA := {5: 2, 4: 3, 3: 9, 2: 10}
const FOREST_QUOTA := {5: 6, 4: 10, 3: 24, 2: 32}
const FARM_SEED := 20261221
const FOREST_SEED := 20261222


## Devolve {linha: quantas}. `fixed` = {nome do no': linha} para pedras com
## tamanho obrigatorio (a pedra de referencia dos testes).
static func assign(entities: Node2D, quota: Dictionary, seed_value: int, blocked_cells: Dictionary,
		fixed: Dictionary = {}) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var rocks: Array[WorldRock] = []
	var others: Array[Node2D] = []
	for child in entities.get_children():
		if child is WorldRock and _has_prefix(child.name):
			rocks.append(child as WorldRock)
		elif child is Node2D:
			others.append(child as Node2D)
	# Embaralha de forma reproduzivel.
	for i in range(rocks.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap := rocks[i]
		rocks[i] = rocks[j]
		rocks[j] = swap
	var counts := {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
	var done := {}
	for rock in rocks:
		if fixed.has(String(rock.name)):
			_choose(rock, int(fixed[String(rock.name)]), rng, counts, done)
	for row: int in [5, 4, 3, 2]:
		for rock in rocks:
			if int(counts[row]) >= int(quota.get(row, 0)):
				break
			if done.has(rock):
				continue
			if row >= 3 and not _fits(rock, row, rocks, others, blocked_cells):
				continue
			_choose(rock, row, rng, counts, done)
	for rock in rocks:
		if not done.has(rock):
			_choose(rock, 1, rng, counts, done)
	return counts


static func _has_prefix(node_name: StringName) -> bool:
	for prefix in PREFIXES:
		if String(node_name).begins_with(prefix):
			return true
	return false


static func _choose(rock: WorldRock, row: int, rng: RandomNumberGenerator, counts: Dictionary, done: Dictionary) -> void:
	rock.row = row
	rock.col = rng.randi_range(1, WorldRock.ROW_COUNTS[row - 1])
	counts[row] = int(counts[row]) + 1
	done[rock] = true


static func _fits(rock: WorldRock, row: int, rocks: Array[WorldRock], others: Array[Node2D], blocked: Dictionary) -> bool:
	# Maior pedra da linha: a parte alta nao tapa outra prop...
	var size: Vector2 = {3: Vector2(44, 33), 4: Vector2(56, 43), 5: Vector2(68, 45)}[row]
	var area := Rect2(rock.position - Vector2(size.x * 0.5, size.y), size).grow(2.0)
	# ...e a base deixa GAP px livres em volta (o jogador passa).
	var foot := Rect2(rock.position + Vector2(-size.x * 0.5, 1.0 - WorldRock.DEPTHS[row - 1]),
		Vector2(size.x, WorldRock.DEPTHS[row - 1]))
	# As medias sao baixas: podem ficar mais juntas das outras props.
	var gap := GAP if row >= 4 else GAP_MEDIUM
	if row == 3:
		area = Rect2(rock.position - Vector2(18, 20), Vector2(36, 20))
	for other in rocks:
		if other == rock:
			continue
		var other_size := WorldRock.base_size(other.row, 20.0 if other.row < 3 else 60.0)
		var other_foot := Rect2(other.position + Vector2(-other_size.x * 0.5, 1.0 - other_size.y), other_size)
		if area.has_point(other.position) or foot.grow(gap).intersects(other_foot):
			return false
	var covered := 0.0
	for node in others:
		var is_tree := String(node.name).begins_with("Tree") or String(node.name).begins_with("Pine")
		if area.has_point(node.position) and not is_tree:
			return false
		# Rochedo escondido atras de uma copa (arvore mais embaixo no mapa) nao serve.
		if row >= 4 and is_tree and node.position.y > rock.position.y:
			var crown := Rect2(node.position + Vector2(-22, -50), Vector2(44, 40))
			covered += crown.intersection(area).get_area()
			if covered > area.get_area() * MAX_COVER:
				return false
		if foot.grow(gap).intersects(Rect2(node.position + Vector2(-5, -8), Vector2(10, 9))):
			return false
	# A base fica fora das trilhas.
	for y in range(floori(foot.position.y / TILE), floori(foot.end.y / TILE) + 1):
		for x in range(floori(foot.position.x / TILE), floori(foot.end.x / TILE) + 1):
			if blocked.has(Vector2i(x, y)):
				return false
	return true


## Celulas dos retangulos (trilhas e clareiras da fazenda).
static func cells_of(rects: Array[Rect2i]) -> Dictionary:
	var cells := {}
	for r in rects:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				cells[Vector2i(x, y)] = true
	return cells


## Trilhas da floresta: celulas do mapa sem grama, musgo nem folhas secas.
static func forest_paths(overlay: Node, map_size: Vector2i) -> Dictionary:
	var cells := {}
	for y in map_size.y:
		for x in map_size.x:
			cells[Vector2i(x, y)] = true
	for key: String in ["grass_cells", "moss_cells", "litter_cells"]:
		for p: Vector2 in overlay.get_meta(key, PackedVector2Array()):
			cells.erase(Vector2i(p))
	return cells
