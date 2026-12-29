extends SceneTree

const LegacyCombatFixture := preload("res://tools/legacy_combat_fixture.gd")
## Validacao automatizada da Etapa 7 (sem interface grafica).
##
## Cobre: catalogo das 14 criaturas (elementos duais e chance de alma),
## configuracao de encontros da floresta (dia/noite), capim alto da floresta
## (no GrassEncounters, 5 manchas/70 celulas, tiles de capim no Decor), regras
## do GrassEncounter (so dispara caminhando dentro do capim, intervalo minimo,
## bloqueio, protecao pos-batalha, sorteio ponderado deterministico), SoulData
## e SoulInventory (5 espacos, sem almas repetidas, sinal changed),
## SoulRewardManager (5 resultados, bonus por nivel, teto 95%, semente fixa),
## XP/nivel em GameState, HUD e painel de almas (5 espacos) e o fluxo completo
## de batalha selvagem pela cena principal: vitoria rende XP + rubi de alma e
## derrota nao rende nada.
##
## Uso: godot --headless --path . --script res://tools/validate_stage7.gd

const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const FOREST_SCENE_PATH := "res://scenes/world/regions/forest.tscn"

## 17 desde 2026-12-21 (Rokthar, Veydrak e Draknid, da caverna, fora do capim).
const EXPECTED_MONSTER_COUNT := 36
const EXPECTED_STARTER_COUNT := 4
const EXPECTED_WILD_COUNT := 11
const EXPECTED_DUAL_COUNT := 10
## 2026-12-22: so' Lumons de Grama e Normais na floresta (Verdaryn, Elarion e
## Ravok de dia; Morvane e Ravok de noite).
const EXPECTED_DAY_ENTRIES := 4
const EXPECTED_NIGHT_ENTRIES := 4
const EXPECTED_FOREST_SPECIES := 7
const EXPECTED_PATCH_CELLS := 70
const EXPECTED_PATCHES := 5
const GRASS_ROW := 2
const GRASS_COLUMN_MIN := 8
const GRASS_COLUMN_MAX := 15
const PATCH_CENTERS := [
	Vector2i(30, 27), Vector2i(38, 33), Vector2i(57, 13), Vector2i(64, 51), Vector2i(20, 48),
]
const PATCH_SEARCH_RADIUS := 3.0
const PATCH_MIN_CELLS := 8
## Pasta dos sprites das criaturas (nenhum deles pode aparecer solto no mapa).
const MONSTER_SPRITE_DIR := "res://assets/monsters/"
## Celulas usadas pela batalha selvagem do fluxo principal.
const THALASSOR_PATCH_CELL := Vector2i(30, 27)
const DAY_CHANCE := 1.0
## Elemento combinado esperado das criaturas duais. Nymbryalis saiu da lista na
## correcao de catalogo pos-Lote 2: virou criatura de elemento unico (Agua).
## Na correcao pos-Lote 4 o Draeven trocou o secundario Agua por Normal
## (continua dual, Fogo / Normal). Em 2026-12-19 a Nerith virou so' Agua
## (agua-viva, pedido do usuario). Em 2026-12-20 o Elarion virou so' Grama
## (arte de folhas e flores, pedido do usuario).
const DUAL_ELEMENTS := {
	MonsterCatalog.MYRTHALIS_ID: "Água / Grama",
	MonsterCatalog.DRAEVEN_ID: "Fogo / Normal",
}
## Descricoes gravadas na correcao de catalogo pos-Lote 4: as tres passam a
## descrever a arte aprovada (urso-panda do bambu, sapo samurai, ninja robo).
const RAVOK_DESCRIPTION := "Urso-panda robusto e brincalhao que vive entre os bambus." \
	+ " Forte, calmo e adora brincar com a haste."
## Em 2026-12-20 a Myrthalis ganhou a arte de referencia do usuario (raposa de
## folhas e agua) e a descricao nova.
const MYRTHALIS_DESCRIPTION := "Raposa dos brejos coberta de folhas, com cristais de água no corpo" \
	+ " e uma onda na cauda. Calma, cuida das nascentes da mata."
## Em 2026-12-20 o Draeven ganhou a arte de referencia do usuario (fera de
## chamas) e a descricao nova.
const DRAEVEN_DESCRIPTION := "Fera de pelo escuro com uma juba de chamas e a cauda em fogo." \
	+ " Orgulhosa e veloz, deixa brasas por onde passa."

var _failures := 0
var _catalog_snapshot: Dictionary = {}
var _main: Node
var _regions: RegionManager
var _player: Player
var _ui
var _hud
var _panel: Control
var _forest: Node2D
var _encounters: GrassEncounter
var _fake_player: CharacterBody2D
var _emitted: Array[StringName] = []
var _bag_changes: int = 0
var _grass: GrassEncounter


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	LegacyCombatFixture.apply()
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	_snapshot_catalog()
	print("=== Validação da Etapa 7 (catálogo, capim alto, almas e recompensas) ===")
	_check_catalog()
	_check_encounter_config()
	_check_soul_data()
	_check_soul_inventory()
	_check_reward_manager()
	_check_game_state_progress()
	print("--- Parte 6: floresta, capim alto e regras do GrassEncounter ---")
	await _check_forest_scene()
	_check_encounter_pick_monster()
	_check_encounter_roll_rules()
	_check_encounter_determinism()
	await _check_encounter_process_rules()
	await _check_unconfigured_encounter()
	_free_forest_fixture()
	print("--- Parte 7: cena principal (HUD, painel de almas, capim e batalha selvagem) ---")
	await _check_main_flow()
	_check_catalog_untouched()
	print("---")
	if _failures == 0:
		print("TODAS AS VERIFICACOES PASSARAM")
	else:
		print("%d VERIFICACAO(OES) FALHARAM" % _failures)
	_finish()


func _finish() -> void:
	for action: String in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	GameState.clear_souls()
	GameState.reset_progress()
	GameState.clear_selection()
	quit(1 if _failures > 0 else 0)


func _check(condition: bool, description: String) -> void:
	if condition:
		print("[ OK ] ", description)
	else:
		_failures += 1
		print("[FALHA] ", description)


func _wait_frames(frames: int) -> void:
	for i in frames:
		await process_frame


func _wait_physics(frames: int) -> void:
	for i in frames:
		await physics_frame


