extends RefCounted
## Uso das ferramentas pelo protagonista com o corpo inteiro (refeito em
## 2026-12-22 com as sprites do usuario, tools/tool_sprite_art.gd).
##
## Quadros de 48x56; o corpo de 16x24 de tools/player_art.gd fica em (16, 16),
## com espaco para a ferramenta em toda a volta. Seis tempos: pronto, puxa,
## alto, meio do golpe (com o rastro), impacto e volta. 5 ferramentas x 4
## direcoes = 20 linhas:
##   - enxada e picareta descem de cima da cabeca ate' o chao;
##   - machado desce de cima e para atravessado, na altura do tronco;
##   - foice corta rente, de um lado ao outro na frente do corpo;
##   - regador e' erguido, inclinado e derrama agua pelo bico.
## So' cores da paleta. Deterministico.

const Palette := preload("res://scripts/art/palette.gd")
const PlayerArt := preload("res://tools/player_art.gd")
const ToolArt := preload("res://tools/tool_sprite_art.gd")

const FRAME_SIZE := Vector2i(48, 56)
const BODY_AT := Vector2i(16, 16)
const FRAMES := 6
const WATERING_CAN: StringName = &"watering_can"
const TOOLS: Array[StringName] = [&"axe", &"pickaxe", WATERING_CAN, &"hoe", &"sickle"]
const DIRECTIONS: Array[String] = ["down", "left", "right", "up"]
const SHEET_PATH := "res://assets/characters/player/player_swing_sheet.png"
## Duracao relativa de cada tempo: segura no alto, golpe rapido, segura no impacto.
const FRAME_DURATIONS: Array[float] = [0.5, 0.7, 1.1, 0.5, 1.5, 0.9]
## Quadros por segundo base; Player ajusta speed_scale para a duracao do golpe.
const FPS := 10.0
## Quadro com o rastro e quadro em que a ferramenta acerta o alvo.
const SMEAR_FRAME := 3
const IMPACT_FRAME := 4
## Espessura (px) do meio do rastro.
const SMEAR_WIDTH := 3.6

