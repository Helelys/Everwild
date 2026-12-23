extends SceneTree

const LegacyCombatFixture := preload("res://tools/legacy_combat_fixture.gd")
## Validacao automatizada da Etapa 6 (sem interface grafica).
##
## Cobre: carregamento dos monstros pelo catalogo, monstro do jogador via
## GameState, inicializacao de HP, ordem inicial pela velocidade, desempate
## deterministico, formula de dano (minimo 1), defesa de 50% consumida em um
## unico ataque (sem acumular), alternancia e bloqueio de turnos, IA simples e
## deterministica do adversario, condicoes de vitoria/derrota, bloqueio apos o
## fim, integridade do catalogo, da cena de batalha (interface, barras de vida,
## mensagens, botoes e retorno), do acesso temporario de teste e dos sistemas
## existentes (inventario, dinheiro e fazenda).
##
## Uso: godot --headless --path . --script res://tools/validate_stage6.gd

const TestFarmFixture := preload("res://tools/test_farm_fixture.gd")
const MAIN_SCENE_PATH := "res://scenes/main.tscn"
const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const BATTLE_TEST_SCENE_PATH := "res://scenes/combat/battle_test.tscn"
const ItemData = preload("res://scripts/inventory/item_data.gd")

const FARM_PLOT_CELL := Vector2i(34, 25)
const FARM_PLOT2_CELL := Vector2i(35, 25)

var _failures := 0
var _catalog_snapshot: Dictionary = {}
var _main: Node
var _inventory: Inventory
var _economy: Economy
var _farm_field


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	LegacyCombatFixture.apply()
	GameState.clear_selection()
	print("=== Validação da Etapa 6 (combate por turnos) ===")
	_snapshot_catalog()
	_check_catalog_and_game_state()
	_check_battle_monster_copy()
	_check_initial_setup_and_turn_order()
	_check_damage_formula()
	_check_defense_effect()
	_check_turn_alternation_and_blocking()
	_check_ai_behavior()
	_check_victory_and_defeat()
	_check_catalog_untouched()
	print("--- Parte 8: cena de batalha (interface, cliques e resultado) ---")
	await _check_battle_scene_ui()
	print("--- Parte 9: acesso temporario de teste (battle_test.tscn) ---")
	await _check_battle_test_scene()
	print("--- Parte 10: inventário, dinheiro e fazenda intactos ---")
	await _check_world_state_untouched()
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


## Espera o turno automatico do adversario terminar (limite de quadros).
func _wait_until_idle(battle, max_frames: int = 600) -> bool:
	var frames := 0
	while battle.is_resolving() and frames < max_frames:
		await process_frame
		frames += 1
	return not battle.is_resolving()


## Cria uma copia de batalha a partir do catalogo.
func _battle_monster(monster_id: StringName) -> BattleMonster:
	return BattleMonster.from_monster_data(MonsterCatalog.get_monster(monster_id))


## Cria um BattleManager ja iniciado com dois monstros do catalogo.
func _make_manager(player_id: StringName, opponent_id: StringName) -> BattleManager:
	var manager := BattleManager.new()
	manager.start(_battle_monster(player_id), _battle_monster(opponent_id))
	return manager


func _snapshot_catalog() -> void:
	_catalog_snapshot.clear()
	for monster: MonsterData in MonsterCatalog.get_all():
		_catalog_snapshot[monster.id] = {
			"instance": monster,
			"display_name": monster.display_name,
			"element": monster.element,
			"description": monster.description,
			"sprite": monster.sprite,
			"base_hp": monster.base_hp,
			"base_attack": monster.base_attack,
			"base_defense": monster.base_defense,
			"base_speed": monster.base_speed,
		}


func _check_catalog_and_game_state() -> void:
	var ids: Array[StringName] = MonsterCatalog.monster_ids()
	_check(ids.size() == 17 and MonsterCatalog.get_all().size() == 17, "catálogo carrega os 17 monstros")
	var loaded_ok := true
	for monster: MonsterData in MonsterCatalog.get_all():
		if monster == null or monster.sprite == null or monster.base_hp <= 0 or monster.base_speed <= 0:
			loaded_ok = false
	_check(loaded_ok, "monstros do catálogo com sprite e atributos carregados")
	_check(GameState.get_selected_monster() == null and GameState.get_selected_monster_id().is_empty(),
		"GameState sem monstro antes da escolha")
	_check(GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID), "GameState registra a escolha (Varkhan)")
	var selected: MonsterData = GameState.get_selected_monster()
	_check(selected != null and selected.id == MonsterCatalog.VARKHAN_ID
		and selected == MonsterCatalog.get_monster(MonsterCatalog.VARKHAN_ID),
		"GameState devolve o monstro escolhido do catálogo")
	_check(selected.base_hp == 20 and selected.base_attack == 9
		and selected.base_defense == 4 and selected.base_speed == 7,
		"atributos reais de Varkhan usados como base (20/9/4/7)")

func _check_battle_monster_copy() -> void:
	var ember_data: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.VARKHAN_ID)
	var copy: BattleMonster = BattleMonster.from_monster_data(ember_data)
	var copy2: BattleMonster = BattleMonster.from_monster_data(ember_data)
	_check(copy != null and copy2 != null and copy != copy2, "BattleMonster cria cópias independentes")
	if copy == null or copy2 == null:
		return
	_check(copy.monster_id == MonsterCatalog.VARKHAN_ID and copy.display_name == "Varkhan"
		and copy.element == MonsterData.Element.FIRE and copy.get_element_name() == "Fogo"
		and copy.sprite == ember_data.sprite,
		"copia mantem id, nome, elemento e sprite do catálogo")
	_check(copy.max_hp == 20 and copy.hp == 20 and copy.attack == 9 and copy.defense == 4
		and copy.speed == 7 and not copy.defending and copy.last_action == &"",
		"copia começa com HP cheio, atributos copiados e sem defesa ativa")
	_check(not copy.is_defeated() and is_equal_approx(copy.get_hp_ratio(), 1.0),
		"monstro cheio não está derrotado (ratio 1.0)")
	_check(BattleMonster.from_monster_data(null) == null, "from_monster_data(null) devolve null")
	copy2.take_damage(15)
	copy2.start_defending()
	_check(ember_data.base_hp == 20 and copy.hp == 20 and not copy.defending,
		"alterar uma copia não contamina o catálogo nem outra copia")
	_check(copy2.take_damage(100) == 0 and copy2.is_defeated() and copy2.hp == 0,
		"dano zera o HP sem ficar negativo e monstro fica derrotado")
	_check(copy2.take_damage(-5) == 0, "dano negativo é ignorado")
	_check(copy2.get_hp_ratio() == 0.0, "ratio de HP zerado é 0.0")
	copy.start_defending()
	_check(copy.defending and copy.consume_defense() and not copy.defending,
		"consume_defense devolve o efeito uma única vez")
	_check(not copy.consume_defense(), "efeito de defesa já consumido não repete")

