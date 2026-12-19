extends RefCounted
## Arte procedural definitiva do Sylvarn (96x96, 5 animacoes, 29 quadros).
##
## Besouro-Hercules guardiao da floresta, de pe e de frente: carapaca (elite)
## arredondada e rigida - sutura central, duas estrias por lado, escutelo e aro
## escuro na borda -, pronoto em degrau de valor mais escuro que a elite (le
## cabeca -> torax -> abdomen), cabeca redonda com mandibulas, dois chifres em
## pinca (o toracico longo, nascendo do pronoto, com forquilha na ponta; o da
## cabeca curto, fechando o vao sem tocar), antenas com clava, seis pernas
## articuladas (femur, joelho, tibia e pe com duas unhas) e asas membranosas que
## abrem atras da elite no ataque/entrada. Vegetacao integrada: samambaia no
## ombro esquerdo, folhas, tres flores e musgo na base. Personalidade calma e
## protetora.
##
## So' desenho + dados (quem grava e' tools/generate_creature_sheets.gd).
## Deterministico: Image + set_pixel, sem RNG e sem antialias.
## Cores: rampa do proprio Sylvarn em MONSTER_ART (tools/generate_pixel_art.gd
## 80-86) + petala amarela que ja' existe no projeto (FLOWER_PINK_CENTER,
## #ffd95e). Nenhum hex novo. Arquivos fora de res://assets/.

const Canvas := preload("res://tools/creature_canvas.gd")

const FRAME_SIZE := 96
const CENTER_X := 48
const SHEET_COLUMNS := 7
const SHEET_ROWS := 5
const ART_DIR := "res://art/sylvarn/"
const SHEET_PATH := "res://art/sylvarn/sylvarn_sheet.png"
const FRAMES_PATH := "res://art/sylvarn/sylvarn_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"sylvarn"

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 6.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 7, "fps": 14.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 6, "fps": 8.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const PAL := {
	"outline": Color("14300f"),    # sylvarn.outline
	"deep": Color("2f6b32"),       # sylvarn.deep
	"dark": Color("3f8a3f"),       # sylvarn.dark
	"mid": Color("5fb254"),        # sylvarn.mid (carapaca base)
	"light": Color("86cf68"),      # sylvarn.light
	"highlight": Color("b8e888"),  # sylvarn.highlight
	"belly": Color("eaf5c4"),      # sylvarn.belly (asa membranosa / brilho)
	"eye": Color("1c2b16"),        # sylvarn.eye
	"accent": Color("e8a4a4"),     # sylvarn.accent (petalas/flores/bochecha)
	"petal": Color("ffd95e"),      # Palette.FLOWER_PINK_CENTER (miolo da flor)
}

# --------------------------------------------------------------------- poses
## Chaves das poses (opcionais; neutro = idle quadro 0):
##   lean/lift     deslocamento do corpo (px); lift negativo sobe
##   squash        >0 achata e alarga; <0 estica (salto/investida)
##   rock          deslocamento da cabeca/pronoto/chifres (balanco do impacto)
##   horn          giro dos chifres em graus (+) para direita/baixo (investida
##                 e queda); (-) para tras (preparacao)
##   wing          0..1 asas membranosas abertas atras da carapaca
##   leg           0..1 pernas da frente levantadas; negativo = esparramadas
##   sway          fase das antenas e das folhas
##   mound         0..1 monte de folhas na base (entrada)
##   eyes          open|sparkle|closed|shut|focus|sad|x
##   mouth         smile|open|flat|grit
##   flash         ""|half|full
##   leaves        folhas soltas voando; stomp 0..1 estrela de impacto no chao

const IDLE_POSES: Array[Dictionary] = [
	{},
	{"lift": -0.6, "squash": -0.15, "sway": 1.0},
	{"lift": -1.0, "squash": -0.25, "sway": 2.0, "wing": 0.05},
	{"lift": -0.8, "squash": -0.10, "sway": 3.0, "wing": 0.08},
	{"lift": -0.4, "squash": 0.05, "sway": 4.0, "eyes": "closed"},
	{"lift": 0.0, "squash": 0.10, "sway": 5.0},
]

const ATTACK_POSES: Array[Dictionary] = [
	{"lift": 2.0, "squash": 0.50, "horn": -16.0, "wing": 0.25, "sway": 0.4,
		"eyes": "focus", "mouth": "flat"},
	{"lift": 3.0, "squash": 0.80, "horn": -26.0, "wing": 0.45, "sway": 0.9,
		"eyes": "focus", "mouth": "flat", "leaves": 2},
	{"lean": 5.0, "lift": -2.0, "squash": -0.30, "horn": 8.0, "wing": 0.75, "sway": 1.4,
		"eyes": "focus", "mouth": "open", "leg": 0.6, "leaves": 3},
	{"lean": 6.0, "lift": -3.0, "squash": -0.40, "horn": 28.0, "wing": 1.0, "sway": 1.9,
		"eyes": "focus", "mouth": "open", "leg": 1.0, "stomp": 1.0, "leaves": 4, "flash": "half"},
	{"lean": 4.0, "lift": -1.0, "squash": 0.10, "horn": 16.0, "wing": 0.80, "sway": 2.4,
		"eyes": "open", "mouth": "open", "leg": 0.4, "stomp": 0.6, "leaves": 2},
	{"lean": 1.5, "lift": 0.8, "squash": 0.30, "horn": 4.0, "wing": 0.40, "sway": 2.9,
		"eyes": "open", "mouth": "smile"},
	{"lift": 0.4, "squash": 0.10, "horn": 0.0, "wing": 0.15, "sway": 3.4},
]