## Poses por direcao (o lado direito e' o espelho do esquerdo).
## body: deslocamento do tronco e da cabeca; hand: onde as maos seguram;
## angle: para onde o cabo aponta (graus; 0 = direita, 90 = baixo), continuo de
## um tempo para o outro; behind: ferramenta atras do corpo; arms_behind: bracos
## atras do corpo; stretch: cabo encurtado pela perspectiva; stride: passada.
const OVERHEAD := {
	"down": [
		{"body": Vector2i(0, 0), "hand": Vector2i(25, 33), "angle": -20.0},
		{"body": Vector2i(0, 0), "hand": Vector2i(25, 19), "angle": -65.0, "behind": true},
		{"body": Vector2i(0, -1), "hand": Vector2i(24, 13), "angle": -80.0, "behind": true},
		{"body": Vector2i(0, 1), "hand": Vector2i(28, 24), "angle": 15.0},
		{"body": Vector2i(0, 2), "hand": Vector2i(24, 34), "angle": 82.0},
		{"body": Vector2i(0, 1), "hand": Vector2i(24, 32), "angle": 62.0},
	],
	"up": [
		{"body": Vector2i(0, 0), "hand": Vector2i(29, 32), "angle": -40.0},
		{"body": Vector2i(0, 0), "hand": Vector2i(25, 17), "angle": 50.0, "stretch": 0.8},
		{"body": Vector2i(0, -1), "hand": Vector2i(24, 13), "angle": 30.0, "stretch": 0.8},
		{"body": Vector2i(0, 1), "hand": Vector2i(28, 17), "angle": -45.0, "behind": true},
		{"body": Vector2i(0, 2), "hand": Vector2i(24, 20), "angle": -98.0, "behind": true, "arms_behind": true},
		{"body": Vector2i(0, 1), "hand": Vector2i(24, 21), "angle": -80.0, "behind": true, "arms_behind": true},
	],
	"left": [
		{"body": Vector2i(0, 0), "hand": Vector2i(20, 32), "angle": -200.0},
		{"body": Vector2i(1, 0), "hand": Vector2i(26, 22), "angle": -50.0, "behind": true},
		{"body": Vector2i(2, -1), "hand": Vector2i(27, 15), "angle": -32.0, "behind": true},
		{"body": Vector2i(-1, 0), "hand": Vector2i(17, 21), "angle": -135.0, "stride": -1},
		{"body": Vector2i(-2, 2), "hand": Vector2i(16, 32), "angle": -208.0, "stride": -1},
		{"body": Vector2i(-1, 1), "hand": Vector2i(17, 31), "angle": -192.0, "stride": -1},
	],
}
## Machado de lado: o golpe para na altura do tronco da arvore, com o cabo
## quase na horizontal e o fio entrando na madeira.
const AXE_SIDE := {
	4: {"body": Vector2i(-2, 1), "hand": Vector2i(16, 29), "angle": -168.0, "stride": -1},
	5: {"body": Vector2i(-1, 1), "hand": Vector2i(17, 30), "angle": -155.0, "stride": -1},
}
## Foice: varre rente ao chao, passando pela frente do corpo.
const SWEEP := {
	"down": [
		{"body": Vector2i(0, 0), "hand": Vector2i(26, 33), "angle": 20.0},
		{"body": Vector2i(1, 0), "hand": Vector2i(31, 29), "angle": -30.0},
		{"body": Vector2i(2, -1), "hand": Vector2i(33, 27), "angle": -48.0},
		{"body": Vector2i(0, 1), "hand": Vector2i(27, 35), "angle": 65.0},
		{"body": Vector2i(-1, 2), "hand": Vector2i(17, 34), "angle": 140.0},
		{"body": Vector2i(-1, 1), "hand": Vector2i(17, 32), "angle": 160.0},
	],
	"up": [
		{"body": Vector2i(0, 0), "hand": Vector2i(29, 31), "angle": -30.0},
		{"body": Vector2i(1, 0), "hand": Vector2i(32, 28), "angle": 15.0},
		{"body": Vector2i(2, -1), "hand": Vector2i(33, 26), "angle": 30.0},
		{"body": Vector2i(0, 1), "hand": Vector2i(27, 19), "angle": -70.0, "behind": true, "arms_behind": true},
		{"body": Vector2i(-1, 2), "hand": Vector2i(17, 22), "angle": -150.0, "behind": true, "arms_behind": true},
		{"body": Vector2i(-1, 1), "hand": Vector2i(17, 25), "angle": -165.0, "behind": true, "arms_behind": true},
	],
	"left": [
		{"body": Vector2i(0, 0), "hand": Vector2i(21, 32), "angle": 150.0},
		{"body": Vector2i(1, 0), "hand": Vector2i(29, 30), "angle": 10.0},
		{"body": Vector2i(2, -1), "hand": Vector2i(31, 28), "angle": -20.0},
		{"body": Vector2i(-1, 1), "hand": Vector2i(24, 34), "angle": 95.0, "stride": -1},
		{"body": Vector2i(-2, 2), "hand": Vector2i(15, 32), "angle": 172.0, "stride": -1},
		{"body": Vector2i(-1, 1), "hand": Vector2i(16, 30), "angle": 195.0, "stride": -1},
	],
}
## Regador: tilt = inclinacao (graus; negativo = em pe'); water: 0 nada,
## 1 primeiras gotas, 2 fio ate' o chao com respingo, 3 ultimas gotas.
const WATERING := {
	"down": [
		{"body": Vector2i(0, 0), "hand": Vector2i(25, 30), "tilt": -45.0, "water": 0},
		{"body": Vector2i(0, -1), "hand": Vector2i(25, 27), "tilt": -35.0, "water": 0},
		{"body": Vector2i(0, 0), "hand": Vector2i(25, 27), "tilt": -5.0, "water": 0},
		{"body": Vector2i(0, 1), "hand": Vector2i(25, 28), "tilt": 25.0, "water": 1},
		{"body": Vector2i(0, 2), "hand": Vector2i(25, 29), "tilt": 38.0, "water": 2},
		{"body": Vector2i(0, 1), "hand": Vector2i(25, 29), "tilt": 5.0, "water": 3},
	],
	"up": [
		{"body": Vector2i(0, 0), "hand": Vector2i(29, 28), "tilt": -45.0, "water": 0, "behind": true},
		{"body": Vector2i(0, -1), "hand": Vector2i(31, 24), "tilt": -45.0, "water": 0, "behind": true},
		{"body": Vector2i(0, 0), "hand": Vector2i(32, 20), "tilt": -30.0, "water": 0, "behind": true},
		{"body": Vector2i(0, 1), "hand": Vector2i(32, 19), "tilt": -20.0, "water": 1, "behind": true},
		{"body": Vector2i(0, 1), "hand": Vector2i(32, 19), "tilt": -5.0, "water": 2, "behind": true},
		{"body": Vector2i(0, 0), "hand": Vector2i(32, 21), "tilt": -20.0, "water": 3, "behind": true},
	],
	"left": [
		{"body": Vector2i(0, 0), "hand": Vector2i(18, 30), "tilt": -45.0, "water": 0},
		{"body": Vector2i(1, -1), "hand": Vector2i(17, 28), "tilt": -45.0, "water": 0},
		{"body": Vector2i(0, 0), "hand": Vector2i(15, 28), "tilt": -20.0, "water": 0},
		{"body": Vector2i(-1, 1), "hand": Vector2i(14, 29), "tilt": 10.0, "water": 1, "stride": -1},
		{"body": Vector2i(-2, 1), "hand": Vector2i(14, 29), "tilt": 25.0, "water": 2, "stride": -1},
		{"body": Vector2i(-1, 1), "hand": Vector2i(15, 30), "tilt": -5.0, "water": 3, "stride": -1},
	],
}
## Altura do chao onde a agua cai, por direcao.
const WATER_GROUND_Y := {"left": 45, "down": 48, "up": 11}