func _send_action(action: StringName, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _on_encounter_triggered(monster_id: StringName) -> void:
	_emitted.append(monster_id)


func _on_bag_changed() -> void:
	_bag_changes += 1


func _element_name(monster_id: StringName) -> String:
	var monster: MonsterData = MonsterCatalog.get_monster(monster_id)
	return monster.get_element_name() if monster != null else ""


func _count_dual() -> int:
	var total := 0
	for monster: MonsterData in MonsterCatalog.get_all():
		if monster != null and monster.is_dual_element():
			total += 1
	return total


func _stats_match(monster_id: StringName, hp: int, attack: int, defense: int, speed: int) -> bool:
	var monster: MonsterData = MonsterCatalog.get_monster(monster_id)
	if monster == null:
		return false
	return monster.base_hp == hp and monster.base_attack == attack \
		and monster.base_defense == defense and monster.base_speed == speed


## Descricao do catalogo igual ao texto esperado (descricoes corrigidas depois do
## Lote 4 passam a descrever a arte aprovada de Ravok, Myrthalis e Draeven).
func _description_is(monster_id: StringName, text: String) -> bool:
	var monster: MonsterData = MonsterCatalog.get_monster(monster_id)
	return monster != null and monster.description == text


func _count_sprites(node: Node) -> int:
	var total := 0
	for child in node.get_children():
		if child is Sprite2D or child is AnimatedSprite2D or child is Sprite3D:
			total += 1
		total += _count_sprites(child)
	return total


## Conta sprites (do mundo) que usam arte de criatura do catalogo.
func _count_monster_sprites(node: Node) -> int:
	var total := 0
	if node is Sprite2D:
		var texture: Texture2D = (node as Sprite2D).texture
		if texture != null and texture.resource_path.begins_with(MONSTER_SPRITE_DIR):
			total += 1
	for child in node.get_children():
		total += _count_monster_sprites(child)
	return total


func _snapshot_catalog() -> void:
	_catalog_snapshot.clear()
	for monster: MonsterData in MonsterCatalog.get_all():
		_catalog_snapshot[monster.id] = {
			"instance": monster,
			"display_name": monster.display_name,
			"element": monster.element,
			"has_secondary_element": monster.has_secondary_element,
			"secondary_element": monster.secondary_element,
			"soul_chance": monster.soul_chance,
			"sprite": monster.sprite,
			"base_hp": monster.base_hp,
			"base_attack": monster.base_attack,
			"base_defense": monster.base_defense,
			"base_speed": monster.base_speed,
		}


func _check_catalog() -> void:
	var ids: Array[StringName] = MonsterCatalog.monster_ids()
	var starter_ids: Array[StringName] = MonsterCatalog.starter_ids()
	var wild_ids: Array[StringName] = MonsterCatalog.wild_ids()
	var all: Array[MonsterData] = MonsterCatalog.get_all()
	_check(ids.size() == EXPECTED_MONSTER_COUNT and all.size() == EXPECTED_MONSTER_COUNT
		and MonsterCatalog.wild_monsters().size() == EXPECTED_WILD_COUNT,
		"catálogo carrega os 36 monstros (4 iniciais + 11 selvagens + 3 da caverna + 3 da praia + 7 do cemitério + 8 versões Dark)")
	_check(starter_ids.size() == EXPECTED_STARTER_COUNT and wild_ids.size() == EXPECTED_WILD_COUNT
		and starter_ids == [MonsterCatalog.VARKHAN_ID, MonsterCatalog.NERITH_ID,
			MonsterCatalog.SYLVARN_ID, MonsterCatalog.KAEDRON_ID],
		"4 iniciais na ordem esperada (Varkhan, Nerith, Sylvarn, Kaedron)")
	var overlap_ok := true
	var combined: Array[StringName] = []
	for id: StringName in starter_ids:
		if wild_ids.has(id):
			overlap_ok = false
		combined.append(id)
	for id: StringName in wild_ids:
		combined.append(id)
	for id: StringName in MonsterCatalog.CAVE_IDS + MonsterCatalog.BEACH_IDS + MonsterCatalog.GRAVEYARD_IDS + DarkForms.ids():
		overlap_ok = overlap_ok and not combined.has(id)
		combined.append(id)
	combined.sort()
	var sorted_ids: Array[StringName] = ids.duplicate()
	sorted_ids.sort()
	_check(overlap_ok and combined == sorted_ids, "iniciais, selvagens, caverna, praia e cemitério são disjuntos e cobrem o catálogo")
	var loaded_ok := true
	var names: Array[String] = []
	var chance_ok := true
	var stats_ok := true
	for monster: MonsterData in all:
		if monster == null:
			loaded_ok = false
			continue
		if monster.sprite == null or monster.description.is_empty() or monster.display_name.is_empty():
			loaded_ok = false
		if MonsterCatalog.get_monster(monster.id) != monster or not MonsterCatalog.has_monster(monster.id):
			loaded_ok = false
		names.append(monster.display_name)
		if monster.soul_chance <= 0 or monster.soul_chance > SoulRewardManager.MAX_SOUL_CHANCE:
			chance_ok = false
		if monster.base_hp < 20 or maxi(monster.base_attack, monster.base_sp_attack) < 6 or monster.base_defense < 3 \
				or monster.base_speed < 4:
			stats_ok = false
	var unique_names := {}
	for display_name: String in names:
		unique_names[display_name] = true
	var descriptions_ok: bool = _description_is(MonsterCatalog.RAVOK_ID, RAVOK_DESCRIPTION) \
		and _description_is(MonsterCatalog.MYRTHALIS_ID, MYRTHALIS_DESCRIPTION) \
		and _description_is(MonsterCatalog.DRAEVEN_ID, DRAEVEN_DESCRIPTION)
	_check(loaded_ok and names.size() == EXPECTED_MONSTER_COUNT
		and unique_names.size() == EXPECTED_MONSTER_COUNT and descriptions_ok,
		"36 criaturas com nome único, sprite, descrição e id consistente no catálogo"
		+ " (Ravok, Myrthalis e Draeven descrevem a arte do Lote 4)")
	_check(chance_ok, "chance de alma positiva e limitada a 95% em todas as criaturas")
	_check(stats_ok and _stats_match(MonsterCatalog.DRAEVEN_ID, 28, 10, 5, 7)
		and _stats_match(MonsterCatalog.VERDARYN_ID, 22, 7, 4, 5),
		"atributos mínimos respeitados (Draeven 28/10/5/7, Verdaryn 22/7/4/5)")
	_check(MonsterCatalog.get_monster(MonsterCatalog.DRAEVEN_ID).soul_chance == 30
		and MonsterCatalog.get_monster(MonsterCatalog.THALASSOR_ID).soul_chance == 60
		and MonsterCatalog.get_monster(MonsterCatalog.VERDARYN_ID).soul_chance == 60
		and MonsterCatalog.get_monster(MonsterCatalog.NERITH_ID).soul_chance == 40
		and MonsterCatalog.get_monster(MonsterCatalog.ZARVETH_ID).soul_chance == 55,
		"chances de alma do catálogo (Draeven 30, Thalassor/Verdaryn 60, Nerith 40, Zarveth 55)")
	var dual_ok := true
	var labels_ok := true
	for monster: MonsterData in all:
		if monster == null:
			continue
		var expected_dual: bool = DUAL_ELEMENTS.has(monster.id) or DarkForms.is_dark(monster.id)
		if monster.is_dual_element() != expected_dual:
			dual_ok = false
		if expected_dual:
			var label: String = DUAL_ELEMENTS.get(monster.id, "%s / Dark" % MonsterData.element_name(monster.element))
			if monster.get_element_name() != label:
				labels_ok = false
			if monster.get_element_names().size() != 2 or not monster.has_secondary_element:
				labels_ok = false
		elif monster.get_element_names().size() != 1 or monster.has_secondary_element:
			labels_ok = false
	_check(dual_ok and _count_dual() == EXPECTED_DUAL_COUNT
		and all.size() - _count_dual() == EXPECTED_MONSTER_COUNT - EXPECTED_DUAL_COUNT,
		"10 criaturas duais (Myrthalis, Draeven e as 8 versões Dark) e 26 de elemento único")
	_check(labels_ok and _element_name(MonsterCatalog.DRAEVEN_ID) == "Fogo / Normal"
		and _element_name(MonsterCatalog.MYRTHALIS_ID) == "Água / Grama"
		and _element_name(MonsterCatalog.RAVOK_ID) == "Normal"
		and _element_name(MonsterCatalog.ELARION_ID) == "Grama"
		and _element_name(MonsterCatalog.VARKHAN_ID) == "Fogo"
		and _element_name(MonsterCatalog.KAEDRON_ID) == "Normal"
		and _element_name(MonsterCatalog.THALASSOR_ID) == "Água"
		and _element_name(MonsterCatalog.NYMBRYALIS_ID) == "Água"
		and _element_name(MonsterCatalog.ZARVETH_ID) == "Fogo"
		and _element_name(MonsterCatalog.CALDRAK_ID) == "Fogo",
		"nomes de elemento único e combinado (ex.: 'Fogo / Normal', 'Água / Grama')")
	var nerith: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.NERITH_ID)
	var varkhan: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.VARKHAN_ID)
	var draeven: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.DRAEVEN_ID)
	var ravok: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.RAVOK_ID)
	var myrthalis: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.MYRTHALIS_ID)
	_check(nerith.has_element(MonsterData.Element.WATER) and not nerith.has_element(MonsterData.Element.GRASS)
		and not nerith.has_element(MonsterData.Element.FIRE)
		and varkhan.has_element(MonsterData.Element.FIRE) and not varkhan.has_element(MonsterData.Element.WATER)
		and draeven.has_element(MonsterData.Element.FIRE) and draeven.has_element(MonsterData.Element.NORMAL)
		and not draeven.has_element(MonsterData.Element.WATER)
		and draeven.secondary_element == MonsterData.Element.NORMAL
		and myrthalis.element == MonsterData.Element.WATER
		and myrthalis.secondary_element == MonsterData.Element.GRASS
		and myrthalis.has_element(MonsterData.Element.WATER) and myrthalis.has_element(MonsterData.Element.GRASS)
		and ravok.element == MonsterData.Element.NORMAL and ravok.has_element(MonsterData.Element.NORMAL)
		and not ravok.is_dual_element() and not ravok.has_secondary_element
		and not ravok.has_element(MonsterData.Element.FIRE) and ravok.get_elements().size() == 1
		and nerith.get_elements().size() == 1 and varkhan.get_elements().size() == 1
		and draeven.get_elements().size() == 2,
		"has_element/get_elements respeitam o elemento secundario (Ravok Normal, sem secundario)")
	var copy: BattleMonster = BattleMonster.from_monster_data(draeven)
	_check(copy != null and copy.is_dual_element() and copy.get_element_name() == "Fogo / Normal"
		and copy.has_secondary_element and copy.secondary_element == MonsterData.Element.NORMAL
		and copy.element == MonsterData.Element.FIRE and copy.max_hp == 28 and copy.hp == 28
		and copy.attack == 10 and copy.defense == 5 and copy.speed == 7,
		"copia de batalha mantem elemento secundario e atributos de Draeven")


