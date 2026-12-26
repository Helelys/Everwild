class_name PlayerLook
extends RefCounted
## Aparencia do protagonista escolhida na criacao de personagem (2026-12-21).
##
## Desde 2026-12-26 em pixel fino (art_src/characters/protagonista.mjs desenha
## uma folha por combinacao). Penteado e corpo escolhem a folha; pele, cabelo, camiseta e calca/saia sao cores trocadas por
## shader (assets/shaders/palette_swap.gdshader), sem gerar PNGs novos. Todas as
## cores a escolher sao tokens da paleta que ja' existem nas artes do jogo.

const Palette := preload("res://scripts/art/palette.gd")
const SWAP_SHADER := preload("res://assets/shaders/palette_swap.gdshader")

const HAIR_IDS: Array[StringName] = [&"spiky", &"long", &"bun", &"ponytail"]
const HAIR_NAMES: Array[String] = ["Espetado", "Longo", "Coque", "Rabo de cavalo"]
const BODY_IDS: Array[StringName] = [&"overall", &"skirt"]
const BODY_NAMES: Array[String] = ["Macacão", "Jardineira"]
const PLAYER_DIR := "res://art/characters/player/"
## Quadro das folhas de andar e o recorte com o personagem (sem as sobras).
const CELL := Vector2i(52, 68)
const BODY_RECT := Rect2(6, 3, 40, 64)
## Da cabeca a cintura, para os retratinhos das telas.
const BUST_RECT := Rect2(10, 5, 32, 44)
const FACE_RECT := Rect2(13, 3, 26, 26)
## Quanto o tom mais escuro puxa para a tinta e o mais claro para o branco.
const DEEP_MIX := 0.45
const GLOW_MIX := 0.4

## Opcoes de cada grupo: [nome, [base, sombra, luz (opcional)]]. A primeira e'
## a original da folha. Os 4 tons da arte saem daqui (`ramp`).
const OPTIONS := {
	&"skin": [
		["Clara", [Palette.C_SKIN, Palette.C_SKIN_SHADE]],
		["Morena clara", [Palette.DIRT_LIGHT, Palette.DIRT_BASE]],
		["Morena", [Palette.SHOP_WOOD_LIGHT, Palette.SHOP_WOOD_MID]],
		["Escura", [Palette.MUSHROOM_CAP_BROWN_LIGHT, Palette.BARK_BROWN]],
		["Retinta", [Palette.WOOD_LIGHT, Palette.TRUNK_DARK]],
	],
	&"hair": [
		["Castanho", [Palette.C_HAIR, Palette.C_HAIR_DARK, Palette.WOOD_LIGHT]],
		["Preto", [Palette.WOOD_DEEP, Palette.INK_DARK, Palette.WOOD_SHADE]],
		["Loiro", [Palette.GOLD, Palette.GOLD_SHADE, Palette.GOLD_BRIGHT]],
		["Ruivo", [Palette.CARROT_ORANGE, Palette.CARROT_DARK, Palette.CARROT_LIGHT]],
		["Grisalho", [Palette.ROCK_LIGHT, Palette.ROCK_MID, Palette.PETAL_WHITE]],
		["Rosa", [Palette.FLOWER_PINK, Palette.RUBY_BODY, Palette.RUBY_LIGHT]],
		["Azul", [Palette.BLUEBELL_MID, Palette.BLUEBELL_DARK, Palette.BLUEBELL_LIGHT]],
		["Roxo", [Palette.TITLE_HORIZON, Palette.CLOTH_PURPLE, Palette.ROCK_VIOLET_LIGHT]],
	],
	&"shirt": [
		["Vermelha", [Palette.BERRY, Palette.C_BAND]],
		["Verde", [Palette.LEAF_MID, Palette.LEAF_DARK, Palette.LEAF_LIGHT]],
		["Amarela", [Palette.GOLD, Palette.GOLD_SHADE, Palette.GOLD_BRIGHT]],
		["Azul", [Palette.BLUEBELL_MID, Palette.BLUEBELL_DARK, Palette.BLUEBELL_LIGHT]],
		["Branca", [Palette.PETAL_WHITE, Palette.MUSHROOM_STEM_SHADE, Palette.PETAL_WHITE]],
		["Rosa", [Palette.FLOWER_PINK, Palette.RUBY_BODY, Palette.RUBY_LIGHT]],
		["Laranja", [Palette.CARROT_ORANGE, Palette.CARROT_DARK, Palette.CARROT_LIGHT]],
		["Roxa", [Palette.TITLE_HORIZON, Palette.CLOTH_PURPLE, Palette.ROCK_VIOLET_LIGHT]],
	],
	&"pants": [
		["Jeans", [Palette.C_OVERALL, Palette.C_OVERALL_SHADE, Palette.C_OVERALL_LIGHT]],
		["Marrom", [Palette.WOOD_MID, Palette.WOOD_SHADE, Palette.WOOD_LIGHT]],
		["Verde", [Palette.LEAF_MID, Palette.LEAF_DARK, Palette.LEAF_LIGHT]],
		["Cinza", [Palette.ROCK_MID, Palette.ROCK_DARK, Palette.ROCK_LIGHT]],
		["Grafite", [Palette.CLIFF_MID, Palette.CLIFF_DARK, Palette.CLIFF_LIGHT]],
		["Vermelha", [Palette.BERRY, Palette.C_BAND, Palette.SHOP_ROSE]],
		["Roxa", [Palette.TITLE_HORIZON, Palette.CLOTH_PURPLE, Palette.ROCK_VIOLET_LIGHT]],
	],
}
const COLOR_GROUPS: Array[StringName] = [&"skin", &"hair", &"shirt", &"pants"]