## Folha 288x1120: colunas = tempos, linhas = ferramenta x direcao.
static func build_sheet() -> Image:
	var sheet := Image.create_empty(FRAME_SIZE.x * FRAMES, FRAME_SIZE.y * TOOLS.size() * DIRECTIONS.size(),
			false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0, 0, 0, 0))
	for t in TOOLS.size():
		for d in DIRECTIONS.size():
			for f in FRAMES:
				var frame := build_frame(TOOLS[t], DIRECTIONS[d], f)
				sheet.blit_rect(frame, Rect2i(Vector2i.ZERO, FRAME_SIZE),
						Vector2i(f * FRAME_SIZE.x, (t * DIRECTIONS.size() + d) * FRAME_SIZE.y))
	return sheet


## Nome da animacao no SpriteFrames: "axe_down", "pickaxe_left"...
static func animation_name(tool: StringName, direction: String) -> StringName:
	return StringName("%s_%s" % [tool, direction])


## Acrescenta as animacoes de uso ao SpriteFrames do protagonista.
static func add_animations(frames: SpriteFrames, sheet: Texture2D) -> void:
	for t in TOOLS.size():
		for d in DIRECTIONS.size():
			var anim := animation_name(TOOLS[t], DIRECTIONS[d])
			if frames.has_animation(anim):
				frames.remove_animation(anim)
			frames.add_animation(anim)
			frames.set_animation_speed(anim, FPS)
			frames.set_animation_loop(anim, false)
			for f in FRAMES:
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(f * FRAME_SIZE.x, (t * DIRECTIONS.size() + d) * FRAME_SIZE.y,
					FRAME_SIZE.x, FRAME_SIZE.y)
				frames.add_frame(anim, atlas, FRAME_DURATIONS[f])


