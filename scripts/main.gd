extends Node2D
## Cena principal: integra regioes, monstros, agricultura, inventario, economia e UI.
##
## Este script e' a unica ponte entre os sistemas, mantendo cada um isolado:
## - o RegionManager decide qual regiao esta ativa (fazenda/floresta) e o
##   sinal region_changed avisa quando uma regiao nova entra em jogo;
## - em uma nova partida (GameState sem monstro confirmado), a selecao inicial
##   do monstro aparece antes de liberar o jogador; apos confirmar, a escolha
##   fica em GameState e a tela nunca mais e' reaberta (nem ao trocar de regiao);
## - a colheita do canteiro chega pelo sinal "harvested" de farming_field.gd e
##   e' guardada no inventario (sem duplicar a logica de colheita);
## - a caixa de vendas apenas pede a abertura do painel de venda;
## - a UI conversa com inventario/economia pelos sinais e por economy.sell;
## - Etapa 7: o capim alto da regiao (no GrassEncounter) apenas avisa que um
##   encontro foi sorteado; main.gd instancia battle_scene.tscn por cima do
##   mapa (sem trocar de regiao), guarda a posicao do jogador e, ao voltar da
##   batalha, devolve o jogador ao mesmo ponto. Vitoria contra selvagem rende
##   XP (GameState) e um unico sorteio de rubi com alma (SoulRewardManager).
## - dia e noite (2026-12-19): o DayClock anda so' com o jogador livre (pausa
##   em batalha, menus e na selecao inicial); a cada passo main.gd atualiza o
##   relogio da HUD, a luz do mundo (CanvasModulate "DayTint"; dentro de casa
##   fica clara) e a lista de encontros dia/noite da floresta. Dormir na cama
##   (Bed.sleep_requested) ou desmaiar as 2:00 (DayClock.day_ended) escurece a
##   tela, faz a roca crescer um dia, poe o jogador na cama da cabana e comeca
##   o dia seguinte as 6:00; o desmaio custa moedas (DayClock.pass_out_penalty).
##   Partida nova comeca dentro da cabana, ao lado da cama.
## Inventario, economia, almas e UI vivem fora das regioes: trocar de mapa
## nunca reinicia esses sistemas nem o estado das plantacoes.

const Palette := preload("res://scripts/art/palette.gd")
const SELL_BOX_GROUP: StringName = &"sell_boxes"
const CHEST_GROUP: StringName = &"chests"
const FARM_FIELD_NODE: String = "FarmingField"
const PLAYER_GROUP: StringName = &"player"
const ENCOUNTER_NODE_NAME: String = "GrassEncounters"
const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const WILD_BATTLE_NODE_NAME: String = "WildBattle"
## Entrada na batalha: crossfade curto para a musica pegar o susto do encontro.
const BATTLE_MUSIC_FADE := 0.4
## Tempo entre o turno do adversario e o proximo estado na batalha selvagem.
const BATTLE_ACTION_DELAY: float = 0.45
const BED_GROUP: StringName = &"beds"
## Grupo dos lotes de plantio (scripts/farming/plot.gd, Plot.GROUP).
const PLOT_GROUP: StringName = &"plots"
## Ponto da cabana ao lado da cama (acordar e partida nova).
const BED_SPAWN: StringName = &"bed"
## Regioes cobertas (luz de dentro de casa, sem o escuro da noite).
const INDOOR_REGIONS: Array[StringName] = [&"cabin"]
## Duracao (s) de cada metade do escurecer ao dormir.
const SLEEP_FADE: float = 0.6

@onready var _regions: RegionManager = $Regions
@onready var _inventory: Inventory = $Inventory
@onready var _economy: Economy = $Economy
@onready var _ui: CanvasLayer = $GameUI
@onready var _clock: DayClock = $DayClock
@onready var _tint: CanvasModulate = $DayTint

var _battle: Control
var _active_opponent_id: StringName = &""
var _battle_return_position: Vector2 = Vector2.ZERO
var _battle_return_position_valid: bool = false
var _reward_manager: SoulRewardManager = SoulRewardManager.new()
var _sleeping: bool = false
var _fade: ColorRect
## Energia do jogador (barra na HUD). Criada em _ready; regras em energy.tres.
var _energy: PlayerEnergy


