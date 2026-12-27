class_name FifthQuestYard
extends RefCounted
## Mostra a missao do Quinto Guardiao no mapa (2026-12-27): a lapide da Aurora,
## os tres lampioes da vigilia, a porta da cripta e o sarcofago. As cenas nao
## mudam; main.gd chama refresh() ao entrar na regiao e a cada etapa. As regras
## ficam em FifthQuest.

const ART := "res://art/farm/%s.png"
const GRAVE_NODE := "AuroraGrave"
const LAMP_NODE := "VigilLamp_%d"
const DOOR_NODE := "CryptDoor"
const CRYPT_NODE := "Entities/Crypt_001"
const COFFIN_NODE := "Entities/Sarcophagus"
## Numero do lampiao no objeto.
const LAMP_META: StringName = &"vigil_lamp"
const LIT_META: StringName = &"vigil_lit"

const GRAVE_AT := Vector2(842, 410)
## Diante da porta; a placa da cripta (NoticeSign) fica calada enquanto ela vale.
const DOOR_AT := Vector2(512, 196)
const SIGN_RANGE := 30.0
const LAMP_GLOW_AT := Vector2(0, -35)


static func refresh(region: RegionBase, region_id: StringName) -> void:
	if region_id == RegionCatalog.CRYPT_ID:
		_refresh_coffin(region)
	if region_id != RegionCatalog.CEMETERY_ID or not FifthQuest.is_open():
		return
	if grave_of(region) == null:
		MainQuestYard.make_spot(region, GRAVE_NODE, InteractSpot.KIND_AURORA_GRAVE, GRAVE_AT,
			load(ART % "cemetery/aurora_grave"), Rect2(-13, -7, 26, 7), true)
	for index in FifthQuest.lamp_count():
		_refresh_lamp(region, index)
	_refresh_door(region)


static func grave_of(region: Node) -> InteractSpot:
	return region.get_node_or_null("Entities/" + GRAVE_NODE) as InteractSpot


static func lamp_of(region: Node, index: int) -> InteractSpot:
	return region.get_node_or_null("Entities/" + LAMP_NODE % index) as InteractSpot


static func door_of(region: Node) -> InteractSpot:
	return region.get_node_or_null("Entities/" + DOOR_NODE) as InteractSpot


static func coffin_of(region: Node) -> InteractSpot:
	return region.get_node_or_null(COFFIN_NODE) as InteractSpot


## A porta aceita a oferenda, ou ja' esta' aberta.
static func door_answers() -> bool:
	return FifthQuest.is_open() and FifthQuest.step() >= FifthQuest.Step.OFFER


static func is_crypt_open() -> bool:
	return FifthQuest.is_open() and FifthQuest.step() > FifthQuest.Step.OFFER


static func _refresh_lamp(region: RegionBase, index: int) -> void:
	var lamp := lamp_of(region, index)
	if lamp == null:
		lamp = MainQuestYard.make_spot(region, LAMP_NODE % index, InteractSpot.KIND_VIGIL_LAMP,
			FifthQuestConfig.shared().lamps[index]["at"], load(ART % "cemetery/vigil_off"), Rect2(-10, -7, 20, 7), true)
		lamp.set_meta(LAMP_META, index)
	if not FifthQuest.is_lit(index) or lamp.has_meta(LIT_META):
		return
	lamp.set_meta(LIT_META, true)
	(lamp.get_node(^"Sprite") as Sprite2D).texture = load(ART % "cemetery/vigil_on")
	var config := FifthQuestConfig.shared()
	var glow := GlowLight.make("Glow", config.lamp_size, config.lamp_color, config.lamp_energy)
	glow.position = LAMP_GLOW_AT
	lamp.add_child(glow)
	var fog := region.get_node_or_null(^"Fog") as CemeteryFog
	if fog != null:
		var at := lamp.position + LAMP_GLOW_AT
		fog.add_lamp(Vector3(at.x, at.y, config.lamp_reach))


static func _refresh_door(region: RegionBase) -> void:
	var crypt := region.get_node_or_null(CRYPT_NODE) as NoticeSign
	if crypt == null:
		return
	crypt.interact_range = 0.0 if door_answers() else SIGN_RANGE
	(crypt.get_node(^"Sprite") as Sprite2D).texture = load(ART % ("cemetery/crypt_open" if is_crypt_open() else "cemetery/crypt"))
	if door_answers() and door_of(region) == null:
		var door := MainQuestYard.make_spot(region, DOOR_NODE, InteractSpot.KIND_CRYPT_DOOR, DOOR_AT, null, Rect2(), true)
		door.interact_range = 26.0


static func _refresh_coffin(region: RegionBase) -> void:
	var coffin := coffin_of(region)
	if coffin == null:
		return
	var woke := FifthQuest.is_open() and FifthQuest.step() > FifthQuest.Step.GUARDIAN
	(coffin.get_node(^"Sprite") as Sprite2D).texture = load(ART % ("crypt/sarcophagus_open" if woke else "crypt/sarcophagus"))
