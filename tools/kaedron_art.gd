extends RefCounted
## Arte procedural definitiva do Kaedron (96x96, 5 animacoes, 27 quadros).
##
## Boneco de treinamento de madeira: poste vertical com alvo pintado no peito,
## travessa de braco com nos nas pontas, cabeca de tora com olhos/marca de
## pintura e base em cruz. Tematica "Normal" (madeira + anilina do alvo), sem
## referencia animal. Personalidade: fica imovel por muito tempo - no idle os
## olhos sao marcas de tinta e quase nada se move; no ataque ele "acorda" de
## uma vez (olhos abertos, braco que gira e bate) e volta a ficar parado.
##
## So' desenho + dados (quem grava e' tools/generate_creature_sheets.gd).
## Deterministico: Image + set_pixel, sem RNG e sem antialias.
## Cores: rampa do proprio Kaedron em MONSTER_ART (tools/generate_pixel_art.gd
## 87-93) + vermelhos do rubi/berry que ja' existem no projeto (Palette.BERRY
## #c8403c, RUBY_SHADE #7e1c36, RUBY_LIGHT #ff6b7a) e corda em TRUNK (#6b4a2f).
## Nenhum hex novo. Arquivos fora de res://assets/.

const Canvas := preload("res://tools/creature_canvas.gd")

const FRAME_SIZE := 96
const CENTER_X := 48
const SHEET_COLUMNS := 7
const SHEET_ROWS := 5
const ART_DIR := "res://art/kaedron/"
const SHEET_PATH := "res://art/kaedron/kaedron_sheet.png"
const FRAMES_PATH := "res://art/kaedron/kaedron_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"kaedron"

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 5, "fps": 3.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 7, "fps": 14.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 6, "fps": 8.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 5, "fps": 8.0, "loop": false},
]

const PAL := {
	"outline": Color("3a2a1c"),    # kaedron.outline
	"deep": Color("7a5a3a"),       # kaedron.deep
	"dark": Color("a9835a"),       # kaedron.dark
	"mid": Color("d2b083"),        # kaedron.mid (madeira base)
	"light": Color("ecd3a8"),      # kaedron.light
	"highlight": Color("fbf0d8"),  # kaedron.highlight
	"belly": Color("fff6e6"),      # kaedron.belly (faixas claras do alvo)
	"eye": Color("2a1d14"),        # kaedron.eye
	"accent": Color("d99a86"),     # kaedron.accent (bochecha / anilina clara)
	"target": Color("c8403c"),     # Palette.BERRY (anel vermelho do alvo)
	"target_sh": Color("7e1c36"),  # Palette.RUBY_SHADE (sombra do vermelho)
	"target_hi": Color("ff6b7a"),  # Palette.RUBY_LIGHT (brilho do vermelho)
	"rope": Color("6b4a2f"),       # Palette.TRUNK (cordas e pinos)
}

# --------------------------------------------------------------------- poses
## Chaves das poses (opcionais; neutro = idle quadro 0):
##   lean/lift     deslocamento do boneco inteiro (px)
##   rock          deslocamento do topo do poste em relacao a base (px):
##                 e' o balanco do boneco (impacto, queda); a cabeca, o alvo
##                 e os ombros acompanham
##   arm_l/arm_r   angulo de cada braco em graus (0 = horizontal para fora;
##                 negativo = levantado; positivo = descendo/batendo)
##   head_dx/head_dy  cabeca se soltando (derrota)
##   eyes          painted|glint|open|focus|wide|closed|shut|sad|x
##   mouth         flat|smile|open|grit|o
##   flash         ""|half|full
##   chips         lascas de madeira voando; dust 0..1 poeira na base
##   creak         0..1 rangido (arcos curtos no ombro); spark 0..1 brilho no olho
##   motion        0..1 rastro do arco do braco; impact 0..1 estrela da batida

const IDLE_POSES: Array[Dictionary] = [
	{},
	{"rock": 0.6, "arm_r": -1.2, "arm_l": 0.8, "creak": 0.45},
	{"rock": -0.4, "arm_r": 0.9, "arm_l": -0.6, "dust": 0.5},
	{"rock": 0.2, "arm_l": -0.8, "creak": 0.8},
	{"eyes": "glint", "spark": 0.6},
]