static func build_frame(tool: StringName, direction: String, index: int) -> Image:
	if direction == "right":
		var mirrored := build_frame(tool, "left", index)
		mirrored.flip_x()
		return mirrored
	var can := tool == WATERING_CAN
	var pose := _pose(tool, direction, index)
	var img := Image.create_empty(FRAME_SIZE.x, FRAME_SIZE.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var pal := PlayerArt.colors()
	var lean: Vector2i = pose["body"]
	var hand: Vector2i = pose["hand"]
	var body := _body_layers(direction, lean.x, lean.y, int(pose.get("stride", 0)))
	var shoulders := _shoulders(direction, lean.x, lean.y)
	var behind := bool(pose.get("behind", false))
	var arms_behind := bool(pose.get("arms_behind", can and behind))
	if behind:
		_draw_tool(img, tool, direction, pose)
	if arms_behind:
		_draw_arms(img, pal, shoulders, hand)
	_paint(img, pal, body["under"])
	# A alca do regador passa por tras do rosto.
	var head_last := can and not behind
	if not head_last:
		_paint(img, pal, body["head"])
	if not arms_behind:
		_draw_arms(img, pal, shoulders, hand)
	if not behind:
		_draw_tool(img, tool, direction, pose)
	if head_last:
		_paint(img, pal, body["head"])
	if not arms_behind:
		_draw_hands(img, pal, hand)
	PlayerArt._outline(img, Palette.C_OUTLINE)
	# Rastro e agua: depois do contorno, para ficarem claros e sem borda.
	if can:
		_draw_water(img, direction, _tool_tip(tool, direction, pose), int(pose["water"]))
	elif index == SMEAR_FRAME or index == IMPACT_FRAME:
		_draw_smear(img, tool, direction, index)
	return img


static func _pose(tool: StringName, direction: String, index: int) -> Dictionary:
	if tool == WATERING_CAN:
		return WATERING[direction][index]
	if tool == &"sickle":
		return SWEEP[direction][index]
	if tool == &"axe" and direction == "left" and AXE_SIDE.has(index):
		return AXE_SIDE[index]
	return OVERHEAD[direction][index]


## A lamina vai na frente do movimento: golpes no sentido anti-horario (para a
## esquerda e para cima) usam a ferramenta espelhada.
static func _is_flipped(tool: StringName, direction: String) -> bool:
	if tool == WATERING_CAN:
		return direction != "up"
	return direction == "up" or (direction == "left" and tool != &"sickle")


static func _tool_angle(tool: StringName, direction: String, pose: Dictionary) -> float:
	if tool != WATERING_CAN:
		return pose["angle"]
	return 180.0 - float(pose["tilt"]) if _is_flipped(tool, direction) else float(pose["tilt"])


static func _draw_tool(img: Image, tool: StringName, direction: String, pose: Dictionary) -> void:
	ToolArt.draw(img, tool, Vector2(pose["hand"]) + Vector2(0.5, 0.5), _tool_angle(tool, direction, pose),
		_is_flipped(tool, direction), float(pose.get("stretch", 1.0)))


static func _tool_tip(tool: StringName, direction: String, pose: Dictionary) -> Vector2:
	return ToolArt.tip_at(tool, Vector2(pose["hand"]) + Vector2(0.5, 0.5), _tool_angle(tool, direction, pose),
		_is_flipped(tool, direction), float(pose.get("stretch", 1.0)))


## Rastro em meia-lua, como na imagem: segue a ponta da lamina do tempo
## anterior ate' este, grosso no meio e fino nas pontas. No impacto fica so' um
## fio, perto da lamina. So' pinta pixels vazios.
static func _draw_smear(img: Image, tool: StringName, direction: String, index: int) -> void:
	var from := _pose(tool, direction, index - 1)
	var to := _pose(tool, direction, index)
	var fading := index == IMPACT_FRAME
	var steps := 64
	for i in range(28 if fading else 6, steps):
		var t := float(i) / float(steps)
		var mixed := {"hand": Vector2(from["hand"]).lerp(Vector2(to["hand"]), t),
			"angle": lerpf(from["angle"], to["angle"], t)}
		var tip := _tool_tip(tool, direction, mixed)
		var inward := ((mixed["hand"] as Vector2) - tip).normalized()
		var width := sin(PI * t) * (SMEAR_WIDTH * 0.45 if fading else SMEAR_WIDTH) + 0.4
		var depth := 0.0
		while depth <= width:
			var q := Vector2i((tip + inward * depth).floor())
			if Rect2i(Vector2i.ZERO, FRAME_SIZE).has_point(q) and img.get_pixelv(q).a == 0.0:
				img.set_pixelv(q, Palette.TITLE_SNOW if depth < 1.0 else Palette.ROCK_LIGHT)
			depth += 0.5


## Camadas do corpo como listas de [x, y, letra], ja' na posicao do quadro.
static func _body_layers(direction: String, dx: int, dy: int, stride: int) -> Dictionary:
	var under: Array = []
	var head: Array = []
	var ox := BODY_AT.x
	var oy := BODY_AT.y
	if direction == "left":
		_rows(under, PlayerArt.leg_back(), ox + 7 - stride, oy + PlayerArt.LEG_TOP, ox + 6 - stride)
		_rows(under, PlayerArt.leg(), ox + 4 + stride, oy + PlayerArt.LEG_TOP, ox + 3 + stride)
		_part(under, PlayerArt.torso("left"), ox + dx, oy + dy)
		_hem(under, "left", ox + dx, oy + dy)
		_part(head, PlayerArt.head("left"), ox + dx, oy + dy)
	else:
		var front := direction == "down"
		var dir := "down" if front else "up"
		_rows(under, PlayerArt.leg(), ox + 4, oy + PlayerArt.LEG_TOP, ox + 3)
		_rows(under, PlayerArt.leg(), ox + 9, oy + PlayerArt.LEG_TOP, ox + 9)
		_part(under, PlayerArt.torso(dir), ox + dx, oy + dy)
		_hem(under, dir, ox + dx, oy + dy)
		_part(head, PlayerArt.head(dir), ox + dx, oy + dy)
	return {"under": under, "head": head, "over_head": []}


## Barra da saia da jardineira (nada no macacao).
static func _hem(out: Array, direction: String, x: int, y: int) -> void:
	var part := PlayerArt.hem(direction)
	if not part.is_empty():
		_part(out, part, x, y)


static func _shoulders(direction: String, dx: int, dy: int) -> Array[Vector2i]:
	var y := BODY_AT.y + PlayerArt.ARM_TOP + dy
	if direction == "left":
		return [Vector2i(BODY_AT.x + 7 + dx, y)]
	return [Vector2i(BODY_AT.x + 4 + dx, y), Vector2i(BODY_AT.x + 11 + dx, y)]


static func _part(out: Array, part: Array, x: int, y: int) -> void:
	var rows: Array = part[1]
	for i in rows.size():
		var line: String = rows[i]
		for j in line.length():
			if line[j] != ".":
				out.append([x + j, y + int(part[0]) + i, line[j]])


## Perna (3 colunas e a sola de 4, como em player_art._stamp_leg).
static func _rows(out: Array, leg: Array, x: int, y: int, sole_x: int) -> void:
	for i in leg.size():
		var line: String = leg[i]
		var lx: int = sole_x if line.length() == 4 else x
		for j in line.length():
			if line[j] != ".":
				out.append([lx + j, y + i, line[j]])


static func _paint(img: Image, pal: Dictionary, pixels: Array) -> void:
	for p: Array in pixels:
		_put(img, pal[p[2]], p[0], p[1])


static func _put(img: Image, color: Color, x: int, y: int) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, color)


