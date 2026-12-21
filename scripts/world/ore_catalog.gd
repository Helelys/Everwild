class_name OreCatalog
extends RefCounted
## Minerios (2026-12-21), guardados para as cavernas. O jogo ainda nao tem
## cavernas: nenhum mapa usa estas imagens e nao ha' regra de mineracao, so' a
## arte pronta em assets/environment/ores/ e esta lista.
##
## Cada minerio tem 6 pedras, da menor para a maior: 1 e 2 pequenas, 3 e 4
## medias, 5 e 6 grandes.

const COPPER: StringName = &"copper"
const EMERALD: StringName = &"emerald"
const OBSIDIAN: StringName = &"obsidian"
const ALL: Array[StringName] = [COPPER, EMERALD, OBSIDIAN]

const DISPLAY_NAMES := {COPPER: "Cobre", EMERALD: "Esmeralda", OBSIDIAN: "Obsidiana"}
const VARIANTS := 6
const TEXTURE_PATH := "res://assets/environment/ores/%s_%d.png"

const SIZE_SMALL: StringName = &"small"
const SIZE_MEDIUM: StringName = &"medium"
const SIZE_LARGE: StringName = &"large"


## Imagem da pedra `variant` (1 a 6) do minerio; "" se nao existir.
static func texture_path(ore: StringName, variant: int) -> String:
	if ore not in ALL or variant < 1 or variant > VARIANTS:
		return ""
	return TEXTURE_PATH % [ore, variant]


## Tamanho da pedra `variant`: pequena, media ou grande.
static func size_of(variant: int) -> StringName:
	if variant <= 2:
		return SIZE_SMALL
	return SIZE_MEDIUM if variant <= 4 else SIZE_LARGE