const HIT_POSES: Array[Dictionary] = [
	{"lean": -6.0, "lift": 0.5, "squash": 0.50, "rock": -4.0, "horn": -12.0, "wing": 0.60,
		"sway": 0.5, "eyes": "shut", "mouth": "o", "flash": "full", "leaves": 4},
	{"lean": -8.0, "lift": -1.0, "squash": -0.20, "rock": -6.0, "horn": -20.0, "wing": 0.85,
		"sway": 1.2, "eyes": "shut", "mouth": "o", "flash": "half", "leaves": 3},
	{"lean": -4.0, "lift": 0.5, "squash": 0.35, "rock": -3.0, "horn": -6.0, "wing": 0.40,
		"sway": 1.9, "eyes": "closed", "mouth": "flat"},
	{"lean": -1.0, "lift": 0.2, "squash": 0.10, "rock": -1.0, "horn": 0.0, "wing": 0.10,
		"sway": 2.6, "eyes": "closed", "mouth": "smile"},
]

const DEFEAT_POSES: Array[Dictionary] = [
	{"lean": -4.0, "lift": 1.0, "squash": 0.40, "rock": -4.0, "horn": -10.0, "wing": 0.70,
		"sway": 0.4, "eyes": "shut", "mouth": "o", "flash": "half", "leaves": 3},
	{"lean": -3.0, "lift": 2.0, "squash": 0.70, "rock": -2.0, "horn": 26.0, "wing": 0.50,
		"sway": 1.0, "eyes": "sad", "mouth": "flat", "leaves": 2},
	{"lean": -2.0, "lift": 2.8, "squash": 1.00, "rock": -1.0, "horn": 48.0, "wing": 0.30,
		"sway": 1.6, "eyes": "closed", "mouth": "flat"},
	{"lean": -1.0, "lift": 3.4, "squash": 1.30, "horn": 68.0, "wing": 0.12, "leg": -0.5,
		"sway": 2.2, "eyes": "closed", "mouth": "flat"},
	{"lift": 3.8, "squash": 1.50, "horn": 84.0, "wing": 0.0, "leg": -0.8, "sway": 2.8,
		"eyes": "closed", "mouth": "flat", "leaves": 1},
	{"lift": 4.0, "squash": 1.60, "horn": 94.0, "wing": 0.0, "leg": -1.0, "sway": 3.4,
		"eyes": "x", "mouth": "flat"},
]

const ENTRANCE_POSES: Array[Dictionary] = [
	{"lift": 3.0, "squash": 1.20, "horn": -10.0, "wing": 0.0, "sway": 0.0, "mound": 1.0,
		"eyes": "closed", "mouth": "flat", "leaves": 5},
	{"lift": 1.5, "squash": 0.80, "horn": -18.0, "wing": 0.15, "sway": 0.5, "mound": 0.7,
		"eyes": "closed", "leaves": 4},
	{"lift": 1.0, "squash": 0.30, "horn": -8.0, "wing": 0.55, "sway": 1.0, "mound": 0.35,
		"eyes": "sparkle", "mouth": "flat", "leaves": 3},
	{"lift": 0.0, "squash": -0.20, "horn": 0.0, "wing": 1.0, "sway": 1.5, "eyes": "sparkle",
		"mouth": "open", "leaves": 2},
	{"lift": -0.4, "squash": -0.10, "horn": -4.0, "wing": 0.70, "sway": 2.2, "eyes": "open",
		"mouth": "smile"},
	{},
]

const POSES: Array = [IDLE_POSES, ATTACK_POSES, HIT_POSES, DEFEAT_POSES, ENTRANCE_POSES]
## Quadro representativo de cada animacao (tira de estados e capturas).
const KEY_FRAMES: Array[int] = [0, 3, 0, 5, 3]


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