const ATTACK_POSES: Array[Dictionary] = [
	{"lean": 2.0, "rock": -3.0, "arm_r": -30.0, "arm_l": 12.0, "eyes": "focus", "mouth": "flat",
		"lift": 0.5, "dust": 0.4},
	{"lean": 1.0, "rock": -6.0, "arm_r": -68.0, "arm_l": 20.0, "eyes": "focus", "mouth": "grit",
		"lift": -0.5, "creak": 0.6},
	{"rock": -7.0, "arm_r": -82.0, "arm_l": 24.0, "eyes": "focus", "mouth": "open", "lift": -1.0,
		"motion": 0.6},
	{"lean": 4.0, "rock": 4.0, "arm_r": -20.0, "arm_l": 8.0, "eyes": "focus", "mouth": "open",
		"lift": 0.5, "motion": 1.0, "chips": 2},
	{"lean": 6.0, "rock": 6.0, "arm_r": 55.0, "arm_l": -6.0, "eyes": "focus", "mouth": "grit",
		"lift": 1.0, "motion": 0.8, "chips": 4, "dust": 1.0, "flash": "half", "impact": 1.0},
	{"lean": 3.0, "rock": 2.0, "arm_r": 28.0, "arm_l": 4.0, "eyes": "open", "mouth": "flat",
		"chips": 2},
	{"lean": 0.5, "rock": 0.5, "arm_r": 4.0, "arm_l": 0.0, "eyes": "painted", "mouth": "flat"},
]

const HIT_POSES: Array[Dictionary] = [
	{"lean": -3.0, "rock": -11.0, "arm_r": -22.0, "arm_l": -45.0, "eyes": "shut", "mouth": "o",
		"flash": "full", "chips": 4},
	{"lean": -2.0, "rock": 10.0, "arm_r": 18.0, "arm_l": -24.0, "eyes": "shut", "mouth": "o",
		"flash": "half", "chips": 2},
	{"lean": -1.0, "rock": -6.0, "arm_r": -10.0, "arm_l": 8.0, "eyes": "closed", "mouth": "flat",
		"chips": 1},
	{"rock": 3.0, "arm_r": 4.0, "arm_l": -3.0, "eyes": "closed", "mouth": "flat"},
]

const DEFEAT_POSES: Array[Dictionary] = [
	{"lean": -3.0, "rock": -4.0, "arm_r": -18.0, "arm_l": -14.0, "lift": 0.5, "eyes": "shut",
		"mouth": "o", "flash": "half", "chips": 3},
	{"lean": -2.0, "rock": -9.0, "arm_r": 24.0, "arm_l": -45.0, "lift": 1.0, "eyes": "sad",
		"mouth": "flat", "chips": 2, "dust": 0.5},
	{"lean": -1.0, "rock": -14.0, "arm_r": 46.0, "arm_l": -55.0, "lift": 2.5, "eyes": "closed",
		"mouth": "flat", "head_dx": 2.0, "head_dy": 4.0, "dust": 0.6},
	{"rock": -4.0, "arm_r": 62.0, "arm_l": 44.0, "lift": 4.0, "eyes": "closed", "mouth": "flat",
		"head_dx": 4.0, "head_dy": 16.0},
	{"rock": 10.0, "arm_r": 70.0, "arm_l": 60.0, "lift": 5.5, "eyes": "closed", "mouth": "flat",
		"head_dx": 6.0, "head_dy": 34.0, "chips": 1, "dust": 0.8},
	{"rock": 22.0, "arm_r": 74.0, "arm_l": 70.0, "lift": 6.0, "eyes": "x", "mouth": "flat",
		"head_dx": 8.0, "head_dy": 49.0, "dust": 0.8},
]

const ENTRANCE_POSES: Array[Dictionary] = [
	{},
	{"creak": 0.35},
	{"rock": 0.8, "eyes": "glint", "spark": 0.8},
	{"rock": -0.5, "arm_r": -8.0, "arm_l": 2.0, "eyes": "glint", "creak": 1.0, "dust": 0.6},
	{},
]

const POSES: Array = [IDLE_POSES, ATTACK_POSES, HIT_POSES, DEFEAT_POSES, ENTRANCE_POSES]
## Quadro representativo de cada animacao (tira de estados e capturas).
const KEY_FRAMES: Array[int] = [0, 4, 0, 5, 3]