func _check_encounter_config() -> void:
	var config: EncounterConfig = RegionCatalog.get_encounter_config(RegionCatalog.FOREST_ID)
	_check(config != null and not config.is_empty() and config.region_id == RegionCatalog.FOREST_ID,
		"floresta tem configuração de encontros valida")
	if config == null:
		return
	_check(config.daytime_entries.size() == EXPECTED_DAY_ENTRIES
		and config.nighttime_entries.size() == EXPECTED_NIGHT_ENTRIES
		and config.entry_count() == EXPECTED_DAY_ENTRIES + EXPECTED_NIGHT_ENTRIES,
		"floresta com 4 criaturas de dia e 4 de noite cadastradas")
	_check(config.total_weight(false) == 100 and config.total_weight(true) == 100,
		"pesos da floresta somam 100 no dia e 100 na noite")
	var all_valid := true
	var only_forest_elements := true
	var seen := {}
	for flag: bool in [false, true]:
		for entry: Dictionary in config.get_entries(flag):
			var monster_id: StringName = StringName(entry.get("monster_id", &""))
			if monster_id.is_empty() or not MonsterCatalog.has_monster(monster_id):
				all_valid = false
				continue
			seen[monster_id] = true
			# As versoes Dark (2026-12-27) sao a excecao de noite: vale o elemento do original.
			var data := MonsterCatalog.get_monster(DarkForms.base_of(monster_id))
			if not RegionCatalog.FOREST_ELEMENTS.has(data.element) \
					or not RegionCatalog.FOREST_ELEMENTS.has(data.secondary_element):
				only_forest_elements = false
	_check(all_valid and config.get_monster_ids(false).size() == EXPECTED_DAY_ENTRIES
		and config.get_monster_ids(true).size() == EXPECTED_NIGHT_ENTRIES
		and seen.size() == EXPECTED_FOREST_SPECIES,
		"todas as entradas são monstros do catálogo (7 espécies entre dia e noite)")
	_check(only_forest_elements, "na floresta só aparecem Lumons de Grama e Normais")
	var others_absent := true
	for id: StringName in [MonsterCatalog.ZARVETH_ID, MonsterCatalog.CALDRAK_ID, MonsterCatalog.THALASSOR_ID,
			MonsterCatalog.NYMBRYALIS_ID, MonsterCatalog.MYRTHALIS_ID, MonsterCatalog.DRAEVEN_ID]:
		if config.has_monster(id, false) or config.has_monster(id, true):
			others_absent = false
	_check(others_absent, "Lumons de Fogo e Água ficam fora da floresta (Myrthalis e Draeven também)")
	var starters_absent := true
	for starter: StringName in MonsterCatalog.starter_ids():
		if config.has_monster(starter, false) or config.has_monster(starter, true):
			starters_absent = false
	_check(starters_absent, "monstros iniciais nunca aparecem nos encontros da floresta")
	_check(config.has_monster(MonsterCatalog.MORVANE_ID, true) and not config.has_monster(MonsterCatalog.MORVANE_ID, false)
		and config.has_monster(MonsterCatalog.VERDARYN_ID, false) and not config.has_monster(MonsterCatalog.VERDARYN_ID, true)
		and config.has_monster(MonsterCatalog.ELARION_ID, false) and not config.has_monster(MonsterCatalog.ELARION_ID, true),
		"criaturas exclusivas de período (Morvane a noite, Verdaryn/Elarion de dia)")
	var farm: EncounterConfig = RegionCatalog.get_encounter_config(RegionCatalog.FARM_ID)
	_check(farm != null and farm.is_empty() and farm.total_weight(false) == 0,
		"fazenda continua sem criaturas configuradas")
	_check(RegionCatalog.get_encounter_config(&"regiao_inexistente") == null,
		"região desconhecida devolve configuração nula")

func _check_soul_data() -> void:
	var draeven: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.DRAEVEN_ID)
	var soul: SoulData = SoulData.from_monster_data(draeven)
	_check(soul != null and soul.monster_id == MonsterCatalog.DRAEVEN_ID and soul.display_name == "Draeven"
		and soul.get_element_name() == "Fogo / Normal"
		and soul.element_names.size() == 2 and soul.element_names[0] == "Fogo"
		and soul.element_names[1] == "Normal" and soul.sprite == draeven.sprite
		and soul.soul_chance == 30,
		"SoulData copia id, nome, elementos duais, sprite e chance do catálogo")
	_check(soul != null and soul.matches(MonsterCatalog.DRAEVEN_ID)
		and not soul.matches(MonsterCatalog.THALASSOR_ID) and not soul.matches(&""),
		"matches() identifica apenas o dono da alma")
	_check(SoulData.from_monster_data(null) == null and SoulData.from_monster_data(MonsterData.new()) == null,
		"SoulData.from_monster_data recusa dados inválidos")
	var custom := MonsterData.new()
	custom.id = &"teste"
	custom.display_name = "Teste"
	custom.element = MonsterData.Element.GRASS
	var custom_soul: SoulData = SoulData.from_monster_data(custom)
	custom.display_name = "Alterado"
	_check(custom_soul != null and custom_soul.get_element_name() == "Grama"
		and custom_soul.display_name == "Teste" and custom_soul.soul_chance == 60,
		"alma é copia leve dos dados (não muda com o recurso original)")

func _check_soul_inventory() -> void:
	var bag := SoulInventory.new()
	_bag_changes = 0
	bag.changed.connect(_on_bag_changed)
	_check(SoulInventory.CAPACITY == 5 and bag.get_capacity() == 5 and bag.count() == 0
		and bag.is_empty() and not bag.is_full(),
		"baú de almas começa vazio com 5 espacos")
	_check(bag.get_souls().is_empty() and bag.get_monster_ids().is_empty() and bag.get_soul(0) == null,
		"baú vazio: lista, ids e espacos nulos")
	_check(bag.add_soul(MonsterCatalog.VERDARYN_ID) and bag.count() == 1
		and bag.has_soul(MonsterCatalog.VERDARYN_ID) and not bag.has_soul(MonsterCatalog.THALASSOR_ID)
		and _bag_changes == 1,
		"add_soul guarda a alma e emite changed")
	_check(not bag.add_soul(MonsterCatalog.VERDARYN_ID) and bag.count() == 1 and _bag_changes == 1,
		"alma repetida é recusada sem alterar o baú")
	_check(not bag.add_soul(&"criatura_inexistente") and bag.count() == 1 and _bag_changes == 1,
		"id inválido é recusado sem alterar o baú")
	var first: SoulData = bag.get_soul(0)
	var ids: Array[StringName] = bag.get_monster_ids()
	_check(first != null and first.monster_id == MonsterCatalog.VERDARYN_ID
		and first.get_element_name() == "Grama" and ids.size() == 1
		and ids[0] == MonsterCatalog.VERDARYN_ID,
		"get_soul/get_monster_ids devolvem a alma guardada (Verdaryn, Grama)")
	_check(bag.get_soul(-1) == null and bag.get_soul(1) == null and bag.get_soul(99) == null,
		"get_soul devolve null para espacos vazios ou índices inválidos")
	var copy: Array[SoulData] = bag.get_souls()
	copy.append(SoulData.from_monster_data(MonsterCatalog.get_monster(MonsterCatalog.THALASSOR_ID)))
	_check(bag.count() == 1 and copy.size() == 2, "get_souls devolve uma copia da lista")
	for id: StringName in [MonsterCatalog.THALASSOR_ID, MonsterCatalog.NYMBRYALIS_ID,
			MonsterCatalog.ZARVETH_ID, MonsterCatalog.CALDRAK_ID]:
		bag.add_soul(id)
	_check(bag.count() == 5 and bag.is_full() and not bag.is_empty() and _bag_changes == 5
		and bag.get_monster_ids()[4] == MonsterCatalog.CALDRAK_ID,
		"baú cheio com 5 almas na ordem de entrada")
	var before := _bag_changes
	_check(not bag.add_soul(MonsterCatalog.ELARION_ID) and bag.count() == 5 and _bag_changes == before,
		"baú cheio recusa novas almas")
	_check(bag.remove_soul(MonsterCatalog.THALASSOR_ID) and bag.count() == 4 and not bag.is_full()
		and not bag.has_soul(MonsterCatalog.THALASSOR_ID) and _bag_changes == before + 1
		and bag.get_monster_ids()[0] == MonsterCatalog.VERDARYN_ID,
		"remove_soul libera o espaco e emite changed")
	_check(not bag.remove_soul(MonsterCatalog.THALASSOR_ID) and bag.count() == 4 and _bag_changes == before + 1,
		"remove_soul de alma ausente não altera o baú")
	bag.clear()
	_check(bag.count() == 0 and bag.is_empty() and _bag_changes == before + 2,
		"clear esvazia o baú e emite changed")
	bag.clear()
	_check(bag.count() == 0 and _bag_changes == before + 2, "clear com o baú vazio não emite changed")

