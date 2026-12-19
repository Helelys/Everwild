extends RefCounted
## Arte procedural definitiva da Nerith (96x96, 5 animacoes, 28 quadros).
##
## Agua-viva elemental: sino alto e translucido (massa de agua com janelas
## vazadas), tentaculos de comprimentos variados que balancam sozinhos, manchas
## luminosas verdes ao redor do corpo e olhos grandes. Personalidade curiosa e
## delicada; nada de assustador.
##
## So' desenho + dados (quem grava e' tools/generate_creature_sheets.gd).
## Deterministico por construcao: Image + set_pixel, sem RNG e sem antialias.
##
## Cores: rampa da propria Nerith em MONSTER_ART (tools/generate_pixel_art.gd
## 73-79), mais "white" (elarion.belly) e os acentos que ja' existem no
## projeto: nel. accent = ELEM_GRASS (#9be07a), accent_sh = MOSS (#4d8a3f),
## glow = ELEM_WATER (#7cc8ff). Nenhum hex novo entra na paleta do jogo.
## Os arquivos ficam em res://art/nerith/ (fora de res://assets/), como o
## Varkhan: a auditoria V1 continua vendo 36 PNGs / 251 cores.

const Canvas := preload("res://tools/creature_canvas.gd")

const FRAME_SIZE := 96
const CENTER_X := 48
const SHEET_COLUMNS := 6
const SHEET_ROWS := 5
const ART_DIR := "res://art/nerith/"
const SHEET_PATH := "res://art/nerith/nerith_sheet.png"
const FRAMES_PATH := "res://art/nerith/nerith_frames.tres"
const PREVIEW_DIR := "res://tools/_preview/"
const MONSTER_ID: StringName = &"nerith"

const ANIMATIONS: Array[Dictionary] = [
	{"name": &"idle", "row": 0, "frames": 6, "fps": 6.0, "loop": true},
	{"name": &"attack", "row": 1, "frames": 6, "fps": 12.0, "loop": false},
	{"name": &"hit", "row": 2, "frames": 4, "fps": 12.0, "loop": false},
	{"name": &"defeat", "row": 3, "frames": 6, "fps": 8.0, "loop": false},
	{"name": &"entrance", "row": 4, "frames": 6, "fps": 10.0, "loop": false},
]

const PAL := {
	"outline": Color("102a4a"),    # nerith.outline
	"deep": Color("1d4f96"),       # nerith.deep
	"dark": Color("2a6fbe"),       # nerith.dark
	"mid": Color("3f93da"),        # nerith.mid (agua base)
	"light": Color("6cc0f0"),      # nerith.light
	"highlight": Color("bdeaff"),  # nerith.highlight
	"belly": Color("e2f7ff"),      # nerith.belly (esclera / brilho)
	"eye": Color("10203a"),        # nerith.eye
	"white": Color("eafaff"),      # elarion.belly (ponto de luz mais claro)
	"accent": Color("9be07a"),     # nerith.accent = Palette.ELEM_GRASS (manchas)
	"accent_sh": Color("4d8a3f"),  # Palette.MOSS (mancha apagada)
	"glow": Color("7cc8ff"),       # Palette.ELEM_WATER (energia/nucleo)
}

# --------------------------------------------------------------------- poses
## Chaves das poses (todas opcionais; o neutro e' o idle quadro 0):
##   lean/lift     deslocamento do corpo (px); lift negativo sobe
##   pulse         -1..1 sino murcho..inflado; form 0..1 tamanho do corpo (entrada)
##   sag           0..1 sino perdendo forma (impacto/derrota): achata e afunda
##   sway          fase base do balanco dos tentaculos (radianos)
##   wave          amplitude do balanco; tuck 0..1 recolhe os tentaculos
##   curl          0..1 tentaculos relaxados/abertos (derrota)
##   spread        0..1 abertura dos tentaculos para os lados
##   whip          0..1 chicotada dos tentaculos para a direita (ataque)
##   len           multiplicador do comprimento dos tentaculos
##   spot/spot_size brilho (0..1) e tamanho das manchas luminosas
##   core          0..1 brilho do nucleo de agua
##   eyes          open|sparkle|happy|closed|shut|wide|focus|sad|x
##   mouth         smile|o|open|flat
##   flash         ""|half|full (clarao de impacto, como no Varkhan)
##   ripple        0..1 aneis de ondulacao em volta do corpo (dano)
##   jet           0..1 jato de agua do ataque; drops/sparkles gotas e brilhos
##   puddle        0..1 poca d'agua na base (derrota); bloom 0..1 anel de agua (entrada)
##   swirl         0..1 redemoinho que forma o corpo (entrada); hide_bell esconde o sino

const IDLE_POSES: Array[Dictionary] = [
	{"lift": 0.0, "pulse": 0.3, "sway": 0.0, "spot": 0.85, "spot_size": 1.00, "core": 0.55},
	{"lift": -0.5, "pulse": 0.8, "sway": 1.05, "spot": 1.0, "spot_size": 1.06, "core": 0.62},
	{"lift": -1.0, "pulse": 1.0, "sway": 2.09, "spot": 1.0, "spot_size": 1.12, "core": 0.72},
	{"lift": -1.2, "pulse": 0.4, "sway": 3.14, "spot": 0.9, "spot_size": 1.04, "core": 0.65},
	{"lift": -0.9, "pulse": -0.4, "sway": 4.19, "spot": 0.8, "spot_size": 0.98, "core": 0.55,
		"eyes": "closed"},
	{"lift": -0.2, "pulse": -0.3, "sway": 5.24, "spot": 0.85, "spot_size": 0.96, "core": 0.5},
]