func _check_initial_setup_and_turn_order() -> void:
	var empty_manager := BattleManager.new()
	_check(not empty_manager.start(null, _battle_monster(MonsterCatalog.KAEDRON_ID))
		and not empty_manager.has_started(), "start rejeita monstro ausente")
	_check(not empty_manager.start(_battle_monster(MonsterCatalog.VARKHAN_ID), null)
		and not empty_manager.has_started(), "start rejeita adversário ausente")
	var defeated_copy: BattleMonster = _battle_monster(MonsterCatalog.KAEDRON_ID)
	defeated_copy.take_damage(999)
	_check(not empty_manager.start(_battle_monster(MonsterCatalog.VARKHAN_ID), defeated_copy),
		"start rejeita monstro já derrotado")

	# Monstro do jogador obtido de GameState (Varkhan confirmado acima).
	var manager := BattleManager.new()
	var started: bool = manager.start(
		BattleMonster.from_monster_data(GameState.get_selected_monster()),
		_battle_monster(MonsterCatalog.KAEDRON_ID))
	_check(started and manager.has_started(), "batalha inicia com monstro de GameState e adversário do catálogo")
	var player: BattleMonster = manager.get_player()
	var opponent: BattleMonster = manager.get_opponent()
	_check(player != null and player.monster_id == MonsterCatalog.VARKHAN_ID
		and opponent != null and opponent.monster_id == MonsterCatalog.KAEDRON_ID,
		"lados da batalha: Varkhan (jogador) x Kaedron (adversário)")
	_check(player.max_hp == 20 and player.hp == 20 and opponent.max_hp == 26 and opponent.hp == 26,
		"HP inicial cheio e igual ao máximo (20/20 e 26/26)")
	_check(not player.defending and not opponent.defending, "batalha começa sem efeitos de defesa")
	_check(manager.get_outcome() == BattleManager.Outcome.ONGOING and not manager.is_finished(),
		"batalha começa em andamento")
	_check(manager.get_turn_count() == 0 and manager.get_winner() == null
		and manager.get_winner_side() == &"", "batalha começa sem turnos e sem vencedor")
	_check(manager.is_player_turn() and not manager.is_enemy_turn()
		and manager.get_current_side() == BattleManager.SIDE_PLAYER
		and manager.get_current_actor() == player,
		"maior velocidade começa: Varkhan (VEL 7) antes de Kaedron (VEL 4)")
	_check(manager.get_log().size() >= 2 and manager.get_log()[0].contains("Varkhan")
		and manager.get_log()[1].contains("velocidade 7 contra 4"),
		"log inicial informa os combatentes e quem começa pela velocidade")

	# Adversario mais rapido: Nerith (VEL 8) comeca contra Sylvarn (VEL 5).
	var faster_opponent := _make_manager(MonsterCatalog.SYLVARN_ID, MonsterCatalog.NERITH_ID)
	_check(faster_opponent.is_enemy_turn() and not faster_opponent.is_player_turn()
		and faster_opponent.get_current_actor().monster_id == MonsterCatalog.NERITH_ID,
		"adversário mais rápido (Nerith, VEL 8) começa a batalha")
	var blocked_attack: Dictionary = faster_opponent.player_attack()
	var blocked_defend: Dictionary = faster_opponent.player_defend()
	_check(not blocked_attack.get("performed", true) and blocked_attack.get("reason", &"") == &"not_your_turn"
		and not blocked_defend.get("performed", true) and faster_opponent.get_turn_count() == 0
		and faster_opponent.get_player().hp == 24,
		"jogador não age fora do seu turno (adversário mais rápido)")
	_check(faster_opponent.enemy_take_turn().get("performed", false)
		and faster_opponent.is_player_turn() and faster_opponent.get_player().hp == 23,
		"adversário age e devolve o turno ao jogador")

	# Empate de velocidade: deterministico, o jogador comeca.
	var tie_player: BattleMonster = _battle_monster(MonsterCatalog.VARKHAN_ID)
	var tie_opponent: BattleMonster = _battle_monster(MonsterCatalog.KAEDRON_ID)
	tie_player.speed = 5
	tie_opponent.speed = 5
	var tie_manager := BattleManager.new()
	_check(tie_manager.start(tie_player, tie_opponent), "batalha com velocidade empatada inicia")
	var first_tie_side: StringName = tie_manager.get_current_side()
	var tie_log: Array[String] = tie_manager.get_log()
	var tie_ok: bool = first_tie_side == BattleManager.SIDE_PLAYER
	for i in 4:
		var repeat_player: BattleMonster = _battle_monster(MonsterCatalog.VARKHAN_ID)
		var repeat_opponent: BattleMonster = _battle_monster(MonsterCatalog.KAEDRON_ID)
		repeat_player.speed = 5
		repeat_opponent.speed = 5
		var repeat_manager := BattleManager.new()
		repeat_manager.start(repeat_player, repeat_opponent)
		if repeat_manager.get_current_side() != first_tie_side:
			tie_ok = false
	_check(tie_ok and tie_manager.is_player_turn(), "empate de velocidade é determinístico (jogador começa)")
	_check(tie_log.size() >= 2 and tie_log[1].contains("Empate de velocidade (5)"),
		"log do empate informa a velocidade igual (5)")

func _check_damage_formula() -> void:
	_check(BattleManager.base_damage(9, 6) == 3, "dano base: 9 - 6 = 3 (Varkhan x Kaedron)")
	_check(BattleManager.base_damage(9, 8) == 1, "dano base: 9 - 8 = 1 (Varkhan x Sylvarn)")
	_check(BattleManager.base_damage(6, 6) == 1, "dano base: 6 - 6 = 1 (empate vira dano mínimo)")
	_check(BattleManager.base_damage(7, 4) == 3, "dano base: 7 - 4 = 3 (Kaedron x Varkhan)")
	_check(BattleManager.base_damage(2, 99) == 1 and BattleManager.base_damage(5, 5) == 1
		and BattleManager.base_damage(1, 1) == 1, "dano mínimo nunca inferior a 1")
	_check(BattleManager.defended_damage(3) == 1 and BattleManager.defended_damage(4) == 2
		and BattleManager.defended_damage(5) == 2, "defesa reduz 50% arredondando para baixo")
	_check(BattleManager.defended_damage(1) == 1 and BattleManager.defended_damage(2) == 1,
		"dano defendido também respeita o mínimo 1")

	var attacker: BattleMonster = _battle_monster(MonsterCatalog.VARKHAN_ID)
	var defender: BattleMonster = _battle_monster(MonsterCatalog.KAEDRON_ID)
	_check(BattleManager.attack_damage(attacker, defender) == 3, "attack_damage sem defesa = 3")
	defender.defending = true
	_check(BattleManager.attack_damage(attacker, defender) == 1 and defender.defending,
		"attack_damage com defesa = 1 e não consome o efeito (quem consome é a resolução)")
	_check(BattleManager.attack_damage(null, defender) == 0, "attack_damage com atacante nulo = 0")

	var manager := _make_manager(MonsterCatalog.VARKHAN_ID, MonsterCatalog.KAEDRON_ID)
	var result: Dictionary = manager.player_attack()
	_check(result.get("performed", false) and result.get("action", &"") == BattleManager.ACTION_ATTACK
		and result.get("damage", 0) == 3 and not result.get("defended", true),
		"ataque do jogador: 3 de dano em Kaedron")
	_check(result.get("target_hp_before", 0) == 26 and result.get("target_hp_after", 0) == 23
		and manager.get_opponent().hp == 23 and manager.get_player().hp == 20,
		"HP do adversário atualizado (26 -> 23) e do jogador intacto")
	var messages: Array = result.get("messages", [])
	_check(messages.size() == 1 and String(messages[0]).contains("Varkhan ataca Kaedron")
		and String(messages[0]).contains("3 de dano"),
		"mensagem informa quem atacou, quem recebeu e o dano causado")
	_check(manager.get_log()[manager.get_log().size() - 1] == String(messages[0]),
		"mensagem do ataque entra no histórico da batalha")

	# Dano minimo dentro de uma batalha real: Nerith (ATQ 6) x Kaedron (DEF 6).
	var min_manager := _make_manager(MonsterCatalog.NERITH_ID, MonsterCatalog.KAEDRON_ID)
	var min_result: Dictionary = min_manager.player_attack()
	_check(min_result.get("performed", false) and min_result.get("damage", 0) == 1
		and min_manager.get_opponent().hp == 25,
		"ataque com ataque igual a defesa causa 1 de dano (26 -> 25)")