func _ready() -> void:
	_energy = PlayerEnergy.new()
	_energy.name = "Energy"
	add_child(_energy)
	_economy.bind_inventory(_inventory)
	_ui.bind(_inventory, _economy, GameState.get_soul_inventory())
	_ui.monster_selected.connect(_on_monster_selected)
	_energy.energy_changed.connect(_on_energy_changed)
	_on_energy_changed(_energy.get_energy(), _energy.get_max())
	_regions.region_changed.connect(_on_region_changed)
	var current := _regions.get_current_instance()
	if current != null:
		_connect_region(current)
	_clock.time_changed.connect(_on_time_changed)
	_clock.day_ended.connect(_on_day_ended)
	_begin_new_game_if_needed()
	_play_region_music()
	_refresh_time_of_day()


func _process(_delta: float) -> void:
	_clock.paused = not _can_time_flow()


## O relogio so' anda com o jogador livre no mapa.
func _can_time_flow() -> bool:
	if _sleeping or has_active_battle():
		return false
	if _ui.is_monster_selection_open() or _ui.is_panel_open():
		return false
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP)
	if player != null and player.has_method("is_control_enabled"):
		return bool(player.call("is_control_enabled"))
	return true


## Energia do jogador (andar nao gasta; acoes futuras chamam spend()).
func get_energy() -> PlayerEnergy:
	return _energy


func _on_energy_changed(current: int, maximum: int) -> void:
	_ui.show_energy(current, maximum, _energy.config.mid_ratio, _energy.config.low_ratio)


func get_day_clock() -> DayClock:
	return _clock


func is_sleeping() -> bool:
	return _sleeping


func _on_time_changed(_day: int, _minute: int) -> void:
	_refresh_time_of_day()


## Relogio da HUD, luz do mundo e encontros dia/noite da regiao ativa.
func _refresh_time_of_day() -> void:
	var night := _clock.is_night()
	_ui.show_clock(_clock.day, _clock.get_time_text(), night)
	var indoor := INDOOR_REGIONS.has(_regions.get_current_region_id())
	_tint.color = _clock.config.indoor_tint if indoor else _clock.current_tint()
	var encounters := _current_encounter_node()
	if encounters != null and encounters.has_method("set_night") and bool(encounters.get("night")) != night:
		encounters.call("set_night", night)


func _on_bed_sleep_requested(_bed: Node) -> void:
	sleep()


func _on_day_ended(_day: int) -> void:
	pass_out()


## Dormir na cama: termina o dia sem penalidade.
func sleep() -> void:
	await _end_day(false)


## 2:00 sem dormir: o jogador desmaia e acorda na cama sem parte das moedas.
func pass_out() -> void:
	await _end_day(true)


func _end_day(passed_out: bool) -> void:
	if _sleeping:
		return
	_sleeping = true
	_set_player_control(false)
	_ui.close_panels()
	await _fade_to(1.0)
	var lost := 0
	if passed_out:
		lost = _clock.pass_out_penalty(_economy.get_coins())
		if lost > 0:
			_economy.remove_coins(lost)
	for plot in get_tree().get_nodes_in_group(PLOT_GROUP):
		plot.call("advance_day")
	if passed_out:
		_energy.restore_after_pass_out()
	else:
		_energy.refill()
	if _regions.get_current_region_id() != RegionCatalog.CABIN_ID or _regions.get_current_spawn_id() != BED_SPAWN:
		_regions.change_region(RegionCatalog.CABIN_ID, BED_SPAWN)
	else:
		_move_player_to_bed()
	_clock.start_next_day()
	await _fade_to(0.0)
	_sleeping = false
	_set_player_control(true)
	var notice := "Dia %d" % _clock.day
	if passed_out:
		notice = "Voce desmaiou de cansaco... Dia %d (-%d moedas)" % [_clock.day, lost]
	_ui.show_notice(notice)


func _move_player_to_bed() -> void:
	var region := _regions.get_current_instance() as RegionBase
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if region != null and player != null:
		player.global_position = region.get_spawn_position(BED_SPAWN)