var hair: int = 0
var body: int = 0
## Indice da opcao escolhida em OPTIONS, por grupo.
var colors: Dictionary = {&"skin": 0, &"hair": 0, &"shirt": 0, &"pants": 0}


## Folha de andar (swing = false) ou de golpes de um estilo.
static func sheet_path(hair_index: int, body_index: int, swing: bool = false) -> String:
	return PLAYER_DIR + "%s_%s%s.png" % [BODY_IDS[body_index], HAIR_IDS[hair_index], "_swing" if swing else ""]


## Recorte `rect` do quadro (coluna, linha) da folha de andar.
static func cell_region(rect: Rect2, column: int = 0, row: int = 0) -> Rect2:
	return Rect2(rect.position + Vector2(CELL * Vector2i(column, row)), rect.size)


## Os 4 tons (do escuro ao claro) de [base, sombra, luz?]. A mesma conta, em 8
## bits, esta' em art_src/characters/protagonista.mjs: a troca exige cor exata.
static func ramp(tones: Array) -> Array[Color]:
	var glow: Color = tones[2] if tones.size() > 2 else _mix(tones[0], Palette.PETAL_WHITE, GLOW_MIX)
	return [_mix(tones[1], Palette.INK_DARK, DEEP_MIX), tones[1], tones[0], glow]


static func _mix(from: Color, to: Color, weight: float) -> Color:
	return Color8(_mix8(from.r8, to.r8, weight), _mix8(from.g8, to.g8, weight), _mix8(from.b8, to.b8, weight))


static func _mix8(from: int, to: int, weight: float) -> int:
	return floori(from + (to - from) * weight + 0.5)


static func option_count(group: StringName) -> int:
	return (OPTIONS[group] as Array).size()


static func option_name(group: StringName, index: int) -> String:
	return String((OPTIONS[group] as Array)[index][0])


func duplicate_look() -> PlayerLook:
	var copy := PlayerLook.new()
	copy.from_dict(to_dict())
	return copy


func is_default() -> bool:
	if hair != 0 or body != 0:
		return false
	for group: StringName in COLOR_GROUPS:
		if int(colors.get(group, 0)) != 0:
			return false
	return true