func _check_defense_effect() -> void:
	var manager := _make_manager(MonsterCatalog.VARKHAN_ID, MonsterCatalog.KAEDRON_ID)
	var defend_result: Dictionary = manager.player_defend()
	_check(defend_result.get("performed", false) and defend_result.get("action", &"") == BattleManager.ACTION_DEFEND
		and defend_result.get("damage", -1) == 0,
		"Defender é aceito no turno do jogador e não causa dano")
	_check(manager.get_player().defending and manager.get_player().hp == 20
		and manager.get_opponent().hp == 26,
		"Defender ativa o efeito, não recupera vida e não fere o adversário")
	var defend_messages: Array = defend_result.get("messages", [])
	_check(defend_messages.size() == 1 and String(defend_messages[0]).contains("Varkhan está se defendendo")
		and String(defend_messages[0]).contains("50%"),
		"mensagem informa que o monstro está se defendendo")
	_check(manager.get_current_side() == BattleManager.SIDE_OPPONENT,
		"após Defender o turno passa ao adversário")

	# Adversario ataca com o efeito ativo: 3 de dano base viram 1 (50% para baixo).
	var enemy_result: Dictionary = manager.enemy_take_turn()
	_check(enemy_result.get("performed", false) and enemy_result.get("action", &"") == BattleManager.ACTION_ATTACK
		and enemy_result.get("damage", 0) == 1 and enemy_result.get("defended", false),
		"ataque contra defensor: 3 de dano base reduzidos para 1 (50%)")
	_check(manager.get_player().hp == 19 and manager.get_player().hp != 20
		and enemy_result.get("target_hp_before", 0) == 20 and enemy_result.get("target_hp_after", 0) == 19,
		"HP do defensor cai de 20 para 19 (defesa não cura)")
	_check(not manager.get_player().defending, "efeito de defesa consumido pelo primeiro ataque recebido")
	var enemy_messages: Array = enemy_result.get("messages", [])
	_check(enemy_messages.size() == 2 and String(enemy_messages[0]).contains("estava se defendendo")
		and String(enemy_messages[0]).contains("dano reduzido em 50%")
		and String(enemy_messages[1]).contains("Kaedron ataca Varkhan")
		and String(enemy_messages[1]).contains("1 de dano"),
		"mensagens do ataque defendido mostram a redução e o dano final")

	# Na rodada seguinte, sem defesa ativa, o ataque volta a causar o dano cheio.
	_check(manager.player_attack().get("performed", false), "jogador volta a atacar no seu turno")
	var full_hit: Dictionary = manager.enemy_take_turn()
	_check(not full_hit.get("defended", true) and full_hit.get("damage", 0) == 3
		and manager.get_player().hp == 16,
		"defesa não persiste: segundo ataque causa 3 de dano (19 -> 16)")

	# Nao acumular: defesa repetida continua uma unica reducao de 50%.
	var stack_manager := _make_manager(MonsterCatalog.VARKHAN_ID, MonsterCatalog.KAEDRON_ID)
	stack_manager.player_defend()
	stack_manager.get_opponent().hp = 5
	var ai_defend: Dictionary = stack_manager.enemy_take_turn()
	_check(ai_defend.get("performed", false) and ai_defend.get("action", &"") == BattleManager.ACTION_DEFEND
		and stack_manager.get_opponent().defending and stack_manager.get_player().hp == 20,
		"adversário com vida baixa escolhe Defender (sem causar dano)")
	_check(stack_manager.get_player().defending, "jogador continua com defesa ativa após o turno do adversário")
	var stack_result: Dictionary = stack_manager.player_defend()
	_check(stack_result.get("performed", false) and stack_manager.get_player().defending
		and String((stack_result.get("messages", []) as Array)[0]).contains("não acumula"),
		"Defender novamente não acumula efeitos (mensagem avisa)")
	var no_repeat: Dictionary = stack_manager.enemy_take_turn()
	_check(no_repeat.get("action", &"") == BattleManager.ACTION_ATTACK and no_repeat.get("damage", 0) == 1
		and no_repeat.get("defended", false) and stack_manager.get_player().hp == 19
		and not stack_manager.get_player().defending,
		"adversário não repete Defender e o dano reduzido é apenas 50% (3 -> 1), consumindo o efeito")

func _check_turn_alternation_and_blocking() -> void:
	_check(not BattleManager.new().player_attack().get("performed", true),
		"jogador não age em batalha não iniciada")
	var manager := _make_manager(MonsterCatalog.VARKHAN_ID, MonsterCatalog.KAEDRON_ID)
	var turn_events: Array = []
	var finished_events: Array = []
	manager.turn_changed.connect(func(actor): turn_events.append(actor))
	manager.battle_finished.connect(func(outcome): finished_events.append(outcome))
	# Turno do jogador: ataca e passa para o adversario.
	_check(manager.player_attack().get("performed", false), "jogador age no seu turno")
	_check(manager.get_current_side() == BattleManager.SIDE_OPPONENT and manager.is_enemy_turn()
		and not manager.is_player_turn(), "turno passa ao adversário após a ação do jogador")
	_check(turn_events.size() == 1 and turn_events[0] == manager.get_opponent(),
		"sinal turn_changed emitido para o adversário")
	# Bloqueio fora do turno.
	var hp_before: int = manager.get_opponent().hp
	var early_attack: Dictionary = manager.player_attack()
	var early_defend: Dictionary = manager.player_defend()
	_check(not early_attack.get("performed", true) and early_attack.get("reason", &"") == &"not_your_turn"
		and not early_defend.get("performed", true) and early_defend.get("reason", &"") == &"not_your_turn",
		"ações do jogador bloqueadas no turno do adversário")
	_check(manager.get_opponent().hp == hp_before and manager.get_turn_count() == 1
		and manager.get_player().hp == 20 and not manager.get_player().defending,
		"tentativas fora do turno não alteram a batalha")
	# Adversario age automaticamente e devolve o turno.
	var enemy_result: Dictionary = manager.enemy_take_turn()
	_check(enemy_result.get("performed", false) and manager.get_current_side() == BattleManager.SIDE_PLAYER
		and manager.is_player_turn() and not manager.is_enemy_turn(),
		"adversário age e o turno volta ao jogador")
	_check(turn_events.size() == 2 and turn_events[1] == manager.get_player() and manager.get_turn_count() == 2,
		"turnos alternam um a um (2 ações executadas)")
	# Adversario nao age no turno do jogador.
	var early_enemy: Dictionary = manager.enemy_take_turn()
	_check(not early_enemy.get("performed", true) and early_enemy.get("reason", &"") == &"not_your_turn"
		and manager.get_turn_count() == 2,
		"turno automático do adversário bloqueado no turno do jogador")
	# Acao invalida e lado invalido.
	var invalid_action: Dictionary = manager.perform_action(BattleManager.SIDE_PLAYER, &"flee")
	var invalid_side: Dictionary = manager.perform_action(&"terceiro", BattleManager.ACTION_ATTACK)
	_check(not invalid_action.get("performed", true) and invalid_action.get("reason", &"") == &"invalid_action"
		and not invalid_side.get("performed", true) and invalid_side.get("reason", &"") == &"invalid_side"
		and manager.get_turn_count() == 2,
		"ações e lados inválidos são recusados sem gastar turno")
	# Jogador age de novo: Defender tambem passa o turno.
	_check(manager.player_defend().get("performed", false)
		and manager.get_current_side() == BattleManager.SIDE_OPPONENT,
		"jogador volta a agir e Defender também passa o turno")
	_check(finished_events.is_empty(), "battle_finished não é emitido com a batalha em andamento")


