class_name CaveRules
extends RefCounted
## Regras da caverna (2026-12-21), sem estado de cena.
##
## A caverna SOBE a montanha: andar 1 na base, o ultimo no topo. Os minerios
## vem em blocos de `block_size` andares (cobre, esmeraldite, obsidianita) e
## cada mineral so' aparece no proprio bloco. Dentro do bloco:
##   1..stone_only_until          so' pedra;
##   ate' small_until             tambem pedras pequenas e medias do mineral;
##   dai' ate' o fim do bloco      tambem as grandes e gigantes.
## Depois do ultimo bloco (46-50 com os numeros padrao) os tres minerais se
## misturam, de todos os tamanhos.
##
## Pedras de minerio: variante 1-2 pequena, 3-4 media, 5 grande, 6 gigante
## (OreCatalog). Na regra de quebra elas valem como as linhas 2, 3, 4 e 5 das
## pedras comuns (WorldRock.row).

const ORES: Array[StringName] = [OreCatalog.COPPER, OreCatalog.EMERALD, OreCatalog.OBSIDIAN]
const SMALL_VARIANTS: Array[int] = [1, 2, 3, 4]
const ALL_VARIANTS: Array[int] = [1, 2, 3, 4, 5, 6]


## Andar valido (1 .. floors).
static func clamp_floor(floor_number: int, config: CaveConfig) -> int:
	return clampi(floor_number, 1, config.floors)


## Minerios que podem aparecer no andar (vazio = so' pedra).
static func ores_for(floor_number: int, config: CaveConfig) -> Array[StringName]:
	var block := (floor_number - 1) / config.block_size
	if block >= ORES.size():
		return ORES.duplicate()
	var stage := (floor_number - 1) % config.block_size + 1
	if stage <= config.stone_only_until:
		return []
	return [ORES[block]]


## Variantes de pedra de minerio permitidas no andar (vazio = nenhuma).
static func variants_for(floor_number: int, config: CaveConfig) -> Array[int]:
	if ores_for(floor_number, config).is_empty():
		return []
	var block := (floor_number - 1) / config.block_size
	var stage := (floor_number - 1) % config.block_size + 1
	if block < ORES.size() and stage <= config.small_until:
		return SMALL_VARIANTS.duplicate()
	return ALL_VARIANTS.duplicate()


## Linha de quebra (WorldRock.row) de uma pedra de minerio.
static func row_for_variant(variant: int) -> int:
	if variant <= 2:
		return 2
	if variant <= 4:
		return 3
	return 4 if variant == 5 else 5


## Paradas do elevador ate' o andar mais alto ja' visitado: 1, 5, 10, ...
static func elevator_stops(best_floor: int, config: CaveConfig) -> Array[int]:
	var stops: Array[int] = [1]
	var top := mini(best_floor, config.floors)
	var stop := config.elevator_step
	while stop <= top:
		stops.append(stop)
		stop += config.elevator_step
	return stops


## Parada do elevador que leva ao topo (o vulcao): uma depois do ultimo andar.
static func summit_stop(config: CaveConfig) -> int:
	return config.floors + 1


## Quantos Rokthars disfarcados o andar pode ter (0 acima de rokthar_until).
static func has_rokthar(floor_number: int, config: CaveConfig) -> bool:
	return clamp_floor(floor_number, config) <= config.rokthar_until


## Nivel central do Rokthar no andar (sobe do andar 1 ate' rokthar_until).
static func rokthar_level(floor_number: int, config: CaveConfig) -> int:
	var span := maxi(1, config.rokthar_until - 1)
	var t := clampf(float(clamp_floor(floor_number, config) - 1) / span, 0.0, 1.0)
	return roundi(lerpf(config.rokthar_level_bottom, config.rokthar_level_top, t))


## True nos andares altos, onde o Draknid vive.
static func has_draknid(floor_number: int, config: CaveConfig) -> bool:
	return clamp_floor(floor_number, config) >= config.draknid_from


## Nivel central do Draknid no andar (sobe de draknid_from ate' o topo).
static func draknid_level(floor_number: int, config: CaveConfig) -> int:
	var span := maxi(1, config.floors - config.draknid_from)
	var t := clampf(float(clamp_floor(floor_number, config) - config.draknid_from) / span, 0.0, 1.0)
	return roundi(lerpf(config.draknid_level_bottom, config.draknid_level_top, t))


## Nivel central do Veydrak no andar (sobe do andar 1 ate' o topo).
static func veydrak_level(floor_number: int, config: CaveConfig) -> int:
	var t := clampf(float(clamp_floor(floor_number, config) - 1) / maxi(1, config.floors - 1), 0.0, 1.0)
	return roundi(lerpf(config.veydrak_level_bottom, config.veydrak_level_top, t))


## Luz do mundo no andar: bem escuro na base, clareando ate' o topo.
static func tint_for(floor_number: int, config: CaveConfig) -> Color:
	var t := 0.0 if config.floors <= 1 else float(clamp_floor(floor_number, config) - 1) / float(config.floors - 1)
	return config.tint_bottom.lerp(config.tint_top, t)


## Cor da rocha no andar: um clima por bloco de minerio.
static func rock_tint(floor_number: int, config: CaveConfig) -> Color:
	var block := (clamp_floor(floor_number, config) - 1) / config.block_size
	return config.block_tints[mini(block, config.block_tints.size() - 1)]


## Cor da pedra comum que acompanha a cinza no andar.
static func stone_color(floor_number: int, config: CaveConfig) -> StringName:
	var block := (clamp_floor(floor_number, config) - 1) / config.block_size
	return config.block_stones[mini(block, config.block_stones.size() - 1)]


## True no ultimo andar (o topo: a escada leva a uma saida fechada).
static func is_top(floor_number: int, config: CaveConfig) -> bool:
	return floor_number >= config.floors