# ------------------------------------------------------------------ consulta

static func anim_index(anim_name: StringName) -> int:
	for i in ANIMATIONS.size():
		if ANIMATIONS[i]["name"] == anim_name:
			return i
	return 0


static func frame_count(index: int) -> int:
	return int((ANIMATIONS[clampi(index, 0, ANIMATIONS.size() - 1)] as Dictionary)["frames"])


static func key_frame(index: int) -> int:
	return KEY_FRAMES[clampi(index, 0, KEY_FRAMES.size() - 1)]


## Quadro `frame_index` da animacao `index` (Image 96x96 RGBA8, transparente).
static func frame(index: int, frame_index: int) -> Image:
	var poses: Array = POSES[clampi(index, 0, POSES.size() - 1)]
	var pose: Dictionary = poses[clampi(frame_index, 0, poses.size() - 1)]
	return _draw_pose(pose, index * 100 + frame_index)


## Folha completa: SHEET_COLUMNS x SHEET_ROWS quadros de 96x96.
static func sheet() -> Image:
	var out := Image.create_empty(FRAME_SIZE * SHEET_COLUMNS, FRAME_SIZE * SHEET_ROWS, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for a in ANIMATIONS.size():
		for f in frame_count(a):
			out.blit_rect(frame(a, f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, a * FRAME_SIZE))
	return out


## Faixa horizontal de uma animacao (frames x 96), para previas e capturas.
static func strip(index: int) -> Image:
	var count: int = frame_count(index)
	var out := Image.create_empty(FRAME_SIZE * count, FRAME_SIZE, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for f in count:
		out.blit_rect(frame(index, f), Rect2i(0, 0, FRAME_SIZE, FRAME_SIZE), Vector2i(f * FRAME_SIZE, 0))
	return out


# ------------------------------------------------------------ clarao de impacto

## `half` clareia a madeira; `full` deixa o boneco quase creme (marcas em eye).
static func _palette(flash: String) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if flash == "half":
		pal["deep"] = PAL["dark"]
		pal["dark"] = PAL["mid"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["belly"]
		pal["target_sh"] = PAL["target"]
		pal["target"] = PAL["target_hi"]
		pal["rope"] = PAL["dark"]
	elif flash == "full":
		pal["outline"] = PAL["highlight"]
		pal["deep"] = PAL["light"]
		pal["dark"] = PAL["light"]
		pal["mid"] = PAL["highlight"]
		pal["light"] = PAL["belly"]
		pal["highlight"] = PAL["belly"]
		pal["target_sh"] = PAL["target_hi"]
		pal["target"] = PAL["belly"]
		pal["target_hi"] = PAL["belly"]
		pal["rope"] = PAL["light"]
	return pal


# ------------------------------------------------------------------ corpo

const POST_RX := 8.5
const POST_TOP := 28.0
const POST_BOTTOM := 80.0
const GROUND_Y := 86.0
const SHOULDER_Y := 44.0
const SHOULDER_X := 8.0
const ARM_LEN := 24.0
const ARM_R := 4.2
const KNOB_RX := 5.0
const KNOB_RY := 5.8
const HEAD_Y := 21.0


## x do eixo do poste na altura `y`: inclina de `rock` no topo a 0 na base.
static func _post_x(y: float, cx: float, top_y: float, bottom_y: float, rock: float) -> float:
	var t: float = clampf((y - top_y) / maxf(1.0, bottom_y - top_y), 0.0, 1.0)
	return cx + rock * (1.0 - t)


## Base em cruz: maos-francesas, travessa no chao e pinos.
static func _draw_base(img: Image, cx: float, pal: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		Canvas.polygon(img, [Vector2(cx + side * 4.0, 72.0), Vector2(cx + side * 9.0, 72.0),
			Vector2(cx + side * 18.0, 82.0), Vector2(cx + side * 14.0, 82.0)], pal["deep"])
		Canvas.polygon(img, [Vector2(cx + side * 5.0, 73.0), Vector2(cx + side * 7.5, 73.0),
			Vector2(cx + side * 16.0, 81.0), Vector2(cx + side * 14.0, 81.0)], pal["dark"])
	Canvas.ellipse(img, cx, 83.4, 20.0, 3.6, pal["deep"])
	Canvas.ellipse(img, cx, 82.8, 19.2, 3.0, pal["mid"])
	Canvas.ellipse(img, cx - 5.0, 82.0, 11.5, 1.5, pal["light"])
	for side: float in [-1.0, 1.0]:
		Canvas.ellipse(img, cx + side * 17.6, 83.2, 2.0, 2.0, pal["rope"])
		Canvas.plot(img, int(cx + side * 17.6) - 1, 82, pal["highlight"])


## Poste (tronco): quadrilatero inclinado com luz/sombra, veios, no', rachadura
## e duas cordas.
static func _draw_post(img: Image, cx: float, top_y: float, bottom_y: float, rock: float,
		pal: Dictionary) -> void:
	var tx: float = cx + rock
	Canvas.polygon(img, [Vector2(tx - POST_RX, top_y + 2.0), Vector2(tx + POST_RX, top_y + 2.0),
		Vector2(cx + POST_RX, bottom_y), Vector2(cx - POST_RX, bottom_y)], pal["mid"])
	Canvas.ellipse(img, tx, top_y + 2.0, POST_RX, 3.2, pal["mid"])
	# luz na esquerda, sombra na direita (luz de cima-esquerda)
	Canvas.polygon(img, [Vector2(tx - POST_RX + 0.4, top_y + 3.0), Vector2(tx - POST_RX + 3.6, top_y + 3.0),
		Vector2(cx - POST_RX + 3.6, bottom_y), Vector2(cx - POST_RX + 0.4, bottom_y)], pal["light"])
	Canvas.polygon(img, [Vector2(tx - POST_RX + 1.0, top_y + 4.0), Vector2(tx - POST_RX + 2.0, top_y + 4.0),
		Vector2(cx - POST_RX + 2.0, bottom_y - 2.0), Vector2(cx - POST_RX + 1.0, bottom_y - 2.0)],
		pal["highlight"])
	Canvas.polygon(img, [Vector2(tx + POST_RX - 3.6, top_y + 3.0), Vector2(tx + POST_RX - 0.4, top_y + 3.0),
		Vector2(cx + POST_RX - 0.4, bottom_y), Vector2(cx + POST_RX - 3.6, bottom_y)], pal["dark"])
	# veios da madeira (acompanham a inclinacao)
	for off: float in [-1.0, 2.4, 5.2]:
		for seg in 2:
			var y0: float = 38.0 + 20.0 * float(seg) + off * 0.6
			var y1: float = y0 + 14.0
			Canvas.line(img, Vector2(_post_x(y0, cx, top_y, bottom_y, rock) + off, y0),
				Vector2(_post_x(y1, cx, top_y, bottom_y, rock) + off, y1), pal["dark"], 1.1)
	# no' de madeira
	var knot_y: float = 70.0
	var kx: float = _post_x(knot_y, cx, top_y, bottom_y, rock) + 3.0
	Canvas.ellipse(img, kx, knot_y, 2.4, 3.0, pal["dark"])
	Canvas.ellipse(img, kx, knot_y, 1.2, 1.6, pal["deep"])
	# rachadura em zigue-zague
	var crack_x: float = _post_x(40.0, cx, top_y, bottom_y, rock) - 4.6
	Canvas.line(img, Vector2(crack_x, 38.0), Vector2(crack_x + 1.6, 44.0), pal["deep"], 1.2)
	Canvas.line(img, Vector2(crack_x + 1.6, 44.0), Vector2(crack_x - 0.6, 49.0), pal["deep"], 1.2)
	# cordas
	for band_y: float in [34.0, 74.5]:
		_draw_rope(img, cx, top_y, bottom_y, rock, band_y, pal)


## Faixa de corda que acompanha a inclinacao do poste.
static func _draw_rope(img: Image, cx: float, top_y: float, bottom_y: float, rock: float, y: float,
		pal: Dictionary) -> void:
	var x0: float = _post_x(y, cx, top_y, bottom_y, rock)
	var x1: float = _post_x(y + 2.4, cx, top_y, bottom_y, rock)
	var left0: float = x0 - POST_RX + 0.6
	var left1: float = x1 - POST_RX + 0.6
	Canvas.polygon(img, [Vector2(left0, y), Vector2(left0 + POST_RX * 2.0 - 1.2, y),
		Vector2(left1 + POST_RX * 2.0 - 1.2, y + 2.4), Vector2(left1, y + 2.4)], pal["rope"])
	for i in 3:
		var px: float = left0 + 3.0 + 5.0 * float(i)
		Canvas.plot(img, int(px), int(y) + 1, pal["highlight"])
		Canvas.plot(img, int(px) + 1, int(y), pal["dark"])


## Alvo pintado no peito: aro escuro, aneis vermelho/creme alternados e brilho.
static func _draw_target(img: Image, x: float, y: float, pal: Dictionary) -> void:
	Canvas.ellipse(img, x, y, 12.0, 12.4, pal["deep"])
	Canvas.ellipse(img, x, y, 11.0, 11.4, pal["target"])
	Canvas.arc(img, x, y, 9.4, 9.8, 18.0, 104.0, pal["target_sh"], 2.4)
	Canvas.arc(img, x, y, 9.4, 9.8, 198.0, 262.0, pal["target_hi"], 1.8)
	Canvas.ellipse(img, x, y, 7.6, 7.9, pal["belly"])
	Canvas.arc(img, x, y, 6.4, 6.8, 22.0, 100.0, pal["light"], 1.8)
	Canvas.ellipse(img, x, y, 4.5, 4.7, pal["target"])
	Canvas.arc(img, x, y, 3.6, 3.8, 26.0, 96.0, pal["target_sh"], 1.5)
	Canvas.ellipse(img, x - 1.2, y - 1.4, 1.6, 1.5, pal["target_hi"])
	Canvas.ellipse(img, x, y, 1.9, 2.0, pal["belly"])


## Cabeca de tora: circulo de madeira com aneis de crescimento e brilho.
static func _draw_head(img: Image, x: float, y: float, pal: Dictionary) -> void:
	var clip: Image = Canvas.mask_ellipse(x, y, 12.5, 12.0)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.paint_except(img, clip, Canvas.mask_ellipse(x + 2.0, y + 2.4, 11.0, 10.4), pal["light"])
	Canvas.paint_except(img, clip, Canvas.mask_ellipse(x - 1.6, y - 2.0, 10.6, 10.0), pal["dark"])
	Canvas.ellipse_in(img, clip, x - 4.8, y - 5.4, 3.6, 2.2, pal["highlight"])
	Canvas.arc_in(img, clip, x + 1.4, y + 1.0, 9.4, 9.0, 152.0, 250.0, pal["dark"], 1.3)
	Canvas.arc_in(img, clip, x + 1.0, y + 0.6, 7.0, 6.6, 160.0, 236.0, pal["dark"], 1.1)


## Braco (travessa) girando em torno do ombro: viga com luz/sombra, corda
## junto ao ombro e no' de madeira na ponta.
static func _draw_arm(img: Image, pivot: Vector2, side: float, angle: float, pal: Dictionary) -> void:
	var rad: float = deg_to_rad(angle)
	var dir := Vector2(side * cos(rad), sin(rad))
	var tip: Vector2 = pivot + dir * ARM_LEN
	var perp := Vector2(-dir.y, dir.x)
	Canvas.bezier_tube(img, pivot, pivot.lerp(tip, 0.5), tip, ARM_R, ARM_R * 0.92, pal["mid"], 10)
	for i in 9:
		var t: float = float(i) / 8.0
		var p: Vector2 = pivot.lerp(tip, t)
		Canvas.ellipse(img, p.x - perp.x * 1.4, p.y - perp.y * 1.4, 1.4, 1.4, pal["light"])
		Canvas.ellipse(img, p.x + perp.x * 2.0, p.y + perp.y * 2.0, 1.5, 1.5, pal["dark"])
	var band: Vector2 = pivot + dir * 4.5
	Canvas.line(img, band - perp * 4.0, band + perp * 4.0, pal["rope"], 1.6)
	Canvas.ellipse(img, tip.x, tip.y, KNOB_RX, KNOB_RY, pal["mid"])
	Canvas.ellipse(img, tip.x - 1.4, tip.y - 1.6, KNOB_RX * 0.62, KNOB_RY * 0.55, pal["light"])
	Canvas.ellipse(img, tip.x + 1.2, tip.y + 1.8, KNOB_RX * 0.55, KNOB_RY * 0.50, pal["dark"])
	Canvas.ellipse(img, tip.x, tip.y, 1.6, 1.6, pal["rope"])


## Pino do ombro (encaixe do braco no poste).
static func _draw_shoulder_pin(img: Image, pivot: Vector2, pal: Dictionary) -> void:
	Canvas.ellipse(img, pivot.x, pivot.y, 2.6, 2.6, pal["deep"])
	Canvas.ellipse(img, pivot.x, pivot.y, 1.6, 1.6, pal["rope"])
	Canvas.plot(img, int(pivot.x) - 1, int(pivot.y) - 1, pal["highlight"])


# -------------------------------------------------------------------- rosto

## Olho de boneco: "painted" e' so' a marca escura de tinta (inanimado);
## "open" ganha brilho de vida; as demais sao expressoes do golpe/derrota.
static func _draw_eye(img: Image, ex: float, ey: float, flip: float, eyes: String,
		pal: Dictionary) -> void:
	var ink: Color = pal["eye"]
	match eyes:
		"shut":
			Canvas.line(img, Vector2(ex - flip * 3.4, ey - 3.0), Vector2(ex + flip * 0.8, ey), ink, 1.7)
			Canvas.line(img, Vector2(ex - flip * 3.4, ey + 3.0), Vector2(ex + flip * 0.8, ey), ink, 1.7)
		"closed":
			Canvas.arc(img, ex, ey - 1.0, 3.4, 3.0, 22.0, 158.0, ink, 1.7)
		"x":
			Canvas.line(img, Vector2(ex - 3.0, ey - 3.0), Vector2(ex + 3.0, ey + 3.0), ink, 1.7)
			Canvas.line(img, Vector2(ex + 3.0, ey - 3.0), Vector2(ex - 3.0, ey + 3.0), ink, 1.7)
		"painted", "glint":
			Canvas.ellipse(img, ex, ey, 3.0, 3.4, pal["deep"])
			Canvas.ellipse(img, ex, ey, 2.1, 2.5, ink)
			if eyes == "glint":
				Canvas.rect(img, int(ex) - 1, int(ey) - 2, 1, 1, pal["belly"])
		_:
			var wide: bool = eyes == "wide"
			Canvas.ellipse(img, ex, ey, 3.4 if wide else 2.9, 3.8 if wide else 3.3, ink)
			Canvas.rect(img, int(ex - flip * 0.8) - 1, int(ey - 1.8), 2, 2, pal["belly"])
			Canvas.plot(img, int(ex + 0.6), int(ey + 1.4), pal["mid"])
			if eyes == "focus":
				Canvas.line(img, Vector2(ex - flip * 3.8, ey - 5.0), Vector2(ex + flip * 2.6, ey - 3.2),
					pal["deep"], 1.6)
			elif eyes == "sad":
				Canvas.line(img, Vector2(ex + flip * 3.4, ey - 5.4), Vector2(ex - flip * 2.4, ey - 3.4),
					pal["deep"], 1.6)


static func _draw_mouth(img: Image, mx: float, my: float, mouth: String, pal: Dictionary) -> void:
	match mouth:
		"smile":
			Canvas.arc(img, mx, my - 1.0, 3.2, 2.4, 26.0, 154.0, pal["deep"], 1.6)
		"open":
			Canvas.ellipse(img, mx, my + 0.6, 3.0, 2.8, pal["deep"])
			Canvas.ellipse(img, mx, my + 0.8, 1.9, 1.7, pal["eye"])
		"grit":
			Canvas.rect(img, int(mx) - 4, int(my) - 1, 8, 4, pal["deep"])
			Canvas.rect(img, int(mx) - 3, int(my), 6, 2, pal["belly"])
			Canvas.plot(img, int(mx) - 1, int(my), pal["deep"])
			Canvas.plot(img, int(mx) + 1, int(my), pal["deep"])
		"o":
			Canvas.ellipse(img, mx, my + 0.4, 2.2, 2.4, pal["deep"])
			Canvas.ellipse(img, mx, my + 0.6, 1.2, 1.3, pal["eye"])
		_:
			Canvas.line(img, Vector2(mx - 3.0, my), Vector2(mx + 3.0, my), pal["deep"], 1.6)


static func _draw_face(img: Image, x: float, y: float, eyes: String, mouth: String,
		pal: Dictionary) -> void:
	for side in 2:
		var flip: float = -1.0 if side == 0 else 1.0
		_draw_eye(img, x + flip * 4.8, y + 0.2, flip, eyes, pal)
		Canvas.ellipse(img, x + flip * 8.4, y + 5.0, 2.6, 1.7, pal["accent"])
	_draw_mouth(img, x, y + 5.6, mouth, pal)


# ------------------------------------------------------------------ efeitos

## Poeira levantando na base (impacto/queda).
static func _draw_dust(img: Image, cx: float, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.02:
		return
	for i in 3:
		var side: float = -1.0 if i == 0 else (1.0 if i == 1 else 0.0)
		var hx: int = Canvas.hash(i + 1, 19, seed_value)
		var px: float = cx + side * (13.0 + 5.0 * amount) + float(hx % 5) - 2.0
		var py: float = 84.0 - float(hx % 3) - 2.0 * amount
		Canvas.ellipse(img, px, py, 3.2 + 2.0 * amount, 2.0 + 1.0 * amount, pal["light"])
		Canvas.ellipse(img, px - 0.8, py - 0.6, 1.8 + amount, 1.0, pal["highlight"])


## Lascas de madeira voando (golpe e derrota).
static func _draw_chips(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 1, 31, seed_value)
		var hy: int = Canvas.hash(i + 1, 67, seed_value)
		var x: float = 12.0 + float(hx % 70)
		var y: float = 8.0 + float(hy % 26)
		var deg: float = float(hx % 180)
		Canvas.rot_ellipse(img, x, y, 3.2, 1.8, deg, pal["light"])
		Canvas.rot_ellipse(img, x - 0.6, y - 0.4, 1.8, 0.9, deg, pal["highlight"])


## Rangido do encaixe: dois arcos curtos perto do ombro.
static func _draw_creak(img: Image, pivot: Vector2, side: float, amount: float,
		pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var cx: float = pivot.x + side * 11.0
	var cy: float = pivot.y - 13.0
	var deg0: float = -74.0 if side > 0.0 else 250.0
	Canvas.arc(img, cx, cy, 5.0 + 2.0 * amount, 5.0 + 2.0 * amount, deg0, deg0 + 46.0,
		pal["highlight"], 1.5)
	Canvas.arc(img, cx, cy, 8.0 + 2.5 * amount, 8.0 + 2.5 * amount, deg0 + 6.0, deg0 + 40.0,
		pal["light"], 1.3)


## Rastro em arco do braco que bate.
static func _draw_motion(img: Image, pivot: Vector2, side: float, angle: float, amount: float,
		pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var span: float = 42.0 * amount
	var a0: float = angle - span
	var a1: float = angle - 6.0
	var steps: int = 20
	for i in steps + 1:
		var t: float = float(i) / float(steps)
		var a: float = a0 + (a1 - a0) * t
		var rad: float = deg_to_rad(a)
		var dir := Vector2(side * cos(rad), sin(rad))
		var inner: Vector2 = pivot + dir * (ARM_LEN - 2.0)
		var outer: Vector2 = pivot + dir * (ARM_LEN + 2.0)
		if outer.x > 88.0 or inner.x > 88.0 or outer.x < 5.0 or inner.x < 5.0:
			continue
		if outer.y > 88.0 or inner.y > 88.0 or outer.y < 4.0 or inner.y < 4.0:
			continue
		if i % 2 == 0:
			Canvas.line(img, inner, outer, pal["highlight"], 1.6)
		else:
			Canvas.line(img, inner, outer, pal["light"], 1.3)


## Estrela de impacto no ponto da batida.
static func _draw_impact(img: Image, x: float, y: float, pal: Dictionary) -> void:
	for deg: float in [-90.0, -50.0, -130.0, -10.0, -170.0]:
		var rad: float = deg_to_rad(deg)
		var dir := Vector2(cos(rad), sin(rad))
		Canvas.line(img, Vector2(x, y) + dir * 4.0, Vector2(x, y) + dir * 8.0, pal["highlight"], 1.8)
	Canvas.ellipse(img, x, y, 3.0, 3.0, pal["belly"])
	Canvas.ellipse(img, x, y, 1.6, 1.6, pal["highlight"])


## Brilho em cruz no olho ("acordou").
static func _draw_spark(img: Image, x: float, y: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var px: int = int(round(x))
	var py: int = int(round(y))
	Canvas.rect(img, px - 2, py, 5, 1, pal["highlight"])
	Canvas.rect(img, px, py - 2, 1, 5, pal["highlight"])
	Canvas.plot(img, px, py, pal["belly"])


# ------------------------------------------------------------ quadro inteiro

## Monta um quadro: poeira -> base -> poste -> alvo -> rastro/bracos -> pinos
## -> cabeca -> rosto -> rangido/impacto/brilho -> lascas -> contorno externo.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("flash", "")))
	var img := Canvas.new_image(FRAME_SIZE)
	var lean: float = Canvas.f(pose, "lean", 0.0)
	var lift: float = Canvas.f(pose, "lift", 0.0)
	var rock: float = Canvas.f(pose, "rock", 0.0)
	var arm_l: float = Canvas.f(pose, "arm_l", 0.0)
	var arm_r: float = Canvas.f(pose, "arm_r", 0.0)
	var head_dx: float = Canvas.f(pose, "head_dx", 0.0)
	var head_dy: float = Canvas.f(pose, "head_dy", 0.0)
	var dust: float = Canvas.f(pose, "dust", 0.0)
	var creak: float = Canvas.f(pose, "creak", 0.0)
	var spark: float = Canvas.f(pose, "spark", 0.0)
	var motion: float = Canvas.f(pose, "motion", 0.0)
	var impact: float = Canvas.f(pose, "impact", 0.0)
	var eyes: String = String(pose.get("eyes", "painted"))
	var mouth: String = String(pose.get("mouth", "flat"))
	var chips: int = int(pose.get("chips", 0))

	var cx: float = float(CENTER_X) + lean
	var top_y: float = POST_TOP + lift
	var bottom_y: float = POST_BOTTOM + lift
	var shoulder_l := Vector2(cx + rock * 0.86 - SHOULDER_X, SHOULDER_Y + lift)
	var shoulder_r := Vector2(cx + rock * 0.86 + SHOULDER_X, SHOULDER_Y + lift)
	var head_pos := Vector2(cx + rock + head_dx, HEAD_Y + lift + head_dy)
	var target_pos := Vector2(_post_x(59.0, cx, top_y, bottom_y, rock), 59.0 + lift)

	_draw_dust(img, cx, dust, seed_value, pal)
	_draw_base(img, cx, pal)
	_draw_post(img, cx, top_y, bottom_y, rock, pal)
	_draw_target(img, target_pos.x, target_pos.y, pal)
	if motion > 0.05:
		_draw_motion(img, shoulder_r, 1.0, arm_r, motion, pal)
	_draw_arm(img, shoulder_l, -1.0, arm_l, pal)
	_draw_arm(img, shoulder_r, 1.0, arm_r, pal)
	_draw_shoulder_pin(img, shoulder_l, pal)
	_draw_shoulder_pin(img, shoulder_r, pal)
	# encaixe da cabeca no topo do poste (fica vazio quando a cabeca cai)
	var top_x: float = cx + rock
	Canvas.ellipse(img, top_x, top_y + 1.0, 5.4, 2.8, pal["deep"])
	if head_dy > 2.0:
		Canvas.ellipse(img, top_x, top_y + 1.0, 4.0, 1.9, pal["rope"])
	_draw_head(img, head_pos.x, head_pos.y, pal)
	_draw_face(img, head_pos.x, head_pos.y, eyes, mouth, pal)
	if creak > 0.05:
		_draw_creak(img, shoulder_l, -1.0, creak, pal)
		_draw_creak(img, shoulder_r, 1.0, creak * 0.7, pal)
	if impact > 0.05:
		var ir: float = deg_to_rad(arm_r)
		var hit: Vector2 = shoulder_r + Vector2(cos(ir), sin(ir)) * (ARM_LEN + 5.0)
		_draw_impact(img, minf(hit.x, 83.0), minf(hit.y + 3.0, 84.0), pal)
	if spark > 0.05:
		_draw_spark(img, head_pos.x - 3.2, head_pos.y - 2.8, spark, pal)
	if chips > 0:
		_draw_chips(img, chips, seed_value, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img