func _check_ai_behavior() -> void:
	var ai_monster: BattleMonster = _battle_monster(MonsterCatalog.KAEDRON_ID)
	var player: BattleMonster = _battle_monster(MonsterCatalog.VARKHAN_ID)
	_check(BattleAI.choose_action(ai_monster, player) == BattleManager.ACTION_ATTACK,
		"IA prioriza Atacar com vida cheia")
	var deterministic := true
	for i in 5:
		if BattleAI.choose_action(ai_monster, player) != BattleManager.ACTION_ATTACK:
			deterministic = false
	_check(deterministic, "IA é determinística (mesmo estado, mesma ação)")
	# Limite: 35% de 26 = 9.1 -> vida 9 defende; vida 10 ataca.
	ai_monster.hp = 10
	_check(ai_monster.get_hp_ratio() > BattleAI.DEFEND_HP_RATIO
		and BattleAI.choose_action(ai_monster, player) == BattleManager.ACTION_ATTACK,
		"IA acima do limite de vida continua atacando (10/26)")
	ai_monster.hp = 9
	_check(ai_monster.get_hp_ratio() <= BattleAI.DEFEND_HP_RATIO
		and BattleAI.choose_action(ai_monster, player) == BattleManager.ACTION_DEFEND,
		"IA com vida baixa escolhe Defender (9/26)")
	ai_monster.defending = true
	_check(BattleAI.choose_action(ai_monster, player) == BattleManager.ACTION_ATTACK,
		"IA não repete Defender enquanto o efeito está ativo")
	ai_monster.defending = false
	ai_monster.last_action = BattleManager.ACTION_DEFEND
	_check(BattleAI.choose_action(ai_monster, player) == BattleManager.ACTION_ATTACK,
		"IA não repete Defender em turnos seguidos (alterna com ataque)")
	ai_monster.last_action = &""
	ai_monster.hp = 0
	_check(BattleAI.choose_action(ai_monster, player) == &"",
		"IA não escolhe ação para monstro derrotado")
	_check(BattleAI.choose_action(null, player) == &"" and BattleAI.choose_action(player, null) == &"",
		"IA não escolhe ação sem combatentes")

	# Comportamento real na batalha: vida cheia -> ataca; vida baixa -> defende.
	var manager := _make_manager(MonsterCatalog.VARKHAN_ID, MonsterCatalog.KAEDRON_ID)
	manager.player_attack()
	var attack_turn: Dictionary = manager.enemy_take_turn()
	_check(attack_turn.get("action", &"") == BattleManager.ACTION_ATTACK and attack_turn.get("damage", 0) == 3
		and manager.get_player().hp == 17,
		"adversário com vida cheia ataca automaticamente (Varkhan 20 -> 17)")
	manager.player_attack()
	manager.get_opponent().hp = 9
	var defend_turn: Dictionary = manager.enemy_take_turn()
	_check(defend_turn.get("action", &"") == BattleManager.ACTION_DEFEND and manager.get_opponent().defending
		and manager.get_player().hp == 17,
		"adversário com vida baixa (9/26) defende automaticamente sem causar dano")
	var hit_defended: Dictionary = manager.player_attack()
	_check(hit_defended.get("damage", 0) == 1 and hit_defended.get("defended", false)
		and manager.get_opponent().hp == 8 and not manager.get_opponent().defending,
		"ataque do jogador contra adversário defendendo causa dano reduzido e consome a defesa")
	_check(manager.get_turn_count() == 5, "cada ação (jogador ou adversário) conta um turno")

