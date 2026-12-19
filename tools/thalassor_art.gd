extends RefCounted
## Arte procedural definitiva do Thalassor (96x96, 5 animacoes, 30 quadros).
##
## Orca elemental: corpo grande e pesado em perfil 3/4 (cabeca a esquerda,
## cauda a direita), dorso azul-escuro e barriga clara de orca, mancha branca
## atras do olho, nadadeira dorsal alta, peitoral e cauda robusta com duas
## lobos. Nada de rosto humanoide. Personalidade nobre e serena: idle lento e
## pesado, golpe de corpo inteiro, dano contido, derrota desabando devagar ate
## dormir, entrada com uma onda que emoldura o tamanho.
##
## So' desenho + dados (quem grava e' tools/generate_creature_sheets.gd).
## Deterministico: Image + set_pixel, sem RNG e sem antialias.
## Cores: rampa do proprio Thalassor em MONSTER_ART (tools/generate_pixel_art.gd
## 94-100). Nenhum hex novo. Arquivos fora de res://assets/.

const Canvas := preload("res://tools/creature_canvas.gd")

const FRAME_SIZE := 96
const SHEET_COLUMNS := 7
const SHEET_ROWS := 5
const ART_DIR := "res://art/thalassor/"
const SHEET_PATH := "res://art/thalassor/thalassor_sheet.png"
const FRAMES_PATH := "res://art/thalassor/thalassor_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"thalassor"

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 5.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 7, "fps": 12.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 10.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 7, "fps": 7.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const PAL := {
	"outline": Color("0e2440"),    # thalassor.outline
	"deep": Color("14406f"),       # thalassor.deep (dorso escuro da orca)
	"dark": Color("1e5f96"),       # thalassor.dark
	"mid": Color("2f84b8"),        # thalassor.mid
	"light": Color("58b0d8"),      # thalassor.light
	"highlight": Color("a8e0f5"),  # thalassor.highlight
	"belly": Color("dff5ff"),      # thalassor.belly (barriga/mancha branca)
	"eye": Color("0c1c30"),        # thalassor.eye
	"accent": Color("ffd166"),     # thalassor.accent (brilho dourado do olhar)
}

# --------------------------------------------------------------------- poses
## Chaves das poses (opcionais; neutro = idle quadro 0):
##   lean/lift     deslocamento do corpo (px); lift negativo sobe
##   deg           inclinacao do corpo em graus (neutro -8: cauda mais alta)
##   bulk          -1..1 corpo mais magro..mais cheio (respiro e impacto)
##   fin           giro da dorsal em graus (+ para tras); flipper giro da peitoral
##   tail          giro dos lobos da cauda em graus; tail_dy sobe/desce a cauda
##   eye           calm|closed|wince|focus|sleep|sparkle|x
##   mouth         line|open|smile
##   wave          0..1 esteira de agua em volta; splash 0..1 onda na base
##   drops/bubbles gotas e bolhas; flash ""|half|full (clarao de impacto)

const IDLE_POSES: Array[Dictionary] = [
	{},
	{"lift": -0.8, "bulk": 0.3, "flipper": 6.0, "tail": 5.0, "wave": 0.6},
	{"lift": -1.4, "bulk": 0.5, "flipper": 9.0, "tail": 9.0, "wave": 0.8},
	{"lift": -1.0, "bulk": 0.2, "flipper": 4.0, "tail": 2.0, "wave": 0.6},
	{"lift": -0.4, "bulk": -0.2, "flipper": -4.0, "tail": -6.0, "wave": 0.4, "eye": "closed"},
	{"lift": 0.2, "bulk": -0.3, "flipper": -2.0, "tail": -3.0, "wave": 0.3},
]