func _check_reward_manager() -> void:
	var manager := SoulRewardManager.new(1)
	var draeven: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.DRAEVEN_ID)
	var thalassor: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.THALASSOR_ID)
	var zarveth: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.ZARVETH_ID)
	_check(SoulRewardManager.LEVEL_CHANCE_BONUS == 5 and SoulRewardManager.MAX_SOUL_CHANCE == 95
		and SoulRewardManager.XP_STAT_DIVISOR == 4
		and manager.effective_chance(draeven) == 30 and manager.effective_chance(thalassor) == 60
		and manager.effective_chance(zarveth, 1) == 55,
		"chances de alma base (Draeven 30, Thalassor 60, Zarveth 55) e constantes do balanceamento")
	_check(manager.effective_chance(draeven, 2) == 35 and manager.effective_chance(draeven, 4) == 45
		and manager.effective_chance(thalassor, 3) == 70 and manager.effective_chance(draeven, 0) == 30,
		"cada nível acima do 1 soma +5 pontos percentuais")
	_check(manager.effective_chance(draeven, 14) == 95 and manager.effective_chance(thalassor, 6) == 85
		and manager.effective_chance(null) == 0,
		"chance limitada a 95% e monstro nulo devolve 0")
	_check(SoulRewardManager.xp_reward_for(draeven) == 12 and SoulRewardManager.xp_reward_for(thalassor) == 9
		and SoulRewardManager.xp_reward_for(zarveth) == 10 and SoulRewardManager.xp_reward_for(null) == 0,
		"XP de batalha = soma dos atributos / 4 (Draeven 12, Thalassor 9, Zarveth 10)")
	_check(manager.get_last_result().is_empty(), "get_last_result começa vazio")

	var bag := SoulInventory.new()
	var no_drop: Dictionary = manager.resolve_reward(MonsterCatalog.THALASSOR_ID, bag, 1, 60.0)
	_check(no_drop.get("reason", &"") == SoulRewardManager.RESULT_NO_DROP and not bool(no_drop.get("found", true))
		and bag.count() == 0 and int(no_drop.get("chance", 0)) == 60
		and String(no_drop.get("message", "")).contains("Thalassor")
		and no_drop.get("soul") == null and manager.get_last_result() == no_drop,
		"sorteio >= chance: sem queda (no_drop), baú intacto e resultado guardado")
	var found: Dictionary = manager.resolve_reward(MonsterCatalog.THALASSOR_ID, bag, 1, 0.0)
	var found_soul: SoulData = found.get("soul") as SoulData
	_check(found.get("reason", &"") == SoulRewardManager.RESULT_FOUND and bool(found.get("found", false))
		and found_soul != null and found_soul.monster_id == MonsterCatalog.THALASSOR_ID
		and bag.count() == 1 and bag.has_soul(MonsterCatalog.THALASSOR_ID)
		and int(found.get("inventory_count", 0)) == 1 and int(found.get("inventory_capacity", 0)) == 5
		and String(found.get("message", "")).contains("rubi")
		and String(found.get("message", "")).contains("Thalassor"),
		"sorteio < chance: rubi com a alma guardado (found)")
	var duplicate: Dictionary = manager.resolve_reward(MonsterCatalog.THALASSOR_ID, bag, 1, 0.0)
	_check(duplicate.get("reason", &"") == SoulRewardManager.RESULT_DUPLICATE
		and not bool(duplicate.get("found", true)) and bag.count() == 1
		and String(duplicate.get("message", "")).contains("já guarda"),
		"alma repetida: duplicate sem consumir espaco")
	var full_bag := SoulInventory.new()
	for id: StringName in [MonsterCatalog.VERDARYN_ID, MonsterCatalog.ELARION_ID, MonsterCatalog.ZARVETH_ID,
			MonsterCatalog.MORVANE_ID, MonsterCatalog.RAVOK_ID]:
		full_bag.add_soul(id)
	var full_result: Dictionary = manager.resolve_reward(MonsterCatalog.DRAEVEN_ID, full_bag, 1, 0.0)
	_check(full_result.get("reason", &"") == SoulRewardManager.RESULT_FULL
		and not bool(full_result.get("found", true)) and full_bag.count() == 5
		and not full_bag.has_soul(MonsterCatalog.DRAEVEN_ID)
		and String(full_result.get("message", "")).contains("cheio")
		and int(full_result.get("inventory_count", 0)) == 5,
		"baú cheio: o rubi não cabe (full) e nada é alterado")
	var invalid: Dictionary = manager.resolve_reward(&"criatura_inexistente", bag, 1, 0.0)
	_check(invalid.get("reason", &"") == SoulRewardManager.RESULT_INVALID
		and not bool(invalid.get("found", true)) and bag.count() == 1
		and not String(invalid.get("message", "")).is_empty(),
		"id desconhecido: invalid sem recompensa")

	# Nivel 2: Draeven sai de 30% para 35% (roll 34 passa a render rubi).
	var low_bag := SoulInventory.new()
	var level_bag := SoulInventory.new()
	var low_result: Dictionary = manager.resolve_reward(MonsterCatalog.DRAEVEN_ID, low_bag, 1, 34.0)
	var level_result: Dictionary = manager.resolve_reward(MonsterCatalog.DRAEVEN_ID, level_bag, 2, 34.0)
	_check(low_result.get("reason", &"") == SoulRewardManager.RESULT_NO_DROP
		and int(low_result.get("chance", 0)) == 30 and low_bag.is_empty()
		and level_result.get("reason", &"") == SoulRewardManager.RESULT_FOUND
		and int(level_result.get("chance", 0)) == 35
		and level_bag.has_soul(MonsterCatalog.DRAEVEN_ID),
		"bonus de nível entra no sorteio (roll 34: nível 1 falha, nível 2 acha)")
	# Sem bau informado o Manager usa o bau de GameState.
	var game_bag: SoulInventory = GameState.get_soul_inventory()
	GameState.clear_souls()
	var default_bag: Dictionary = manager.resolve_reward(MonsterCatalog.VERDARYN_ID, null, 1, 0.0)
	_check(default_bag.get("reason", &"") == SoulRewardManager.RESULT_FOUND
		and game_bag.count() == 1 and game_bag.has_soul(MonsterCatalog.VERDARYN_ID),
		"sem baú informado a recompensa vai para o baú de GameState")
	GameState.clear_souls()
	# Mesma semente repete a mesma sequencia de sorteios.
	var seeded_a := SoulRewardManager.new(4242)
	var seeded_b := SoulRewardManager.new(4242)
	var bag_a := SoulInventory.new()
	var bag_b := SoulInventory.new()
	var rolls_a: Array[float] = []
	var rolls_b: Array[float] = []
	var reasons_ok := true
	for i in 5:
		var result_a: Dictionary = seeded_a.roll_reward(MonsterCatalog.DRAEVEN_ID, bag_a, 1)
		var result_b: Dictionary = seeded_b.roll_reward(MonsterCatalog.DRAEVEN_ID, bag_b, 1)
		rolls_a.append(float(result_a.get("roll", -1.0)))
		rolls_b.append(float(result_b.get("roll", -1.0)))
		if result_a.get("reason") != result_b.get("reason"):
			reasons_ok = false
	_check(rolls_a.size() == 5 and rolls_a == rolls_b and reasons_ok
		and seeded_a.get_last_result() == seeded_b.get_last_result()
		and bag_a.count() == bag_b.count(),
		"mesma semente repete exatamente os mesmos sorteios e resultados")
	var seeded_c := SoulRewardManager.new(99)
	var roll_c: Dictionary = seeded_c.roll_reward(MonsterCatalog.DRAEVEN_ID, SoulInventory.new(), 1)
	_check(float(roll_c.get("roll", -1.0)) != rolls_a[0], "sementes diferentes geram sorteios diferentes")