const ATTACK_POSES: Array[Dictionary] = [
	{"lift": 2.0, "pulse": -1.0, "sway": 0.4, "spread": 0.25, "tuck": 0.25, "core": 1.0,
		"spot": 1.0, "spot_size": 1.15, "eyes": "focus", "mouth": "flat"},
	{"lift": 3.0, "pulse": -1.3, "sway": 0.9, "spread": 0.20, "tuck": 0.35, "core": 1.0,
		"spot": 1.0, "spot_size": 1.25, "eyes": "focus", "mouth": "o", "jet": 0.22},
	{"lean": 4.0, "lift": 0.5, "pulse": 0.9, "sway": 1.4, "spread": 0.5, "whip": 0.35, "core": 0.9,
		"spot": 1.0, "spot_size": 1.10, "eyes": "focus", "mouth": "open", "jet": 0.7, "drops": 3},
	{"lean": 7.0, "lift": -1.5, "pulse": 1.2, "sway": 2.0, "spread": 0.6, "whip": 0.7, "core": 0.8,
		"spot": 1.0, "spot_size": 1.15, "eyes": "focus", "mouth": "open", "jet": 1.0, "drops": 5,
		"flash": "half"},
	{"lean": 4.5, "lift": 0.5, "pulse": 0.6, "sway": 2.6, "spread": 0.45, "whip": 0.3, "core": 0.7,
		"spot": 0.95, "eyes": "open", "mouth": "o", "jet": 0.42, "drops": 2},
	{"lean": 1.5, "lift": 0.8, "pulse": 0.1, "sway": 3.2, "spread": 0.40, "core": 0.6,
		"spot": 0.9, "eyes": "open", "mouth": "smile"},
]

const HIT_POSES: Array[Dictionary] = [
	{"lean": -5.0, "lift": 1.0, "pulse": 1.6, "sag": 0.35, "sway": 0.5, "wave": 1.6, "tuck": 0.5,
		"spot": 0.45, "spot_size": 0.85, "core": 0.2, "eyes": "shut", "mouth": "o", "ripple": 1.0,
		"flash": "full", "drops": 4},
	{"lean": -7.0, "lift": 2.0, "pulse": 1.1, "sag": 0.20, "sway": 1.1, "wave": 1.8, "tuck": 0.6,
		"spot": 0.40, "spot_size": 0.80, "core": 0.25, "eyes": "shut", "mouth": "o", "ripple": 1.0,
		"flash": "half", "drops": 3},
	{"lean": -3.0, "lift": 0.5, "pulse": 0.4, "sway": 1.7, "wave": 1.4, "tuck": 0.3,
		"spot": 0.60, "spot_size": 0.90, "core": 0.4, "eyes": "closed", "mouth": "flat", "ripple": 0.6,
		"drops": 1},
	{"lean": -0.8, "lift": 0.2, "pulse": 0.1, "sway": 2.3, "wave": 1.1, "tuck": 0.05,
		"spot": 0.80, "core": 0.5, "eyes": "closed", "mouth": "smile"},
]

const DEFEAT_POSES: Array[Dictionary] = [
	{"lean": -3.0, "lift": 1.5, "pulse": 0.8, "sag": 0.30, "sway": 0.4, "wave": 1.2, "tuck": 0.3,
		"spot": 0.50, "core": 0.3, "eyes": "shut", "mouth": "o", "ripple": 0.8, "drops": 3,
		"flash": "half"},
	{"lean": -2.0, "lift": 4.0, "sag": 0.50, "sway": 0.9, "wave": 0.9, "tuck": 0.25, "curl": 0.3,
		"len": 0.98, "spot": 0.35, "spot_size": 0.90, "core": 0.15, "eyes": "sad", "mouth": "flat",
		"ripple": 0.4, "drops": 2, "puddle": 0.25},
	{"lean": -1.0, "lift": 7.0, "pulse": -0.4, "sag": 0.70, "sway": 1.4, "wave": 0.6, "tuck": 0.1,
		"curl": 0.6, "len": 0.92, "spot": 0.22, "spot_size": 0.80, "core": 0.08, "eyes": "closed",
		"mouth": "flat", "puddle": 0.5},
	{"lift": 9.0, "pulse": -0.8, "sag": 0.85, "sway": 1.9, "wave": 0.35, "curl": 0.85, "len": 0.86,
		"spot": 0.12, "spot_size": 0.70, "core": 0.0, "eyes": "closed", "mouth": "flat", "puddle": 0.75},
	{"lift": 10.5, "pulse": -1.0, "sag": 1.0, "sway": 2.4, "wave": 0.2, "curl": 1.0, "len": 0.80,
		"spot": 0.06, "spot_size": 0.60, "core": 0.0, "eyes": "closed", "mouth": "flat", "puddle": 0.92},
	{"lift": 11.5, "pulse": -1.0, "sag": 1.1, "sway": 2.9, "wave": 0.12, "curl": 1.0, "len": 0.76,
		"spot": 0.05, "spot_size": 0.55, "core": 0.0, "eyes": "closed", "mouth": "flat", "puddle": 1.0},
]