const ATTACK_POSES: Array[Dictionary] = [
	{"lift": -2.0, "deg": -18.0, "bulk": 0.4, "fin": -10.0, "flipper": 14.0, "tail": -10.0,
		"eye": "focus", "wave": 0.5},
	{"lift": -4.0, "deg": -24.0, "bulk": 0.5, "fin": -14.0, "flipper": 22.0, "tail": 12.0,
		"eye": "focus", "mouth": "open", "wave": 0.7, "bubbles": 2},
	{"lean": 0.5, "lift": 1.0, "deg": -3.0, "bulk": -0.3, "fin": 6.0, "flipper": -10.0, "tail": 18.0,
		"eye": "focus", "mouth": "open", "wave": 1.0},
	{"lean": 1.0, "lift": 1.5, "deg": 2.0, "bulk": 0.9, "fin": 10.0, "flipper": -18.0, "tail": 22.0,
		"eye": "focus", "mouth": "open", "wave": 1.0, "splash": 1.0, "drops": 6, "flash": "half"},
	{"lean": 0.0, "lift": -0.5, "deg": -6.0, "bulk": 0.3, "fin": 4.0, "flipper": 6.0, "tail": 10.0,
		"eye": "focus", "wave": 0.8, "splash": 0.5, "drops": 4},
	{"lift": -0.5, "bulk": 0.1, "flipper": 2.0, "tail": 2.0, "wave": 0.5, "drops": 2},
	{"lift": 0.0, "wave": 0.3},
]

const HIT_POSES: Array[Dictionary] = [
	{"lean": 4.0, "lift": -1.0, "deg": -2.0, "bulk": -0.4, "fin": -12.0, "flipper": 16.0, "tail": -14.0,
		"eye": "wince", "mouth": "open", "wave": 1.0, "flash": "full", "drops": 4},
	{"lean": 4.0, "lift": -0.5, "deg": 2.0, "bulk": -0.2, "fin": -16.0, "flipper": 20.0, "tail": -14.0,
		"eye": "wince", "wave": 1.0, "flash": "half", "drops": 3},
	{"lean": 3.0, "lift": 0.5, "deg": -6.0, "bulk": 0.4, "fin": 4.0, "flipper": 4.0, "tail": 8.0,
		"eye": "closed", "wave": 0.8, "drops": 2},
	{"lean": 1.0, "lift": 0.2, "bulk": 0.2, "tail": 2.0, "eye": "calm", "wave": 0.5},
]

const DEFEAT_POSES: Array[Dictionary] = [
	{"lean": 3.0, "lift": -1.0, "deg": -2.0, "bulk": -0.3, "fin": -10.0, "flipper": 14.0, "tail": -12.0,
		"eye": "wince", "mouth": "open", "wave": 0.9, "flash": "half", "drops": 4},
	{"lean": 2.0, "lift": 0.5, "deg": 0.0, "bulk": 0.2, "fin": -6.0, "flipper": 10.0, "tail": -4.0,
		"eye": "sleep", "wave": 0.8, "drops": 2},
	{"lean": 1.0, "lift": 1.5, "deg": 2.0, "bulk": 0.4, "fin": 2.0, "flipper": 14.0, "tail": 4.0,
		"eye": "sleep", "wave": 0.6, "bubbles": 2},
	{"lean": 0.5, "lift": 2.2, "deg": 3.0, "bulk": 0.4, "fin": 4.0, "flipper": 20.0, "tail": 8.0,
		"eye": "sleep", "wave": 0.5, "bubbles": 3},
	{"lift": 2.7, "deg": 3.0, "bulk": 0.3, "fin": 5.0, "flipper": 24.0, "tail": 10.0,
		"eye": "sleep", "wave": 0.4, "bubbles": 4},
	{"lift": 3.0, "deg": 3.0, "bulk": 0.2, "fin": 6.0, "flipper": 26.0, "tail": 12.0,
		"eye": "sleep", "wave": 0.35, "bubbles": 5},
	{"lift": 3.0, "deg": 3.0, "bulk": 0.2, "fin": 6.0, "flipper": 27.0, "tail": 12.0,
		"eye": "sleep", "wave": 0.3, "bubbles": 6},
]