func _check_game_state_progress() -> void:
	GameState.reset_progress()
	_check(GameState.XP_PER_LEVEL == 30 and GameState.MAX_PLAYER_LEVEL == 6
		and GameState.get_player_level() == 1 and GameState.get_player_xp() == 0
		and GameState.get_xp_to_next_level() == 30,
		"progresso inicial: nível 1, 0 XP e 30 XP para o próximo nível")
	_check(GameState.add_battle_xp(10) == 0 and GameState.get_player_level() == 1
		and GameState.get_player_xp() == 10 and GameState.get_xp_to_next_level() == 30,
		"10 XP não sobem de nível")
	_check(GameState.add_battle_xp(20) == 1 and GameState.get_player_level() == 2
		and GameState.get_player_xp() == 0 and GameState.get_xp_to_next_level() == 60,
		"30 XP sobem para o nível 2 (60 para o próximo)")
	_check(GameState.add_battle_xp(75) == 1 and GameState.get_player_level() == 3
		and GameState.get_player_xp() == 15 and GameState.get_xp_to_next_level() == 90,
		"XP excedente fica no nível novo (75 XP -> nível 3 com 15)")
	_check(GameState.add_battle_xp(500) == 3 and GameState.get_player_level() == 6
		and GameState.get_player_xp() == 0 and GameState.get_xp_to_next_level() == 0,
		"nível máximo 6 com XP zerada e sem próximo nível")
	_check(GameState.add_battle_xp(50) == 0 and GameState.get_player_level() == 6
		and GameState.get_player_xp() == 0,
		"no nível máximo não acumula mais XP")
	GameState.reset_progress()
	_check(GameState.add_battle_xp(0) == 0 and GameState.add_battle_xp(-30) == 0
		and GameState.get_player_level() == 1 and GameState.get_player_xp() == 0,
		"XP zero ou negativa é ignorada")
	var bag_a: SoulInventory = GameState.get_soul_inventory()
	var bag_b: SoulInventory = GameState.get_soul_inventory()
	GameState.clear_souls()
	bag_a.add_soul(MonsterCatalog.NERITH_ID)
	_check(bag_a == bag_b and bag_a.count() == 1,
		"GameState expoe sempre o mesmo baú de almas da partida")
	GameState.clear_souls()
	_check(bag_b.is_empty(), "GameState.clear_souls esvazia o baú compartilhado")

## Semente em que o primeiro selvagem diurno sai no nivel 1: a batalha do
## Kaedron (nivel 1) fica deterministica.
func _find_wild_level_seed() -> int:
	for candidate in range(1, 5000):
		var rng := RandomNumberGenerator.new()
		rng.seed = candidate
		if LumonProgression.roll_wild_level(rng, false) == 1:
			return candidate
	return 0

func _find_reward_seed(chance: int) -> int:
	for candidate in range(1, 5000):
		var rng := RandomNumberGenerator.new()
		rng.seed = candidate
		if rng.randf() * 100.0 < float(chance):
			return candidate
	return 0

func _check_forest_scene() -> void:
	var packed: PackedScene = load(FOREST_SCENE_PATH) as PackedScene
	_check(packed != null, "forest.tscn carregada para a validação do capim alto")
	if packed == null:
		return
	_forest = packed.instantiate() as Node2D
	_check(_forest != null and _forest is RegionBase, "floresta instanciada com RegionBase na raiz")
	if _forest == null:
		return
	root.add_child(_forest)
	await _wait_frames(2)
	_encounters = _forest.get_node_or_null("GrassEncounters") as GrassEncounter
	_check(_encounters != null, "no GrassEncounters (GrassEncounter) na raiz da floresta")
	if _encounters == null:
		return
	_check(_encounters.region_id == RegionCatalog.FOREST_ID, "capim alto aponta para a região 'forest'")
	_check(get_nodes_in_group(&"encounters").is_empty(),
		"floresta sem encontros fixos (grupo 'encounters' vazio)")
	_check(_count_monster_sprites(_forest) == 0,
		"nenhum sprite de criatura espalhado pelo mapa da floresta")
	_encounters.encounter_triggered.connect(_on_encounter_triggered)
	var cells: PackedVector2Array = _encounters.get_patch_cells()
	var config: EncounterConfig = _encounters.get_config()
	_check(config != null and config.total_weight(false) == 100 and config.total_weight(true) == 100
		and config.has_monster(MonsterCatalog.VERDARYN_ID, false)
		and config.has_monster(MonsterCatalog.MORVANE_ID, true),
		"capim alto usa a configuração dia/noite da floresta")
	_check(_encounters.get_patch_cell_count() == EXPECTED_PATCH_CELLS
		and cells.size() == EXPECTED_PATCH_CELLS,
		"capim alto com exatamente 70 células registradas")
	_check_patches(cells)
	_check_forest_grass(cells)
	_fake_player = CharacterBody2D.new()
	_fake_player.name = "FakePlayer"
	_fake_player.add_to_group(&"player")
	_fake_player.global_position = Vector2(8, 8)
	root.add_child(_fake_player)
	# O capim nunca dispara sozinho nos testes: o jogador falso fica parado fora dele.
	_encounters.set_blocked(true)


## Confere as 5 manchas: cada centro conhecido tem uma mancha cheia em volta.
func _check_patches(cells: PackedVector2Array) -> void:
	var counts: Array[int] = []
	var total := 0
	for center: Vector2i in PATCH_CENTERS:
		var count := 0
		for cell: Vector2 in cells:
			if (cell - Vector2(center)).length() <= PATCH_SEARCH_RADIUS:
				count += 1
		counts.append(count)
		total += count
	var patches_ok: bool = counts.size() == EXPECTED_PATCHES
	var centers_in_cells := true
	for index in counts.size():
		if counts[index] < PATCH_MIN_CELLS:
			patches_ok = false
		if not _encounters.is_in_patch_cell(PATCH_CENTERS[index]):
			centers_in_cells = false
	_check(patches_ok and total == EXPECTED_PATCH_CELLS,
		"5 manchas de capim alto nos centros esperados (>= 8 células cada, 70 no total)")
	_check(centers_in_cells
		and _encounters.is_in_patch_at(Vector2(PATCH_CENTERS[0] * 16) + Vector2(8, 8))
		and not _encounters.is_in_patch_at(Vector2(8, 8)),
		"is_in_patch_cell/is_in_patch_at reconhecem as manchas de capim")


## Grama V3 (2026-12-20): o capim alto e' um PNG transparente (TallGrass)
## acima do Decor; confere que ele cobre cada celula das manchas e nada fora
## delas, e que os tiles antigos de capim sairam do Decor.
func _check_forest_grass(cells: PackedVector2Array) -> void:
	var decor := _forest.get_node_or_null("Decor") as TileMapLayer
	var tall := _forest.get_node_or_null("TallGrass") as Sprite2D
	_check(decor != null and tall != null and tall.texture != null, "camada Decor e capim alto (TallGrass) presentes")
	if decor == null or tall == null or tall.texture == null:
		return
	var old_tiles := 0
	for used: Vector2i in decor.get_used_cells():
		if _is_grass_tile(decor, used):
			old_tiles += 1
	_check(old_tiles == 0 and tall.get_index() == decor.get_index() + 1,
		"capim alto saiu do Decor (tiles antigos: %d) e o TallGrass fica logo acima dele" % old_tiles)
	var img := tall.texture.get_image()
	# Pixel fino (2026-12-26): uma casa de 16 px do mundo tem 32 px na arte.
	var side := int(16.0 / tall.scale.x)
	var covered := 0
	for cell: Vector2 in cells:
		if img.get_pixel(int(cell.x) * side + side / 2, int(cell.y) * side + side / 2).a > 0.5:
			covered += 1
	var outside := 0
	var far := Vector2i(side / 2, side / 2)
	for y in range(0, img.get_height(), side):
		for x in range(0, img.get_width(), side):
			var c := Vector2i(x / side, y / side)
			var near := false
			for p: Vector2 in cells:
				if absi(int(p.x) - c.x) <= 1 and absi(int(p.y) - c.y) <= 1:
					near = true
					break
			if not near and img.get_pixel(x + far.x, y + far.y).a > 0.0:
				outside += 1
	_check(covered == cells.size() and covered == EXPECTED_PATCH_CELLS,
		"o PNG do capim cobre o centro das %d células das manchas (%d cobertas)" % [EXPECTED_PATCH_CELLS, covered])
	_check(outside == 0, "capim alto só nas manchas (células longe delas com capim: %d)" % outside)


func _is_grass_tile(decor: TileMapLayer, cell: Vector2i) -> bool:
	var coords: Vector2i = decor.get_cell_atlas_coords(cell)
	return coords.y == GRASS_ROW and coords.x >= GRASS_COLUMN_MIN and coords.x <= GRASS_COLUMN_MAX