func _check_victory_and_defeat() -> void:
	var manager := _make_manager(MonsterCatalog.VARKHAN_ID, MonsterCatalog.KAEDRON_ID)
	var finished_events: Array = []
	manager.battle_finished.connect(func(outcome): finished_events.append(outcome))
	manager.player_attack()
	manager.enemy_take_turn()
	manager.get_opponent().hp = 2
	var lethal: Dictionary = manager.player_attack()
	_check(lethal.get("performed", false) and lethal.get("battle_over", false)
		and manager.get_outcome() == BattleManager.Outcome.PLAYER_VICTORY and manager.is_finished(),
		"vitória: ataque que zera o HP do adversário encerra a batalha")
	_check(manager.get_opponent().hp == 0 and lethal.get("target_hp_after", -1) == 0
		and manager.get_winner() == manager.get_player()
		and manager.get_winner_side() == BattleManager.SIDE_PLAYER,
		"vitória do jogador: adversário em HP 0 e vencedor registrado")
	_check(finished_events.size() == 1 and finished_events[0] == BattleManager.Outcome.PLAYER_VICTORY,
		"battle_finished emitido uma vez com PLAYER_VICTORY")
	var victory_messages: Array = lethal.get("messages", [])
	_check(victory_messages.size() >= 2
		and String(victory_messages[victory_messages.size() - 2]).contains("derrotado")
		and String(victory_messages[victory_messages.size() - 1]).contains("Vitória"),
		"mensagens informam a derrota do adversário e a vitória do jogador")
	var turns_at_end: int = manager.get_turn_count()
	var log_size: int = manager.get_log().size()
	_check(not manager.is_player_turn() and not manager.is_enemy_turn()
		and not manager.can_act(BattleManager.SIDE_PLAYER) and not manager.can_act(BattleManager.SIDE_OPPONENT),
		"após o fim nenhum lado pode agir")
	var late_attack: Dictionary = manager.player_attack()
	var late_defend: Dictionary = manager.player_defend()
	var late_enemy: Dictionary = manager.enemy_take_turn()
	_check(not late_attack.get("performed", true) and late_attack.get("reason", &"") == &"battle_over"
		and not late_defend.get("performed", true) and late_defend.get("reason", &"") == &"battle_over"
		and not late_enemy.get("performed", true) and late_enemy.get("reason", &"") == &"battle_over",
		"ações após o fim são bloqueadas (battle_over)")
	_check(manager.get_turn_count() == turns_at_end and manager.get_log().size() == log_size
		and manager.get_player().hp == 17 and manager.get_opponent().hp == 0 and finished_events.size() == 1,
		"ações tardias não alteram nada nem reemitem battle_finished")

	# Derrota: Kaedron zera o HP de Varkhan.
	var defeat_manager := _make_manager(MonsterCatalog.VARKHAN_ID, MonsterCatalog.KAEDRON_ID)
	var defeat_events: Array = []
	defeat_manager.battle_finished.connect(func(outcome): defeat_events.append(outcome))
	defeat_manager.player_attack()
	defeat_manager.get_player().hp = 2
	var lethal_enemy: Dictionary = defeat_manager.enemy_take_turn()
	_check(lethal_enemy.get("performed", false)
		and defeat_manager.get_outcome() == BattleManager.Outcome.PLAYER_DEFEAT
		and defeat_manager.is_finished(),
		"derrota: ataque do adversário que zera o HP do jogador encerra a batalha")
	_check(defeat_manager.get_player().hp == 0 and lethal_enemy.get("target_hp_after", -1) == 0
		and defeat_manager.get_winner() == defeat_manager.get_opponent()
		and defeat_manager.get_winner_side() == BattleManager.SIDE_OPPONENT,
		"derrota do jogador: HP 0 e adversário vencedor")
	_check(defeat_events.size() == 1 and defeat_events[0] == BattleManager.Outcome.PLAYER_DEFEAT,
		"battle_finished emitido uma vez com PLAYER_DEFEAT")
	var defeat_messages: Array = lethal_enemy.get("messages", [])
	_check(defeat_messages.size() >= 2
		and String(defeat_messages[defeat_messages.size() - 2]).contains("derrotado")
		and String(defeat_messages[defeat_messages.size() - 1]).contains("Derrota"),
		"mensagens informam a derrota do jogador")
	var defeat_turns: int = defeat_manager.get_turn_count()
	_check(not defeat_manager.player_attack().get("performed", true)
		and not defeat_manager.player_defend().get("performed", true)
		and not defeat_manager.enemy_take_turn().get("performed", true)
		and defeat_manager.get_turn_count() == defeat_turns and defeat_manager.get_player().hp == 0,
		"após a derrota nenhuma ação é aceita e o HP permanece 0")
	_check(not defeat_manager.is_player_turn() and not defeat_manager.is_enemy_turn(),
		"derrota encerra os turnos imediatamente")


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
			and monster.description == entry["description"]
			and monster.sprite == entry["sprite"])
		var stats_ok: bool = (monster.base_hp == entry["base_hp"]
			and monster.base_attack == entry["base_attack"]
			and monster.base_defense == entry["base_defense"]
			and monster.base_speed == entry["base_speed"])
		if not meta_ok or not stats_ok:
			all_ok = false
	_check(all_ok, "dados originais do catálogo (recursos, nomes e atributos) permanecem intactos")
	_check(MonsterCatalog.get_all().size() == _catalog_snapshot.size(),
		"catálogo continua com os mesmos monstros cadastrados")