const ENTRANCE_POSES: Array[Dictionary] = [
	{"lift": 4.0, "deg": -2.0, "fin": -6.0, "flipper": 10.0, "tail": -8.0, "eye": "closed",
		"splash": 1.0, "drops": 7, "wave": 0.8},
	{"lift": 2.0, "deg": -5.0, "bulk": 0.3, "fin": -10.0, "flipper": 16.0, "tail": 6.0, "eye": "closed",
		"splash": 0.85, "drops": 6, "wave": 0.9},
	{"lift": 0.0, "deg": -12.0, "bulk": 0.5, "fin": -14.0, "flipper": 22.0, "tail": 14.0,
		"eye": "sparkle", "splash": 0.6, "drops": 4, "wave": 1.0},
	{"lift": -2.0, "deg": -16.0, "bulk": 0.4, "fin": -8.0, "flipper": 12.0, "tail": 8.0,
		"eye": "sparkle", "splash": 0.35, "drops": 3, "wave": 0.9},
	{"lift": -0.8, "deg": -10.0, "bulk": 0.2, "flipper": 4.0, "tail": 2.0, "eye": "calm",
		"splash": 0.15, "wave": 0.6, "drops": 1},
	{},
]

const POSES: Array = [IDLE_POSES, ATTACK_POSES, HIT_POSES, DEFEAT_POSES, ENTRANCE_POSES]
## Quadro representativo de cada animacao (tira de estados e capturas).
const KEY_FRAMES: Array[int] = [0, 3, 0, 6, 3]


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