func _check_encounter_pick_monster() -> void:
	_encounters.set_blocked(true)
	_encounters.set_night(false)
	_check(_encounters.pick_monster(0.0) == MonsterCatalog.VERDARYN_ID
		and _encounters.pick_monster(0.319) == MonsterCatalog.VERDARYN_ID
		and _encounters.pick_monster(0.321) == MonsterCatalog.ELARION_ID
		and _encounters.pick_monster(0.589) == MonsterCatalog.ELARION_ID
		and _encounters.pick_monster(0.591) == MonsterCatalog.RAVOK_ID
		and _encounters.pick_monster(0.799) == MonsterCatalog.RAVOK_ID
		and _encounters.pick_monster(0.801) == MonsterCatalog.SYLVANIN_ID
		and _encounters.pick_monster(0.999) == MonsterCatalog.SYLVANIN_ID
		and _encounters.pick_monster(5.0) == MonsterCatalog.SYLVANIN_ID
		and _encounters.pick_monster(-1.0) == MonsterCatalog.VERDARYN_ID,
		"sorteio diurno segue os pesos da floresta (Verdaryn 32, Elarion 27, Ravok 21, Sylvanin 20)")
	_encounters.set_night(true)
	_check(_encounters.pick_monster(0.0) == MonsterCatalog.MORVANE_ID
		and _encounters.pick_monster(0.399) == MonsterCatalog.MORVANE_ID
		and _encounters.pick_monster(0.401) == MonsterCatalog.RAVOK_ID
		and _encounters.pick_monster(0.719) == MonsterCatalog.RAVOK_ID
		and _encounters.pick_monster(0.721) == &"ravok_dark"
		and _encounters.pick_monster(0.869) == &"ravok_dark"
		and _encounters.pick_monster(0.871) == &"elarion_dark"
		and _encounters.pick_monster(0.999) == &"elarion_dark",
		"sorteio noturno segue os pesos da floresta (Morvane 40, Ravok 32, Ravok Dark 15, Elarion Dark 13)")
	var config: EncounterConfig = _encounters.get_config()
	var coverage_ok: bool = config != null
	for flag: bool in [false, true]:
		_encounters.set_night(flag)
		var picked := {}
		for step in 1000:
			picked[_encounters.pick_monster(float(step) / 1000.0)] = true
		var expected: Array[StringName] = config.get_monster_ids(flag) if config != null else []
		if picked.size() != expected.size():
			coverage_ok = false
		for monster_id: StringName in expected:
			if not picked.has(monster_id):
				coverage_ok = false
		for monster_id: StringName in picked.keys():
			if not expected.has(monster_id):
				coverage_ok = false
	_check(coverage_ok, "cada criatura configurada no período sai em algum sorteio (nada fora da lista)")
	_encounters.set_night(false)


func _check_encounter_roll_rules() -> void:
	_check(_encounters.encounter_chance > 0.0 and _encounters.encounter_chance < 1.0
		and _encounters.check_interval == 0.4 and _encounters.post_encounter_protection == 5.0
		and _encounters.tile_size == 16,
		"ajustes padrão do capim (chance 26%, passo 0.4 s, proteção 5 s, tile 16)")
	var default_chance: float = _encounters.encounter_chance
	var expected_ids: Array[StringName] = _encounters.get_config().get_monster_ids(false)
	_encounters.set_night(false)
	_encounters.set_blocked(false)
	_encounters.set_rng_seed(1234)
	_encounters.encounter_chance = 1.0
	_emitted.clear()
	var rolled: StringName = _encounters.roll_encounter()
	_check(rolled != &"" and expected_ids.has(rolled) and _emitted.size() == 1
		and _emitted[0] == rolled and _encounters.get_last_monster_id() == rolled
		and _encounters.is_battle_pending(),
		"roll_encounter sorteia um monstro da lista, emite o sinal e marca a espera")
	_check(_encounters.roll_encounter() == &"" and _emitted.size() == 1,
		"um encontro pendente bloqueia novo sorteio")
	_encounters.cancel_pending()
	_check(not _encounters.is_battle_pending() and _encounters.get_protection_remaining() == 0.0,
		"cancel_pending libera o capim sem conceder proteção")
	_encounters.set_blocked(true)
	_check(_encounters.roll_encounter() == &"" and _emitted.size() == 1,
		"capim bloqueado não sorteia encontro")
	_encounters.set_blocked(false)
	_encounters.set_rng_seed(4321)
	_encounters.encounter_chance = 0.0
	_check(_encounters.roll_encounter() == &"" and not _encounters.is_battle_pending()
		and _emitted.size() == 1, "com chance zero o sorteio nunca dispara")
	_encounters.set_rng_seed(4321)
	_encounters.encounter_chance = 1.0
	_check(_encounters.roll_encounter() != &"" and _encounters.is_battle_pending()
		and _emitted.size() == 2, "chance máxima sempre dispara quando o sorteio roda")
	# Protecao pos-batalha: libera o proximo encontro, mas segura o capim por 5 s.
	_encounters.notify_battle_finished()
	_check(not _encounters.is_battle_pending() and _encounters.get_protection_remaining() == 5.0,
		"notify_battle_finished libera o capim e inicia a proteção pós-batalha")
	_check(_encounters.roll_encounter() == &"" and _emitted.size() == 2,
		"durante a proteção pós-batalha o capim não sorteia")
	_encounters.set_rng_seed(99)
	_check(_encounters.get_protection_remaining() == 0.0 and _encounters.roll_encounter() != &""
		and _emitted.size() == 3, "com a proteção zerada o capim volta a sortear")
	_encounters.cancel_pending()
	_encounters.encounter_chance = default_chance
	_encounters.set_blocked(true)


func _check_encounter_determinism() -> void:
	_encounters.set_night(false)
	_encounters.encounter_chance = 1.0
	var first: Array[StringName] = _roll_sequence(777, 16)
	var second: Array[StringName] = _roll_sequence(777, 16)
	var other: Array[StringName] = _roll_sequence(778, 16)
	_check(first.size() == 16 and first == second,
		"mesma semente repete exatamente a mesma sequência de encontros")
	_check(other.size() == 16 and other != first, "sementes diferentes mudam a sequência sorteada")
	_encounters.set_night(true)
	var night_first: Array[StringName] = _roll_sequence(777, 12)
	var night_ids: Array[StringName] = _encounters.get_config().get_monster_ids(true)
	var night_ok: bool = night_first.size() == 12
	for monster_id: StringName in night_first:
		if not night_ids.has(monster_id):
			night_ok = false
	_check(night_ok, "sequência noturna só sorteia criaturas da lista da noite")
	_encounters.set_night(false)
	_encounters.encounter_chance = 0.26
	_encounters.set_blocked(true)
	_encounters.set_rng_seed(1234)


## Sorteia uma sequencia de encontros com a semente dada (sempre libera a espera).
func _roll_sequence(seed_value: int, count: int) -> Array[StringName]:
	var result: Array[StringName] = []
	_encounters.set_blocked(false)
	_encounters.set_rng_seed(seed_value)
	for i in count:
		var monster_id: StringName = _encounters.roll_encounter()
		if monster_id.is_empty():
			break
		result.append(monster_id)
		_encounters.cancel_pending()
	return result


func _check_encounter_process_rules() -> void:
	var grass := _encounters
	var default_chance: float = grass.encounter_chance
	grass.set_blocked(false)
	grass.encounter_chance = 1.0
	grass.set_night(false)
	grass.set_patch_cells(PackedVector2Array([
		Vector2(PATCH_CENTERS[0]),
		Vector2(PATCH_CENTERS[0]) + Vector2(1, 0),
		Vector2(PATCH_CENTERS[0]) + Vector2(2, 0),
	]))
	var patch_position: Vector2 = Vector2(PATCH_CENTERS[0] * 16) + Vector2(4, 8)
	_emitted.clear()
	# 1) Jogador parado no capim: nada acontece.
	_fake_player.global_position = patch_position
	_fake_player.velocity = Vector2.ZERO
	grass.set_rng_seed(31)
	await _wait_physics(50)
	_check(_emitted.is_empty() and not grass.is_battle_pending(),
		"capim alto não dispara com o jogador parado")
	# 2) Jogador andando fora do capim: nada acontece.
	_fake_player.global_position = Vector2(8, 8)
	_fake_player.velocity = Vector2(30, 0)
	grass.set_rng_seed(31)
	await _wait_physics(50)
	_check(_emitted.is_empty() and not grass.is_battle_pending(),
		"capim alto não dispara com o jogador andando fora do capim")
	# 3) Capim bloqueado: nada acontece mesmo andando dentro.
	_fake_player.global_position = patch_position
	_fake_player.velocity = Vector2(30, 0)
	grass.set_blocked(true)
	grass.set_rng_seed(31)
	await _wait_physics(50)
	_check(_emitted.is_empty() and not grass.is_battle_pending(),
		"capim bloqueado (set_blocked) não dispara encontro")
	# 4) Solto e andando dentro do capim: dispara exatamente um encontro.
	grass.set_blocked(false)
	grass.set_rng_seed(31)
	await _wait_physics(50)
	_check(_emitted.size() == 1 and grass.is_battle_pending()
		and grass.get_last_monster_id() == _emitted[0],
		"caminhar dentro do capim dispara um encontro (sinal encounter_triggered)")
	# 5) Encontro pendente segura novos disparos.
	await _wait_physics(50)
	_check(_emitted.size() == 1, "com encontro pendente o capim não dispara outro")
	# 6) Protecao pos-batalha: 5 s sem encontros.
	grass.set_rng_seed(31)
	grass.notify_battle_finished()
	await _wait_physics(50)
	_check(_emitted.size() == 1 and grass.get_protection_remaining() > 0.0,
		"proteção pós-batalha impede novos encontros logo depois da batalha")
	# 7) Com a protecao zerada o capim volta a disparar.
	grass.post_encounter_protection = 0.0
	grass.notify_battle_finished()
	grass.set_rng_seed(31)
	await _wait_physics(50)
	_check(_emitted.size() == 2, "sem proteção o capim volta a disparar ao caminhar no capim")
	_fake_player.velocity = Vector2.ZERO
	grass.set_blocked(true)
	grass.cancel_pending()
	grass.post_encounter_protection = 5.0
	grass.encounter_chance = default_chance
	grass.set_patch_cells(grass.patch_cells)