## Tela preta por cima de tudo (alpha 0 -> 1 ou 1 -> 0).
func _fade_to(alpha: float) -> void:
	if _fade == null:
		_fade = ColorRect.new()
		_fade.name = "SleepFade"
		_fade.color = Palette.INK_DARK
		_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
		_fade.modulate.a = 0.0
		_ui.add_child(_fade)
	_ui.move_child(_fade, _ui.get_child_count() - 1)
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", alpha, SLEEP_FADE)
	await tween.finished


## Nova partida: sem monstro confirmado em GameState, a selecao inicial aparece
## e o jogador fica parado ate escolher. So e' chamada aqui (ao carregar o jogo):
## trocar de regiao nunca reabre a selecao.
func _begin_new_game_if_needed() -> void:
	if GameState.is_selection_confirmed():
		return
	# Partida nova: acorda dentro da cabana, ao lado da cama. Deferido para
	# rodar depois do inicio (tambem deferido) do RegionManager.
	_regions.change_region.call_deferred(RegionCatalog.CABIN_ID, BED_SPAWN)
	_set_player_control(false)
	_ui.open_monster_selection()


func _on_monster_selected(monster_id: StringName) -> void:
	if GameState.confirm_monster_selection(monster_id):
		_set_player_control(true)


## Liga/desliga o controle do jogador (bloqueado durante a selecao inicial).
func _set_player_control(enabled: bool) -> void:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP)
	if player != null and player.has_method("set_control_enabled"):
		player.call("set_control_enabled", enabled)


## Monstro escolhido pelo jogador (via GameState), ou null antes de escolher.
func get_selected_monster() -> MonsterData:
	return GameState.get_selected_monster()


func _on_region_changed(_region_id: StringName, _spawn_id: StringName) -> void:
	_connect_region(_regions.get_current_instance())
	_play_region_music()
	_refresh_time_of_day()


## Trilha da regiao ativa (a batalha tem a sua; ao voltar, a da regiao retorna).
## A faixa tem o mesmo id da regiao (farm, forest) em MusicPlayer.TRACKS.
func _play_region_music() -> void:
	if has_active_battle():
		return
	var region_id := _regions.get_current_region_id()
	if MusicPlayer.TRACKS.has(region_id):
		MusicPlayer.request(self, region_id)


## Liga os sinais dos objetos da regiao ativa aos sistemas globais. A conexao
## e' idempotente e feita por regiao: vale para a fazenda e para qualquer
## regiao futura que tenha canteiro ou caixa de vendas.
func _connect_region(region: Node2D) -> void:
	if region == null:
		return
	var field := region.find_child(FARM_FIELD_NODE, true, false)
	if field != null and field.has_signal("harvested"):
		var on_harvested := Callable(self, "_on_harvested")
		if not field.is_connected(&"harvested", on_harvested):
			field.connect(&"harvested", on_harvested)
	var open_sell := Callable(_ui, "open_sell_panel")
	for node in get_tree().get_nodes_in_group(SELL_BOX_GROUP):
		if not region.is_ancestor_of(node):
			continue
		if node.has_signal("interaction_requested") and not node.is_connected(&"interaction_requested", open_sell):
			node.connect(&"interaction_requested", open_sell)
	var open_chest := Callable(_ui, "open_chest_panel")
	for node in get_tree().get_nodes_in_group(CHEST_GROUP):
		if region.is_ancestor_of(node) and not node.is_connected(&"interaction_requested", open_chest):
			node.connect(&"interaction_requested", open_chest)
	var on_sleep := Callable(self, "_on_bed_sleep_requested")
	for node in get_tree().get_nodes_in_group(BED_GROUP):
		if region.is_ancestor_of(node) and not node.is_connected(&"sleep_requested", on_sleep):
			node.connect(&"sleep_requested", on_sleep)
	var encounters := region.find_child(ENCOUNTER_NODE_NAME, true, false)
	if encounters != null and encounters.has_signal("encounter_triggered"):
		var on_encounter := Callable(self, "_on_wild_encounter_requested")
		if not encounters.is_connected(&"encounter_triggered", on_encounter):
			encounters.connect(&"encounter_triggered", on_encounter)