func _check_battle_scene_ui() -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.VARKHAN_ID)
	var packed: PackedScene = load(BATTLE_SCENE_PATH) as PackedScene
	_check(packed != null, "battle_scene.tscn carregada")
	if packed == null:
		return
	var battle = packed.instantiate()
	battle.set_action_delay(0.05)
	root.add_child(battle)
	await _wait_frames(2)
	var manager: BattleManager = battle.get_manager()
	_check(manager != null and manager.has_started(), "cena de batalha inicia ao carregar")
	_check(manager.get_player() != null and manager.get_player().monster_id == MonsterCatalog.VARKHAN_ID
		and manager.get_player().display_name == "Varkhan",
		"monstro do jogador vem de GameState (Varkhan)")
	_check(manager.get_opponent() != null and manager.get_opponent().monster_id == MonsterCatalog.KAEDRON_ID
		and manager.get_opponent().display_name == "Kaedron",
		"adversário controlado do catálogo (Kaedron)")
	var enemy_sprite := battle.get_node_or_null("EnemyPanel/EnemySprite") as TextureRect
	var enemy_name := battle.get_node_or_null("EnemyPanel/EnemyName") as Label
	var enemy_element := battle.get_node_or_null("EnemyPanel/EnemyElement") as Label
	var enemy_bar := battle.get_node_or_null("EnemyPanel/EnemyHpBar") as ProgressBar
	var enemy_hp_label := battle.get_node_or_null("EnemyPanel/EnemyHpLabel") as Label
	var player_sprite := battle.get_node_or_null("PlayerPanel/PlayerSprite") as TextureRect
	var player_name := battle.get_node_or_null("PlayerPanel/PlayerName") as Label
	var player_element := battle.get_node_or_null("PlayerPanel/PlayerElement") as Label
	var player_bar := battle.get_node_or_null("PlayerPanel/PlayerHpBar") as ProgressBar
	var player_hp_label := battle.get_node_or_null("PlayerPanel/PlayerHpLabel") as Label
	var message_label := battle.get_node_or_null("LogPanel/MessageLabel") as Label
	var turn_label := battle.get_node_or_null("LogPanel/TurnLabel") as Label
	var attack_button := battle.get_node_or_null("ActionPanel/AttackButton") as Button
	var defend_button := battle.get_node_or_null("ActionPanel/FleeButton") as Button
	var result_label := battle.get_node_or_null("ActionPanel/ResultLabel") as Label
	var return_button := battle.get_node_or_null("ActionPanel/ReturnButton") as Button
	_check(enemy_sprite != null and enemy_name != null and enemy_element != null and enemy_bar != null
		and enemy_hp_label != null and player_sprite != null and player_name != null
		and player_element != null and player_bar != null and player_hp_label != null,
		"área superior e inferior com sprite, nome, elemento, barra e HP")
	_check(message_label != null and turn_label != null and attack_button != null
		and defend_button != null and result_label != null and return_button != null,
		"área de mensagens e área de ações presentes")
	if (enemy_sprite == null or enemy_name == null or enemy_element == null or enemy_bar == null
			or enemy_hp_label == null or player_sprite == null or player_name == null
			or player_element == null or player_bar == null or player_hp_label == null
			or message_label == null or turn_label == null or attack_button == null
			or defend_button == null or result_label == null or return_button == null):
		battle.queue_free()
		return
	var ember_data: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.VARKHAN_ID)
	var critter_data: MonsterData = MonsterCatalog.get_monster(MonsterCatalog.KAEDRON_ID)
	_check(enemy_sprite.texture == critter_data.sprite and player_sprite.texture == ember_data.sprite,
		"sprites dos monstros usam os assets do catálogo")
	_check(enemy_name.text == "Kaedron" and enemy_element.text == "Normal"
		and player_name.text == "Varkhan" and player_element.text == "Fogo",
		"nomes e elementos exibidos nas duas áreas")
	_check(is_equal_approx(enemy_bar.max_value, 26.0) and is_equal_approx(enemy_bar.value, 26.0)
		and is_equal_approx(player_bar.max_value, 20.0) and is_equal_approx(player_bar.value, 20.0),
		"barras de vida começam cheias (26/26 e 20/20)")
	_check(enemy_hp_label.text == "HP 26/26" and player_hp_label.text == "HP 20/20",
		"valores de HP atual e máximo exibidos")
	_check(attack_button.visible and defend_button.visible and not attack_button.disabled
		and not defend_button.disabled and attack_button.text == "Ataque"
		and defend_button.text == "Fugir",
		"comandos Ataque e Fugir visíveis e habilitados no turno do jogador")
	_check(not result_label.visible and not return_button.visible,
		"resultado e retorno ocultos durante a batalha")
	_check(turn_label.text == "Sua vez: Varkhan", "rótulo de turno indica o jogador")
	_check(message_label.text.contains("Batalha iniciada") and message_label.text.contains("Varkhan começa"),
		"mensagens iniciais da batalha exibidas")

	# Atacar: dano atualiza HP/barra/mensagens e o adversario responde sozinho.
	attack_button.pressed.emit()
	_check(manager.get_turn_count() == 1 and manager.get_opponent().hp == 23,
		"clicar em Atacar executa o ataque uma única vez (26 -> 23)")
	_check(battle.is_resolving() and attack_button.disabled and defend_button.disabled,
		"durante a resolução os botões ficam desabilitados")
	attack_button.pressed.emit()
	battle.call("_request_player_action", BattleManager.ACTION_DEFEND)
	_check(manager.get_turn_count() == 1 and manager.get_opponent().hp == 23,
		"cliques repetidos durante a resolução são ignorados")
	_check(enemy_hp_label.text == "HP 23/26" and is_equal_approx(enemy_bar.value, 23.0),
		"barra e valor de HP do adversário atualizados após o ataque")
	_check(manager.get_current_side() == BattleManager.SIDE_OPPONENT,
		"turno passa ao adversário após o ataque do jogador")
	_check(turn_label.text == "Vez do adversário: Kaedron", "rótulo indica o turno do adversário")
	var idle: bool = await _wait_until_idle(battle)
	_check(idle, "adversário executa o turno automaticamente")
	_check(manager.get_current_side() == BattleManager.SIDE_PLAYER and manager.get_player().hp == 17,
		"turno volta ao jogador com o dano do adversário aplicado (20 -> 17)")
	_check(player_hp_label.text == "HP 17/20" and is_equal_approx(player_bar.value, 17.0),
		"barra e valor de HP do jogador atualizados")
	_check(not attack_button.disabled and not defend_button.disabled,
		"botões reabilitados no turno do jogador")
	_check(message_label.text.contains("Varkhan ataca Kaedron")
		and message_label.text.contains("Kaedron ataca Varkhan"),
		"mensagens do turno informam os dois ataques e os danos")
	_check(turn_label.text == "Sua vez: Varkhan", "rótulo volta a indicar o jogador")
	# Defender: mensagem de defesa, dano reduzido e efeito consumido.
	battle.call("_request_player_action", BattleManager.ACTION_DEFEND)
	_check(manager.get_player().defending and manager.get_turn_count() == 3,
		"botão Defender ativa a defesa no turno do jogador")
	_check(battle.is_resolving() and attack_button.disabled and defend_button.disabled,
		"botões continuam bloqueados durante a defesa e o turno do adversário")
	_check(message_label.text.contains("Varkhan está se defendendo"),
		"mensagem informa que o monstro está se defendendo")
	var idle_defend: bool = await _wait_until_idle(battle)
	_check(idle_defend and manager.get_player().hp == 16,
		"defesa reduz o ataque seguinte em 50% (3 -> 1; HP 17 -> 16)")
	_check(not manager.get_player().defending and manager.get_turn_count() == 4,
		"efeito de defesa consumido no único ataque recebido")
	_check(player_hp_label.text == "HP 16/20" and is_equal_approx(player_bar.value, 16.0),
		"barra e valor de HP refletem o dano reduzido")
	_check(message_label.text.contains("dano reduzido em 50%"),
		"mensagem informa a redução do dano pela defesa")
	_check(not attack_button.disabled and not defend_button.disabled,
		"botões reabilitados após o turno do adversário")

	# Vitoria: zera o HP do adversario e encerra a batalha.
	manager.get_opponent().take_damage(manager.get_opponent().hp - 1)
	var turns_before: int = manager.get_turn_count()
	attack_button.pressed.emit()
	_check(manager.is_finished() and manager.get_outcome() == BattleManager.Outcome.PLAYER_VICTORY
		and manager.get_turn_count() == turns_before + 1,
		"golpe que zera o HP encerra a batalha imediatamente na vitória")
	_check(manager.get_opponent().hp == 0 and not battle.is_resolving(),
		"adversário derrotado com HP 0 e sem turno pendente")
	_check(attack_button.disabled and defend_button.disabled,
		"ações bloqueadas após o fim da batalha")
	_check(return_button.visible and not return_button.disabled and return_button.text == "Voltar",
		"opção de retornar aparece ao fim da batalha")
	_check(result_label.visible and result_label.text.contains("Vitória")
		and result_label.text.contains("Varkhan"),
		"mensagem de vitória exibida na interface")
	_check(enemy_hp_label.text == "HP 0/26" and is_equal_approx(enemy_bar.value, 0.0),
		"barra e valor de HP do adversário zerados")
	_check(turn_label.text == "Batalha encerrada", "rótulo indica batalha encerrada")
	_check(message_label.text.contains("Kaedron foi derrotado")
		and message_label.text.contains("Vitória"),
		"mensagens informam a derrota do adversário e a vitória")
	attack_button.pressed.emit()
	battle.call("_request_player_action", BattleManager.ACTION_DEFEND)
	_check(manager.get_turn_count() == turns_before + 1,
		"cliques após o fim não executam novas ações")
	var returned: Array = []
	battle.return_requested.connect(func(outcome): returned.append(outcome))
	return_button.pressed.emit()
	_check(returned.size() == 1 and int(returned[0]) == BattleManager.Outcome.PLAYER_VICTORY,
		"botão Voltar emite return_requested com o resultado")
	_check(not battle.visible, "batalha fecha ao clicar em Voltar")
	battle.queue_free()
	await _wait_frames(2)
	# Segunda batalha: adversario mais rapido comeca e vence (derrota do jogador).
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.SYLVARN_ID)
	var slow_battle = packed.instantiate()
	slow_battle.set("opponent_id", MonsterCatalog.NERITH_ID)
	# Folga para a maquina ocupada: com 0.05 s o adversario ja' tinha agido antes
	# das verificacoes quando a suite roda em paralelo.
	slow_battle.set_action_delay(0.5)
	root.add_child(slow_battle)
	await _wait_frames(2)
	var slow_manager: BattleManager = slow_battle.get_manager()
	_check(slow_manager.get_player().monster_id == MonsterCatalog.SYLVARN_ID
		and slow_manager.get_opponent().monster_id == MonsterCatalog.NERITH_ID,
		"segunda batalha usa Sylvarn (GameState) x Nerith (adversário configurado)")
	_check(slow_manager.is_enemy_turn() and not slow_manager.is_player_turn(),
		"adversário mais rápido começa a batalha na interface")
	var slow_attack := slow_battle.get_node("ActionPanel/AttackButton") as Button
	var slow_defend := slow_battle.get_node("ActionPanel/FleeButton") as Button
	var slow_result := slow_battle.get_node("ActionPanel/ResultLabel") as Label
	var slow_return := slow_battle.get_node("ActionPanel/ReturnButton") as Button
	var slow_turn_label := slow_battle.get_node("LogPanel/TurnLabel") as Label
	var slow_player_hp := slow_battle.get_node("PlayerPanel/PlayerHpLabel") as Label
	_check(slow_attack.disabled and slow_defend.disabled
		and slow_turn_label.text == "Vez do adversário: Nerith",
		"botões bloqueados antes do primeiro turno do jogador")
	slow_attack.pressed.emit()
	_check(slow_manager.get_turn_count() == 0, "clique antes do turno do jogador é ignorado")
	var slow_idle: bool = await _wait_until_idle(slow_battle)
	_check(slow_idle and slow_manager.is_player_turn() and slow_manager.get_player().hp == 23,
		"adversário age sozinho no início (Sylvarn 24 -> 23) e devolve o turno")
	_check(slow_player_hp.text == "HP 23/24" and not slow_attack.disabled,
		"interface atualizada e ações liberadas no turno do jogador")
	# Derrota: HP do jogador chega a zero no ataque do adversario.
	slow_manager.get_player().take_damage(slow_manager.get_player().hp - 1)
	slow_attack.pressed.emit()
	_check(slow_battle.is_resolving() and slow_manager.get_player().hp == 1
		and slow_manager.is_enemy_turn() and slow_manager.get_turn_count() == 2,
		"ataque do jogador passa o turno ao adversário com o jogador em 1 de HP")
	var defeat_idle: bool = await _wait_until_idle(slow_battle)
	_check(defeat_idle and slow_manager.is_finished()
		and slow_manager.get_outcome() == BattleManager.Outcome.PLAYER_DEFEAT
		and slow_manager.get_winner_side() == BattleManager.SIDE_OPPONENT,
		"derrota: ataque do adversário zera o HP do jogador e encerra a batalha")
	_check(slow_manager.get_player().hp == 0 and slow_manager.get_turn_count() == 3,
		"derrota encerra os turnos imediatamente (jogador em HP 0)")
	_check(slow_result.visible and slow_result.text.contains("Derrota")
		and slow_result.text.contains("Sylvarn"),
		"mensagem de derrota exibida na interface")
	_check(slow_return.visible and slow_attack.disabled and slow_defend.disabled,
		"ações bloqueadas e opção de retorno disponível na derrota")
	_check(slow_turn_label.text == "Batalha encerrada", "rótulo indica batalha encerrada na derrota")
	slow_attack.pressed.emit()
	_check(slow_manager.get_turn_count() == 3, "cliques após a derrota não executam ações")
	slow_battle.queue_free()
	await _wait_frames(2)

	# Sem monstro confirmado em GameState a cena nao inicia a batalha.
	GameState.clear_selection()
	var empty_battle = packed.instantiate()
	root.add_child(empty_battle)
	await _wait_frames(2)
	var empty_manager: BattleManager = empty_battle.get_manager()
	_check(not empty_manager.has_started() and not empty_battle.is_battle_over(),
		"sem escolha em GameState a batalha não inicia")
	_check(empty_battle.get_node("ActionPanel/AttackButton").disabled
		and empty_battle.get_node("ActionPanel/FleeButton").disabled
		and not empty_battle.get_node("ActionPanel/ReturnButton").visible
		and not empty_battle.get_node("ActionPanel/ResultLabel").visible,
		"ações bloqueadas quando a batalha não pode iniciar")
	_check(String(empty_battle.get_error_message()).contains("Nenhum Lumon escolhido")
		and empty_battle.get_node("LogPanel/MessageLabel").text.contains("Nenhum Lumon escolhido"),
		"aviso explica que falta a escolha inicial")
	empty_battle.queue_free()
	await _wait_frames(2)