## `half` clareia a rampa; `full` deixa o corpo quase creme (olhos em eye e
## contorno claro, como no Varkhan).
static func _palette(flash: String) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if flash == "half":
		pal["deep"] = PAL["dark"]
		pal["dark"] = PAL["mid"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["belly"]
		pal["accent"] = PAL["light"]
	elif flash == "full":
		pal["outline"] = PAL["highlight"]
		pal["deep"] = PAL["light"]
		pal["dark"] = PAL["light"]
		pal["mid"] = PAL["highlight"]
		pal["light"] = PAL["belly"]
		pal["highlight"] = PAL["belly"]
		pal["accent"] = PAL["belly"]
		pal["petal"] = PAL["belly"]
	return pal


## Gira `v` em torno da origem por `deg` graus (horario na tela).
static func _rot(v: Vector2, deg: float) -> Vector2:
	var rad: float = deg_to_rad(deg)
	return Vector2(v.x * cos(rad) - v.y * sin(rad), v.x * sin(rad) + v.y * cos(rad))


# ------------------------------------------------------------- corpo

## Asas membranosas atras da carapaca: abrem em leque (wing 0..1).
static func _draw_wings(img: Image, cx: float, cy: float, wing: float, pal: Dictionary) -> void:
	if wing <= 0.05:
		return
	var span: float = 22.0 * wing
	var up: float = 32.0 * wing
	for side: float in [-1.0, 1.0]:
		var pivot := Vector2(cx + side * 8.0, cy - 12.0)
		var p1: Vector2 = pivot + Vector2(side * span * 0.50, -up * 0.42)
		var p2: Vector2 = pivot + Vector2(side * span * 1.05, -up * 1.05)
		var p3: Vector2 = pivot + Vector2(side * (span + 4.0), -up * 0.42)
		var p4: Vector2 = pivot + Vector2(side * span * 0.78, -up * 0.06)
		var pts: Array = [pivot, p1, p2, p3, p4]
		Canvas.polygon(img, pts, pal["light"])
		var inner: Array = []
		for p: Vector2 in pts:
			inner.append(pivot.lerp(p, 0.80))
		Canvas.polygon(img, inner, pal["belly"])
		# nervuras da asa (3 principais, sem zigue-zague)
		Canvas.line(img, pivot, p2, pal["mid"], 1.2)
		Canvas.line(img, pivot, p3, pal["mid"], 1.3)
		Canvas.line(img, pivot, p1, pal["light"], 1.2)
		Canvas.ellipse(img, p2.x - side * 5.0, p2.y + 8.0, 2.0, 3.0, pal["highlight"])


## Carapaca (elite): duas asas rigidas e segmentadas. Luz de cima-esquerda,
## sombra de baixo-direita, aro escuro na borda inferior, sutura central, duas
## estrias por lado (segmentos das asas), escutelo entre as asas e brilho de
## quitina. O aro e as estrias sao o que le' como casulo duro, nao como pele.
static func _draw_shell(img: Image, cx: float, cy: float, rx: float, ry: float, pal: Dictionary) -> void:
	var clip: Image = Canvas.mask_ellipse(cx, cy, rx, ry)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx + rx * 0.16, cy + ry * 0.20, rx * 0.88, ry * 0.86), pal["light"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx - rx * 0.14, cy - ry * 0.16, maxf(2.0, rx * 0.86), maxf(2.0, ry * 0.84)),
		pal["dark"])
	# aro rigido junto a borda de baixo (espessura da elite)
	Canvas.arc_in(img, clip, cx, cy - 1.2, rx - 1.0, ry - 1.0, 26.0, 154.0, pal["deep"], 3.2)
	Canvas.arc_in(img, clip, cx, cy - 2.4, rx - 3.0, ry - 3.0, 34.0, 146.0, pal["deep"], 1.2)
	# estrias: duas por lado, acompanhando a curva da asa
	for side: float in [-1.0, 1.0]:
		Canvas.bezier_tube(img, Vector2(cx + side * rx * 0.30, cy - ry * 0.84),
			Vector2(cx + side * rx * 0.68, cy), Vector2(cx + side * rx * 0.31, cy + ry * 0.80),
			0.9, 0.9, pal["deep"], 14)
		Canvas.bezier_tube(img, Vector2(cx + side * rx * 0.60, cy - ry * 0.66),
			Vector2(cx + side * rx * 0.90, cy + ry * 0.04), Vector2(cx + side * rx * 0.64, cy + ry * 0.58),
			0.9, 0.9, pal["dark"], 12)
	# sutura central das elites (encontro das duas asas)
	Canvas.line(img, Vector2(cx, cy - ry * 0.62), Vector2(cx, cy + ry * 0.92), pal["deep"], 2.0)
	Canvas.line(img, Vector2(cx + 1.8, cy - ry * 0.44), Vector2(cx + 1.8, cy + ry * 0.66),
		pal["dark"], 1.2)
	# escutelo: pequeno triangulo entre as asas, logo abaixo do pronoto
	Canvas.polygon(img, [Vector2(cx - 3.8, cy - ry * 0.56), Vector2(cx + 3.8, cy - ry * 0.56),
		Vector2(cx, cy - ry * 0.18)], pal["deep"])
	# brilho de quitina e pintas
	Canvas.ellipse_in(img, clip, cx - rx * 0.34, cy - ry * 0.34, rx * 0.30, ry * 0.14, pal["highlight"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.56, cy - ry * 0.02, 1.8, 2.8, pal["belly"])
	Canvas.ellipse_in(img, clip, cx + rx * 0.46, cy - ry * 0.28, 1.5, 2.2, pal["highlight"])


## Pronoto (placa do torax) entre a cabeca e a carapaca: um degrau de valor mais
## escuro que a elite, com luz em cima-esquerda e costura escura na frente. A
## diferenca de valor e' o que faz ler cabeca -> torax -> abdomen.
static func _draw_pronotum(img: Image, cx: float, cy: float, rx: float, ry: float,
		pal: Dictionary) -> void:
	var clip: Image = Canvas.mask_ellipse(cx, cy, rx, ry)
	Canvas.paint_in(img, clip, pal["dark"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx + rx * 0.18, cy + ry * 0.30, rx * 0.86, ry * 0.78), pal["mid"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx - rx * 0.08, cy - ry * 0.20, rx * 0.88, ry * 0.74), pal["deep"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.44, cy - ry * 0.34, rx * 0.22, ry * 0.20, pal["light"])
	# brilho na borda de cima: da' volume de placa de quitina ao torax
	Canvas.arc_in(img, clip, cx, cy + 0.6, rx - 1.2, ry - 1.2, 200.0, 340.0, pal["light"], 1.5)
	# duas carenas curtas nas laterais do torax (sem sulco central: a linha
	# vertical continua sendo so' a sutura dos elitros, mais abaixo)
	for side: float in [-1.0, 1.0]:
		Canvas.bezier_tube(img, Vector2(cx + side * rx * 0.54, cy - ry * 0.46),
			Vector2(cx + side * rx * 0.68, cy + ry * 0.10), Vector2(cx + side * rx * 0.44, cy + ry * 0.74),
			0.9, 0.9, pal["deep"], 8)
	# costura da frente: fronteira visivel entre o torax e os elitros
	Canvas.arc_in(img, clip, cx, cy - 0.8, rx - 1.0, ry - 1.0, 16.0, 164.0, pal["deep"], 2.6)


## Cabeca arredondada do besouro, com faixa escura do pescoco embaixo.
static func _draw_head(img: Image, cx: float, cy: float, rx: float, ry: float,
		pal: Dictionary) -> void:
	var clip: Image = Canvas.mask_ellipse(cx, cy, rx, ry)
	Canvas.paint_in(img, clip, pal["mid"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx + rx * 0.16, cy + ry * 0.22, rx * 0.88, ry * 0.86), pal["light"])
	Canvas.paint_except(img, clip,
		Canvas.mask_ellipse(cx - rx * 0.14, cy - ry * 0.18, rx * 0.86, ry * 0.84), pal["dark"])
	Canvas.ellipse_in(img, clip, cx - rx * 0.32, cy - ry * 0.42, rx * 0.36, ry * 0.20, pal["highlight"])
	# pescoco: faixa escura que destaca a cabeca sobre o pronoto
	Canvas.arc_in(img, clip, cx, cy - 1.6, rx - 1.0, ry - 1.0, 24.0, 156.0, pal["deep"], 2.6)


# ------------------------------------------------------- chifres e antenas

## Chifres em pinca de besouro-Hercules. O chifre toracico (longo) nasce no
## pronoto, sobe em arco e termina em forquilha apontando para dentro; o chifre
## da cabeca (curto) sobe do lado esquerdo e aponta para o vao da forquilha.
## Os dois nunca se tocam: fica sempre um vao aberto, para ler como pinca e
## nao como argola. `horn` gira os dois em torno da base (- = para tras,
## + = para a direita/baixo: investida e queda).
static func _draw_horns(img: Image, hx: float, hy: float, horn: float, pal: Dictionary) -> void:
	# --- chifre toracico: arco longo saindo do pronoto + forquilha na ponta
	var base_top := Vector2(hx + 10.0, hy + 9.0)
	var t1: Vector2 = base_top + _rot(Vector2(9.0, -14.0), horn)
	var t2: Vector2 = base_top + _rot(Vector2(-8.0, -32.0), horn)
	Canvas.bezier_tube(img, base_top, t1, t2, 4.2, 2.3, pal["dark"], 16)
	Canvas.bezier_tube(img, base_top + Vector2(-0.9, -0.6), t1 + Vector2(-1.1, -0.8),
		t2 + Vector2(-0.9, -0.8), 1.8, 0.9, pal["light"], 16)
	var fork_base: Vector2 = Canvas.bezier(base_top, t1, t2, 0.82)
	var tooth_a: Vector2 = fork_base + _rot(Vector2(-7.5, 4.0), horn)
	var tooth_b: Vector2 = fork_base + _rot(Vector2(-6.0, -3.5), horn)
	Canvas.bezier_tube(img, fork_base, fork_base + _rot(Vector2(-4.0, 1.0), horn), tooth_a,
		2.2, 1.0, pal["dark"], 8)
	Canvas.bezier_tube(img, fork_base, fork_base + _rot(Vector2(-3.2, -1.0), horn), tooth_b,
		2.0, 1.0, pal["dark"], 8)
	# --- chifre da cabeca: curto, sobe pela esquerda e fecha a pinca
	var base_low := Vector2(hx - 3.0, hy - 6.5)
	var l1: Vector2 = base_low + _rot(Vector2(-9.5, -6.0), horn)
	var l2: Vector2 = base_low + _rot(Vector2(-6.0, -11.0), horn)
	Canvas.bezier_tube(img, base_low, l1, l2, 3.6, 1.9, pal["dark"], 14)
	Canvas.bezier_tube(img, base_low + Vector2(-0.8, -0.4), l1 + Vector2(-0.9, -0.6),
		l2 + Vector2(-0.8, -0.6), 1.5, 0.8, pal["light"], 14)
	# pontas claras (quitina polida)
	Canvas.ellipse(img, tooth_a.x, tooth_a.y, 1.6, 1.6, pal["mid"])
	Canvas.ellipse(img, tooth_a.x - 0.4, tooth_a.y - 0.5, 0.9, 0.9, pal["light"])
	Canvas.ellipse(img, tooth_b.x, tooth_b.y, 1.5, 1.5, pal["mid"])
	Canvas.ellipse(img, l2.x, l2.y, 1.8, 1.8, pal["mid"])
	Canvas.ellipse(img, l2.x - 0.4, l2.y - 0.5, 0.9, 0.9, pal["light"])


## Antenas curtas com clava na ponta, saindo para os lados (balancam com `sway`).
## Ficam baixas, na altura da cabeca, para nao disputar espaco com os chifres.
static func _draw_antennae(img: Image, hx: float, hy: float, sway: float, pal: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		var swing: float = sin(sway + side * 1.3) * 1.6
		var p0 := Vector2(hx + side * 8.0, hy + 1.0)
		var p1 := Vector2(hx + side * 12.0, hy + 2.0 + swing * 0.4)
		var p2 := Vector2(hx + side * (14.5 + absf(swing) * 0.3), hy + 5.0 + swing)
		Canvas.bezier_tube(img, p0, p1, p2, 1.8, 1.4, pal["deep"], 10)
		Canvas.ellipse(img, p2.x, p2.y, 2.4, 2.0, pal["dark"])
		Canvas.ellipse(img, p2.x - side * 0.5, p2.y - 0.8, 1.2, 1.0, pal["light"])


# -------------------------------------------------------------------- pernas

## Perna articulada de besouro: femur (quadril -> joelho), tibia (joelho -> pe),
## articulacao visivel no joelho e pe com duas unhas. O contorno externo fecha
## cada perna e o vao entre elas, entao os seis apendices leem separados.
static func _draw_leg(img: Image, hip: Vector2, knee: Vector2, foot: Vector2,
		pal: Dictionary) -> void:
	var mid_f: Vector2 = hip.lerp(knee, 0.5) + Vector2(0.0, -1.8)
	var mid_t: Vector2 = knee.lerp(foot, 0.5) + Vector2(0.0, -1.4)
	Canvas.bezier_tube(img, hip, mid_f, knee, 3.0, 2.5, pal["deep"], 10)
	Canvas.bezier_tube(img, hip + Vector2(-0.6, -0.6), mid_f + Vector2(-0.6, -1.2),
		knee + Vector2(-0.5, -0.5), 1.3, 0.9, pal["dark"], 10)
	Canvas.bezier_tube(img, knee, mid_t, foot, 2.8, 2.0, pal["deep"], 10)
	Canvas.bezier_tube(img, knee + Vector2(-0.5, -0.4), mid_t + Vector2(-0.5, -1.0),
		foot + Vector2(-0.5, -0.4), 1.1, 0.7, pal["dark"], 10)
	Canvas.ellipse(img, knee.x, knee.y, 3.1, 2.8, pal["deep"])
	Canvas.ellipse(img, knee.x - 0.7, knee.y - 0.9, 1.7, 1.4, pal["mid"])
	Canvas.ellipse(img, foot.x, foot.y + 1.2, 3.8, 2.4, pal["dark"])
	Canvas.ellipse(img, foot.x - 0.8, foot.y + 0.4, 2.2, 1.3, pal["light"])
	Canvas.rect(img, int(foot.x) - 2, int(foot.y) + 2, 1, 2, pal["outline"])
	Canvas.rect(img, int(foot.x) + 1, int(foot.y) + 2, 1, 2, pal["outline"])


## Par do meio e par de tras (desenhados antes da carapaca): joelho e pe ficam
## fora da silhueta, em alturas diferentes, para os tres pares aparecerem.
## `leg` < 0 esparrama as pernas (queda).
static func _draw_legs_back(img: Image, cx: float, cy: float, rx: float, ry: float, leg: float,
		pal: Dictionary) -> void:
	var splay: float = maxf(0.0, -leg) * 4.0
	var up: float = maxf(0.0, leg)
	for side: float in [-1.0, 1.0]:
		# par do meio: sai reto pelo lado e desce ate' o chao
		_draw_leg(img, Vector2(cx + side * rx * 0.94, cy + ry * 0.04),
			Vector2(cx + side * (rx + 8.0 + splay), cy + ry * 0.14 - up * 1.0),
			Vector2(cx + side * (rx + 5.0 + splay), cy + ry * 0.92 - up * 2.0), pal)
		# par de tras: sai por baixo e dobra para fora
		_draw_leg(img, Vector2(cx + side * rx * 0.68, cy + ry * 0.64),
			Vector2(cx + side * (rx + 5.0 + splay), cy + ry * 1.00 - up * 0.8),
			Vector2(cx + side * (rx - 0.5 + splay), cy + ry + 4.5 - up * 1.6), pal)


## Par da frente (por cima da borda da carapaca; levanta no golpe).
static func _draw_legs_front(img: Image, cx: float, cy: float, rx: float, ry: float, leg: float,
		pal: Dictionary) -> void:
	var splay: float = maxf(0.0, -leg) * 3.0
	var up: float = maxf(0.0, leg)
	for side: float in [-1.0, 1.0]:
		_draw_leg(img, Vector2(cx + side * rx * 0.82, cy - ry * 0.42),
			Vector2(cx + side * (rx + 5.5 + splay), cy - ry * 0.30 - up * 4.0),
			Vector2(cx + side * (rx + 1.5 + splay), cy + ry * 0.42 - up * 9.0), pal)


# ----------------------------------------------------------- vegetacao

## Folha simples: elipse girada com nervura.
static func _draw_leaf(img: Image, x: float, y: float, deg: float, size: float,
		pal: Dictionary) -> void:
	Canvas.rot_ellipse(img, x, y, 4.6 * size, 2.3 * size, deg, pal["dark"])
	Canvas.rot_ellipse(img, x - 0.5, y - 0.6, 3.0 * size, 1.3 * size, deg, pal["light"])
	var rad: float = deg_to_rad(deg)
	var dx: float = cos(rad) * 4.0 * size
	var dy: float = sin(rad) * 4.0 * size
	Canvas.line(img, Vector2(x - dx, y - dy), Vector2(x + dx, y + dy), pal["deep"], 1.0)


## Flor pequena (4 petalas rosa + miolo amarelo) presa na carapaca.
static func _draw_flower(img: Image, x: float, y: float, size: float, pal: Dictionary) -> void:
	for i in 4:
		var deg: float = 90.0 * float(i)
		var rad: float = deg_to_rad(deg)
		Canvas.rot_ellipse(img, x + cos(rad) * 2.2 * size, y + sin(rad) * 2.2 * size,
			2.2 * size, 1.7 * size, deg, pal["accent"])
	Canvas.ellipse(img, x, y, 1.5 * size, 1.5 * size, pal["petal"])


## Samambaia presa no ombro esquerdo: haste curva com folhas alternadas.
static func _draw_fern(img: Image, x: float, y: float, sway: float, pal: Dictionary) -> void:
	var lean_x: float = sin(sway) * 1.6
	var p0 := Vector2(x, y)
	var p1 := Vector2(x - 5.0 + lean_x * 0.4, y - 8.0)
	var p2 := Vector2(x - 8.0 + lean_x, y - 17.0)
	Canvas.bezier_tube(img, p0, p1, p2, 1.7, 1.1, pal["deep"], 8)
	for i in 2:
		var t: float = 0.42 + 0.32 * float(i)
		var p: Vector2 = Canvas.bezier(p0, p1, p2, t)
		_draw_leaf(img, p.x - 3.4, p.y - 1.2, -30.0 - 10.0 * i, 0.82, pal)
		_draw_leaf(img, p.x + 3.4, p.y - 0.6, 28.0 + 10.0 * i, 0.78, pal)
	_draw_leaf(img, p2.x, p2.y - 2.0, -78.0 + lean_x * 6.0, 0.9, pal)


## Vegetacao da carapaca: folhas, flores e musgo no lado iluminado. Tudo fica
## abaixo do pronoto e longe da sutura central, para nao esconder nem a
## fronteira torax/abdomen nem o escutelo.
static func _draw_foliage(img: Image, cx: float, cy: float, rx: float, ry: float, sway: float,
		pal: Dictionary) -> void:
	# musgo na base esquerda da elite
	Canvas.ellipse(img, cx - rx * 0.52, cy + ry * 0.58, 6.4, 3.4, pal["dark"])
	Canvas.ellipse(img, cx - rx * 0.60, cy + ry * 0.50, 4.0, 2.0, pal["mid"])
	Canvas.ellipse(img, cx - rx * 0.30, cy + ry * 0.72, 4.4, 2.4, pal["deep"])
	# folhas grandes no lado direito da elite, logo abaixo do pronoto
	var bob: float = sin(sway) * 1.2
	_draw_leaf(img, cx + rx * 0.50, cy - ry * 0.26 + bob, -34.0, 1.25, pal)
	_draw_leaf(img, cx + rx * 0.74, cy + ry * 0.22 + bob * 0.6, 18.0, 1.05, pal)
	_draw_leaf(img, cx - rx * 0.26, cy - ry * 0.20 + bob * 0.8, -140.0, 1.0, pal)
	# flores
	_draw_flower(img, cx + rx * 0.30, cy + ry * 0.06 + bob, 1.0, pal)
	_draw_flower(img, cx - rx * 0.50, cy + ry * 0.06 + bob * 0.7, 0.85, pal)
	_draw_flower(img, cx + rx * 0.52, cy + ry * 0.46 + bob * 0.5, 0.8, pal)


## Monte de folhas na base (entrada): o besouro sai de dentro da vegetacao.
static func _draw_mound(img: Image, cx: float, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var rx: float = 20.0 + 12.0 * amount
	var ry: float = 3.0 + 3.0 * amount
	var cy: float = 82.0
	Canvas.ellipse(img, cx, cy, rx, ry, pal["deep"])
	Canvas.ellipse(img, cx - 2.0, cy - 1.0, rx - 4.0, ry - 1.4, pal["dark"])
	var count: int = 7 + int(round(3.0 * amount))
	for i in count:
		var hx: int = Canvas.hash(i + 1, 13, seed_value)
		var hy: int = Canvas.hash(i + 1, 29, seed_value)
		var fx: float = float(hx % 100) / 100.0 * 2.0 - 1.0
		var fy: float = float(hy % 100) / 100.0
		var lx: float = cx + fx * (rx - 4.0)
		var ly: float = cy - fy * (ry + 2.0) - 1.0
		_draw_leaf(img, lx, ly, float(hx % 120) - 60.0, 0.9, pal)


## Folhas soltas voando (impacto, investida, entrada).
static func _draw_leaves(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 1, 47, seed_value)
		var hy: int = Canvas.hash(i + 1, 83, seed_value)
		var x: float = 12.0 + float(hx % 72)
		var y: float = 8.0 + float(hy % 26)
		_draw_leaf(img, x, y, float(hx % 180), 0.7, pal)


## Estrela de impacto no chao (batida do golpe) com poeira levantando.
static func _draw_stomp(img: Image, x: float, y: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.05:
		return
	var reach: float = 5.0 + 5.0 * amount
	for deg: float in [-150.0, -120.0, -90.0, -60.0, -30.0]:
		var rad: float = deg_to_rad(deg)
		var dir := Vector2(cos(rad), sin(rad))
		Canvas.line(img, Vector2(x, y - 2.0) + dir * 3.0, Vector2(x, y - 2.0) + dir * (3.0 + reach),
			pal["highlight"], 1.6)
	Canvas.ellipse(img, x, y - 1.0, 4.0 + 2.0 * amount, 2.4 + 1.2 * amount, pal["belly"])
	Canvas.ellipse(img, x - 9.0 * amount, y, 3.4, 2.0, pal["light"])
	Canvas.ellipse(img, x + 9.0 * amount, y, 3.4, 2.0, pal["light"])


# -------------------------------------------------------------------- rosto

## Olho facetado de besouro: massa escura, iris verde e brilho. `es` acompanha
## o tamanho da cabeca.
static func _draw_eye(img: Image, ex: float, ey: float, flip: float, es: float, eyes: String,
		pal: Dictionary) -> void:
	var rim: Color = pal["eye"]
	match eyes:
		"shut":
			Canvas.line(img, Vector2(ex - flip * 4.4 * es, ey - 3.4 * es),
				Vector2(ex + flip * 1.0 * es, ey), rim, 1.9)
			Canvas.line(img, Vector2(ex - flip * 4.4 * es, ey + 3.4 * es),
				Vector2(ex + flip * 1.0 * es, ey), rim, 1.9)
		"closed":
			Canvas.arc(img, ex, ey - 1.2 * es, 4.4 * es, 3.8 * es, 22.0, 158.0, rim, 2.0)
		"x":
			Canvas.line(img, Vector2(ex - 3.8 * es, ey - 3.8 * es),
				Vector2(ex + 3.8 * es, ey + 3.8 * es), rim, 1.8)
			Canvas.line(img, Vector2(ex + 3.8 * es, ey - 3.8 * es),
				Vector2(ex - 3.8 * es, ey + 3.8 * es), rim, 1.8)
		_:
			var wide: bool = eyes == "wide" or eyes == "sparkle"
			var erx: float = (5.0 if wide else 4.6) * es
			var ery: float = (5.8 if wide else 5.4) * es
			Canvas.ellipse(img, ex, ey, erx, ery, rim)
			Canvas.ellipse(img, ex + flip * 0.4 * es, ey + 1.0 * es, erx * 0.62, ery * 0.58, pal["deep"])
			Canvas.ellipse(img, ex + flip * 0.4 * es, ey + 1.2 * es, erx * 0.34, ery * 0.34, pal["mid"])
			Canvas.rect(img, int(ex - flip * 1.4 * es) - 1, int(ey - 2.4 * es), 2, 2, pal["belly"])
			if eyes == "sparkle":
				Canvas.rect(img, int(ex + flip * 1.6 * es) - 1, int(ey + 1.8 * es), 2, 2, pal["belly"])
			elif eyes == "focus":
				Canvas.line(img, Vector2(ex - flip * 4.8 * es, ey - 5.6 * es),
					Vector2(ex + flip * 3.2 * es, ey - 3.6 * es), pal["deep"], 1.8 * es)
			elif eyes == "sad":
				Canvas.line(img, Vector2(ex + flip * 4.4 * es, ey - 6.2 * es),
					Vector2(ex - flip * 2.8 * es, ey - 3.8 * es), pal["deep"], 1.8 * es)


## Mandibulas (sempre presentes) + boca.
static func _draw_mouth(img: Image, mx: float, my: float, es: float, mouth: String,
		pal: Dictionary) -> void:
	# mandibulas curtas de cada lado
	for side: float in [-1.0, 1.0]:
		var bx: float = mx + side * 3.0 * es
		Canvas.polygon(img, [Vector2(bx, my - 1.0 * es), Vector2(bx + side * 3.0 * es, my + 0.4 * es),
			Vector2(bx + side * 1.2 * es, my + 3.2 * es)], pal["deep"])
	match mouth:
		"o":
			Canvas.ellipse(img, mx, my + 1.4 * es, 2.4 * es, 2.4 * es, pal["deep"])
			Canvas.ellipse(img, mx, my + 1.6 * es, 1.4 * es, 1.5 * es, pal["eye"])
		"open":
			Canvas.ellipse(img, mx, my + 2.0 * es, 3.6 * es, 3.8 * es, pal["deep"])
			Canvas.ellipse(img, mx, my + 2.2 * es, 2.4 * es, 2.6 * es, pal["eye"])
			Canvas.ellipse(img, mx, my + 3.4 * es, 1.8 * es, 1.2 * es, pal["accent"])
		"grit":
			Canvas.rect(img, int(mx - 4.0 * es), int(my), int(8.0 * es), int(3.0 * es), pal["deep"])
			Canvas.rect(img, int(mx - 3.0 * es), int(my) + 1, int(6.0 * es), int(1.0 * es), pal["belly"])
		"flat":
			Canvas.line(img, Vector2(mx - 3.0 * es, my + 1.0 * es), Vector2(mx + 3.0 * es, my + 1.0 * es),
				pal["deep"], 1.6 * es)
		_:
			Canvas.arc(img, mx, my - 0.4 * es, 3.6 * es, 2.4 * es, 28.0, 152.0, pal["deep"], 1.6 * es)


static func _draw_face(img: Image, hx: float, hy: float, rx: float, eyes: String, mouth: String,
		pal: Dictionary) -> void:
	var es: float = clampf(rx / 11.5, 0.7, 1.2)
	for side in 2:
		var flip: float = -1.0 if side == 0 else 1.0
		_draw_eye(img, hx + flip * rx * 0.70, hy + 0.8, flip, es, eyes, pal)
		# bochecha rosa (o catalogo marca cheeks=true para o Sylvarn)
		Canvas.ellipse(img, hx + flip * rx * 0.96, hy + rx * 0.52, 2.8 * es, 1.9 * es, pal["accent"])
	_draw_mouth(img, hx, hy + rx * 0.46, es, mouth, pal)


# ------------------------------------------------------------ quadro inteiro

## Monta um quadro: asas -> pernas de tras -> samambaia -> elite -> vegetacao
## -> pernas da frente -> antenas -> pronoto -> cabeca -> chifres -> rosto ->
## impacto/monte de folhas -> folhas soltas -> contorno externo.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("flash", "")))
	var img := Canvas.new_image(FRAME_SIZE)
	var lean: float = Canvas.f(pose, "lean", 0.0)
	var lift: float = Canvas.f(pose, "lift", 0.0)
	var squash: float = Canvas.f(pose, "squash", 0.0)
	var rock: float = Canvas.f(pose, "rock", 0.0)
	var horn: float = Canvas.f(pose, "horn", 0.0)
	var wing: float = Canvas.f(pose, "wing", 0.0)
	var leg: float = Canvas.f(pose, "leg", 0.0)
	var sway: float = Canvas.f(pose, "sway", 0.0)
	var mound: float = Canvas.f(pose, "mound", 0.0)
	var stomp: float = Canvas.f(pose, "stomp", 0.0)
	var eyes: String = String(pose.get("eyes", "open"))
	var mouth: String = String(pose.get("mouth", "smile"))
	var leaves: int = int(pose.get("leaves", 0))

	var cx: float = float(CENTER_X) + lean
	var cy: float = 61.0 + lift
	var rx: float = 24.0 + 2.0 * squash
	var ry: float = 19.0 - 2.0 * squash
	var hx: float = cx + rock
	var hy: float = cy - 31.0
	var head_rx: float = 12.0 - 1.0 * squash
	var head_ry: float = 9.5 - 0.6 * squash

	_draw_wings(img, cx, cy, wing, pal)
	_draw_legs_back(img, cx, cy, rx, ry, leg, pal)
	_draw_fern(img, cx - rx * 0.74, cy - ry * 0.56, sway, pal)
	_draw_shell(img, cx, cy, rx, ry, pal)
	_draw_foliage(img, cx, cy, rx, ry, sway, pal)
	_draw_legs_front(img, cx, cy, rx, ry, leg, pal)
	_draw_antennae(img, hx, hy, sway, pal)
	_draw_pronotum(img, cx + rock * 0.6, cy - 17.5 + rock * 0.3, 18.5, 8.5, pal)
	# os chifres nascem atras da cabeca: a base some atras dela e o rosto fica
	# sempre limpo (olhos, bochechas e mandibulas por cima de tudo).
	_draw_horns(img, hx, hy, horn, pal)
	_draw_head(img, hx, hy, head_rx, head_ry, pal)
	_draw_face(img, hx, hy, head_rx, eyes, mouth, pal)
	if stomp > 0.01:
		_draw_stomp(img, cx + rx * 0.62 + 2.0, cy + ry + 2.0, stomp, pal)
	_draw_mound(img, cx, mound, seed_value, pal)
	if leaves > 0:
		_draw_leaves(img, leaves, seed_value, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img