func _check_unconfigured_encounter() -> void:
	var farm_config: EncounterConfig = RegionCatalog.get_encounter_config(RegionCatalog.FARM_ID)
	_check(farm_config != null and farm_config.is_empty() and farm_config.total_weight(false) == 0
		and farm_config.total_weight(true) == 0,
		"fazenda sem criaturas configuradas (lista de encontros vazia)")
	var empty := GrassEncounter.new()
	empty.name = "EmptyGrass"
	empty.region_id = RegionCatalog.FARM_ID
	root.add_child(empty)
	await _wait_frames(2)
	empty.set_patch_cells(PackedVector2Array([Vector2(PATCH_CENTERS[0]), Vector2(PATCH_CENTERS[1])]))
	empty.encounter_chance = 1.0
	empty.set_rng_seed(77)
	var emitted: Array[StringName] = []
	var collect := func(monster_id: StringName) -> void: emitted.append(monster_id)
	empty.encounter_triggered.connect(collect)
	_check(empty.get_config() != null and empty.get_config().is_empty()
		and empty.pick_monster(0.5) == &"" and empty.pick_monster(0.99) == &""
		and empty.roll_encounter() == &"",
		"região sem criaturas configuradas nunca sorteia monstro")
	_fake_player.global_position = Vector2(PATCH_CENTERS[0] * 16) + Vector2(8, 8)
	_fake_player.velocity = Vector2(40, 0)
	await _wait_physics(50)
	_check(emitted.is_empty() and not empty.is_battle_pending(),
		"capim de região sem encontros configurados nunca dispara")
	_fake_player.velocity = Vector2.ZERO
	empty.set_blocked(true)
	empty.get_parent().remove_child(empty)
	empty.queue_free()
	await _wait_frames(1)


## Remove os nos de teste da floresta (cena, jogador falso e sinal ligado).
func _free_forest_fixture() -> void:
	if _encounters != null and is_instance_valid(_encounters) \
			and _encounters.encounter_triggered.is_connected(_on_encounter_triggered):
		_encounters.encounter_triggered.disconnect(_on_encounter_triggered)
	_encounters = null
	if _fake_player != null and is_instance_valid(_fake_player):
		if _fake_player.get_parent() != null:
			_fake_player.get_parent().remove_child(_fake_player)
		_fake_player.queue_free()
	_fake_player = null
	if _forest != null and is_instance_valid(_forest):
		if _forest.get_parent() != null:
			_forest.get_parent().remove_child(_forest)
		_forest.queue_free()
	_forest = null
	_emitted.clear()
	_check(get_first_node_in_group(&"player") == null,
		"fixture removida: nenhum jogador falso sobrando na árvore")


func _check_main_flow() -> void:
	GameState.clear_selection()
	GameState.clear_souls()
	GameState.reset_progress()
	GameState.confirm_monster_selection(MonsterCatalog.KAEDRON_ID)
	var packed: PackedScene = load(MAIN_SCENE_PATH) as PackedScene
	_check(packed != null, "cena principal carregada para o fluxo da Etapa 7")
	if packed == null:
		return
	_main = packed.instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_regions = _main.get_node_or_null("Regions") as RegionManager
	_ui = _main.get_node_or_null("GameUI")
	_check(_regions != null and _ui != null, "Regions e GameUI presentes em main.tscn")
	if _regions == null or _ui == null:
		return
	_player = _regions.get_player() as Player
	_hud = _ui.get_node_or_null("HUD") as Control
	_panel = _ui.get_soul_panel()
	_check(_player != null and _hud != null and _panel != null,
		"jogador, HUD e painel de almas resolvidos na cena principal")
	if _player == null or _hud == null or _panel == null:
		return
	_check(_player.is_control_enabled() and _regions.get_current_region_id() == RegionCatalog.FARM_ID
		and not _ui.is_monster_selection_open(),
		"jogo abre na fazenda com controle liberado (seleção inicial já confirmada)")
	_check(_hud.get_displayed_souls() == "0/5" and _panel.get_slot_count() == 5
		and _panel.get_soul_count() == 0 and _panel.get_capacity() == 5
		and _panel.get_capacity_text() == "0/5" and _panel.get_message_text().is_empty(),
		"HUD e painel de almas em 0/5 (5 espacos vazios, sem mensagem)")
	_check(not _ui.is_soul_panel_open() and not _panel.is_open(),
		"painel de almas fechado ao iniciar a partida")
	_send_action(&"toggle_souls", true)
	await _wait_frames(2)
	_send_action(&"toggle_souls", false)
	await _wait_frames(1)
	_check(_ui.is_soul_panel_open() and _panel.is_open() and _ui.is_panel_open(),
		"atalho de almas (R) abre o painel de almas")
	var slot_names: Array[String] = _panel.get_slot_names()
	_check(slot_names.size() == 5 and slot_names[0].is_empty() and slot_names[4].is_empty()
		and _panel.get_slot_count() == 5,
		"painel aberto lista os 5 espacos vazios")
	_send_action(&"toggle_souls", true)
	await _wait_frames(2)
	_send_action(&"toggle_souls", false)
	await _wait_frames(1)
	_check(not _ui.is_soul_panel_open() and not _panel.is_open() and not _ui.is_panel_open(),
		"atalho de almas (R) fecha o painel de almas")
	_check(_regions.change_region(RegionCatalog.FOREST_ID), "troca de região para a floresta")
	await _wait_physics(6)
	_check(_regions.get_current_region_id() == RegionCatalog.FOREST_ID,
		"floresta passa a ser a região ativa da partida")
	var forest := _regions.get_current_instance()
	_grass = forest.get_node_or_null("GrassEncounters") as GrassEncounter \
		if forest != null else null
	_check(_grass != null and _grass.region_id == RegionCatalog.FOREST_ID,
		"capim alto da floresta conectado a cena principal")
	if _grass == null:
		return
	_grass.encounter_chance = DAY_CHANCE
	_grass.check_interval = 0.1
	_grass.set_night(false)
	_grass.set_rng_seed(123)
	_main.set_wild_level_seed(_find_wild_level_seed())
	await _check_wild_victory()
	await _check_wild_defeat()