func _check_battle_test_scene() -> void:
	GameState.clear_selection()
	var packed: PackedScene = load(BATTLE_TEST_SCENE_PATH) as PackedScene
	_check(packed != null, "battle_test.tscn carregada (acesso temporario de teste)")
	if packed == null:
		return
	var hub = packed.instantiate()
	root.add_child(hub)
	await _wait_frames(2)
	_check(GameState.is_selection_confirmed()
		and GameState.get_selected_monster_id() == MonsterCatalog.VARKHAN_ID,
		"cena de teste registra escolha controlada só quando não há escolha")
	var info := hub.get_node_or_null("Frame/InfoLabel") as Label
	_check(info != null and info.text.contains("Varkhan") and info.text.contains("Kaedron"),
		"hub do teste mostra monstro do jogador e adversário")
	var start_button := hub.get_node_or_null("Frame/StartButton") as Button
	_check(start_button != null and start_button.visible and not start_button.disabled,
		"botão Iniciar batalha disponível no teste")
	if start_button == null:
		hub.queue_free()
		return
	start_button.pressed.emit()
	await _wait_frames(2)
	var battle = hub.get_battle()
	_check(battle != null and battle.get_manager().has_started(),
		"cena de teste abre a batalha isolada")
	if battle != null:
		_check(battle.get_manager().get_player().monster_id == MonsterCatalog.VARKHAN_ID
			and battle.get_manager().get_opponent().monster_id == MonsterCatalog.KAEDRON_ID,
			"batalha de teste usa o monstro de GameState e o adversário controlado")
		battle.set_action_delay(0.02)
		battle.get_manager().get_opponent().take_damage(battle.get_manager().get_opponent().hp - 1)
		var attack_button := battle.get_node("ActionPanel/AttackButton") as Button
		attack_button.pressed.emit()
		await _wait_frames(2)
		_check(battle.get_manager().is_finished(), "batalha de teste chega ao resultado")
		var return_button := battle.get_node("ActionPanel/ReturnButton") as Button
		_check(return_button.visible, "batalha de teste oferece a opção de retornar")
		return_button.pressed.emit()
		await _wait_frames(3)
		_check(hub.get_battle() == null, "Voltar encerra a batalha de teste")
		var frame := hub.get_node_or_null("Frame") as Control
		_check(frame != null and frame.visible, "hub do teste reaparece após a batalha")
	hub.queue_free()
	await _wait_frames(2)

	# Com escolha ja confirmada, a cena de teste respeita a escolha real.
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.NERITH_ID)
	var hub2 = packed.instantiate()
	root.add_child(hub2)
	await _wait_frames(2)
	_check(GameState.get_selected_monster_id() == MonsterCatalog.NERITH_ID,
		"cena de teste respeita escolha já confirmada em GameState")
	var info2 := hub2.get_node_or_null("Frame/InfoLabel") as Label
	_check(info2 != null and info2.text.contains("Nerith"),
		"hub do teste mostra a escolha real (Nerith)")
	hub2.queue_free()
	await _wait_frames(2)