const ENTRANCE_POSES: Array[Dictionary] = [
	{"hide_bell": true, "swirl": 1.0, "bloom": 1.0, "sparkles": 5, "drops": 5, "spot": 0.2},
	{"swirl": 0.7, "bloom": 0.7, "form": 0.62, "lift": 3.5, "sway": 0.5, "tuck": 0.35, "spread": 0.15,
		"eyes": "closed", "spot": 0.5, "spot_size": 0.80, "core": 0.4, "drops": 4},
	{"form": 0.82, "lift": 2.0, "sway": 1.0, "tuck": 0.15, "spread": 0.5, "eyes": "closed",
		"spot": 0.75, "spot_size": 0.95, "core": 0.6, "bloom": 0.45, "drops": 3},
	{"form": 0.95, "lift": 1.0, "sway": 1.5, "spread": 0.85, "eyes": "sparkle", "mouth": "smile",
		"spot": 1.0, "spot_size": 1.12, "core": 0.8, "bloom": 0.25, "drops": 2, "sparkles": 5},
	{"lift": -0.6, "sway": 2.0, "spread": 0.65, "eyes": "sparkle", "mouth": "smile",
		"spot": 1.0, "spot_size": 1.05, "core": 0.65, "sparkles": 2},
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


## Quadro `frame_index` da animacao `index` (Image 96x96 RGBA8, fundo transparente).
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

## `half` clareia a rampa; `full` deixa o corpo quase branco (olhos continuam
## legiveis em eye). Mesma ideia do flash do Varkhan.
static func _palette(flash: String) -> Dictionary:
	var pal: Dictionary = PAL.duplicate()
	if flash == "half":
		pal["deep"] = PAL["dark"]
		pal["dark"] = PAL["mid"]
		pal["mid"] = PAL["light"]
		pal["light"] = PAL["highlight"]
		pal["highlight"] = PAL["white"]
		pal["glow"] = PAL["belly"]
		pal["accent_sh"] = PAL["accent"]
	elif flash == "full":
		pal["outline"] = PAL["highlight"]
		pal["deep"] = PAL["light"]
		pal["dark"] = PAL["light"]
		pal["mid"] = PAL["highlight"]
		pal["light"] = PAL["white"]
		pal["highlight"] = PAL["white"]
		pal["belly"] = PAL["white"]
		pal["glow"] = PAL["white"]
		pal["accent"] = PAL["white"]
		pal["accent_sh"] = PAL["belly"]
	return pal


# ------------------------------------------------------------- corpo (sino)

static func _union_mask(a: Image, b: Image) -> Image:
	var out: Image = Canvas.new_image(FRAME_SIZE)
	for y in FRAME_SIZE:
		for x in FRAME_SIZE:
			if a.get_pixel(x, y).a > 0.0 or b.get_pixel(x, y).a > 0.0:
				out.set_pixel(x, y, Color(1, 1, 1, 1))
	return out


## Sino: cupula + saia (borda larga), luz de cima-esquerda, miolo claro de agua,
## nucleo luminoso, sulcos, borda ondulada e janelas translucidas (alpha 0).
static func _draw_bell(img: Image, cx: float, cy: float, rx: float, ry: float, skirt_rx: float,
		skirt_ry: float, pal: Dictionary, core: float) -> void:
	var skirt_cy: float = cy + ry * 0.56
	var dome: Image = Canvas.mask_ellipse(cx, cy, rx, ry)
	var skirt: Image = Canvas.mask_ellipse(cx, skirt_cy, skirt_rx, skirt_ry)
	var union: Image = _union_mask(dome, skirt)
	Canvas.paint_in(img, union, pal["mid"])
	Canvas.paint_except(img, union,
		Canvas.mask_ellipse(cx + rx * 0.16, cy + ry * 0.20, rx * 0.90, ry * 0.88), pal["light"])
	Canvas.paint_except(img, union,
		Canvas.mask_ellipse(cx - rx * 0.12, cy - ry * 0.14, maxf(2.0, rx * 0.86), maxf(2.0, ry * 0.84)),
		pal["dark"])
	# miolo de agua: massa clara (translucidez) com a cupula interna mais escura
	Canvas.ellipse_in(img, union, cx - rx * 0.08, cy - ry * 0.12, rx * 0.64, ry * 0.60, pal["highlight"])
	Canvas.ellipse_in(img, union, cx + rx * 0.06, cy + ry * 0.52, rx * 0.56, ry * 0.46, pal["light"])
	Canvas.ellipse_in(img, union, cx - rx * 0.02, cy + ry * 0.66, rx * 0.34, ry * 0.28, pal["glow"])
	# nucleo luminoso (cresce no ataque e na entrada)
	var core_rx: float = rx * (0.10 + 0.08 * core)
	var core_ry: float = ry * (0.08 + 0.07 * core)
	Canvas.ellipse_in(img, union, cx - 0.4, cy + ry * 0.66, core_rx * 1.6, core_ry * 1.6, pal["glow"])
	Canvas.ellipse_in(img, union, cx - 0.6, cy + ry * 0.66 - 0.4, core_rx,
		core_ry, pal["belly"] if core > 0.25 else pal["highlight"])
	if core > 0.55:
		Canvas.ellipse_in(img, union, cx - 0.8, cy + ry * 0.66 - 0.6, core_rx * 0.55,
			core_ry * 0.55, pal["white"])
	# sulcos verticais da saia (dobras)
	for fx: float in [-0.34, 0.0, 0.34]:
		var gx: float = cx + fx * skirt_rx
		Canvas.line(img, Vector2(gx, cy + ry * 0.74), Vector2(gx, skirt_cy + skirt_ry * 0.78),
			pal["dark"], 1.3)
	# borda ondulada (lappets)
	for fx: float in [-0.62, -0.21, 0.21, 0.62]:
		var bx: float = cx + fx * skirt_rx
		var by: float = skirt_cy + skirt_ry * sqrt(maxf(0.10, 1.0 - fx * fx)) * 0.94
		Canvas.ellipse(img, bx, by, 3.6, 2.8, pal["mid"])
		Canvas.ellipse(img, bx - 0.7, by - 0.8, 2.3, 1.5, pal["light"])
	# janelas translucidas: alpha 0 no miolo (o contorno externo nao fecha)
	Canvas.ellipse(img, cx - rx * 0.50, cy - ry * 0.38, maxf(1.6, rx * 0.13), maxf(1.2, ry * 0.10),
		Color(0, 0, 0, 0))
	Canvas.ellipse(img, cx + rx * 0.46, cy - ry * 0.52, maxf(1.2, rx * 0.09), maxf(1.0, ry * 0.07),
		Color(0, 0, 0, 0))


## Gota de agua no topo do sino: da' um marco de silhueta proprio a Nerith.
static func _draw_crown(img: Image, cx: float, top_y: float, pal: Dictionary) -> void:
	Canvas.ellipse(img, cx, top_y + 1.4, 4.4, 2.4, pal["mid"])
	Canvas.ellipse(img, cx - 0.7, top_y + 0.8, 2.8, 1.5, pal["light"])
	Canvas.ellipse(img, cx, top_y - 0.9, 2.3, 2.6, pal["light"])
	Canvas.ellipse(img, cx - 0.7, top_y - 1.6, 1.2, 1.4, pal["white"])
	Canvas.ellipse(img, cx + 6.2, top_y + 1.6, 1.6, 1.8, pal["light"])
	Canvas.plot(img, int(cx + 6.2) - 1, int(top_y + 1.0), pal["white"])


# --------------------------------------------------- manchas luminosas

## Posicoes (fx, fy em raios do sino; raio em px) das manchas no corpo.
const SPOTS: Array[Vector3] = [
	Vector3(-0.74, -0.46, 2.5), Vector3(0.76, -0.34, 2.3), Vector3(-0.86, 0.30, 2.1),
	Vector3(0.86, 0.36, 2.4), Vector3(-0.38, -0.80, 1.9), Vector3(0.44, -0.82, 2.1),
	Vector3(-0.16, 0.72, 1.8), Vector3(0.22, 0.76, 2.0), Vector3(-0.58, 0.88, 1.7),
	Vector3(0.62, 0.90, 1.8),
]


static func _draw_orb(img: Image, x: float, y: float, r: float, spot: float, pal: Dictionary) -> void:
	if r <= 0.9:
		return
	var outer: Color = pal["accent"] if spot > 0.3 else pal["accent_sh"]
	Canvas.ellipse(img, x, y, r, r, outer)
	Canvas.ellipse(img, x - r * 0.2, y - r * 0.2, r * 0.45, r * 0.45,
		pal["white"] if spot > 0.5 else pal["highlight"])


static func _draw_spots(img: Image, cx: float, cy: float, rx: float, ry: float, spot: float,
		spot_size: float, pal: Dictionary) -> void:
	for s: Vector3 in SPOTS:
		var px: float = cx + s.x * rx
		var py: float = cy + s.y * ry
		var r: float = s.z * spot_size * (0.55 + 0.45 * spot)
		_draw_orb(img, px, py, r, spot, pal)
	# manchas soltas ao redor do corpo (luzezinhas flutuando junto)
	_draw_orb(img, cx - rx - 6.5, cy - ry * 0.30, 2.4 * spot_size, spot, pal)
	_draw_orb(img, cx + rx + 5.0, cy + ry * 0.28, 2.0 * spot_size, spot, pal)
	_draw_orb(img, cx - rx * 0.55, cy - ry * 0.92, 1.9 * spot_size, spot, pal)


# --------------------------------------------------------------- tentaculos

const TENTACLE_BOTTOM := 86
## 6 tentaculos da frente: comprimento, fase propria e bulbo luminoso na ponta.
const FRONT_TENTACLES: Array[Dictionary] = [
	{"x": -0.70, "len": 26.0, "phase": 0.00, "bulb": false},
	{"x": -0.44, "len": 34.0, "phase": 1.05, "bulb": true},
	{"x": -0.16, "len": 29.0, "phase": 2.10, "bulb": false},
	{"x": 0.12, "len": 36.0, "phase": 3.14, "bulb": true},
	{"x": 0.40, "len": 24.0, "phase": 4.19, "bulb": false},
	{"x": 0.68, "len": 31.0, "phase": 5.24, "bulb": true},
]
## 3 tentaculos escuros atras do corpo (profundidade).
const BACK_TENTACLES: Array[Dictionary] = [
	{"x": -0.56, "len": 24.0, "phase": 0.55},
	{"x": 0.04, "len": 27.0, "phase": 2.30},
	{"x": 0.58, "len": 22.0, "phase": 4.00},
]


## Cadeia de discos afunilada (tentaculo): base no sino, ponta em `anchor.y+len`.
static func _chain(img: Image, anchor: Vector2, length: float, phase: float, amp: float, k: float,
		splay: float, whip_x: float, r0: float, r1: float, body: Color, hi: Color,
		steps: int = 18) -> Vector2:
	var tip: Vector2 = anchor
	for step in steps + 1:
		var t: float = float(step) / float(steps)
		var y: float = minf(float(TENTACLE_BOTTOM), anchor.y + length * t)
		var x: float = anchor.x + splay * t * t + whip_x * t * t + amp * sin(phase + t * k) * t
		var r: float = r0 + (r1 - r0) * t
		Canvas.ellipse(img, x, y, r, r, body)
		Canvas.ellipse(img, x - r * 0.28, y - 0.25, r * 0.52, r * 0.52, hi)
		tip = Vector2(x, y)
	return tip


static func _draw_back_tentacles(img: Image, cx: float, skirt_cy: float, skirt_ry: float,
		skirt_rx: float, sway: float, wave: float, tuck: float, spread: float, curl: float,
		len_scale: float, pal: Dictionary) -> void:
	for def: Dictionary in BACK_TENTACLES:
		var fx: float = float(def["x"])
		var anchor := Vector2(cx + fx * skirt_rx,
			skirt_cy + skirt_ry * sqrt(maxf(0.08, 1.0 - fx * fx)) - 3.0)
		var length: float = float(def["len"]) * len_scale * (1.0 - 0.55 * tuck)
		var phase: float = sway + float(def["phase"])
		var amp: float = 3.6 * wave * (1.0 + 0.3 * curl)
		var k: float = 5.0 * (1.0 + 1.3 * tuck)
		var splay: float = fx * skirt_rx * (spread * 0.26 + curl * 0.40)
		_chain(img, anchor, length, phase, amp, k, splay, 0.0, 2.8, 1.5, pal["deep"], pal["dark"])


static func _draw_front_tentacles(img: Image, cx: float, skirt_cy: float, skirt_ry: float,
		skirt_rx: float, sway: float, wave: float, tuck: float, spread: float, curl: float,
		whip: float, len_scale: float, spot: float, spot_size: float, pal: Dictionary) -> void:
	var glow: Color = pal["accent"] if spot > 0.3 else pal["accent_sh"]
	for def: Dictionary in FRONT_TENTACLES:
		var fx: float = float(def["x"])
		var anchor := Vector2(cx + fx * skirt_rx * (1.0 + 0.10 * spread),
			skirt_cy + skirt_ry * sqrt(maxf(0.08, 1.0 - fx * fx)) - 2.0)
		var length: float = float(def["len"]) * len_scale * (1.0 - 0.55 * tuck)
		var phase: float = sway + float(def["phase"])
		var amp: float = 4.4 * wave * (1.0 + 0.35 * curl)
		var k: float = 5.2 * (1.0 + 1.4 * tuck + 0.5 * curl)
		var splay: float = fx * skirt_rx * (spread * 0.32 + curl * 0.46)
		var whip_x: float = whip * (14.0 if fx > 0.0 else -5.0)
		var tip: Vector2 = _chain(img, anchor, length, phase, amp, k, splay, whip_x, 3.0, 1.6,
			pal["mid"], pal["light"])
		if bool(def["bulb"]):
			Canvas.ellipse(img, tip.x, tip.y + 0.4, 2.5, 2.3, pal["mid"])
			Canvas.ellipse(img, tip.x - 0.7, tip.y - 0.2, 1.4, 1.3, pal["light"])
			var br: float = 1.5 * (0.6 + 0.5 * spot * spot_size)
			Canvas.ellipse(img, tip.x, tip.y + 0.9, br, br, glow)
			Canvas.plot(img, int(tip.x) - 1, int(tip.y), pal["white"])
		else:
			Canvas.ellipse(img, tip.x, tip.y, 1.9, 1.9, pal["light"])
			var br2: float = 1.1 * (0.6 + 0.5 * spot * spot_size)
			Canvas.ellipse(img, tip.x, tip.y + 0.2, br2, br2, glow)


## Duas fitas curtas saindo das laterais da saia (tentaculos externos).
static func _draw_frills(img: Image, cx: float, skirt_cy: float, skirt_ry: float, skirt_rx: float,
		spread: float, tuck: float, len_scale: float, sway: float, spot: float, pal: Dictionary) -> void:
	var rim_y: float = skirt_cy + skirt_ry * 0.55
	var glow: Color = pal["accent"] if spot > 0.3 else pal["accent_sh"]
	for side: float in [-1.0, 1.0]:
		var p0 := Vector2(cx + side * skirt_rx * 0.92, skirt_cy + skirt_ry * 0.20)
		var p1 := Vector2(cx + side * (skirt_rx + 4.0 + 3.0 * spread), skirt_cy + skirt_ry * 0.95)
		var drop: float = (15.0 + 6.0 * spread) * len_scale * (1.0 - 0.55 * tuck)
		var sway_x: float = sin(sway + side * 1.2) * 2.2
		var p2 := Vector2(cx + side * (skirt_rx + 3.0 + 8.0 * spread) + sway_x, rim_y + drop)
		var tip: Vector2 = Canvas.bezier_tube(img, p0, p1, p2, 2.7, 1.5, pal["mid"], 12)
		Canvas.bezier_tube(img, p0 + Vector2(-0.8, 0.0), p1 + Vector2(-0.9, 0.0),
			p2 + Vector2(-0.9, 0.0), 1.3, 0.8, pal["light"], 12)
		Canvas.ellipse(img, tip.x, tip.y + 0.3, 1.5, 1.5, glow)


# ------------------------------------------------------------ agua e efeitos

## Poca d'agua na base (derrota): a criatura se desfaz mantendo a silhueta.
static func _draw_puddle(img: Image, cx: float, amount: float, seed_value: int,
		pal: Dictionary) -> void:
	if amount <= 0.01:
		return
	var rx: float = 6.0 + 27.0 * amount
	var ry: float = 1.8 + 4.4 * amount
	var cy: float = 81.5
	Canvas.ellipse(img, cx, cy, rx, ry, pal["deep"])
	Canvas.ellipse(img, cx - 1.0, cy - 0.8, rx - 2.6, ry - 1.6, pal["dark"])
	Canvas.ellipse(img, cx - 2.0, cy - 1.3, rx * 0.62, ry * 0.46, pal["mid"])
	Canvas.ellipse(img, cx - 3.0, cy - 1.8, rx * 0.30, maxf(0.9, ry * 0.24), pal["light"])
	# aneis e brilhos na superficie
	Canvas.arc(img, cx, cy, rx + 3.4, ry + 2.2, 196.0, 344.0, pal["light"], 1.6)
	Canvas.arc(img, cx - 1.0, cy - 0.6, rx * 0.66, ry * 0.72, 200.0, 340.0, pal["highlight"], 1.4)
	for i in 3:
		var gx: int = int(cx) + (i - 1) * int(rx * 0.42) + (seed_value % 3) - 1
		var gy: int = int(cy - ry * 0.30) - (i % 2)
		Canvas.rect(img, gx, gy, 2, 1, pal["belly"])
		Canvas.plot(img, gx, gy - 1, pal["white"])


## Anel de agua que abre na base (entrada), antes de o corpo existir.
static func _draw_bloom(img: Image, cx: float, amount: float, pal: Dictionary) -> void:
	if amount <= 0.01:
		return
	var rx: float = 6.0 + 24.0 * amount
	var ry: float = 2.0 + 4.6 * amount
	var cy: float = 81.5
	Canvas.ellipse(img, cx, cy, rx, ry, pal["deep"])
	Canvas.ellipse(img, cx, cy - 0.7, rx - 3.0, ry - 1.7, pal["dark"])
	Canvas.ellipse(img, cx - 2.0, cy - 1.4, rx * 0.60, ry * 0.42, pal["mid"])
	Canvas.arc(img, cx, cy, rx + 4.0, ry + 2.6, 196.0, 344.0, pal["light"], 2.0)
	Canvas.arc(img, cx, cy - 1.2, rx * 0.68, ry + 1.4, 200.0, 340.0, pal["highlight"], 1.6)
	for i in 4:
		var angle: float = 205.0 + 34.0 * float(i)
		var rad: float = deg_to_rad(angle)
		var px: float = cx + cos(rad) * (rx + 1.5)
		var py: float = cy - absf(sin(rad)) * (ry + 4.0) - 1.0
		Canvas.ellipse(img, px, py, 1.5, 1.8, pal["light"])
		Canvas.plot(img, int(px), int(py) - 1, pal["white"])


## Redemoinho de agua que sobe da base e forma o corpo (primeiro quadro da entrada).
static func _draw_swirl(img: Image, cx: float, amount: float, seed_value: int,
		top_y: float, pal: Dictionary) -> void:
	if amount <= 0.01:
		return
	var base_y: float = 82.5
	var height: float = maxf(10.0, base_y - 2.0 - top_y)
	for i in 5:
		var t: float = float(i) / 5.0
		var rx: float = (22.0 - 13.0 * t) * amount
		var ry: float = (5.0 - 2.6 * t) * amount
		var y: float = base_y - 2.0 - height * t * 0.80
		Canvas.ellipse(img, cx, y, rx, ry, pal["deep"] if i % 2 == 0 else pal["dark"])
		Canvas.ellipse(img, cx - rx * 0.20, y - ry * 0.35, rx * 0.62, ry * 0.62, pal["mid"])
		Canvas.ellipse(img, cx - rx * 0.42, y - ry * 0.50, rx * 0.28, ry * 0.36, pal["light"])
	# coluna central com espiral
	var spin: float = float(seed_value % 3) * 1.1
	var steps: int = 20
	for i in steps + 1:
		var t: float = float(i) / float(steps)
		var y: float = base_y - 3.0 - height * t
		var r: float = (8.6 - 4.6 * t) * amount
		var x: float = cx + sin(t * 7.0 + spin) * 3.4 * (1.0 - t * 0.4)
		Canvas.ellipse(img, x, y, r, r * 0.92, pal["dark"] if t < 0.45 else pal["mid"])
		Canvas.ellipse(img, x - r * 0.28, y - r * 0.15, r * 0.55, r * 0.50,
			pal["light"] if t < 0.55 else pal["highlight"])
	# aneis espiralados subindo em volta da coluna (leitura de redemoinho)
	for i in 4:
		var t: float = float(i) / 4.0
		var ring_ry: float = (4.8 - 1.8 * t) * amount
		var ring_y: float = base_y - 8.0 - height * t * 0.70
		Canvas.arc(img, cx, ring_y, 12.5 * (1.0 - 0.42 * t) * amount, ring_ry,
			170.0, 372.0, pal["light"], 1.8)
		Canvas.arc(img, cx - 1.0, ring_y - 0.8, 8.0 * (1.0 - 0.42 * t) * amount, ring_ry * 0.6,
			196.0, 350.0, pal["highlight"], 1.4)
	# respingos na ponta do redemoinho
	_draw_sparkle(img, cx + 2.0, base_y - 3.0 - height, pal)
	Canvas.ellipse(img, cx - 7.0, base_y - height + 2.0, 1.7, 2.0, pal["light"])
	Canvas.ellipse(img, cx + 8.0, base_y - height + 5.0, 1.6, 1.9, pal["light"])
	Canvas.plot(img, int(cx - 7.0) - 1, int(base_y - height) + 1, pal["white"])


## Aneis de ondulacao em volta do corpo (quadros de dano): o corpo "perde a forma".
static func _draw_ripple(img: Image, cx: float, cy: float, rx: float, ry: float, ripple: float,
		pal: Dictionary) -> void:
	if ripple <= 0.01:
		return
	var grow: float = 2.5 + 2.5 * (1.0 - ripple)
	Canvas.arc(img, cx, cy + ry * 0.20, rx + grow + 3.0, ry + grow + 2.0, 206.0, 334.0,
		pal["light"], 2.0)
	Canvas.arc(img, cx, cy + ry * 0.20, rx + grow + 6.0, ry + grow + 5.0, 212.0, 328.0,
		pal["highlight"], 1.6)
	Canvas.arc(img, cx, cy + ry * 0.20, rx + grow + 3.0, ry + grow + 2.0, 30.0, 150.0,
		pal["light"], 1.8)
	Canvas.arc(img, cx - 2.0, cy + ry * 0.20, rx + grow + 4.5, ry + grow + 3.5, 150.0, 205.0,
		pal["highlight"], 1.5)


## Jato de agua do ataque: sai da saia (abaixo do rosto, para nao cobrir os
## olhos) e afunila para a direita.
static func _draw_jet(img: Image, cx: float, cy: float, rx: float, ry: float, jet: float,
		pal: Dictionary) -> void:
	if jet <= 0.01:
		return
	var nozzle := Vector2(cx + rx * 0.66, cy + ry * 0.58)
	var reach: float = minf(8.0 + 22.0 * jet, 86.0 - nozzle.x)
	if reach <= 2.0:
		return
	var tip := nozzle + Vector2(reach, -reach * 0.26)
	var ctrl := nozzle + Vector2(reach * 0.55, -reach * 0.04)
	Canvas.bezier_tube(img, nozzle, ctrl, tip, 6.8, 2.6, pal["mid"], 14)
	Canvas.bezier_tube(img, nozzle, ctrl, tip, 4.9, 1.8, pal["light"], 14)
	Canvas.bezier_tube(img, nozzle, ctrl, tip, 2.9, 1.0, pal["highlight"], 14)
	if jet > 0.6:
		Canvas.bezier_tube(img, nozzle, ctrl, tip, 1.4, 0.6, pal["white"], 14)
	# anel de tensao na saida e respingo na ponta
	Canvas.arc(img, nozzle.x, nozzle.y, 5.0 + 1.6 * jet, 7.0 + 2.0 * jet, 286.0, 74.0,
		pal["highlight"], 2.0)
	Canvas.arc(img, nozzle.x, nozzle.y, 7.2 + 2.0 * jet, 9.6 + 2.6 * jet, 296.0, 64.0,
		pal["light"], 1.6)
	_draw_sparkle(img, tip.x, tip.y, pal)
	for i in 3:
		var hx: int = Canvas.hash(i + 1, 71, int(jet * 100.0))
		var hy: int = Canvas.hash(i + 1, 93, int(jet * 100.0))
		var dx: int = int(tip.x) - 12 + hx % 13
		var dy: int = int(tip.y) - 10 + hy % 15
		Canvas.ellipse(img, dx, dy, 1.5, 1.8, pal["light"])
		Canvas.plot(img, dx - 1, dy - 1, pal["white"])


## Gotas soltas na parte de cima do quadro (longe do rosto e dos rotulos).
static func _draw_drops(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 1, 23, seed_value)
		var hy: int = Canvas.hash(i + 1, 57, seed_value)
		var x: int = 10 + hx % 76
		var y: int = 5 + hy % 22
		Canvas.ellipse(img, x, y, 1.7, 2.2, pal["light"])
		Canvas.plot(img, x - 1, y - 1, pal["white"])


## Brilho em cruz (4 pontas) das manchas luminosas e do respingo do jato.
static func _draw_sparkle(img: Image, x: float, y: float, pal: Dictionary) -> void:
	var px: int = int(round(x))
	var py: int = int(round(y))
	Canvas.rect(img, px - 2, py, 5, 1, pal["highlight"])
	Canvas.rect(img, px, py - 2, 1, 5, pal["highlight"])
	Canvas.rect(img, px - 1, py, 3, 1, pal["white"])
	Canvas.rect(img, px, py - 1, 1, 3, pal["white"])
	Canvas.plot(img, px, py, pal["white"])


static func _draw_sparkles(img: Image, count: int, seed_value: int, pal: Dictionary) -> void:
	for i in count:
		var hx: int = Canvas.hash(i + 1, 37, seed_value)
		var hy: int = Canvas.hash(i + 1, 61, seed_value)
		var x: int = 12 + hx % 72
		var y: int = 8 + hy % 26
		_draw_sparkle(img, x, y, pal)


# -------------------------------------------------------------------- rosto

## Olhos grandes e expressivos: aro escuro, esclera clara, pupila azul grande
## e brilho. `es` acompanha o tamanho do sino (quadros de formacao da entrada).
static func _draw_eye(img: Image, ex: float, ey: float, flip: float, es: float, eyes: String,
		pal: Dictionary) -> void:
	var rim: Color = pal["eye"]
	match eyes:
		"shut":
			Canvas.line(img, Vector2(ex - flip * 4.6 * es, ey - 3.6 * es),
				Vector2(ex + flip * 1.0 * es, ey), rim, 1.8)
			Canvas.line(img, Vector2(ex - flip * 4.6 * es, ey + 3.6 * es),
				Vector2(ex + flip * 1.0 * es, ey), rim, 1.8)
		"closed":
			Canvas.arc(img, ex, ey - 1.6 * es, 4.8 * es, 4.2 * es, 22.0, 158.0, rim, 2.0)
		"happy":
			Canvas.arc(img, ex, ey + 2.6 * es, 4.8 * es, 4.2 * es, 202.0, 338.0, rim, 2.0)
		"x":
			Canvas.line(img, Vector2(ex - 4.0 * es, ey - 4.0 * es),
				Vector2(ex + 4.0 * es, ey + 4.0 * es), rim, 1.8)
			Canvas.line(img, Vector2(ex + 4.0 * es, ey - 4.0 * es),
				Vector2(ex - 4.0 * es, ey + 4.0 * es), rim, 1.8)
		_:
			var wide: bool = eyes == "wide"
			var sclera_rx: float = (5.6 if wide else 5.3) * es
			var sclera_ry: float = (6.6 if wide else 6.4) * es
			Canvas.ellipse(img, ex, ey, sclera_rx + 1.1, sclera_ry + 1.1, rim)
			Canvas.ellipse(img, ex, ey, sclera_rx, sclera_ry, pal["belly"])
			Canvas.ellipse(img, ex - sclera_rx * 0.30, ey - sclera_ry * 0.34, sclera_rx * 0.40,
				sclera_ry * 0.28, pal["white"])
			var prx: float = 3.1 * es
			var pry: float = 4.0 * es
			if wide:
				prx = 2.2 * es
				pry = 2.8 * es
			elif eyes == "focus":
				prx = 2.0 * es
				pry = 4.2 * es
			Canvas.ellipse(img, ex + flip * 0.4 * es, ey + 0.6 * es, prx, pry, rim)
			Canvas.ellipse(img, ex + flip * 0.4 * es, ey + 0.8 * es, prx * 0.55, pry * 0.62, pal["dark"])
			Canvas.ellipse(img, ex + flip * 0.4 * es, ey + 1.0 * es, prx * 0.34, pry * 0.38, pal["glow"])
			Canvas.rect(img, int(ex - flip * 1.6 * es) - 1, int(ey - 2.6 * es), 2, 2, pal["white"])
			if eyes == "sparkle":
				Canvas.rect(img, int(ex + flip * 1.8 * es) - 1, int(ey + 1.8 * es), 2, 2, pal["white"])
			elif eyes == "focus":
				Canvas.line(img, Vector2(ex - flip * 5.4 * es, ey - 6.6 * es),
					Vector2(ex + flip * 3.6 * es, ey - 4.4 * es), pal["deep"], 1.8 * es)
			elif eyes == "sad":
				Canvas.line(img, Vector2(ex + flip * 5.0 * es, ey - 7.2 * es),
					Vector2(ex - flip * 3.2 * es, ey - 4.6 * es), pal["deep"], 1.8 * es)


static func _draw_mouth(img: Image, mx: float, my: float, es: float, mouth: String,
		pal: Dictionary) -> void:
	match mouth:
		"o":
			Canvas.ellipse(img, mx, my, 2.3 * es, 2.6 * es, pal["deep"])
			Canvas.ellipse(img, mx, my + 0.4 * es, 1.4 * es, 1.6 * es, pal["eye"])
		"open":
			Canvas.ellipse(img, mx, my + 0.8 * es, 4.0 * es, 4.4 * es, pal["deep"])
			Canvas.ellipse(img, mx, my + 1.0 * es, 2.9 * es, 3.2 * es, pal["eye"])
			Canvas.ellipse(img, mx, my + 2.8 * es, 2.0 * es, 1.4 * es, pal["light"])
		"flat":
			Canvas.line(img, Vector2(mx - 2.6 * es, my), Vector2(mx + 2.6 * es, my),
				pal["deep"], 1.6 * es)
		_:
			Canvas.arc(img, mx, my - 1.2 * es, 3.4 * es, 2.6 * es, 24.0, 156.0, pal["deep"], 1.6 * es)
			Canvas.plot(img, int(mx - 3.4 * es), int(my - 1.6 * es), pal["deep"])
			Canvas.plot(img, int(mx + 3.4 * es), int(my - 1.6 * es), pal["deep"])


static func _draw_face(img: Image, cx: float, cy: float, rx: float, ry: float, eyes: String,
		mouth: String, pal: Dictionary) -> void:
	var es: float = clampf(rx / 21.0, 0.62, 1.12)
	var eye_y: float = cy + ry * 0.10
	var eye_dx: float = rx * 0.46
	for side in 2:
		var flip: float = -1.0 if side == 0 else 1.0
		_draw_eye(img, cx + flip * eye_dx, eye_y, flip, es, eyes, pal)
	_draw_mouth(img, cx, cy + ry * 0.44, es, mouth, pal)


# ------------------------------------------------------------ quadro inteiro

## Monta um quadro: poca/anel/redemoinho -> ondulacao -> tentaculos de tras ->
## fitas -> tentaculos da frente -> sino -> gota do topo -> manchas -> rosto ->
## jato -> gotas/brilhos -> contorno externo.
static func _draw_pose(pose: Dictionary, seed_value: int) -> Image:
	var pal: Dictionary = _palette(String(pose.get("flash", "")))
	var img := Canvas.new_image(FRAME_SIZE)
	var lean: float = Canvas.f(pose, "lean", 0.0)
	var lift: float = Canvas.f(pose, "lift", 0.0)
	var pulse: float = Canvas.f(pose, "pulse", 0.0)
	var sway: float = Canvas.f(pose, "sway", 0.0)
	var wave: float = Canvas.f(pose, "wave", 1.0)
	var spread: float = Canvas.f(pose, "spread", 0.35)
	var len_scale: float = Canvas.f(pose, "len", 1.0)
	var tuck: float = Canvas.f(pose, "tuck", 0.0)
	var curl: float = Canvas.f(pose, "curl", 0.0)
	var whip: float = Canvas.f(pose, "whip", 0.0)
	var spot: float = Canvas.f(pose, "spot", 0.85)
	var spot_size: float = Canvas.f(pose, "spot_size", 1.0)
	var core: float = Canvas.f(pose, "core", 0.55)
	var form: float = Canvas.f(pose, "form", 1.0)
	var sag: float = Canvas.f(pose, "sag", 0.0)
	var puddle: float = Canvas.f(pose, "puddle", 0.0)
	var ripple: float = Canvas.f(pose, "ripple", 0.0)
	var jet: float = Canvas.f(pose, "jet", 0.0)
	var swirl: float = Canvas.f(pose, "swirl", 0.0)
	var bloom: float = Canvas.f(pose, "bloom", 0.0)
	var hide_bell: bool = bool(pose.get("hide_bell", false))
	var eyes: String = String(pose.get("eyes", "open"))
	var mouth: String = String(pose.get("mouth", "smile"))
	var drops: int = int(pose.get("drops", 0))
	var sparkles: int = int(pose.get("sparkles", 0))

	var cx: float = float(CENTER_X) + lean
	var cy: float = 30.0 + lift + 7.0 * sag
	var rx: float = (21.0 + 1.6 * pulse) * form + 2.6 * sag
	var ry: float = (22.0 + 1.2 * pulse) * form - 5.5 * sag

	if bloom > 0.01:
		_draw_bloom(img, cx, bloom, pal)
	if puddle > 0.01:
		_draw_puddle(img, cx, puddle, seed_value, pal)
	if swirl > 0.01:
		_draw_swirl(img, cx, swirl, seed_value, 44.0 + lift, pal)
	if ripple > 0.01:
		_draw_ripple(img, cx, cy, rx, ry, ripple, pal)
	if not hide_bell:
		var skirt_rx: float = rx * 1.16 + 1.5 * sag
		var skirt_ry: float = maxf(4.2, ry * 0.40)
		var skirt_cy: float = cy + ry * 0.56
		_draw_back_tentacles(img, cx, skirt_cy, skirt_ry, skirt_rx, sway, wave, tuck, spread,
			curl, len_scale, pal)
		_draw_frills(img, cx, skirt_cy, skirt_ry, skirt_rx, spread, tuck, len_scale, sway,
			spot, pal)
		_draw_front_tentacles(img, cx, skirt_cy, skirt_ry, skirt_rx, sway, wave, tuck, spread,
			curl, whip, len_scale, spot, spot_size, pal)
		_draw_bell(img, cx, cy, rx, ry, skirt_rx, skirt_ry, pal, core)
		if form > 0.70 and sag < 0.60:
			_draw_crown(img, cx, cy - ry, pal)
		_draw_spots(img, cx, cy, rx, ry, spot, spot_size, pal)
		_draw_face(img, cx, cy, rx, ry, eyes, mouth, pal)
		if jet > 0.01:
			_draw_jet(img, cx, cy, rx, ry, jet, pal)
	if drops > 0:
		_draw_drops(img, drops, seed_value, pal)
	if sparkles > 0:
		_draw_sparkles(img, sparkles, seed_value, pal)
	Canvas.add_outline_external(img, pal["outline"])
	return img








