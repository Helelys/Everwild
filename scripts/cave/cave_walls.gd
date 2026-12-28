class_name CaveWalls
extends RefCounted
## Paredes de um andar (2026-12-28): pedras inteiras, altas e pontudas,
## encaixadas como escamas. Nenhuma peca e' cortada; a parede inteira e' a pilha
## de pedras seguindo o contorno, que some para o escuro.

const T := 16
const RIM := preload("res://art/farm/cave/rim.png")
## Quadros de rim.png: primeiro as altas, depois as baixas (pe' da parede).
const TALL := 16
const SMALL := 6
const FRAMES := TALL + SMALL
## Distancia (px) entre pedras vizinhas de uma fila, e entre as baixas.
const STEP := 12.0
const SMALL_STEP := 9.0
const SOUTH_STEP := 9.0
const SMALL_CHANCE := 0.6
## Pe' de cada fila do paredao, em px a partir do chao (a ultima e' a escura).
const FACE_ROWS: Array[float] = [1.0, -11.0, -23.0]
const BACK_ROW := -33.0
## Parede de baixo (vista por cima) e dos lados: fila clara e fila escura.
const SOUTH_ROWS: Array[float] = [18.0, 27.0]
const SIDE_ROWS: Array[float] = [6.0, 16.0]
const DARK := 0.45
const JITTER := 3.0
## Quanto (px) o pe' da pedra desce do centro dela.
const FOOT := 9.0
## Altura media (px) de uma pedra alta.
const HEIGHT := 22.0


## Pedras, de tras para a frente: {"pos" (pe'), "frame", "shade"}.
static func rim(layout: Dictionary) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(layout["seed"]) + 3
	var size: Vector2i = layout["size"]
	var out: Array[Dictionary] = []
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			if not CaveLayout.is_open(layout, cell):
				continue
			var left := float(x * T)
			var top := float(y * T)
			if not CaveLayout.is_open(layout, cell + Vector2i.UP):
				_row(out, layout, left, top + BACK_ROW, 0.0, DARK, rng)
				for i in FACE_ROWS.size():
					_row(out, layout, left, top + FACE_ROWS[i], (i % 2) * 0.5, 1.0, rng)
				for at in _marks(left, SMALL_STEP, 0.0):
					if rng.randf() < SMALL_CHANCE:
						_add(out, layout, Vector2(at, top + 3.0), TALL + rng.randi_range(0, SMALL - 1), 1.0, rng)
			if not CaveLayout.is_open(layout, cell + Vector2i.DOWN):
				_row(out, layout, left, top + T + SOUTH_ROWS[0], 0.0, 1.0, rng, SOUTH_STEP)
				_row(out, layout, left, top + T + SOUTH_ROWS[1], 0.5, DARK, rng)
			for side: int in [-1, 1]:
				if CaveLayout.is_open(layout, cell + Vector2i(side, 0)):
					continue
				var edge := left + (T if side > 0 else 0)
				for i in SIDE_ROWS.size():
					for at in _marks(top, STEP, i * 0.5):
						_add(out, layout, Vector2(edge + side * SIDE_ROWS[i], at + FOOT), rng.randi_range(0, TALL - 1),
							1.0 if i == 0 else DARK, rng)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a["shade"] < b["shade"] if a["shade"] != b["shade"] else a["pos"].y < b["pos"].y)
	return out


## Desenha as pedras em `canvas` (o desenho tem o dobro dos pixels do mundo).
static func draw(canvas: CanvasItem, stones: Array[Dictionary]) -> void:
	var frame := Vector2(RIM.get_width() / float(FRAMES), RIM.get_height())
	canvas.draw_set_transform(Vector2.ZERO, 0.0, FineSprite.SCALE)
	for stone in stones:
		var at: Vector2 = stone["pos"] / FineSprite.SCALE - Vector2(frame.x * 0.5, frame.y)
		var shade: float = stone["shade"]
		canvas.draw_texture_rect_region(RIM, Rect2(at, frame), Rect2(Vector2(int(stone["frame"]) * frame.x, 0), frame),
			Color(shade, shade, shade))


static func _row(out: Array[Dictionary], layout: Dictionary, left: float, foot: float, shift: float, shade: float,
		rng: RandomNumberGenerator, step: float = STEP) -> void:
	for at in _marks(left, step, shift):
		_add(out, layout, Vector2(at, foot), rng.randi_range(0, TALL - 1), shade, rng)


## Pontos de uma fila continua (de `step` em `step` no mapa todo) nesta casa.
static func _marks(from: float, step: float, shift: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var at := (ceilf(from / step - shift) + shift) * step
	while at < from + T:
		out.append(at)
		at += step
	return out


## So' entra pedra com o centro na rocha (a escura, inteira).
static func _add(out: Array[Dictionary], layout: Dictionary, foot: Vector2, frame: int, shade: float,
		rng: RandomNumberGenerator) -> void:
	var small := frame >= TALL
	var at := foot + Vector2(rng.randf_range(-JITTER, JITTER), rng.randf_range(-JITTER, 0.0 if small else JITTER))
	at = at.round()
	var cell := CaveLayout.cell_of(at - Vector2(0, FOOT))
	if CaveLayout.is_open(layout, cell) or not Rect2i(Vector2i.ZERO, layout["size"]).has_point(cell):
		return
	if shade == 1.0 or not (CaveLayout.is_open(layout, CaveLayout.cell_of(at)) \
			or CaveLayout.is_open(layout, CaveLayout.cell_of(at - Vector2(0, HEIGHT)))):
		out.append({"pos": at, "frame": frame, "shade": shade})