func _check_world_state_untouched() -> void:
	GameState.clear_selection()
	GameState.confirm_monster_selection(MonsterCatalog.NERITH_ID)
	var main_scene: PackedScene = load(MAIN_SCENE_PATH) as PackedScene
	_check(main_scene != null, "cena principal carregada para o teste de estado")
	if main_scene == null:
		return
	# Desde o menu principal, o jogo abre em main_menu.tscn, e "Novo jogo" /
	# "Continuar" levam a main.tscn (GAME_SCENE_PATH de main_menu.gd).
	var boot_scene := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	var menu_consts: Dictionary = (load("res://scripts/ui/main_menu.gd") as Script).get_script_constant_map()
	_check(boot_scene.ends_with("scenes/main.tscn") or (boot_scene.ends_with("scenes/ui/main_menu.tscn")
			and String(menu_consts.get("GAME_SCENE_PATH", "")).ends_with("scenes/main.tscn")),
		"cena principal do jogo continua sendo main.tscn (direto ou pelo menu principal)")
	_main = main_scene.instantiate()
	root.add_child(_main)
	await _wait_physics(6)
	_inventory = _main.get_node_or_null("Inventory") as Inventory
	_economy = _main.get_node_or_null("Economy") as Economy
	var regions := _main.get_node_or_null("Regions") as RegionManager
	_check(_inventory != null and _economy != null and regions != null,
		"Inventory, Economy e Regions presentes em main.tscn")
	if _inventory == null or _economy == null or regions == null:
		return
	var ui = _main.get_node_or_null("GameUI")
	_check(ui != null and not ui.is_monster_selection_open(),
		"main carrega com escolha confirmada (sem seleção aberta)")
	_check(_main.get_node_or_null("GameUI/Battle") == null
		and _main.find_child("BattleScene", true, false) == null
		and not ui.has_method("open_battle"),
		"nenhuma cena/canal de batalha permanente na interface principal")
	var farm := regions.get_instance(RegionCatalog.FARM_ID)
	_farm_field = farm.get_node_or_null("FarmingField") if farm != null else null
	TestFarmFixture.seed_legacy_grid(_farm_field)
	# Esta etapa planta direto pelo lote; as sementes da fixture nao entram na conta da mochila.
	if _farm_field != null and _inventory != null:
		_inventory.remove_item(ItemData.CARROT_SEEDS, _inventory.get_count(ItemData.CARROT_SEEDS))
	_check(_farm_field != null, "FarmingField presente na fazenda")
	if _farm_field == null:
		return
	var plot_a = _farm_field.get_plot_at(FARM_PLOT_CELL)
	var plot_b = _farm_field.get_plot_at(FARM_PLOT2_CELL)
	_check(plot_a != null and plot_b != null, "lotes de referência da fazenda encontrados")
	if plot_a != null:
		plot_a.set_process(false)
		plot_a.prepare()
		plot_a.plant()
		plot_a.water()
	if plot_b != null:
		plot_b.set_process(false)
		plot_b.prepare()
	_inventory.add_item(ItemData.CARROT, 3)
	_economy.remove_coins(_economy.get_coins())  # independe do saldo inicial
	_economy.add_coins(45)
	var inv_before: Dictionary = _inventory_state()
	var coins_before: int = _economy.get_coins()
	var farm_before: Array = _farm_state()
	var inventory_events: Array = []
	var coin_events: Array = []
	_inventory.changed.connect(func(): inventory_events.append(true))
	_economy.coins_changed.connect(func(_coins): coin_events.append(true))

	# Batalha completa (Nerith do GameState x Varkhan) com a interface real.
	var battle_packed: PackedScene = load(BATTLE_SCENE_PATH) as PackedScene
	var battle = battle_packed.instantiate()
	battle.set("opponent_id", MonsterCatalog.VARKHAN_ID)
	battle.set_action_delay(0.01)
	root.add_child(battle)
	await _wait_frames(2)
	var manager: BattleManager = battle.get_manager()
	_check(manager.has_started() and manager.get_player().monster_id == MonsterCatalog.NERITH_ID,
		"batalha usa o monstro confirmado em GameState (Nerith)")
	var attack_button := battle.get_node("ActionPanel/AttackButton") as Button
	var guard := 0
	while not manager.is_finished() and guard < 80:
		guard += 1
		if not battle.is_resolving() and not attack_button.disabled:
			attack_button.pressed.emit()
		await _wait_frames(1)
		await _wait_until_idle(battle, 120)
	var outcome_text: String = "vitoria"
	if manager.get_outcome() == BattleManager.Outcome.PLAYER_DEFEAT:
		outcome_text = "derrota"
	_check(manager.is_finished() and manager.get_turn_count() > 0
		and (manager.get_outcome() == BattleManager.Outcome.PLAYER_VICTORY
			or manager.get_outcome() == BattleManager.Outcome.PLAYER_DEFEAT),
		"batalha completa terminou com %s em %d turnos" % [outcome_text, manager.get_turn_count()])
	var return_button := battle.get_node("ActionPanel/ReturnButton") as Button
	if return_button.visible:
		return_button.pressed.emit()
	await _wait_frames(2)
	battle.queue_free()
	await _wait_frames(3)

	_check(_same_counts(_inventory_state(), inv_before)
		and _inventory.get_count(ItemData.CARROT) == 3 and _inventory.get_total_items() == 3,
		"inventário inalterado após a batalha (3 cenouras, nenhum item novo)")
	_check(not _inventory.has_item(&"rubi") and not _inventory.has_item(&"soul")
		and not _inventory.has_item(&"alma"),
		"nenhum rubi ou alma concedido pela batalha")
	_check(_economy.get_coins() == coins_before and _economy.get_coins() == 45,
		"dinheiro inalterado após a batalha (45 moedas, sem recompensa)")
	_check(inventory_events.is_empty() and coin_events.is_empty(),
		"batalha não altera inventário nem carteira (sem sinais de mudanca)")
	_check(_farm_state_matches(farm_before), "estado da fazenda inalterado (todos os lotes)")
	_check(plot_a != null and plot_a.state == 2 and plot_a.watered
		and plot_b != null and plot_b.state == 1,
		"lotes de referência preservados (plantado/regado e preparado)")
	_check(ui != null and not ui.is_monster_selection_open() and not ui.is_inventory_open()
		and not ui.is_sell_panel_open(),
		"interface principal segue intacta após a batalha")
	var player := regions.get_player() as Player
	_check(player != null and player.is_control_enabled()
		and GameState.get_selected_monster_id() == MonsterCatalog.NERITH_ID,
		"jogador livre e escolha em GameState preservada")
	_main.queue_free()
	await _wait_frames(2)

func _inventory_state() -> Dictionary:
	var state := {}
	if _inventory == null:
		return state
	for entry: Dictionary in _inventory.get_items():
		state[entry["id"]] = int(entry["count"])
	return state


func _same_counts(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for key in a:
		if not b.has(key) or int(b[key]) != int(a[key]):
			return false
	return true


## Fotografia do estado de todos os lotes de plantio da fazenda.
func _farm_state() -> Array:
	var state: Array = []
	if _farm_field == null:
		return state
	for child in _farm_field.get_children():
		if not child.has_method("interact"):
			continue
		state.append({
			"node": child.get_instance_id(),
			"state": int(child.state),
			"watered": bool(child.watered),
			"growth_stage": int(child.growth_stage),
			"crop_id": child.crop_id,
			"growth_elapsed": float(child.growth_elapsed),
		})
	return state


func _farm_state_matches(before: Array) -> bool:
	if _farm_field == null:
		return false
	var index := 0
	for child in _farm_field.get_children():
		if not child.has_method("interact"):
			continue
		if index >= before.size():
			return false
		var entry: Dictionary = before[index]
		if child.get_instance_id() != int(entry["node"]):
			return false
		if int(child.state) != int(entry["state"]) or bool(child.watered) != bool(entry["watered"]):
			return false
		if int(child.growth_stage) != int(entry["growth_stage"]) or child.crop_id != entry["crop_id"]:
			return false
		if not is_equal_approx(float(child.growth_elapsed), float(entry["growth_elapsed"])):
			return false
		index += 1
	return index == before.size()