## Passa a escolha seguinte (step +1) ou anterior (-1) de um grupo de cores,
## do penteado (&"style_hair") ou do corpo (&"style_body"), dando a volta.
func cycle(group: StringName, step: int) -> void:
	match group:
		&"style_hair":
			hair = posmod(hair + step, HAIR_IDS.size())
		&"style_body":
			body = posmod(body + step, BODY_IDS.size())
		_:
			colors[group] = posmod(int(colors.get(group, 0)) + step, option_count(group))


## Pares [de, para] que mudam (as cores que ficam iguais nao entram).
func swap_pairs() -> Array[Array]:
	var pairs: Array[Array] = []
	for group: StringName in COLOR_GROUPS:
		var from := ramp((OPTIONS[group] as Array)[0][1])
		var to := ramp((OPTIONS[group] as Array)[int(colors.get(group, 0))][1])
		for i in from.size():
			if not from[i].is_equal_approx(to[i]):
				pairs.append([from[i], to[i]])
	return pairs


## Material de troca de cores (null quando nada muda).
func make_material() -> ShaderMaterial:
	var pairs := swap_pairs()
	if pairs.is_empty():
		return null
	var from := PackedColorArray()
	var to := PackedColorArray()
	for pair: Array in pairs:
		from.append(pair[0])
		to.append(pair[1])
	var material := ShaderMaterial.new()
	material.shader = SWAP_SHADER
	material.set_shader_parameter(&"from_colors", from)
	material.set_shader_parameter(&"to_colors", to)
	material.set_shader_parameter(&"swap_count", pairs.size())
	return material


## Animacoes de `base` com as folhas do estilo no lugar das originais. No
## estilo padrao devolve `base` sem copiar.
func build_frames(base: SpriteFrames) -> SpriteFrames:
	if hair == 0 and body == 0:
		return base
	var walk := load(sheet_path(hair, body)) as Texture2D
	var swing := load(sheet_path(hair, body, true)) as Texture2D
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	if FineSprite.is_fine(base):
		frames.set_meta(FineSprite.META_OFFSET, base.get_meta(FineSprite.META_OFFSET))
	for anim: StringName in base.get_animation_names():
		frames.add_animation(anim)
		frames.set_animation_speed(anim, base.get_animation_speed(anim))
		frames.set_animation_loop(anim, base.get_animation_loop(anim))
		for i in base.get_frame_count(anim):
			var texture := base.get_frame_texture(anim, i)
			var atlas := texture as AtlasTexture
			if atlas != null and atlas.atlas != null:
				var copy := AtlasTexture.new()
				copy.region = atlas.region
				var source_path := atlas.atlas.resource_path
				copy.atlas = swing if source_path == sheet_path(0, 0, true) else (walk if source_path == sheet_path(0, 0) else atlas.atlas)
				texture = copy
			frames.add_frame(anim, texture, base.get_frame_duration(anim, i))
	return frames


## Aplica a aparencia a um sprite animado. `base` sao as animacoes originais
## (as do player_frames.tres).
func apply(sprite: AnimatedSprite2D, base: SpriteFrames) -> void:
	var animation := sprite.animation
	FineSprite.dress(sprite, build_frames(base))
	sprite.material = make_material()
	if sprite.sprite_frames.has_animation(animation):
		sprite.animation = animation


func to_dict() -> Dictionary:
	# "penteado"/"corpo": "hair" ja' e' a chave da cor do cabelo.
	var out := {"penteado": hair, "corpo": body}
	for group: StringName in COLOR_GROUPS:
		out[String(group)] = int(colors.get(group, 0))
	return out


func from_dict(data: Dictionary) -> void:
	hair = clampi(int(data.get("penteado", 0)), 0, HAIR_IDS.size() - 1)
	body = clampi(int(data.get("corpo", 0)), 0, BODY_IDS.size() - 1)
	for group: StringName in COLOR_GROUPS:
		colors[group] = clampi(int(data.get(String(group), 0)), 0, option_count(group) - 1)