## Caminha no capim alto da floresta, vence o selvagem e confere XP + rubi.
func _check_wild_victory() -> void:
	_player.global_position = Vector2(THALASSOR_PATCH_CELL * 16) + Vector2(4, 8)
	Input.action_press("move_right")
	var battle: Control = await _wait_for_wild_battle(300)
	Input.action_release("move_right")
	_check(battle != null and battle.name == "WildBattle",
		"capim alto abre a batalha selvagem WildBattle por cima do mapa")
	if battle == null:
		return
	_check(not _player.is_control_enabled() and _grass.is_battle_pending(),
		"jogador bloqueado durante a batalha e capim com encontro pendente")
	var opponent_id: StringName = battle.get(&"opponent_id")
	var config: EncounterConfig = RegionCatalog.get_encounter_config(RegionCatalog.FOREST_ID)
	var day_ids: Array[StringName] = config.get_monster_ids(false)
	# O capim perto da porteira tem a lista da entrada (2026-12-28).
	day_ids.append_array(RegionCatalog.get_edge_config(RegionCatalog.FOREST_ID).get_monster_ids(false))
	_check(day_ids.has(opponent_id),
		"selvagem sorteado pertence a lista diurna da floresta (%s)" % opponent_id)
	battle.set_action_delay(0.02)
	var manager: BattleManager = battle.get_manager()
	var attack_button := battle.get_node_or_null("ActionPanel/AttackButton") as Button
	var return_button := battle.get_node_or_null("ActionPanel/ReturnButton") as Button
	_check(manager != null and manager.has_started() and attack_button != null
		and return_button != null and manager.get_opponent() != null
		and manager.get_opponent().monster_id == opponent_id,
		"batalha selvagem iniciou com Kaedron contra o selvagem sorteado")
	if manager == null or attack_button == null or return_button == null:
		return
	var monster: MonsterData = MonsterCatalog.get_monster(opponent_id)
	var reward_manager: SoulRewardManager = _main.get_reward_manager()
	var level_before: int = GameState.get_player_level()
	var xp_before: int = GameState.get_player_xp()
	var souls_before: int = GameState.get_soul_inventory().count()
	var chance: int = reward_manager.effective_chance(monster, level_before)
	var seed_value: int = _find_reward_seed(chance)
	_check(seed_value != 0, "semente de sorteio encontrada para garantir o rubi (chance %d%%)" % chance)
	reward_manager.set_seed(seed_value)
	var rounds := 0
	while not manager.is_finished() and rounds < 80:
		await _wait_for_battle_input(battle, manager)
		if manager.is_finished():
			break
		rounds += 1
		attack_button.pressed.emit()
		await _wait_for_battle_input(battle, manager)
	_check(manager.is_finished() and manager.get_outcome() == BattleManager.Outcome.PLAYER_VICTORY,
		"Kaedron venceu o selvagem atacando (%d golpes)" % rounds)
	return_button.pressed.emit()
	await _wait_frames(3)
	_check(not _main.has_active_battle() and _player.is_control_enabled(),
		"voltar da batalha fecha a WildBattle e devolve o controle ao jogador")
	var xp_gain: int = SoulRewardManager.xp_reward_for(monster)
	_check(xp_gain > 0 and GameState.get_player_level() == level_before
		and GameState.get_player_xp() == xp_before + xp_gain,
		"vitória contra selvagem rende XP de batalha (+%d XP)" % xp_gain)
	var bag: SoulInventory = GameState.get_soul_inventory()
	_check(bag.count() == souls_before + 1 and bag.has_soul(opponent_id),
		"vitória rende o rubi com a alma do selvagem derrotado")
	var reward: Dictionary = _ui.get_last_reward()
	_check(reward.get("found", false)
		and StringName(reward.get("reason", &"")) == SoulRewardManager.RESULT_FOUND
		and StringName(reward.get("monster_id", &"")) == opponent_id
		and int(reward.get("inventory_count", 0)) == bag.count()
		and int(reward.get("chance", 0)) == chance,
		"recompensa da vitória registrada como rubi encontrado (%s)" % reward.get("reason", ""))
	_check(_hud.get_displayed_souls() == "1/5" and _panel.get_capacity_text() == "1/5"
		and _panel.get_soul_count() == 1 and _panel.get_slot_count() == 5,
		"HUD e painel de almas atualizados para 1/5")
	var names: Array[String] = _panel.get_slot_names()
	_check(names.size() == 5 and names[0] == monster.display_name and names[1].is_empty(),
		"primeiro espaco do painel mostra a alma de %s" % monster.display_name)
	var expected_message: String = "%s deixou um rubi com sua alma!" % monster.display_name
	_check(_panel.get_message_text() == expected_message
		and _hud.get_notice_text() == expected_message,
		"painel de almas e HUD avisam que o rubi foi encontrado")
	_check(_grass.get_last_monster_id() == opponent_id,
		"capim guarda o último monstro sorteado (%s)" % opponent_id)


## Segunda batalha selvagem: so' defende ate' perder; derrota nao rende nada.
func _check_wild_defeat() -> void:
	var bag: SoulInventory = GameState.get_soul_inventory()
	var xp_before: int = GameState.get_player_xp()
	var level_before: int = GameState.get_player_level()
	var souls_before: int = bag.count()
	var reward_before: Dictionary = _ui.get_last_reward().duplicate()
	_grass.check_interval = 0.1
	_grass.encounter_chance = DAY_CHANCE
	_grass.set_rng_seed(2024)
	_player.global_position = Vector2(THALASSOR_PATCH_CELL * 16) + Vector2(4, 8)
	Input.action_press("move_right")
	var battle: Control = await _wait_for_wild_battle(300)
	Input.action_release("move_right")
	_check(battle != null, "capim alto dispara um novo encontro depois da vitória")
	if battle == null:
		return
	battle.set_action_delay(0.02)
	var manager: BattleManager = battle.get_manager()
	var defend_button := battle.get_node_or_null("ActionPanel/FleeButton") as Button
	var return_button := battle.get_node_or_null("ActionPanel/ReturnButton") as Button
	_check(manager != null and manager.has_started() and defend_button != null
		and return_button != null,
		"segunda batalha selvagem iniciou com o jogador no controle do turno")
	if manager == null or defend_button == null or return_button == null:
		return
	var defend_rounds := 0
	while not manager.is_finished() and defend_rounds < 120:
		await _wait_for_battle_input(battle, manager)
		if manager.is_finished():
			break
		defend_rounds += 1
		battle.call("_request_player_action", BattleManager.ACTION_DEFEND)
		await _wait_for_battle_input(battle, manager)
	_check(manager.is_finished() and manager.get_outcome() == BattleManager.Outcome.PLAYER_DEFEAT
		and manager.get_player().is_defeated(),
		"jogador perde a segunda batalha apenas defendendo (%d turnos)" % defend_rounds)
	return_button.pressed.emit()
	await _wait_frames(3)
	_check(not _main.has_active_battle() and _main.call("is_sleeping"),
		"voltar depois da derrota fecha a WildBattle e o jogador desmaia")
	_check(_grass.is_battle_pending() == false and _grass.get_protection_remaining() > 0.0,
		"fim da batalha (derrota) devolve o capim com proteção pós-batalha")
	for i in 600:
		if not _main.call("is_sleeping"):
			break
		await process_frame
	_check(_player.is_control_enabled() and _regions.get_current_region_id() == RegionCatalog.HOSPITAL_ID
		and not GameState.is_team_fainted(), "acorda no hospital, livre e com os Lumons curados")
	_check(GameState.get_player_level() == level_before and GameState.get_player_xp() == xp_before
		and bag.count() == souls_before,
		"derrota não rende XP nem rubi de alma")
	_check(_ui.get_last_reward() == reward_before and _panel.get_message_text()
		== String(reward_before.get("message", "")) and _hud.get_displayed_souls() == "1/5",
		"derrota não troca a recompensa exibida no painel nem no HUD")


## Espera a cena principal abrir a batalha selvagem (ou desiste depois de N quadros).
func _wait_for_wild_battle(max_frames: int) -> Control:
	for i in max_frames:
		var battle: Control = _main.get_active_battle()
		if battle != null:
			return battle
		await process_frame
	return null


## Espera o turno do jogador (ou o fim da batalha), respeitando _resolving.
func _wait_for_battle_input(battle: Control, manager: BattleManager, max_frames: int = 600) -> bool:
	for i in max_frames:
		if manager.is_finished():
			return true
		if manager.is_player_turn() and not battle.is_resolving():
			return true
		await process_frame
	return false


## Confere que o catalogo continua igual ao inicio da validacao (nada mudou).
func _check_catalog_untouched() -> void:
	var all_ok := true
	for monster: MonsterData in MonsterCatalog.get_all():
		if not _catalog_snapshot.has(monster.id):
			all_ok = false
			continue
		var entry: Dictionary = _catalog_snapshot[monster.id]
		if monster != entry["instance"]:
			all_ok = false
		var meta_ok: bool = (monster.display_name == entry["display_name"]
			and monster.element == entry["element"]
			and monster.sprite == entry["sprite"])
		var dual_ok: bool = (monster.has_secondary_element == entry["has_secondary_element"]
			and monster.secondary_element == entry["secondary_element"]
			and monster.soul_chance == entry["soul_chance"])
		var stats_ok: bool = (monster.base_hp == entry["base_hp"]
			and monster.base_attack == entry["base_attack"]
			and monster.base_defense == entry["base_defense"]
			and monster.base_speed == entry["base_speed"])
		if not meta_ok or not dual_ok or not stats_ok:
			all_ok = false
	_check(all_ok, "catálogo da Etapa 7 intacto depois do fluxo (elementos, almas e atributos)")
	_check(MonsterCatalog.get_all().size() == _catalog_snapshot.size()
		and MonsterCatalog.get_all().size() == EXPECTED_MONSTER_COUNT,
		"catálogo continua com as 36 criaturas cadastradas")
	if _panel != null and _hud != null:
		var bag: SoulInventory = GameState.get_soul_inventory()
		_check(bag.count() == 1 and _panel.get_soul_count() == 1
			and _hud.get_displayed_souls() == "1/5",
			"baú de almas termina a validação com o rubi único da vitória (1/5)")