## `half` clareia a rampa; `full` deixa a orca quase branca (olhos em eye).
static func _palette(flash: String) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if flash == "half":
		pal["deep"] = PAL["dark"]
		pal["dark"] = PAL["mid"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["belly"]
	elif flash == "full":
		pal["outline"] = PAL["highlight"]
		pal["deep"] = PAL["mid"]
		pal["dark"] = PAL["light"]
		pal["mid"] = PAL["highlight"]
		pal["light"] = PAL["belly"]
		pal["highlight"] = PAL["belly"]
		pal["accent"] = PAL["belly"]
	return pal


## Ponto local -> mundo (origem + rotacao horaria de `deg` graus).
static func _pt(ox: float, oy: float, deg: float, local: Vector2) -> Vector2:
	var rad: float = deg_to_rad(deg)
	return Vector2(ox + local.x * cos(rad) - local.y * sin(rad),
		oy + local.x * sin(rad) + local.y * cos(rad))


## Vetor local rotacionado por `deg` graus (sentido horario na tela).
static func _rv(v: Vector2, deg: float) -> Vector2:
	var rad: float = deg_to_rad(deg)
	return Vector2(v.x * cos(rad) - v.y * sin(rad), v.x * sin(rad) + v.y * cos(rad))


# ------------------------------------------------------------------- corpo

const ORIGIN_X := 44.0
const ORIGIN_Y := 56.0
const BODY_RX := 31.0
const BODY_RY := 18.0
const BASE_DEG := -8.0


static func _union_mask(a: Image, b: Image) -> Image:
	var out: Image = Canvas.new_image(FRAME_SIZE)
	for y in FRAME_SIZE:
		for x in FRAME_SIZE:
			if a.get_pixel(x, y).a > 0.0 or b.get_pixel(x, y).a > 0.0:
				out.set_pixel(x, y, Color(1, 1, 1, 1))
	return out


## Corpo da orca: dorso escuro, barriga branca que sobe pelo flanco, mancha de
## sela atras da dorsal e brilho no dorso. `deg` gira o corpo inteiro.
static func _draw_body(img: Image, ox: float, oy: float, deg: float, rx: float, ry: float,
		pal: Dictionary) -> void:
	var head_c: Vector2 = _pt(ox, oy, deg, Vector2(-31.0, 10.0))
	var body_mask: Image = Canvas.mask_rot_ellipse(ox, oy, rx, ry, deg)
	var head_mask: Image = Canvas.mask_rot_ellipse(head_c.x, head_c.y, 7.8, 9.4, deg)
	var union: Image = _union_mask(body_mask, head_mask)
	Canvas.paint_in(img, union, pal["deep"])
	# dorso iluminado (luz de cima-esquerda): aro mais claro em duas camadas
	Canvas.paint_except(img, union,
		Canvas.mask_rot_ellipse(ox + 2.2, oy + 3.2, rx - 1.6, ry - 1.4, deg), pal["dark"])
	Canvas.paint_except(img, union,
		Canvas.mask_rot_ellipse(ox + 4.4, oy + 6.0, rx - 4.0, ry - 3.4, deg), pal["mid"])
	# barriga clara (o branco da orca)
	var belly_c: Vector2 = _pt(ox, oy, deg, Vector2(-1.0, 11.0))
	Canvas.rot_ellipse_in(img, union, belly_c.x, belly_c.y, rx * 0.84, ry * 0.44, deg, pal["belly"])
	var belly_sh: Vector2 = _pt(ox, oy, deg, Vector2(1.0, 16.0))
	Canvas.rot_ellipse_in(img, union, belly_sh.x, belly_sh.y, rx * 0.72, ry * 0.20, deg,
		pal["highlight"])
	# contorno inferior escuro (volume)
	var low_c: Vector2 = _pt(ox, oy, deg, Vector2(0.0, 18.0))
	Canvas.rot_ellipse_in(img, union, low_c.x, low_c.y, rx * 0.96, ry * 0.20, deg, pal["dark"])
	# mancha de sela atras da dorsal
	var saddle: Vector2 = _pt(ox, oy, deg, Vector2(14.0, -11.0))
	Canvas.rot_ellipse(img, saddle.x, saddle.y, 6.0, 3.0, deg, pal["mid"])
	Canvas.rot_ellipse(img, saddle.x - 0.6, saddle.y - 0.6, 3.4, 1.6, deg, pal["light"])
	# brilho do dorso
	var sheen: Vector2 = _pt(ox, oy, deg, Vector2(-6.0, -12.0))
	Canvas.rot_ellipse_in(img, union, sheen.x, sheen.y, 12.0, 2.6, deg, pal["mid"])


## Cauda: pedunculo saindo do corpo + dois lobos que giram com `tail`.
static func _draw_tail(img: Image, ox: float, oy: float, deg: float, tail: float,
		pal: Dictionary) -> void:
	var stock_a: Vector2 = _pt(ox, oy, deg, Vector2(24.0, -2.0))
	var stock_b: Vector2 = _pt(ox, oy, deg, Vector2(33.0, -10.0))
	var ctrl: Vector2 = _pt(ox, oy, deg, Vector2(29.0, -3.0))
	Canvas.bezier_tube(img, stock_a, ctrl, stock_b, 7.6, 4.4, pal["deep"], 12)
	Canvas.bezier_tube(img, stock_a + Vector2(-0.8, -1.0), ctrl + Vector2(-0.8, -1.2),
		stock_b + Vector2(-0.6, -1.0), 4.6, 2.4, pal["dark"], 12)
	var lobe_a: Vector2 = stock_b + _rv(_rv(Vector2(8.0, -10.0), tail), deg)
	var lobe_b: Vector2 = stock_b + _rv(_rv(Vector2(7.0, 5.0), tail), deg)
	var mid_a: Vector2 = stock_b.lerp(lobe_a, 0.55) + _rv(Vector2(0.0, -2.0), deg)
	var mid_b: Vector2 = stock_b.lerp(lobe_b, 0.55) + _rv(Vector2(0.0, 2.0), deg)
	Canvas.bezier_tube(img, stock_b, mid_a, lobe_a, 4.6, 2.2, pal["deep"], 8)
	Canvas.bezier_tube(img, stock_b, mid_b, lobe_b, 4.4, 2.1, pal["deep"], 8)
	Canvas.bezier_tube(img, stock_b + Vector2(-0.6, -0.8), mid_a + Vector2(-0.4, -0.8),
		lobe_a + Vector2(-0.6, -0.6), 2.4, 1.1, pal["dark"], 8)
	Canvas.bezier_tube(img, stock_b + Vector2(-0.6, -0.2), mid_b + Vector2(-0.4, -0.2),
		lobe_b + Vector2(-0.6, -0.4), 2.2, 1.0, pal["dark"], 8)
	Canvas.ellipse(img, lobe_a.x, lobe_a.y, 1.9, 1.9, pal["mid"])
	Canvas.ellipse(img, lobe_b.x, lobe_b.y, 1.8, 1.8, pal["mid"])


## Nadadeira dorsal alta: base no dorso e ponta curvada para tras
## (`fin` gira a nadadeira em torno da base).
static func _draw_dorsal(img: Image, ox: float, oy: float, deg: float, fin: float,
		pal: Dictionary) -> void:
	var base_local := Vector2(4.0, -13.0)
	var vec_local: Vector2 = _rv(Vector2(10.0, -30.0), fin)
	var base_w: Vector2 = _pt(ox, oy, deg, base_local)
	var tip_w: Vector2 = _pt(ox, oy, deg, base_local + vec_local)
	var ctrl_w: Vector2 = _pt(ox, oy, deg, base_local + vec_local * 0.55 + Vector2(-1.0, 1.0))
	Canvas.bezier_tube(img, base_w, ctrl_w, tip_w, 6.4, 1.8, pal["deep"], 14)
	var base_h: Vector2 = _pt(ox, oy, deg, base_local + Vector2(-1.4, 0.0))
	var tip_h: Vector2 = tip_w + _rv(Vector2(-1.2, -0.8), deg)
	Canvas.bezier_tube(img, base_h, ctrl_w + _rv(Vector2(-1.2, -0.8), deg), tip_h, 3.4, 0.9,
		pal["dark"], 14)
	Canvas.ellipse(img, tip_w.x, tip_w.y, 1.6, 1.8, pal["mid"])


## Nadadeira peitoral: do flanco para baixo/esquerda (`flipper` gira na raiz).
static func _draw_flipper(img: Image, ox: float, oy: float, deg: float, flipper: float,
		pal: Dictionary) -> void:
	var base_local := Vector2(-8.0, 10.0)
	var tip_local: Vector2 = base_local + _rv(Vector2(-7.0, 18.0), flipper)
	var base_w: Vector2 = _pt(ox, oy, deg, base_local)
	var tip_w: Vector2 = _pt(ox, oy, deg, tip_local)
	var ctrl_w: Vector2 = _pt(ox, oy, deg, base_local + _rv(Vector2(-9.0, 2.0), flipper))
	Canvas.bezier_tube(img, base_w, ctrl_w, tip_w, 5.6, 2.6, pal["deep"], 12)
	Canvas.bezier_tube(img, base_w + Vector2(-1.0, -0.6), ctrl_w + Vector2(-1.0, -0.6),
		tip_w + Vector2(-0.8, -0.6), 3.0, 1.2, pal["dark"], 12)
	Canvas.ellipse(img, tip_w.x, tip_w.y, 1.9, 2.2, pal["deep"])


# -------------------------------------------------------------------- rosto

## Olho da orca: escuro com brilho; "calm" tem a palpebra baixa e nobre,
## "focus" a sobrancelha decidida, "sleep" o olho fechado sereno.
static func _draw_eye(img: Image, c: Vector2, eye: String, pal: Dictionary) -> void:
	var ink: Color = pal["eye"]
	match eye:
		"closed", "sleep":
			Canvas.arc(img, c.x, c.y - 1.0, 3.2, 2.8, 22.0, 158.0, ink, 1.8)
			Canvas.plot(img, int(c.x) - 3, int(c.y) - 2, pal["dark"])
		"wince":
			Canvas.line(img, Vector2(c.x - 3.0, c.y - 2.6), Vector2(c.x + 1.4, c.y), ink, 1.8)
			Canvas.line(img, Vector2(c.x - 3.0, c.y + 2.6), Vector2(c.x + 1.4, c.y), ink, 1.8)
		"x":
			Canvas.line(img, Vector2(c.x - 2.6, c.y - 2.6), Vector2(c.x + 2.6, c.y + 2.6), ink, 1.8)
			Canvas.line(img, Vector2(c.x + 2.6, c.y - 2.6), Vector2(c.x - 2.6, c.y + 2.6), ink, 1.8)
		_:
			Canvas.ellipse(img, c.x, c.y, 2.6, 2.9, ink)
			Canvas.plot(img, int(c.x) - 1, int(c.y) - 2, pal["belly"])
			if eye == "sparkle":
				Canvas.plot(img, int(c.x) + 1, int(c.y) + 1, pal["accent"])
				Canvas.plot(img, int(c.x) - 2, int(c.y) - 3, pal["belly"])
			elif eye == "focus":
				Canvas.line(img, Vector2(c.x - 3.6, c.y - 4.6), Vector2(c.x + 2.6, c.y - 2.6),
					pal["dark"], 1.8)
			else:
				# palpebra calma/nobre: cobre um pouco o topo do olho
				Canvas.line(img, Vector2(c.x - 3.0, c.y - 2.8), Vector2(c.x + 2.6, c.y - 2.4),
					pal["dark"], 1.6)


## Mancha branca atras do olho, queixo claro, linha da boca e olho.
static func _draw_face(img: Image, ox: float, oy: float, deg: float, eye: String, mouth: String,
		pal: Dictionary) -> void:
	var patch: Vector2 = _pt(ox, oy, deg, Vector2(-17.0, -3.5))
	Canvas.rot_ellipse(img, patch.x, patch.y, 7.0, 3.4, deg + 16.0, pal["belly"])
	Canvas.rot_ellipse(img, patch.x - 0.8, patch.y - 0.6, 4.6, 1.8, deg + 16.0, pal["highlight"])
	var chin: Vector2 = _pt(ox, oy, deg, Vector2(-29.0, 15.0))
	Canvas.rot_ellipse(img, chin.x, chin.y, 7.4, 3.2, deg, pal["belly"])
	Canvas.rot_ellipse(img, chin.x + 0.6, chin.y + 1.2, 6.0, 1.6, deg, pal["highlight"])
	# linha da boca descendo da ponta do focinho
	var m0: Vector2 = _pt(ox, oy, deg, Vector2(-37.0, 10.6))
	var m1: Vector2 = _pt(ox, oy, deg, Vector2(-30.0, 13.6))
	var m2: Vector2 = _pt(ox, oy, deg, Vector2(-22.0, 12.8))
	Canvas.line(img, m0, m1, pal["eye"], 1.6)
	Canvas.line(img, m1, m2, pal["eye"], 1.6)
	if mouth == "open":
		var mo: Vector2 = _pt(ox, oy, deg, Vector2(-27.0, 15.2))
		Canvas.ellipse(img, mo.x, mo.y, 4.4, 3.4, pal["deep"])
		Canvas.ellipse(img, mo.x, mo.y + 0.6, 2.8, 2.0, pal["eye"])
		Canvas.ellipse(img, mo.x, mo.y - 1.4, 3.2, 1.0, pal["belly"])
	elif mouth == "smile":
		var m3: Vector2 = _pt(ox, oy, deg, Vector2(-23.0, 11.0))
		Canvas.line(img, m2, m3, pal["eye"], 1.4)
	var eye_c: Vector2 = _pt(ox, oy, deg, Vector2(-20.0, 3.0))
	_draw_eye(img, eye_c, eye, pal)


# ------------------------------------------------------------ agua e efeitos

## Esteira de agua em volta do corpo (acompanha o nadar lento): ondulacoes
## soltas sob a barriga, nunca uma linha reta continua.
static func _draw_wake(img: Image, ox: float, oy: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var cy: float = oy + 19.0
	Canvas.arc(img, ox - 16.0, cy, 14.0, 4.6, 196.0, 344.0, pal["light"], 1.8)
	Canvas.arc(img, ox + 15.0, cy - 1.4, 13.0 + 2.0 * amount, 4.2, 200.0, 340.0, pal["light"], 1.7)
	Canvas.arc(img, ox - 13.0, cy + 1.4, 8.0 + 2.0 * amount, 2.8, 206.0, 334.0, pal["highlight"], 1.4)
	Canvas.arc(img, ox + 17.0, cy + 0.4, 7.0 + 2.0 * amount, 2.6, 210.0, 330.0, pal["highlight"], 1.3)


## Poca d'agua na base (entrada e impacto do golpe), desenhada atras do corpo.
static func _draw_splash(img: Image, ox: float, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var base_y: float = 82.0
	var rx: float = 18.0 + 12.0 * amount
	var ry: float = 2.4 + 4.0 * amount
	Canvas.ellipse(img, ox, base_y, rx, ry, pal["deep"])
	Canvas.ellipse(img, ox, base_y - 0.6, rx - 3.0, ry - 1.6, pal["dark"])
	Canvas.ellipse(img, ox - 2.0, base_y - 1.4, rx * 0.60, ry * 0.42, pal["mid"])
	Canvas.ellipse(img, ox - 4.0, base_y - 2.0, rx * 0.28, maxf(0.9, ry * 0.22), pal["light"])
	for i in 5:
		var hx: int = Canvas.hash(i + 1, 43, seed_value)
		var ang: float = 202.0 + 34.0 * float(i)
		var rad: float = deg_to_rad(ang)
		var px: float = ox + cos(rad) * (rx + 5.0)
		var py: float = base_y + sin(rad) * (ry + 7.0 + 5.0 * amount) - 3.0 + float(hx % 3)
		Canvas.ellipse(img, px, py, 1.8, 2.2, pal["light"])
		Canvas.plot(img, int(px) - 1, int(py) - 1, pal["belly"])


## Onda na frente do corpo: espuma na borda da barriga e duas cristas que
## sobem pelas laterais (emolduram o tamanho sem esconder o rosto).
static func _draw_splash_front(img: Image, ox: float, oy: float, amount: float,
		seed_value: int, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var foam_y: float = oy + 20.0
	var rx: float = 18.0 + 12.0 * amount
	Canvas.ellipse(img, ox, foam_y, rx, 2.4 + 1.4 * amount, pal["dark"])
	Canvas.ellipse(img, ox - 2.0, foam_y - 0.8, rx * 0.82, 1.4 + 0.7 * amount, pal["light"])
	for i in 4:
		var hx: int = Canvas.hash(i + 1, 41, seed_value)
		var fx: float = ox - rx * 0.72 + float(i) * (rx * 0.48) + float(hx % 3)
		Canvas.ellipse(img, fx, foam_y - 2.2 - float(hx % 2), 2.2, 1.4, pal["belly"])
	for side: float in [-1.0, 1.0]:
		var p0 := Vector2(ox + side * rx * 0.92, foam_y - 1.0)
		var p1 := Vector2(ox + side * (rx + 1.5), foam_y - 6.0 - 3.0 * amount)
		var p2 := Vector2(ox + side * (rx - 4.0), foam_y - 12.0 - 5.0 * amount)
		Canvas.bezier_tube(img, p0, p1, p2, 3.4 + 1.0 * amount, 1.4, pal["mid"], 10)
		Canvas.bezier_tube(img, p0 + Vector2(0.4, -0.8), p1 + Vector2(0.3, -0.8),
			p2 + Vector2(-0.4, -0.8), 1.7, 0.7, pal["highlight"], 10)
		Canvas.ellipse(img, p2.x, p2.y - 1.0, 1.9, 2.2, pal["light"])
		Canvas.plot(img, int(p2.x) - 1, int(p2.y) - 2, pal["belly"])


## Gotas soltas na parte de cima do quadro.
static func _draw_drops(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 1, 17, seed_value)
		var hy: int = Canvas.hash(i + 1, 61, seed_value)
		var x: int = 10 + hx % 76
		var y: int = 6 + hy % 24
		Canvas.ellipse(img, x, y, 1.8, 2.2, pal["light"])
		Canvas.plot(img, x - 1, y - 1, pal["belly"])


## Bolhas subindo devagar (derrota: a orca dorme).
static func _draw_bubbles(img: Image, ox: float, base_y: float, count: int, seed_value: int,
		pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 1, 53, seed_value)
		var hy: int = Canvas.hash(i + 1, 79, seed_value)
		var x: float = ox - 21.0 + float(hx % 42)
		var y: float = base_y - 4.0 - float(hy % 22)
		var r: float = 1.3 + float(hx % 3) * 0.4
		Canvas.ellipse(img, x, y, r, r, pal["mid"])
		Canvas.ellipse(img, x - 0.4, y - 0.4, r * 0.5, r * 0.5, pal["belly"])


# ------------------------------------------------------------ quadro inteiro

## Monta um quadro: esteira/onda -> cauda -> dorsal -> corpo -> peitoral ->
## rosto -> bolhas/gotas -> contorno externo.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("flash", "")))
	var img := Canvas.new_image(FRAME_SIZE)
	var lean: float = Canvas.f(pose, "lean", 0.0)
	var lift: float = Canvas.f(pose, "lift", 0.0)
	var deg: float = Canvas.f(pose, "deg", BASE_DEG)
	var bulk: float = Canvas.f(pose, "bulk", 0.0)
	var fin: float = Canvas.f(pose, "fin", 0.0)
	var flipper: float = Canvas.f(pose, "flipper", 0.0)
	var tail: float = Canvas.f(pose, "tail", 0.0)
	var wave: float = Canvas.f(pose, "wave", 0.3)
	var splash: float = Canvas.f(pose, "splash", 0.0)
	var eye: String = String(pose.get("eye", "calm"))
	var mouth: String = String(pose.get("mouth", "line"))
	var drops: int = int(pose.get("drops", 0))
	var bubbles: int = int(pose.get("bubbles", 0))

	var ox: float = ORIGIN_X + lean
	var oy: float = ORIGIN_Y + lift
	var rx: float = BODY_RX + 1.4 * bulk
	var ry: float = BODY_RY + 0.9 * bulk

	_draw_wake(img, ox, oy, wave, pal)
	if splash > 0.05:
		_draw_splash(img, ox, splash, seed_value, pal)
	_draw_tail(img, ox, oy, deg, tail, pal)
	_draw_dorsal(img, ox, oy, deg, fin, pal)
	_draw_body(img, ox, oy, deg, rx, ry, pal)
	_draw_flipper(img, ox, oy, deg, flipper, pal)
	_draw_face(img, ox, oy, deg, eye, mouth, pal)
	if splash > 0.05:
		_draw_splash_front(img, ox, oy, splash, seed_value, pal)
	if bubbles > 0:
		_draw_bubbles(img, ox, oy - 14.0, bubbles, seed_value, pal)
	if drops > 0:
		_draw_drops(img, drops, seed_value, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img