## Linha de pixels (Bresenham) de a ate' b.
static func _line(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var points: Array[Vector2i] = []
	var d := b - a
	var steps := maxi(absi(d.x), absi(d.y))
	if steps == 0:
		points.append(a)
		return points
	for i in steps + 1:
		var t := float(i) / float(steps)
		points.append(Vector2i(roundi(lerpf(a.x, b.x, t)), roundi(lerpf(a.y, b.y, t))))
	return points


## Bracos: manga vermelha perto do ombro e pele ate' as maos, 2 px de largura.
## De frente e de costas, com as maos acima da cabeca, o braco sobe por fora
## da cabeca (cotovelo aberto) antes de fechar nas maos.
static func _draw_arms(img: Image, pal: Dictionary, shoulders: Array[Vector2i], hand: Vector2i) -> void:
	var middle := (shoulders[0].x + shoulders[-1].x) / 2.0
	for s in shoulders:
		var points: Array[Vector2i] = []
		if shoulders.size() == 2 and hand.y < s.y - 6:
			var out := -3 if s.x < middle else 3
			var elbow := Vector2i(s.x + out, hand.y + 6)
			points = _line(s, elbow)
			points.append_array(_line(elbow, hand).slice(1))
		else:
			points = _line(s, hand)
		for i in points.size():
			var key := "R" if i < 2 else ("S" if i % 3 != 2 else "s")
			var p := points[i]
			_put(img, pal[key], p.x, p.y)
			_put(img, pal["r" if key == "R" else "s"], p.x + 1, p.y)


static func _draw_hands(img: Image, pal: Dictionary, hand: Vector2i) -> void:
	for o: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		_put(img, pal["S" if o.y == 0 else "s"], hand.x + o.x, hand.y + o.y)


## Agua saindo do bico: 1 = primeiras gotas, 2 = fio em arco ate' o chao com
## respingo, 3 = ultimas gotas caindo e o respingo se abrindo.
static func _draw_water(img: Image, direction: String, spout: Vector2, stage: int) -> void:
	if stage == 0:
		return
	var out := -4.0 if direction == "left" else (-1.0 if direction == "down" else 1.0)
	var ground := Vector2(clampf(spout.x + out, 4.0, FRAME_SIZE.x - 5.0), WATER_GROUND_Y[direction])
	var steps := 24
	for i in range(1, steps + 1):
		var t := float(i) / float(steps)
		# Arco: a agua sai para a frente e cai acelerando.
		var p := Vector2(lerpf(spout.x, ground.x, sqrt(t)), lerpf(spout.y, ground.y, t * (0.4 + 0.6 * t)))
		var show := stage == 2 or (stage == 1 and i in [4, 9, 10, 15]) or (stage == 3 and i in [14, 18, 19, 23])
		if not show:
			continue
		_drop(img, Vector2i(p.floor()), i % 5 == 0)
		if stage == 2 and i > 5:
			_drop(img, Vector2i(p.floor()) + Vector2i(1, 0), i % 5 == 2)
	if stage >= 2:
		var g := Vector2i(ground.floor())
		var spread := 3 if stage == 2 else 5
		for o: Vector2i in [Vector2i(-spread, 0), Vector2i(spread + 1, 0), Vector2i(1 - spread, -2), Vector2i(spread, -2),
				Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]:
			_drop(img, g + o, o.y != 0)


static func _drop(img: Image, at: Vector2i, glint: bool) -> void:
	if Rect2i(Vector2i.ZERO, FRAME_SIZE).has_point(at) and img.get_pixelv(at).a == 0.0:
		img.set_pixelv(at, Palette.WET_GLINT if glint else Palette.ELEM_WATER)