func _on_harvested(item_id: StringName, amount: int) -> void:
	var added: int = _inventory.add_item(item_id, amount)
	if added < amount and _ui != null:
		_ui.show_notice("Mochila cheia! %d item(ns) ficaram de fora." % (amount - added))


## True enquanto a cena de batalha selvagem esta aberta por cima do mapa.
func has_active_battle() -> bool:
	return _battle != null and is_instance_valid(_battle)


func get_active_battle() -> Control:
	return _battle if has_active_battle() else null


func get_reward_manager() -> SoulRewardManager:
	return _reward_manager


## No de encontros (GrassEncounter) da regiao atual, ou null.
func _current_encounter_node() -> Node:
	var region := _regions.get_current_instance()
	if region == null:
		return null
	var node := region.find_child(ENCOUNTER_NODE_NAME, true, false)
	if node != null and node.has_method("notify_battle_finished"):
		return node
	return null


## Encontro sorteado pelo capim alto: abre a batalha contra o selvagem.
func _on_wild_encounter_requested(monster_id: StringName) -> void:
	if has_active_battle() or not _can_start_wild_battle(monster_id):
		_cancel_current_encounter()
		return
	var packed: PackedScene = load(BATTLE_SCENE_PATH) as PackedScene
	if packed == null:
		_cancel_current_encounter()
		return
	var battle := packed.instantiate() as Control
	if battle == null:
		_cancel_current_encounter()
		return
	_ui.close_panels()
	# A batalha acontece por cima do mapa (sem trocar de regiao): guarda a
	# posicao do jogador para devolve-lo ao mesmo ponto ao sair da batalha.
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if player != null:
		_battle_return_position = player.global_position
		_battle_return_position_valid = true
	_active_opponent_id = monster_id
	_battle = battle
	battle.name = WILD_BATTLE_NODE_NAME
	battle.set("opponent_id", monster_id)
	battle.set("action_delay", BATTLE_ACTION_DELAY)
	battle.connect(&"return_requested", _on_wild_battle_return_requested)
	_set_player_control(false)
	_ui.add_child(battle)
	MusicPlayer.request(self, &"battle", BATTLE_MUSIC_FADE)


func _can_start_wild_battle(monster_id: StringName) -> bool:
	if has_active_battle():
		return false
	if not MonsterCatalog.has_monster(monster_id):
		return false
	if not GameState.is_selection_confirmed() or GameState.get_selected_monster() == null:
		return false
	if _ui.is_monster_selection_open() or _ui.is_panel_open():
		return false
	return true


func _cancel_current_encounter() -> void:
	var node := _current_encounter_node()
	if node != null and node.has_method("cancel_pending"):
		node.call("cancel_pending")


## Fim da batalha selvagem (botao Voltar em battle_scene): fecha a cena,
## restaura o jogador, paga a vitoria e libera o capim com protecao.
func _on_wild_battle_return_requested(outcome: int) -> void:
	if not has_active_battle():
		return
	var monster_id := _active_opponent_id
	_active_opponent_id = &""
	var battle := _battle
	_battle = null
	battle.visible = false
	_ui.remove_child(battle)
	battle.queue_free()
	if _battle_return_position_valid:
		var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
		if player != null:
			player.global_position = _battle_return_position
		_battle_return_position_valid = false
	_set_player_control(true)
	_play_region_music()
	if outcome == BattleManager.Outcome.PLAYER_VICTORY:
		_resolve_wild_victory(monster_id)
	var node := _current_encounter_node()
	if node != null and node.has_method("notify_battle_finished"):
		node.call("notify_battle_finished")


## Vitoria: XP entra em GameState (aumenta a chance de alma do proximo
## sorteio) e um unico sorteio define o rubi de alma da batalha.
func _resolve_wild_victory(monster_id: StringName) -> void:
	var monster: MonsterData = MonsterCatalog.get_monster(monster_id)
	if monster == null:
		return
	var result: Dictionary = _reward_manager.roll_reward(
			monster_id, GameState.get_soul_inventory(), GameState.get_player_level())
	GameState.add_battle_xp(SoulRewardManager.xp_reward_for(monster))
	if _ui.has_method("show_soul_reward"):
		_ui.call("show_soul_reward", result)