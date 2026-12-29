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
## - a UI conversa com inventario/economia pelos sinais e por economy.ship;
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
const ItemData := preload("res://scripts/inventory/item_data.gd")
const PlotScript := preload("res://scripts/farming/plot.gd")
const FarmTotemScript := preload("res://scripts/farming/farm_totem.gd")
const CropData := preload("res://scripts/farming/crop_data.gd")
## Cortar arvores e quebrar pedras (tecla F): regras em gathering.tres.
const GATHERING_CONFIG := preload("res://assets/data/gathering.tres")
const CAVE_CONFIG := preload("res://assets/data/cave.tres")
## Caverna (2026-12-21): regiao dos andares e ponto de volta na montanha.
const CAVE_REGION: StringName = &"cave"
## Thalassor subindo do lago da gruta antes da batalha de chefe.
const THALASSOR_WORLD_FRAMES := "res://art/thalassor/thalassor_frames.tres"
const THALASSOR_WORLD_SCALE := 0.55
## Quanto a camera sobe quando um galho floresce.
const HEART_CAMERA := Vector2(0, -48)
## Transparencia da Aurora: um espirito.
const AURORA_ALPHA := 0.85
const LANTERN_NODE := "AuroraLantern"
## Luzes do jogador: na altura do peito.
const PLAYER_LIGHT_AT := Vector2(0, -10)
const NO_LAMP := -1
## Cutscene do conserto: o Anselmo agachado ao lado do barco, no pier.
const REPAIR_FISHER_FRAMES := "res://art/beach/anselmo_frames.tres"
const REPAIR_FISHER_AT := Vector2(160, 628)
const BattleField := preload("res://scripts/combat/battle_field.gd")
const MOUNTAIN_REGION: StringName = &"mountain"
const FROM_CAVE_SPAWN: StringName = &"from_cave"
const CAVE_LIGHT_NODE := "CaveLight"
const CAVE_FLOOR_NOTICE := "Caverna - Andar %d"
## Topo da montanha (2026-12-22): o vulcao, depois do ultimo andar.
const VOLCANO_NOTICE := "Topo da Montanha"
## Niveis das ferramentas no ferreiro.
const TOOL_UPGRADE_CONFIG := preload("res://assets/data/tool_upgrades.tres")
const USE_TOOL_ACTION: StringName = &"use_tool"
const TIRED_NOTICE := "Você está {cansado|cansada|cansade} demais para golpear. Vá dormir!"
## Ferramenta certa para cada alvo (2026-12-20): avisos quando ela nao esta' na mao.
const NEED_AXE_NOTICE := "Use o machado para cortar árvores."
const NEED_PICKAXE_NOTICE := "Use a picareta para quebrar pedras."
const TOO_HARD_NOTICE := "Essa pedra é dura demais para a sua ferramenta!"
const EMPTY_CAN_NOTICE := "O regador está vazio. Encha no poço ou na fonte."
const CANT_TILL_NOTICE := "Aqui não dá para arar."
const ONLY_FARM_NOTICE := "A enxada só ara o chão da fazenda."
const CAN_FULL_NOTICE := "Regador cheio!"
## Coqueiros da praia (2026-12-22).
const COCONUT_NOTICE := "Você pegou um coco!"
const FERTILIZER_NOTICE := "Escolha o adubo na barra e use F na terra arada, antes de plantar."
const NO_FEED_NOTICE := "Você não tem ração. O Tião vende, ou faça no Craft com uma colheita."
const EMPTY_HOUSE_NOTICE := "Ainda não mora ninguém aqui. O fazendeiro Tião, da floresta, vende Lumons."
const FULL_BAG_NOTICE := "Mochila cheia!"
const NO_COCONUT_NOTICE := "Nenhum coco maduro neste coqueiro hoje."
const BARE_PALM_NOTICE := "Esse coqueiro não dá coco."
const NO_WATER_NOTICE := "Fique de frente para a água para pescar."
const REELED_IN_NOTICE := "Cedo demais: espere o peixe morder."
const FISH_ESCAPED_NOTICE := "O peixe escapou..."
const BAG_FULL_NOTICE := "A mochila está cheia."
const ENERGY_FULL_NOTICE := "Sua energia já está cheia."
const ATE_NOTICE := "%s: +%d de energia."
## Poco: usar o regador olhando para ele enche o regador.
const WELL_SCENE := "res://scenes/town/well.tscn"
## A fonte da praca tambem enche.
const WATER_SCENES: Array[String] = [WELL_SCENE, "res://scenes/town/fountain.tscn"]
const INTERACT_ACTION: StringName = &"interact"
## Moradora que so' sai do centro de pesquisa depois da primeira missao.
const RESEARCHER_ID: StringName = &"iara"
## Teclas da barra de equipamentos: 1..9 escolhem os espacos 1..9 e 0 o 10o.
const HOTBAR_KEYS: Array[Key] = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0]
## Totem a quantas celulas a frente do jogador (o campo 3x3 fica todo a frente).
const TOTEM_DISTANCE: int = FarmTotemScript.RADIUS + 1
const TOTEM_TILE: int = 16
## Centro dos pes do jogador em relacao a' posicao dele.
const FEET_CENTER := Vector2(0, -3)
## Area clicavel de moradores e objetos, a partir dos pes deles.
const POINT_AREA := Rect2(-12, -40, 24, 46)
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
const BATTLE_ACTION_DELAY: float = 0.7
const BED_GROUP: StringName = &"beds"
## Grupo dos lotes de plantio (scripts/farming/plot.gd, Plot.GROUP).
const PLOT_GROUP: StringName = &"plots"
## Ponto da cabana ao lado da cama (acordar e partida nova).
const BED_SPAWN: StringName = &"bed"
const BED_TITLE := "Cama"
const BED_TEXT := "Ainda são %s. Dormir até amanhã ou só descansar até a noite?"
const BED_SLEEP := "Até amanhã"
const BED_REST := "Até a noite"
## Onde acorda no hospital depois de perder uma batalha (2026-12-23).
const FAINT_SPAWN: StringName = &"from_faint"
const FAINT_NOTICE := "Você desmaiou e acordou no hospital. Seus Lumons foram curados."
const FAINT_FALL := 0.45
const BED_RESTED := "Você descansou até a noite (%s)."
## Regioes cobertas (luz de dentro de casa, sem o escuro da noite).
const INDOOR_REGIONS: Array[StringName] = [&"cabin", &"shop", &"smithy", &"hospital", &"furniture_shop", &"atelier", &"house_a", &"house_b", &"house_c", &"carpentry", &"tavern", &"coop", &"barn", &"greenhouse"]
## Intervalo minimo (s) entre avisos de "parceiro sem forcas" no capim.
const FAINTED_NOTICE_COOLDOWN: float = 6.0
## Entre a ultima pancada e a arvore cair (ou a pedra se partir), em segundos.
const BREAK_SOUND_DELAY := 0.08
## Primeira missao (2026-12-20): a partida comeca sem Lumon; a Professora
## Iara, no centro de pesquisa da cidade, entrega o inicial.
const FIRST_QUEST_TEXT := "Vá a cidade e fale com a Professora Iara no Centro de Pesquisa."
const FIRST_QUEST_NOTICE := "Nova missão: vá a cidade, a leste da fazenda."
const NO_LUMON_NOTICE := "Sem um Lumon, é perigoso andar no capim alto!"
## Duracao (s) de cada metade do escurecer ao dormir.
const SLEEP_FADE: float = 0.6

## TEMPORARIO (2026-12-21, para testar o totem): ao escolher o inicial, a
## partida ganha estes rubis de alma (aba Lumons) e itens (mochila). Para
## voltar ao normal, apague "test_start_souls" e "test_start_items" de
## scenes/main.tscn.
@export var test_start_souls: Array[StringName] = []
@export var test_start_items: Dictionary = {}
## TEMPORARIO (2026-12-22, para testar o vulcao): elevador na fazenda, ao lado
## da porta da cabana, que leva direto ao topo da montanha. Para tirar, apague
## "test_volcano_elevator" de scenes/main.tscn.
@export var test_volcano_elevator: bool = false
## TEMPORARIO (2026-12-23, para testar a comida): ao abrir o jogo, o bau da casa
## e' completado ate' esta quantidade de cada ingrediente do fogao (tambem numa
## partida salva). Para tirar, apague "test_chest_food" de scenes/main.tscn.
@export var test_chest_food: int = 0
var _test_chest_stocked := false
const TEST_ELEVATOR_NODE := "TestVolcanoElevator"
const TEST_ELEVATOR_POSITION := Vector2(432, 176)
const TEST_ELEVATOR_TEXTURE := "res://art/farm/cave/stairs_down.png"

@onready var _regions: RegionManager = $Regions
@onready var _inventory: Inventory = $Inventory
@onready var _economy: Economy = $Economy
@onready var _ui: CanvasLayer = $GameUI
@onready var _clock: DayClock = $DayClock
@onready var _tint: CanvasModulate = $DayTint

var _battle: Control
var _active_opponent_id: StringName = &""
var _active_opponent_look: int = 0
## Chefe da batalha atual (ThalassorQuest.BOSS) ou vazio numa batalha comum.
var _active_boss: Dictionary = {}
## Chefe pedido pelo pedestal, lido por _on_wild_encounter_requested.
var _pending_boss: Dictionary = {}
## Viagem de barco ou chamado do chefe em andamento (bloqueia outro uso).
var _quest_busy: bool = false
## O mapa anterior era dentro de casa (som de porta ao sair).
var _was_indoor := false
## A conversa atual com a Iara e' sobre a pagina do diario.
var _telling_iara: bool = false
## A conversa atual com a Iara e' a entrega do segundo Lumon (SecondLumon).
var _gifting: bool = false
var _battle_return_position: Vector2 = Vector2.ZERO
var _battle_return_position_valid: bool = false
var _reward_manager: SoulRewardManager = SoulRewardManager.new()
var _sleeping: bool = false
var _last_fainted_notice: float = -100.0
var _talking_npc: Npc
## Sorteio de quantos materiais caem de arvores e pedras.
var _gather_rng := RandomNumberGenerator.new()
## F segurado: o golpe se repete sozinho.
var _tool_held: bool = false
## Mira do mouse (2026-12-28): vale desde que ele se mexe ate' o jogador andar.
var _mouse_screen := Vector2.ZERO
var _mouse_aims: bool = false
var _fishing: Fishing
## Sorteio do nivel dos Lumons selvagens (LumonProgression.roll_wild_level).
var _wild_rng := RandomNumberGenerator.new()
var _fade: ColorRect
## Energia do jogador (barra na HUD). Criada em _ready; regras em energy.tres.
var _energy: PlayerEnergy
## Agua do regador (regadas que restam; enche no poco).
var _can_water: int = 0
## Melhorias do ferreiro e as regras de coleta com elas aplicadas.
var _upgrades: ToolUpgrades = ToolUpgrades.new(TOOL_UPGRADE_CONFIG)
var _gathering: GatheringConfig = GATHERING_CONFIG
## Pegar, colocar e girar os moveis de casa com o mouse.
var _furniture: FurniturePlacer
## Baus, bancada e sementes: da mochila para o chao e de volta.
var _placer: PlaceablePlacer
## Mira do totem com o mouse (2026-12-21).
var _totem_aim: TotemAim
## Totem que esta' na mira (ItemData.TOTEMS).
var _aimed_totem: StringName = ItemData.FARM_TOTEM
## Quadro, ajudantes e companheiro da fazenda (2026-12-28).
var _farm_lumons: FarmLumons
## O companheiro esta' colhendo junto (a colheita dele nao chama outra).
var _companion_harvests := false
## Casas que a enxada vai arar (verde) ou que nao aceitam (vermelho).
var _hoe_grid: PlacementGrid
## Sentar nas cadeiras e bancos (tecla E).
var _seating: Seating
## Rotina dos moradores.
var _town_life: TownLife
var _friend_talk: FriendTalk
## Desafio de um morador (battle_scene.challenge, mais "friend"): o que vai comecar e o em curso.
var _pending_challenge: Dictionary = {}
var _active_challenge: Dictionary = {}
## Abertura depois da criacao de personagem (scripts/cutscene/intro_cutscene.gd).
var _cutscene: CutscenePlayer
## Troca de andar/saida da caverna em andamento (ignora novos pedidos).
var _cave_moving: bool = false
## True quando esta partida veio de um espaco salvo (SaveGame.load_slot).
var _loaded_game: bool = false
## Retratos das regioes do jogo salvo que ainda nao foram criadas nesta sessao.
var _saved_regions: Dictionary = {}
var _cave_light: PointLight2D
## Lamparina da Aurora (null ate' ser ganha).
var _lantern: PointLight2D
## Lampiao da vigilia em disputa na batalha de agora (NO_LAMP = nenhum).
var _lamp_fight: int = NO_LAMP


func _ready() -> void:
	# A cena e a interface nunca param; so' o mundo (ver _refresh_world_pause).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_regions.process_mode = Node.PROCESS_MODE_PAUSABLE
	_wild_rng.randomize()
	_regions.instance_created.connect(_on_region_instance_created)
	add_child(FocusPause.new())
	_energy = PlayerEnergy.new()
	_energy.name = "Energy"
	add_child(_energy)
	_economy.bind_inventory(_inventory)
	_ui.bind(_inventory, _economy, GameState.get_soul_inventory())
	_ui.get_map_panel().bind(_regions)
	_ui.get_smith_panel().bind(_inventory, _economy, _upgrades)
	_ui.get_house_panel().bind(_economy, _inventory)
	_ui.get_rancher_panel().bind(_economy, _inventory)
	_ui.get_recipe_panel().bind(_economy)
	_ui.get_wardrobe_panel().bind(_economy)
	_ui.get_wardrobe_panel().connect(&"look_changed", _on_look_changed)
	_ui.get_wardrobe_panel().connect(&"closed", _on_service_closed)
	_ui.get_feed_panel().call("bind_eating", eat_item, _energy)
	_upgrades.upgraded.connect(_on_tool_upgraded)
	_can_water = _gathering.watering_can_capacity
	var hotbar := get_hotbar()
	if hotbar != null:
		hotbar.bind(_inventory)
		hotbar.set_water_ratio(get_can_water_ratio())
	_furniture = FurniturePlacer.new()
	_furniture.name = "FurniturePlacer"
	add_child(_furniture)
	_furniture.bind(_inventory, _regions, hotbar, _can_use_furniture, _ui.show_notice)
	_furniture.piece_placed.connect(func(_piece: Furniture) -> void: _connect_region(_regions.get_current_instance()))
	_placer = PlaceablePlacer.new()
	_placer.name = "PlaceablePlacer"
	add_child(_placer)
	_placer.bind(_inventory, _regions, hotbar, GATHERING_CONFIG, _can_use_furniture, _ui.show_notice)
	_placer.placed.connect(func(node: Node2D) -> void:
		_connect_region(_regions.get_current_instance())
		# O irrigador rega assim que e' colocado.
		if node is Sprinkler:
			(node as Sprinkler).water())
	_fishing = Fishing.new()
	_fishing.name = "Fishing"
	add_child(_fishing)
	var bite_mark := _world_label("!", 16)
	bite_mark.size = Vector2(16, 18)
	_fishing.bind(FishingConfig.shared(), _can_keep_fishing, bite_mark)
	_fishing.caught.connect(_on_fish_caught)
	_fishing.bitten.connect(func() -> void: SfxPlayer.play(&"bite"))
	_fishing.escaped.connect(func() -> void:
		SfxPlayer.play(&"fish_escape")
		_ui.show_notice(FISH_ESCAPED_NOTICE))
	var hero := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	if hero != null:
		hero.get_footsteps().surface = _step_sound
	_totem_aim = TotemAim.new()
	_totem_aim.name = "TotemAim"
	_totem_aim.blocker = _totem_blocker_here
	_totem_aim.place = place_totem_at
	_totem_aim.notify = _ui.show_notice
	add_child(_totem_aim)
	_farm_lumons = FarmLumons.new()
	_farm_lumons.name = "FarmLumons"
	add_child(_farm_lumons)
	_seating = Seating.new()
	_seating.name = "Seating"
	add_child(_seating)
	_seating.bind(_regions, _can_sit)
	_town_life = TownLife.new()
	_town_life.name = "TownLife"
	add_child(_town_life)
	_town_life.bind(_regions, _clock, _must_stay_home)
	_friend_talk = FriendTalk.new()
	_friend_talk.name = "FriendTalk"
	add_child(_friend_talk)
	_friend_talk.bind(_ui, _inventory, _clock, _regions.get_current_region_id, _play_friend_scene)
	_friend_talk.ended.connect(_on_friend_talk_ended)
	_friend_talk.scene_lived.connect(_on_friend_scene_lived)
	_friend_talk.date_ended.connect(_on_date_ended)
	_friend_talk.challenge_accepted.connect(_on_challenge_accepted)
	_ui.monster_selected.connect(_on_monster_selected)
	_ui.item_use_requested.connect(_on_item_use_requested)
	_ui.totem_pull_requested.connect(_on_totem_pull_requested)
	_energy.energy_changed.connect(_on_energy_changed)
	_on_energy_changed(_energy.get_energy(), _energy.get_max())
	_regions.region_changed.connect(_on_region_changed)
	_ui.get_elevator_panel().floor_chosen.connect(_on_elevator_floor_chosen)
	var current := _regions.get_current_instance()
	if current != null:
		_connect_region(current)
	_clock.time_changed.connect(_on_time_changed)
	_clock.day_ended.connect(_on_day_ended)
	Achievements.add_listener(_on_achievement_unlocked)
	_apply_loaded_world()
	_stock_test_chest()
	_begin_new_game_if_needed()
	_play_region_music()
	_refresh_time_of_day()


func _exit_tree() -> void:
	get_tree().paused = false
	Achievements.remove_listener(_on_achievement_unlocked)


## Conquista nova: aviso dourado na HUD.
func _on_achievement_unlocked(id: StringName) -> void:
	if _ui != null and is_instance_valid(_ui):
		_ui.show_achievement(id)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_mouse_screen = (event as InputEventMouse).position
		_mouse_aims = _mouse_aims or event is InputEventMouseMotion
	if _handle_hotbar_input(event):
		get_viewport().set_input_as_handled()
		return
	if _handle_totem_hotbar(event):
		get_viewport().set_input_as_handled()
		return
	if _is_right_click(event):
		if _can_right_click():
			_right_click()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(USE_TOOL_ACTION) and not event.is_echo():
		# Segurar F golpeia sem parar (_process repete o golpe ao fim de cada um).
		_tool_held = true
		_try_use_tool()
		get_viewport().set_input_as_handled()
	elif event.is_action_released(USE_TOOL_ACTION):
		_tool_held = false
	elif event.is_action_pressed(INTERACT_ACTION) and not event.is_echo() and _seating.toggle():
		# Os objetos do mapa recebem a tecla antes; sentar fica por ultimo.
		get_viewport().set_input_as_handled()


func _mouse_world() -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * _mouse_screen


## Botao direito como o E (2026-12-28): conversa com o morador, abre o bau, a
## porta... que estiver sob o mouse em `point`, virando o jogador para ele. So'
## o que ja' responderia ao E dali. Devolve false se nao havia nada.
func _use_pointed(point: Vector2) -> bool:
	var region := _regions.get_current_instance()
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	if region == null or player == null or player.is_sitting():
		return false
	var best: Node2D = null
	for node in region.find_children("*", "Node2D", true, false):
		if _interact_check(node) == &"" or not (node as Node2D).is_visible_in_tree():
			continue
		if Rect2((node as Node2D).global_position + POINT_AREA.position, POINT_AREA.size).has_point(point) \
				and (best == null or (node as Node2D).global_position.y > best.global_position.y):
			best = node as Node2D
	if best == null:
		return false
	var animator := player.get_animator()
	var before := animator.get_facing_vector()
	animator.set_facing(best.global_position - player.global_position)
	if not bool(best.call(_interact_check(best))):
		animator.set_facing(before)
		return false
	best.call("_unhandled_input", _interact_event())
	return true


## Metodo que diz se o objeto responde ao E agora (&"" = nao e' interativo).
static func _interact_check(node: Node) -> StringName:
	for method: StringName in [&"can_talk", &"can_interact", &"is_player_in_range"]:
		if node.has_method(method) and node.has_method("_unhandled_input"):
			return method
	return &""


static func _interact_event() -> InputEventAction:
	var press := InputEventAction.new()
	press.action = INTERACT_ACTION
	press.pressed = true
	return press


## Aperta E pelo jogador. True se alguma coisa respondeu.
func _press_interact() -> bool:
	get_viewport().push_input(_interact_event())
	return get_viewport().is_input_handled()


## Botao direito (2026-12-28): 1) o que esta' sob o mouse, 2) colher o
## coco a' frente, 3) comer ou usar o item da mao (o "Usar" da mochila), 4) o
## mesmo que apertar E. Devolve false se nada respondeu.
func _right_click() -> bool:
	if _use_pointed(_mouse_world()):
		return true
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	if player != null and player.is_sitting():
		return _press_interact()
	var hotbar := get_hotbar()
	var held: StringName = hotbar.get_selected_item() if hotbar != null else &""
	var palm := get_palm_in_front()
	if palm != null and palm.has_coconut(_clock.day):
		_try_use_tool()
		return true
	if CookingConfig.shared().is_food(held) or held == ItemData.POTION:
		_on_item_use_requested(held)
		return true
	return _press_interact()


## True com o jogador livre no mapa (sentado tambem conta: o botao levanta).
func _can_right_click() -> bool:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	return player != null and not player.is_puppet() and not player.is_swinging() and not _sleeping \
		and not has_active_battle() and not _ui.is_panel_open() and not _ui.is_monster_selection_open()


static func _is_right_click(event: InputEvent) -> bool:
	var click := event as InputEventMouseButton
	return click != null and click.pressed and click.button_index == MOUSE_BUTTON_RIGHT


## True se a ferramenta da lavoura tem o que fazer no lado da mira (as outras,
## sempre): segurar o botao so' golpeia onde ha' servico.
func _farm_tool_has_work(tool: StringName) -> bool:
	match tool:
		ToolSwing.TOOL_WATERING_CAN:
			return get_well_target() != null or get_water_plots().any(func(plot: Node2D) -> bool:
				return int(plot.get("state")) in [PlotScript.State.PREPARED, PlotScript.State.PLANTED] and not bool(plot.get("watered")))
		ToolSwing.TOOL_HOE:
			return get_hoe_cells().any(can_till)
		ToolSwing.TOOL_SICKLE:
			return not _ripe_plots().is_empty()
	return true


## Golpeia e mostra o aviso, se houver. Sem energia, para de repetir (o aviso
## aparece uma vez so', nao a cada quadro).
func _try_use_tool() -> void:
	var result := use_tool()
	var message := PlayerProfile.fmt(String(result.get("message", "")))
	if not message.is_empty():
		_ui.show_notice(message)
		_tool_held = false
		if message == REELED_IN_NOTICE:
			SfxPlayer.play(&"reel")
		elif not bool(result.get("performed", false)):
			SfxPlayer.play(&"ui_error")


## Totem escolhido na barra (2026-12-22): um clique (ou F) mostra a
## area 5x5 no mouse; o segundo finca (quem finca e' a mira, TotemAim).
func _handle_totem_hotbar(event: InputEvent) -> bool:
	if not (event.is_action_pressed(USE_TOOL_ACTION) or _is_right_click(event)) or event.is_echo():
		return false
	var hotbar := get_hotbar()
	if hotbar == null or not hotbar.get_selected_item() in ItemData.TOTEMS or _totem_aim == null:
		return false
	if _totem_aim.is_active():
		_totem_aim._unhandled_input(event)
		return true
	_start_totem_aim(hotbar.get_selected_item())
	return true


func _start_totem_aim(item: StringName) -> void:
	if _farm_field() == null:
		_ui.show_notice("O totem só pode ser fincado na fazenda.")
		return
	_ui.close_panels()
	_aimed_totem = item
	_totem_aim.radius = _totem_radius(item)
	_totem_aim.start()
	_ui.show_notice("Clique onde quer fincar o totem (Esc cancela).")


## Teclas 1 a 0 e a roda do mouse escolhem o espaco da barra (fora das telas).
func _handle_hotbar_input(event: InputEvent) -> bool:
	var hotbar := get_hotbar()
	if hotbar == null or _ui.is_panel_open() or has_active_battle():
		return false
	var before := hotbar.get_selected_index()
	var changed := false
	if event is InputEventKey and event.pressed and not event.echo:
		var index := HOTBAR_KEYS.find((event as InputEventKey).physical_keycode)
		if index >= 0:
			hotbar.select(index)
			changed = true
	if event is InputEventMouseButton and event.pressed:
		var button := (event as InputEventMouseButton).button_index
		if button == MOUSE_BUTTON_WHEEL_DOWN:
			hotbar.select(hotbar.get_selected_index() + 1)
			changed = true
		elif button == MOUSE_BUTTON_WHEEL_UP:
			hotbar.select(hotbar.get_selected_index() - 1)
			changed = true
	# Trocar de espaco guarda o totem que estava na mira.
	if changed and hotbar.get_selected_index() != before and _totem_aim != null and _totem_aim.is_active():
		_totem_aim.cancel()
	return changed


## Barra de equipamentos da HUD (null sem interface).
func get_hotbar() -> Hotbar:
	var hud: Control = _ui.get_hud() if _ui != null else null
	return hud.call("get_hotbar") as Hotbar if hud != null and hud.has_method("get_hotbar") else null


## Ferramenta do item escolhido na barra (&"" se a mao esta' vazia ou nao e' ferramenta).
func get_selected_tool() -> StringName:
	var hotbar := get_hotbar()
	return ItemData.tool_of(hotbar.get_selected_item()) if hotbar != null else &""


func get_furniture_placer() -> FurniturePlacer:
	return _furniture


func get_placeable_placer() -> PlaceablePlacer:
	return _placer


func get_seating() -> Seating:
	return _seating


func get_town_life() -> TownLife:
	return _town_life


## Sentar (ou levantar): jogador livre, sem telas abertas.
func _can_sit() -> bool:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	return player != null and player.is_control_enabled() and not player.is_swinging() \
		and not _sleeping and not has_active_battle() \
		and not _ui.is_panel_open() and not _ui.is_monster_selection_open()


func _must_stay_home(npc_id: StringName) -> bool:
	return npc_id == RESEARCHER_ID and is_first_quest_active()


## O mouse so' mexe nos moveis com o jogador livre no mapa.
func _can_use_furniture() -> bool:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	return _can_sit() and not player.is_sitting()


## Melhorias das ferramentas nesta partida.
func get_upgrades() -> ToolUpgrades:
	return _upgrades


## Ferreiro melhorou uma ferramenta: as regras de coleta passam a valer na hora.
## O regador volta cheio.
func _on_tool_upgraded(item_id: StringName, _level: int) -> void:
	SfxPlayer.play(&"upgrade")
	_gathering = _upgrades.gathering(GATHERING_CONFIG)
	if item_id == ItemData.WATERING_CAN:
		set_can_water(_gathering.watering_can_capacity)


func get_can_water() -> int:
	return _can_water


func get_can_water_ratio() -> float:
	return float(_can_water) / float(maxi(1, _gathering.watering_can_capacity))


## Ajusta a agua do regador (testes e o poco).
func set_can_water(value: int) -> void:
	_can_water = clampi(value, 0, _gathering.watering_can_capacity)
	var hotbar := get_hotbar()
	if hotbar != null:
		hotbar.set_water_ratio(get_can_water_ratio())


## True enquanto o jogador segura a tecla de golpear.
func is_tool_held() -> bool:
	return _tool_held


## Fixa o sorteio dos materiais (testes).
func set_gather_seed(value: int) -> void:
	_gather_rng.seed = value


## Arvore ou pedra a frente do jogador que pode ser golpeada (ou null).
## Arvores so' na fazenda: as da floresta e da cidade formam os limites do
## mapa. Pedras valem em qualquer lugar. Com varios alvos, vale o mais perto.
## Fora da fazenda nada e' cortado nem quebrado (2026-12-22): arvores so' na
## fazenda, pedras na fazenda e na caverna (que existe para minerar). Pedrinhas
## quebram com a picareta em todo lugar.
## Arbustos so' contam com o machado na mao, na fazenda: com as outras
## ferramentas nao atrapalham a pedra ou o lote ao lado.
func get_gather_target() -> Node2D:
	var on_farm := _current_farming_field() != null
	# Na caverna e no vulcao as pedras quebram (minerar); no resto, so' na fazenda.
	var in_cave := _regions.get_current_region_id() in [RegionCatalog.CAVE_ID, RegionCatalog.VOLCANO_ID]
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	var best: Node2D = null
	for body: Node2D in _bodies_in_front():
		var kind := Gathering.kind_of(body)
		if kind == &"" or (kind == Gathering.KIND_WOOD and not on_farm):
			continue
		if kind == Gathering.KIND_BUSH and (not on_farm or get_selected_tool() != ToolSwing.TOOL_AXE):
			continue
		if kind == Gathering.KIND_STONE and not on_farm and not in_cave and not Gathering.is_pebble(body):
			continue
		if best == null or body.global_position.distance_squared_to(player.global_position) \
				< best.global_position.distance_squared_to(player.global_position):
			best = body
	return best


## Usa a ferramenta escolhida na barra (tecla F). Cada uma serve para uma
## coisa so': machado nas arvores, picareta nas pedras, regador nos lotes (e no
## poco, para encher), enxada no chao da fazenda e foice nas plantas maduras. Com a ferramenta errada aparece um aviso e nada e'
## gasto; com a mao vazia nada acontece. Golpe no ar nao gasta energia.
## Bater num rochedo faz o personagem tremer e tambem nao gasta energia.
func use_tool() -> Dictionary:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	if player == null or has_active_battle() or _sleeping or _ui.is_panel_open():
		return {"performed": false, "message": ""}
	if not player.is_control_enabled() or player.is_swinging() or player.is_sitting():
		return {"performed": false, "message": ""}
	if _fishing.is_active():
		return _pull_line()
	var aim := _tool_aim(player)
	if aim != Vector2i.ZERO:
		player.get_animator().set_facing(Vector2(aim))
	var target := get_gather_target() if aim != Vector2i.ZERO else null
	var palm := get_palm_in_front()
	if palm != null:
		return _pick_coconut(palm)
	if _placer.get_held_item() != &"":
		# Um por aperto: segurar F nao sai plantando.
		_tool_held = false
		var placing := _placer.place_in_front(Vector2(_player_facing_cell(player)))
		return {"performed": placing.get("action", "") == "placed", "message": "", "placed": placing.get("node")}
	if _selected_fertilizer() != &"":
		return _use_fertilizer(player)
	var tool := get_selected_tool()
	if tool == ItemData.FISHING_ROD:
		return _use_rod(player)
	if tool == ToolSwing.TOOL_WATERING_CAN:
		return _use_watering_can(player)
	if tool == &"":
		return {"performed": false, "message": ""}
	var config: GatheringConfig = _gathering
	# Apontar um lote ou irrigador com o mouse vale mais que a pedra ao lado dele.
	if tool == ToolSwing.TOOL_PICKAXE and (target == null or _mouse_aims):
		var sprinkler := _sprinkler_at(_tool_spot(player)["cell"])
		if sprinkler != null:
			return _break_sprinkler(player, sprinkler)
	if tool == ToolSwing.TOOL_PICKAXE and (target == null or _mouse_aims) and _can_break_plot():
		return _break_plot(player)
	if target == null:
		match tool:
			ToolSwing.TOOL_HOE:
				return _use_hoe(player)
			ToolSwing.TOOL_SICKLE:
				return _use_sickle(player)
		player.swing_tool(tool, config.swing_duration, func() -> void: pass)
		return {"performed": false, "message": "", "tool": tool}
	var kind := Gathering.kind_of(target)
	if Gathering.is_unbreakable(target, config) and tool in [ToolSwing.TOOL_AXE, ToolSwing.TOOL_PICKAXE]:
		# Um golpe por aperto: segurar F nao fica batendo no rochedo.
		_tool_held = false
		player.swing_tool(tool, config.swing_duration, func() -> void: _on_boulder_impact(player, target))
		return {"performed": true, "message": TOO_HARD_NOTICE, "kind": kind, "target": target, "tool": tool,
			"too_hard": true}
	var needed := ToolSwing.TOOL_PICKAXE if kind == Gathering.KIND_STONE else ToolSwing.TOOL_AXE
	if tool != needed:
		return {"performed": false, "tool": tool,
			"message": NEED_AXE_NOTICE if kind == Gathering.KIND_WOOD else NEED_PICKAXE_NOTICE}
	if not _energy.spend(config.energy_per_hit):
		return {"performed": false, "message": TIRED_NOTICE}
	player.swing_tool(tool, config.swing_duration, func() -> void: _on_tool_impact(target))
	return {"performed": true, "message": "", "kind": kind, "target": target, "tool": tool}


## Casa do chao logo a frente dos pes do jogador.
func get_front_cell() -> Vector2i:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if player == null:
		return Vector2i.ZERO
	return Vector2i(((player.global_position + FEET_CENTER) / PlacementGrid.CELL).floor()) + _player_facing_cell(player)


func _feet_cell(player: Node2D) -> Vector2i:
	return Vector2i(((player.global_position + FEET_CENTER) / PlacementGrid.CELL).floor())


## Lado em que a ferramenta da lavoura age (ver _tool_spot).
func _tool_aim(player: Node2D) -> Vector2i:
	return _tool_spot(player)["aim"]


## Mira da ferramenta da lavoura (2026-12-28), sem precisar virar o personagem:
## {"cell": a casa apontada pelo mouse em volta do jogador (diagonais e a que ele
## pisa tambem valem), "aim": o lado dela (ZERO = a que ele pisa)}. Com as outras
## ferramentas, ou o mouse longe ou parado, e' a casa para onde ele olha.
func _tool_spot(player: Node2D) -> Dictionary:
	var facing := _player_facing_cell(player)
	var feet := _feet_cell(player)
	var ahead := {"aim": facing, "cell": feet + facing}
	var tool := get_selected_tool()
	if not _mouse_aims or not tool in [ToolSwing.TOOL_HOE, ToolSwing.TOOL_WATERING_CAN, ToolSwing.TOOL_SICKLE, ToolSwing.TOOL_PICKAXE]:
		return ahead
	var point := _mouse_world()
	var offset := point - _cell_center(feet)
	if offset.length() > _gathering.aim_radius:
		return ahead
	var side := Vector2i.ZERO
	var cell := Vector2i((point / PlacementGrid.CELL).floor())
	if cell != feet:
		side = Vector2i(int(signf(offset.x)), 0) if absf(offset.x) > absf(offset.y) else Vector2i(0, int(signf(offset.y)))
	# Mais longe que as casas vizinhas, vale a vizinha daquele lado.
	if maxi(absi(cell.x - feet.x), absi(cell.y - feet.y)) > 1:
		cell = feet + side
	if tool == ToolSwing.TOOL_PICKAXE:
		# So' os lotes e irrigadores seguem o mouse; nas pedras vale para onde ele olha.
		var plots := _current_farming_field()
		if _sprinkler_at(cell) == null and (plots == null or not bool(plots.call("can_break", cell))):
			return ahead
	elif tool != ToolSwing.TOOL_HOE:
		# Sem lote ali, a mira nao tira o regador do poco a' frente.
		var field := _current_farming_field()
		var width := _gathering.water_side_plots if tool == ToolSwing.TOOL_WATERING_CAN else _gathering.sickle_side_plots
		var cells: Array[Vector2i] = [cell]
		if width > 0:
			cells = _line_cells(feet, side, facing, width)
		if field == null or not cells.any(func(at: Vector2i) -> bool: return field.call("get_plot_at", at) != null):
			return ahead
	return {"aim": side, "cell": cell}


## A casa a `aim` dos pes e as `side` vizinhas de cada lado dela.
static func _line_cells(feet: Vector2i, aim: Vector2i, facing: Vector2i, side: int) -> Array[Vector2i]:
	var along := aim if aim != Vector2i.ZERO else facing
	var across := Vector2i(along.y, along.x).abs()
	var cells: Array[Vector2i] = []
	for i in range(-side, side + 1):
		cells.append(feet + aim + across * i)
	return cells


static func _cell_center(cell: Vector2i) -> Vector2:
	return PlacementGrid.cell_rect(cell).get_center()


## True se a enxada pode arar a casa: chao livre da fazenda ou lote ainda nao preparado.
func can_till(cell: Vector2i) -> bool:
	var field := _current_farming_field()
	if field == null:
		return false
	var plot: Node2D = field.call("get_plot_at", cell)
	if plot != null:
		return int(plot.get("state")) == PlotScript.State.UNPREPARED
	if field.get("any_season") == true:
		return false
	return _placer.is_cell_free(_regions.get_current_instance(), cell, true)


## Sem vizinhas (`side` 0), so' a casa na mira do jogador. Senao, a do lado da
## mira e as `side` vizinhas (mirando para o lado, uma coluna; para cima ou para
## baixo, uma fileira).
func get_front_line(side: int) -> Array[Vector2i]:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if player == null:
		return []
	if side == 0:
		return [_tool_spot(player)["cell"]]
	return _line_cells(_feet_cell(player), _tool_aim(player), _player_facing_cell(player), side)


## Casas que a enxada alcanca: a da mira e, nas melhorias, as seguintes em
## linha. Para no primeiro obstaculo; lote ja' arado nao interrompe.
func get_hoe_cells() -> Array[Vector2i]:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	var field := _current_farming_field()
	var cells: Array[Vector2i] = []
	if player == null or field == null:
		return cells
	var aim := _tool_aim(player)
	var line := get_front_line(_gathering.hoe_side_plots)
	var middle := line[line.size() / 2]
	for first in line:
		# Na casa em que o jogador pisa nao ha' "para a frente": so' uma fileira.
		for i in (_gathering.hoe_length if aim != Vector2i.ZERO else 1):
			var cell := first + aim * i
			if not can_till(cell) and field.call("get_plot_at", cell) == null:
				# A casa bem a frente aparece em vermelho mesmo com obstaculo.
				if cell == middle:
					cells.append(cell)
				break
			cells.append(cell)
	return cells


## Enxada: ara as casas a frente. So' com lotes ja' arados, e' golpe no ar.
func _use_hoe(player: Player) -> Dictionary:
	var field := _current_farming_field()
	if field == null:
		return {"performed": false, "message": ONLY_FARM_NOTICE, "tool": ToolSwing.TOOL_HOE}
	var cell: Vector2i = _tool_spot(player)["cell"]
	var cells := get_hoe_cells().filter(can_till)
	if cells.is_empty() and field.call("get_plot_at", cell) == null:
		return {"performed": false, "message": CANT_TILL_NOTICE, "tool": ToolSwing.TOOL_HOE}
	if cells.is_empty():
		player.swing_tool(ToolSwing.TOOL_HOE, _gathering.swing_duration, func() -> void: pass)
		return {"performed": false, "message": "", "tool": ToolSwing.TOOL_HOE}
	if not _energy.spend(_gathering.hoe_energy):
		return {"performed": false, "message": TIRED_NOTICE}
	player.swing_tool(ToolSwing.TOOL_HOE, _gathering.swing_duration, func() -> void:
		SfxPlayer.play(&"hoe")
		for target: Vector2i in cells:
			if is_instance_valid(field) and bool(field.call("till", target)):
				ToolFx.spawn(player.get_parent(), _cell_center(target), ToolFx.KIND_DIRT))
	return {"performed": true, "message": "", "tool": ToolSwing.TOOL_HOE, "cell": cell}


## Casas que a foice alcanca, no lado da mira.
func _sickle_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if player == null:
		return cells
	var aim := _tool_aim(player)
	for row in (_gathering.sickle_rows if aim != Vector2i.ZERO else 1):
		for cell in get_front_line(_gathering.sickle_side_plots):
			cells.append(cell + aim * row)
	return cells


func _ripe_plots() -> Array[Node2D]:
	var field := _current_farming_field()
	return field.call("get_mature_plots", _sickle_cells()) if field != null else ([] as Array[Node2D])


## Foice: colhe o lote maduro a frente e os dos lados (e as fileiras seguintes,
## com as melhorias). Golpe sem nada maduro
## nao gasta energia.
func _use_sickle(player: Player) -> Dictionary:
	var field := _current_farming_field()
	var cells := _sickle_cells()
	var ripe := not _ripe_plots().is_empty()
	if ripe and not _energy.spend(_gathering.sickle_energy):
		return {"performed": false, "message": TIRED_NOTICE}
	player.swing_tool(ToolSwing.TOOL_SICKLE, _gathering.swing_duration, func() -> void:
		if not is_instance_valid(field):
			return
		for plot: Node2D in field.call("harvest_cells", cells):
			ToolFx.spawn(player.get_parent(), plot.global_position, ToolFx.KIND_LEAF))
	return {"performed": ripe, "message": "", "tool": ToolSwing.TOOL_SICKLE}


## Irrigador colocado na casa, na regiao atual, ou null.
func _sprinkler_at(cell: Vector2i) -> Sprinkler:
	var region := _regions.get_current_instance()
	for node in get_tree().get_nodes_in_group(Sprinkler.GROUP):
		if region != null and region.is_ancestor_of(node) and (node as Sprinkler).get_cell() == cell:
			return node as Sprinkler
	return null


## Picareta num irrigador (2026-12-28): ele sai do chao e volta para a mochila.
func _break_sprinkler(player: Player, sprinkler: Sprinkler) -> Dictionary:
	if not _energy.spend(_gathering.hoe_energy):
		return {"performed": false, "message": TIRED_NOTICE}
	_tool_held = false
	var place := _cell_center(sprinkler.get_cell())
	player.swing_tool(ToolSwing.TOOL_PICKAXE, _gathering.swing_duration, func() -> void:
		if not is_instance_valid(sprinkler) or not sprinkler.is_inside_tree():
			return
		var result := _placer.take(sprinkler)
		_ui.show_notice(String(result.get("message", "")))
		if result.get("action", "") == "taken":
			ToolFx.spawn(player.get_parent(), place, ToolFx.KIND_STONE)
		else:
			# Mochila cheia: ele fica no lugar e a energia volta.
			_energy.restore(_gathering.hoe_energy)
			SfxPlayer.play(&"ui_error"))
	return {"performed": true, "message": "", "tool": ToolSwing.TOOL_PICKAXE, "target": sprinkler}


## Casa do lote que a picareta quebra agora: a da mira.
func _can_break_plot() -> bool:
	var field := _current_farming_field()
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	return field != null and player != null and bool(field.call("can_break", _tool_spot(player)["cell"]))


## Picareta num lote: quebra um por aperto, plantado ou vazio (a planta se perde).
func _break_plot(player: Player) -> Dictionary:
	if not _energy.spend(_gathering.hoe_energy):
		return {"performed": false, "message": TIRED_NOTICE}
	_tool_held = false
	var field := _current_farming_field()
	var cell: Vector2i = _tool_spot(player)["cell"]
	player.swing_tool(ToolSwing.TOOL_PICKAXE, _gathering.swing_duration, func() -> void:
		if is_instance_valid(field) and bool(field.call("break_plot", cell)):
			SfxPlayer.play(&"hoe")
			ToolFx.spawn(player.get_parent(), _cell_center(cell), ToolFx.KIND_DIRT))
	return {"performed": true, "message": "", "tool": ToolSwing.TOOL_PICKAXE, "cell": cell}


## Com a enxada na mao, as casas a frente aparecem em verde (pode arar) ou vermelho.
func _refresh_hoe_mark() -> void:
	var region := _regions.get_current_instance()
	var show := get_selected_tool() == ToolSwing.TOOL_HOE and _current_farming_field() != null and _can_use_furniture()
	if not show:
		if is_instance_valid(_hoe_grid):
			_hoe_grid.visible = false
		return
	if not is_instance_valid(_hoe_grid):
		_hoe_grid = PlacementGrid.new()
		_hoe_grid.name = "HoeGrid"
	var cells := get_hoe_cells()
	var marks := {}
	for cell in cells:
		marks[cell] = can_till(cell)
	_hoe_grid.show_in(region, cells, marks)


## Marca da enxada (null enquanto ela nunca apareceu).
func get_hoe_grid() -> PlacementGrid:
	return _hoe_grid if is_instance_valid(_hoe_grid) else null


## Lotes que o regador molha agora: o da mira (com o regador de bronze, tres).
func get_water_plots() -> Array[Node2D]:
	var field := _current_farming_field()
	if field == null:
		return []
	return field.call("water_area", get_front_line(_gathering.water_side_plots))


## Com o regador ou a foice na mao, os cantos dourados marcam todos os lotes que
## o proximo uso pega. Passa a mira do mouse para o canteiro.
func _refresh_water_mark() -> void:
	var field := _current_farming_field()
	if field == null:
		return
	field.call("set_aim_cell", Vector2i((_mouse_world() / PlacementGrid.CELL).floor()) if _mouse_aims else null)
	var plots: Array[Node2D] = []
	if _can_use_furniture():
		if get_selected_tool() == ToolSwing.TOOL_WATERING_CAN:
			plots = get_water_plots()
		elif get_selected_tool() == ToolSwing.TOOL_SICKLE:
			plots = _ripe_plots()
		elif get_selected_tool() == ToolSwing.TOOL_PICKAXE:
			# O irrigador que a picareta tiraria (os lotes ja' tem a marca normal).
			var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
			var sprinkler := _sprinkler_at(_tool_spot(player)["cell"]) if player != null else null
			if sprinkler != null:
				plots.append(sprinkler)
	field.call("mark_plots", plots)


## Regador: olhando para o poco, enche; senao derrama agua a frente (gasta uma
## regada e energia, seja qual for o numero de lotes) e rega os lotes da mira
## no instante em que a agua cai.
func _use_watering_can(player: Player) -> Dictionary:
	var config: GatheringConfig = _gathering
	if get_well_target() != null:
		set_can_water(config.watering_can_capacity)
		SfxPlayer.play(&"fill")
		ToolFx.spawn(player.get_parent(), player.global_position + Vector2(_player_facing_cell(player)) * config.reach,
			ToolFx.KIND_WATER)
		return {"performed": true, "message": CAN_FULL_NOTICE, "tool": ToolSwing.TOOL_WATERING_CAN, "refilled": true}
	if _can_water <= 0:
		return {"performed": false, "message": EMPTY_CAN_NOTICE, "tool": ToolSwing.TOOL_WATERING_CAN}
	if not _energy.spend(config.water_energy):
		return {"performed": false, "message": TIRED_NOTICE}
	set_can_water(_can_water - 1)
	var plots := get_water_plots()
	var splashes: Array[Vector2] = []
	for plot in plots:
		splashes.append(plot.global_position)
	if splashes.is_empty():
		splashes.append(player.global_position + Vector2(_player_facing_cell(player)) * config.reach)
	player.swing_tool(ToolSwing.TOOL_WATERING_CAN, config.watering_duration, func() -> void:
		SfxPlayer.play(&"water")
		for at in splashes:
			ToolFx.spawn(player.get_parent(), at, ToolFx.KIND_WATER)
		var wet := plots.filter(func(plot: Variant) -> bool: return is_instance_valid(plot))
		for plot: Node2D in wet:
			plot.call("water")
		if not wet.is_empty():
			_farm_lumons.help_water((wet[0] as Node2D).get_parent(), wet))
	return {"performed": true, "message": "", "tool": ToolSwing.TOOL_WATERING_CAN, "plots": plots}


## Adubo escolhido na barra (&"" se for outra coisa).
func _selected_fertilizer() -> StringName:
	var hotbar := get_hotbar()
	var item: StringName = hotbar.get_selected_item() if hotbar != null else &""
	return item if FarmingConfig.shared().fertilizers.has(item) else &""


## Adubo: vai no lote arado e vazio a' frente. Um por aperto.
func _use_fertilizer(player: Player) -> Dictionary:
	_tool_held = false
	var field := _current_farming_field()
	var plot: Node2D = field.call("refresh_target") as Node2D if field != null else null
	if plot == null:
		return {"performed": false, "message": FERTILIZER_NOTICE}
	var item := _selected_fertilizer()
	var result: Dictionary = plot.call("fertilize", item)
	if bool(result["performed"]):
		_inventory.remove_item(item, 1)
		SfxPlayer.play(&"plant")
		ToolFx.spawn(player.get_parent(), plot.global_position, ToolFx.KIND_DIRT)
	return {"performed": result["performed"], "message": result["message"], "plot": plot}


## Vara de pesca (2026-12-23): joga a linha na agua a' frente. Quais peixes
## mordem depende do lugar, da estacao e da hora (FishingConfig).
func _use_rod(player: Player) -> Dictionary:
	_tool_held = false
	var config := FishingConfig.shared()
	var facing := Vector2(_player_facing_cell(player))
	var spot := FishingWater.cast_from(get_tree(), player.global_position, facing, config)
	if spot.is_empty():
		return {"performed": false, "message": NO_WATER_NOTICE, "tool": ItemData.FISHING_ROD}
	if not _energy.spend(config.energy):
		return {"performed": false, "message": TIRED_NOTICE}
	SfxPlayer.play(&"cast")
	_fishing.cast(player, facing, spot["at"], config.available(spot["place"], Season.of_day(_clock.day), _clock.minute),
		_gathering.rod_level)
	return {"performed": true, "message": "", "tool": ItemData.FISHING_ROD}


## F com a linha na agua: pega o peixe que mordeu, ou recolhe.
func _pull_line() -> Dictionary:
	_tool_held = false
	var item := _fishing.pull()
	return {"performed": item != &"", "message": REELED_IN_NOTICE if item == &"" else "", "fish": item}


## O jogador continua livre, com a vara escolhida na barra.
func _can_keep_fishing() -> bool:
	return get_selected_tool() == ItemData.FISHING_ROD and _can_use_furniture()


func get_fishing() -> Fishing:
	return _fishing


## O peixe salta da agua ate' o jogador e entra na mochila.
func _on_fish_caught(item: StringName) -> void:
	SfxPlayer.play(&"fish_catch")
	if _inventory.add_item(item, 1) < 1:
		_ui.show_notice(BAG_FULL_NOTICE)
		return
	_ui.show_notice("%s!" % ItemData.display_name(item))
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	var icon := Sprite2D.new()
	icon.texture = ItemData.icon(item)
	icon.scale = FineSprite.SCALE
	icon.z_index = 5
	add_child(icon)
	icon.global_position = _fishing.get_bobber_position()
	var tween := icon.create_tween()
	tween.tween_property(icon, "global_position", player.global_position + Vector2(0, -48), 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.6)
	tween.tween_property(icon, "modulate:a", 0.0, 0.2)
	tween.tween_callback(icon.queue_free)


## Texto dourado solto no mapa (o "!" da pesca).
func _world_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	label.add_theme_color_override("font_outline_color", Palette.TEXT_OUTLINE)
	label.add_theme_constant_override("outline_size", 3)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


## Poco ou fonte a frente do jogador (ou null).
func get_well_target() -> Node2D:
	for body: Node2D in _bodies_in_front():
		if WATER_SCENES.has(body.scene_file_path):
			return body
	return null


func _current_farming_field() -> Node:
	var region := _regions.get_current_instance()
	return region.find_child(FARM_FIELD_NODE, true, false) if region != null else null


## Corpos solidos logo a frente dos pes do jogador.
func _bodies_in_front() -> Array[Node2D]:
	var found: Array[Node2D] = []
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	var region := _regions.get_current_instance()
	if player == null or region == null:
		return found
	var shape := CircleShape2D.new()
	shape.radius = 7.0
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, player.global_position + Vector2(_player_facing_cell(player)) * _gathering.reach)
	query.collision_mask = 1
	query.collide_with_areas = false
	if player is CollisionObject2D:
		query.exclude = [(player as CollisionObject2D).get_rid()]
	for hit: Dictionary in region.get_world_2d().direct_space_state.intersect_shape(query, 8):
		var body := hit.get("collider") as Node2D
		if body != null:
			found.append(body)
	return found


## Coqueiro logo a frente do jogador (null se nao houver).
func get_palm_in_front() -> CoconutPalm:
	for body: Node2D in _bodies_in_front():
		if body is CoconutPalm:
			return body as CoconutPalm
	return null


## Colhe o coco do dia (F ou um clique): sem ferramenta e sem energia.
func _pick_coconut(palm: CoconutPalm) -> Dictionary:
	_tool_held = false
	palm.sway()
	if not palm.has_coconuts:
		return {"performed": false, "message": BARE_PALM_NOTICE, "palm": palm}
	if not palm.has_coconut(_clock.day):
		return {"performed": false, "message": NO_COCONUT_NOTICE, "palm": palm}
	if _inventory.add_item(ItemData.COCONUT, 1) < 1:
		return {"performed": false, "message": BAG_FULL_NOTICE, "palm": palm}
	palm.harvest(_clock.day)
	SfxPlayer.play(&"harvest")
	return {"performed": true, "message": COCONUT_NOTICE, "palm": palm, "coconut": true}


## Come um item que devolve energia (colheita crua, coco ou prato). Energia cheia: nao gasta o item.
func eat_item(item_id: StringName) -> Dictionary:
	var amount := ItemData.energy_amount(item_id)
	if amount <= 0 or _inventory.get_count(item_id) < 1:
		return {"eaten": false, "message": ""}
	if _energy.get_energy() >= _energy.get_max():
		return {"eaten": false, "message": ENERGY_FULL_NOTICE}
	var before := _energy.get_energy()
	_energy.restore(amount)
	_inventory.remove_item(item_id, 1)
	SfxPlayer.play(&"eat")
	return {"eaten": true, "message": ATE_NOTICE % [ItemData.display_name(item_id), _energy.get_energy() - before]}


## Ferramenta batendo num rochedo: faiscas e o corpo inteiro tremendo.
func _on_boulder_impact(player: Player, target: Node2D) -> void:
	SfxPlayer.play(&"pick_clank")
	if target != null and is_instance_valid(target):
		var at := player.global_position + Vector2(_player_facing_cell(player)) * _gathering.reach
		ToolFx.spawn(target.get_parent(), at + Vector2(0, -6), ToolFx.KIND_STONE)
	player.get_tool_swing().recoil(_gathering.recoil_duration, _gathering.recoil_strength)


func _on_tool_impact(target: Node2D) -> void:
	if target == null or not is_instance_valid(target):
		return
	if target.has_meta(CaveFloor.SLEEPER_META) and _wake_sleeper(target):
		return
	var result := Gathering.hit(target, _gathering)
	if StringName(result["kind"]) == Gathering.KIND_STONE and not bool(result["broken"]):
		# O companheiro de Pedra bate junto.
		for i in _farm_lumons.stone_hits(target.global_position):
			if not bool(result["broken"]):
				result = Gathering.hit(target, _gathering)
	if StringName(result["kind"]) == Gathering.KIND_BUSH:
		SfxPlayer.play(&"harvest")
		ToolFx.spawn(target.get_parent(), target.global_position + Vector2(0, -6), ToolFx.KIND_LEAF)
		if bool(result["broken"]):
			_break_gatherable(target, Gathering.KIND_BUSH)
		return
	var wood := StringName(result.get("kind", &"")) == Gathering.KIND_WOOD
	SfxPlayer.play(&"axe_hit" if wood else &"pick_hit")
	if bool(result.get("broken", false)):
		SfxPlayer.play_later(&"tree_fall" if wood else &"rock_break", BREAK_SOUND_DELAY)
	var fx_kind := ToolFx.KIND_WOOD if StringName(result.get("kind", &"")) == Gathering.KIND_WOOD else ToolFx.KIND_STONE
	ToolFx.spawn(target.get_parent(), target.global_position + Vector2(0, -6), fx_kind)
	var sprite := target.get_node_or_null("Sprite") as Node2D
	if not bool(result.get("broken", false)):
		if sprite != null:
			var shake := target.create_tween()
			for dx: float in [2.0, -2.0, 1.0, 0.0]:
				shake.tween_property(sprite, "position:x", dx, 0.04)
		return
	_break_gatherable(target, StringName(result["kind"]))


## Arvore, pedra ou arbusto quebrado: some (sem renascer) e deixa os materiais no chao.
func _break_gatherable(target: Node2D, kind: StringName) -> void:
	var shape := target.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape != null:
		shape.set_deferred("disabled", true)
	var parent := target.get_parent()
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	var origin := target.global_position
	var items: Array[StringName] = []
	items.resize(Gathering.roll_drop_count(target, _gathering, _gather_rng))
	items.fill(Gathering.drop_item(target, kind))
	if target.has_meta(CaveFloor.KEY_META):
		var cave := _regions.get_current_instance() as CaveFloor
		if cave != null:
			cave.reveal_key(origin + Vector2(0, 4))
			SfxPlayer.play_later(&"key", BREAK_SOUND_DELAY * 3.0)
	if kind == Gathering.KIND_WOOD:
		for i in _gathering.seeds_per_tree:
			items.append(PlaceableCatalog.TREE_SEED)
	for item in items:
		var drop := ItemDrop.new()
		drop.name = "Drop_%s" % kind
		parent.add_child(drop)
		var to := origin + Vector2(_gather_rng.randf_range(-14.0, 14.0), _gather_rng.randf_range(2.0, 12.0))
		drop.setup(item, _inventory, player, _gathering, origin + Vector2(0, -4), to)
	var fade := target.create_tween()
	fade.tween_property(target, "modulate:a", 0.0, 0.25)
	fade.tween_callback(target.queue_free)


func _process(_delta: float) -> void:
	_refresh_world_pause()
	_clock.paused = not _can_time_flow()
	_repeat_held_tool()


## Com um bau, uma conversa, uma batalha ou qualquer tela aberta o mundo para (jogador,
## moradores, animais, itens no chao); so' a interface continua (2026-12-24).
## Cutscenes conversam com o mundo andando.
func _refresh_world_pause() -> void:
	var stop: bool = (_ui.is_panel_open() or _ui.is_monster_selection_open() or has_active_battle()) and not is_cutscene_running()
	if get_tree().paused != stop:
		get_tree().paused = stop


## A marca da enxada consulta colisoes: atualizada no passo fisico.
func _physics_process(_delta: float) -> void:
	if Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down") != Vector2.ZERO:
		_mouse_aims = false
	_refresh_hoe_mark()
	_refresh_water_mark()


## Com F segurado, emenda um golpe no outro. Para ao soltar a tecla, ao abrir
## uma tela ou numa batalha (use_tool recusa) e quando a energia acaba.
func _repeat_held_tool() -> void:
	if not _tool_held:
		return
	if not Input.is_action_pressed(USE_TOOL_ACTION):
		_tool_held = false
		return
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	if player == null or player.is_swinging():
		return
	# Segurando o botao, espera a mira chegar num lado com servico.
	if not _farm_tool_has_work(get_selected_tool()):
		return
	_try_use_tool()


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


## Estacao (2026-12-22): Season.today acompanha o relogio; as arvores da regiao
## ativa trocam de copa quando a estacao muda.
func _sync_season() -> void:
	var before := Season.current()
	Season.today = _clock.day
	if Season.current() != before and _regions != null:
		SeasonalTrees.apply(_regions.get_current_instance(), Season.current())


## Na virada para uma estacao nova, as plantas fora de epoca murcham.
func _wither_out_of_season() -> int:
	var count := 0
	# Guardiao de Fogo acordado: nada mais murcha no sitio.
	if MainQuest.is_awake(MainQuest.FIRE):
		return count
	for plot in get_tree().get_nodes_in_group(PLOT_GROUP):
		if plot.get_parent().get("any_season") == true:
			continue
		if not CropData.grows_in(StringName(plot.get("crop_id")), Season.current()) and bool(plot.call("wither")):
			count += 1
	return count


## Loja de sementes: no lugar das sementes do estoque, as da estacao atual
## (e as outras, depois da estufa da vila).
func _season_stock(stock: Array[StringName]) -> Array[StringName]:
	var out: Array[StringName] = []
	var has_seeds := false
	for id: StringName in stock:
		if CropData.is_seed(id):
			has_seeds = true
		else:
			out.append(id)
	if has_seeds:
		var seeds: Array[StringName] = []
		for crop: StringName in CropData.for_season(Season.current()):
			seeds.append(CropData.seed_item(crop))
		# Com a estufa pronta, as sementes das outras estacoes vem depois.
		if VillageProjects.is_done(VillageProjects.GREENHOUSE):
			for crop: StringName in CropData.ids():
				if not CropData.seed_item(crop) in seeds:
					seeds.append(CropData.seed_item(crop))
		out = seeds + out
	return out


## Relogio da HUD, luz do mundo e encontros dia/noite da regiao ativa.
func _refresh_time_of_day() -> void:
	_sync_season()
	if not _quest_busy:
		_play_region_music()
	var night := _clock.is_night()
	_ui.show_clock(_clock.day, _clock.get_time_text(), night)
	for lamp in get_tree().get_nodes_in_group(LampPost.GROUP):
		(lamp as LampPost).set_lit(night)
	night = _is_night_here()
	NightRooms.apply(_regions.get_current_instance(), night)
	var indoor := INDOOR_REGIONS.has(_regions.get_current_region_id())
	_tint.color = _clock.config.indoor_tint if indoor else _outdoor_tint()
	var cave := _regions.get_current_instance() as CaveFloor
	if cave != null:
		_tint.color = CaveRules.tint_for(cave.get_floor(), CAVE_CONFIG)
	if _regions.get_current_region_id() == RegionCatalog.VOLCANO_ID:
		var floor_tint := _clock.config.volcano_min_tint
		var tint := _tint.color
		tint.r = maxf(tint.r, floor_tint.r)
		tint.g = maxf(tint.g, floor_tint.g)
		tint.b = maxf(tint.b, floor_tint.b)
		_tint.color = tint
	_refresh_cave_light(cave != null)
	_refresh_lantern()
	var ranch := _regions.get_current_instance() as RanchInterior
	if ranch != null:
		ranch.set_night(night)
	get_tree().call_group(LumonPen.GROUP, &"set_night", night)
	MapLumon.night_now = night
	get_tree().call_group(MapLumon.GROUP, &"set_night", night)
	var encounters := _current_encounter_node()
	if encounters != null and encounters.has_method("set_night") and bool(encounters.get("night")) != night:
		encounters.call("set_night", night)


## Noite no relogio ou numa regiao onde nunca amanhece (o cemiterio).
func _is_night_here() -> bool:
	return _clock.is_night() or RegionCatalog.is_always_night(_regions.get_current_region_id())


## Luz do ceu na regiao atual.
func _outdoor_tint() -> Color:
	return _clock.config.cemetery_tint if RegionCatalog.is_always_night(_regions.get_current_region_id()) else _clock.current_tint()


## Cama: de noite dorme direto; antes disso pergunta se dorme ate' amanha ou
## so' descansa ate' a noite (Esc ou o X desistem).
func _on_bed_sleep_requested(_bed: Node) -> void:
	if _sleeping:
		return
	if _clock.is_night():
		sleep()
		return
	ask_bed_choice()


func ask_bed_choice() -> void:
	_set_player_control(false)
	var panel: Control = _ui.get_confirm_panel()
	panel.closed.connect(_on_bed_choice_closed, CONNECT_ONE_SHOT)
	_ui.open_confirm(BED_TITLE, BED_TEXT % _clock.get_time_text(), BED_SLEEP, BED_REST, false)


func _on_bed_choice_closed() -> void:
	var choice := int(_ui.get_confirm_panel().get("last_answer"))
	if choice == 1:
		sleep()
	elif choice == 0:
		rest_until_night()
	else:
		_set_player_control(true)


## Descansa na cama ate' o comeco da noite: a tela escurece e o relogio pula
## para as 20:00 do mesmo dia. Nao passa o dia, nao salva e nao repoe energia.
func rest_until_night() -> void:
	if _sleeping or _clock.is_night():
		_set_player_control(true)
		return
	_sleeping = true
	_leave_seat()
	_set_player_control(false)
	_ui.close_panels()
	await _fade_to(1.0)
	_clock.set_time(_clock.day, _clock.night_start())
	await _fade_to(0.0)
	_sleeping = false
	_set_player_control(true)
	_ui.show_notice(BED_RESTED % _clock.get_time_text())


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
	_leave_seat()
	_set_player_control(false)
	_ui.close_panels()
	MusicPlayer.request_stop(self)
	SfxPlayer.play(&"faint" if passed_out else &"sleep")
	await _fade_to(1.0)
	var lost := 0
	if passed_out:
		lost = _clock.pass_out_penalty(_economy.get_coins())
		if lost > 0:
			_economy.remove_coins(lost)
	# A caixa de vendas paga de manha, depois da conta do desmaio.
	var sales := _economy.settle()
	# A estufa cresce mesmo sem o jogador ter entrado nela nesta partida aberta.
	if VillageProjects.is_done(VillageProjects.GREENHOUSE):
		_regions.ensure_region(RegionCatalog.GREENHOUSE_ID)
	for plot in get_tree().get_nodes_in_group(PLOT_GROUP):
		# Guardiao da Floresta acordado: a fazenda cresce mais rapido (a estufa nao).
		if MainQuest.is_awake(MainQuest.GRASS) and plot.get_parent().get("any_season") != true:
			plot.call("advance_time", MainQuestConfig.shared().growth_speed)
		else:
			plot.call("advance_day")
	# A estacao vira na manha seguinte: o que nao cresce nela murcha antes de
	# as criaturas trabalharem (elas limpam as plantas secas e replantam).
	var season_before := Season.current()
	Season.today = _clock.day + 1
	var withered := 0
	if Season.current() != season_before:
		withered = _wither_out_of_season()
	# De manha os irrigadores regam os lotes em volta.
	for sprinkler in get_tree().get_nodes_in_group(Sprinkler.GROUP):
		(sprinkler as Sprinkler).water()
	var farm := _regions.get_instance(RegionCatalog.FARM_ID)
	if farm != null:
		MainQuestYard.water_near_tree(farm.find_child(FARM_FIELD_NODE, true, false))
	# De manha as criaturas dos totens colhem, replantam e regam.
	var totems := get_tree().get_nodes_in_group(FarmTotemScript.GROUP)
	var news: Array[String] = []
	for totem in totems:
		totem.call("advance_day")
		if totem is WorkTotem:
			for grown in (totem as WorkTotem).last_grown:
				news.append("%s subiu de nível treinando" % grown)
	LumonJobs.feed_animals(_inventory)
	for sapling in get_tree().get_nodes_in_group(Sapling.GROUP):
		(sapling as Sapling).advance_day()
	var hungry := Ranch.advance_day()
	news.append_array(LumonJobs.advance_day(_clock.day, _economy, totems))
	var projects := VillageProjects.advance_day()
	GameState.clear_meals()
	GameState.heal_monster_full()
	if passed_out:
		_energy.restore_after_pass_out()
	else:
		_energy.refill()
		Achievements.unlock(&"first_sleep")
	if _regions.get_current_region_id() != RegionCatalog.CABIN_ID or _regions.get_current_spawn_id() != BED_SPAWN:
		_regions.change_region(RegionCatalog.CABIN_ID, BED_SPAWN)
	_move_player_to_bed()
	_clock.start_next_day()
	SfxPlayer.play(&"morning")
	await _fade_to(0.0)
	_sleeping = false
	_play_region_music()
	_set_player_control(true)
	var notice := Season.label(_clock.day)
	if Season.day_in_season(_clock.day) == 1:
		notice = "Começou %s! %s" % [Season.display_name(Season.current()).to_lower(), notice]
	if passed_out:
		notice = "Você desmaiou de cansaço... %s (-%d moedas)" % [Season.label(_clock.day), lost]
	if withered > 0:
		notice += " - %d planta(s) secaram" % withered
	if hungry > 0:
		notice += " - %d animal(is) sem ração" % hungry
	for line in news:
		notice += " - " + line
	for project in projects:
		notice += " - %s" % VillageConfig.shared().project(project)["ready"]
	for id in MainQuest.claim_rubies():
		notice += " - " + MainQuest.NOTICE_RUBY_GIVEN % MonsterCatalog.get_monster(id).display_name
	var visitor := Couple.visitor(_clock.day)
	if visitor != &"":
		notice += " - %s veio visitar você" % YouthYard.data_of(visitor).npc_name
	_deliver_thalassor_letter()
	if int(sales["total"]) > 0:
		if _ui.is_dialog_open():
			notice += " - Vendas: +%d moedas" % sales["total"]
		else:
			_ui.open_sales_panel(sales)
	if save_game() == OK:
		notice += " - Jogo salvo"
	_ui.show_notice(notice)


## Derrota com a equipe toda sem forcas: o jogador cai, a tela escurece e ele
## acorda no hospital com todos os Lumons curados. Nao passa o tempo nem custa
## moedas.
func faint_to_hospital(extra_notice: String = "") -> void:
	if _sleeping:
		return
	_sleeping = true
	_leave_seat()
	_set_player_control(false)
	_ui.close_panels()
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	var body: Node2D = player.get_animator() if player != null else null
	SfxPlayer.play(&"faint")
	if body != null:
		var fall := create_tween()
		fall.tween_property(body, "rotation", PI / 2.0, FAINT_FALL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await fall.finished
	await _fade_to(1.0)
	if body != null:
		body.rotation = 0.0
	GameState.heal_monster_full()
	_regions.change_region(RegionCatalog.HOSPITAL_ID, FAINT_SPAWN)
	await _fade_to(0.0)
	_sleeping = false
	_set_player_control(true)
	_ui.show_notice(FAINT_NOTICE + extra_notice, 5.0)


## Acorda ao lado da cama, mesmo que ela tenha mudado de lugar.
func _move_player_to_bed() -> void:
	var region := _regions.get_current_instance() as RegionBase
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if region != null and player != null:
		player.global_position = _furniture.get_wake_position(region)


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


## Nova partida: sem Lumon confirmado em GameState, o jogador acorda na cabana
## e recebe a primeira missao (ir a cidade falar com a pesquisadora, que abre
## a escolha do inicial). So e' chamada aqui (ao carregar o jogo).
func _begin_new_game_if_needed() -> void:
	_refresh_quest()
	if _loaded_game:
		# Jogo salvo: acorda na cama, na manha do dia salvo.
		_regions.change_region.call_deferred(RegionCatalog.CABIN_ID, BED_SPAWN)
		_move_player_to_bed.call_deferred()
		_ui.show_notice(Season.label(_clock.day), 3.0)
		return
	if GameState.is_selection_confirmed():
		return
	Achievements.reset()
	if PlayerProfile.intro_pending:
		# Vindo da criacao de personagem: a abertura termina na cabana.
		PlayerProfile.intro_pending = false
		play_intro.call_deferred()
		return
	# Partida nova: acorda dentro da cabana, ao lado da cama. Deferido para
	# rodar depois do inicio (tambem deferido) do RegionManager.
	_regions.change_region.call_deferred(RegionCatalog.CABIN_ID, BED_SPAWN)
	_ui.show_notice(FIRST_QUEST_NOTICE, 5.0)


## Toca a abertura (IntroCutscene). Pulada ou nao, termina na cabana, as 6:00
## do dia 1, com o controle de volta e a primeira missao.
func play_intro() -> void:
	if _cutscene == null:
		_cutscene = CutscenePlayer.new()
		_cutscene.name = "Cutscene"
		add_child(_cutscene)
		_cutscene.bind(_regions, _ui, _clock, _fade_to)
	if _cutscene.is_running():
		return
	_cutscene.finished.connect(_on_intro_finished, CONNECT_ONE_SHOT)
	_cutscene.play(IntroCutscene.steps(_hide_residents))


func get_cutscene() -> CutscenePlayer:
	return _cutscene


func is_cutscene_running() -> bool:
	return _cutscene != null and _cutscene.is_running()


func _hide_residents() -> void:
	for npc: Npc in _town_life.residents():
		npc.set_present(false)


func _on_intro_finished(skipped: bool) -> void:
	if skipped:
		await _fade_to(1.0)
		_clock.set_time(1, IntroCutscene.MORNING_MINUTE)
		_regions.change_region(RegionCatalog.CABIN_ID, BED_SPAWN)
	_ui.set_cutscene_mode(false)
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	if player != null:
		player.visible = true
		player.set_puppet(false)
		player.set_control_enabled(true)
	_town_life.snap()
	_refresh_time_of_day()
	if skipped:
		await _fade_to(0.0)
	_ui.show_notice(FIRST_QUEST_NOTICE, 5.0)


## Placa de missao da HUD: a primeira missao fica ativa ate escolher o inicial.
func _refresh_quest() -> void:
	if not GameState.is_selection_confirmed():
		_ui.show_quest(FIRST_QUEST_TEXT)
		return
	if MainQuest.settle():
		_refresh_heart_map()
	_ui.show_quest(_quest_text())


## Objetivo da historia: O Coracao do Vale e, depois dele, o Quinto Guardiao.
func _quest_text() -> String:
	if SecondLumon.is_ready():
		return SecondLumon.QUEST_TEXT
	return FifthQuest.quest_text() if MainQuest.is_done() else MainQuest.quest_text()


## True enquanto a primeira missao (pegar o Lumon inicial) nao foi cumprida.
func is_first_quest_active() -> bool:
	return not GameState.is_selection_confirmed()


## Mapa atual de acordo com a etapa da missao principal.
func _refresh_heart_map() -> void:
	var region := _regions.get_current_instance()
	if region is RegionBase:
		_connect_region(region)


## Entrega os rubis e itens de teste (test_start_souls/test_start_items).
func _grant_test_start() -> void:
	var souls := GameState.get_soul_inventory()
	for soul_id: StringName in test_start_souls:
		if not souls.has_soul(soul_id):
			souls.add_soul(soul_id)
	for item_id: StringName in test_start_items:
		_inventory.add_item(item_id, int(test_start_items[item_id]))


## TEMPORARIO: completa o bau da casa com os ingredientes, uma vez por sessao.
func _stock_test_chest() -> void:
	var cabin := _regions.get_current_instance() as CabinInterior
	if test_chest_food <= 0 or _test_chest_stocked or cabin == null:
		return
	for node in get_tree().get_nodes_in_group(CHEST_GROUP):
		if not cabin.is_ancestor_of(node) or not node is Chest:
			continue
		var storage := (node as Chest).storage
		for id: StringName in ItemData.item_ids():
			if CookingConfig.shared().is_ingredient(id) and storage.get_count(id) < test_chest_food:
				storage.add_item(id, test_chest_food - storage.get_count(id))
		_test_chest_stocked = true
		return


func _on_monster_selected(monster_id: StringName) -> void:
	if not GameState.confirm_monster_selection(monster_id):
		return
	_refresh_quest()
	_grant_test_start()
	Achievements.unlock(&"first_lumon")
	var monster := GameState.get_selected_monster()
	if monster != null:
		_ui.show_notice("%s agora é o seu parceiro! Missão cumprida." % monster.display_name, 4.5)
	if _talking_npc != null and is_instance_valid(_talking_npc):
		_talking_npc.end_talk()
	_talking_npc = null
	if not has_active_battle() and not _sleeping:
		_set_player_control(true)


## Liga/desliga o controle do jogador (bloqueado durante a selecao inicial).
func _set_player_control(enabled: bool) -> void:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP)
	if player != null and player.has_method("set_control_enabled"):
		player.call("set_control_enabled", enabled)


## Monstro escolhido pelo jogador (via GameState), ou null antes de escolher.
func get_selected_monster() -> MonsterData:
	return GameState.get_selected_monster()


## Levanta sem voltar para o lugar de antes (o jogador foi para outro mapa).
func _leave_seat() -> void:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	if player != null:
		player.stand_up(false)


func _on_region_changed(_region_id: StringName, _spawn_id: StringName) -> void:
	_play_arrival(_region_id)
	_leave_seat()
	if _totem_aim != null:
		_totem_aim.cancel()
	_connect_region(_regions.get_current_instance())
	_stock_test_chest()
	var ranch := _regions.get_current_instance() as RanchInterior
	if ranch != null:
		ranch.refresh()
		ranch.set_night(_clock.is_night(), true)
	_play_region_music()
	_refresh_time_of_day()
	if _region_id == RegionCatalog.BEACH_ID and GameState.get_thalassor_stage() == ThalassorQuest.Stage.LETTER \
			and not is_cutscene_running():
		play_boat_repair.call_deferred()


## Trilha e som de ambiente da regiao ativa, de dia ou de noite (Soundscape). A
## batalha e o chefe tem a deles; ao voltar, a da regiao retoma onde parou.
func _play_region_music() -> void:
	if has_active_battle() or _sleeping or _regions == null or _regions.get_current_instance() == null:
		return
	MusicPlayer.request_place(self, _regions.get_current_region_id(), _is_night_here())


## Som de chegar num mapa: porta (casas), escada (caverna) ou uma passagem.
func _play_arrival(region_id: StringName) -> void:
	var indoor := INDOOR_REGIONS.has(region_id)
	if not _sleeping:
		if region_id == CAVE_REGION:
			SfxPlayer.play(&"stairs")
		else:
			SfxPlayer.play(&"door_open" if indoor or _was_indoor else &"travel")
	_was_indoor = indoor


## Chao debaixo dos pes do jogador, para o som do passo.
func _step_sound() -> StringName:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	return StepSurface.at(_regions.get_current_instance(), _regions.get_current_region_id(), player.global_position)


## Liga os sinais dos objetos da regiao ativa aos sistemas globais. A conexao
## e' idempotente e feita por regiao: vale para a fazenda e para qualquer
## regiao futura que tenha canteiro ou caixa de vendas.
func _connect_region(region: Node2D) -> void:
	if test_volcano_elevator and _regions.get_current_region_id() == RegionCatalog.FARM_ID:
		_add_test_elevator(region)
	if region == null:
		return
	Season.today = _clock.day
	SeasonalTrees.apply(region, Season.current())
	if region is RegionBase and _regions.get_current_region_id() == RegionCatalog.FARM_ID:
		RanchYard.refresh(region as RegionBase)
		_regions.connect_exits(region)
		_grow_farm_ores(region as RegionBase)
		_farm_lumons.refresh(region as RegionBase, get_tree().get_first_node_in_group(PLAYER_GROUP))
	else:
		_farm_lumons.refresh(null, null)
	if region is RegionBase:
		MainQuestYard.refresh(region as RegionBase, _regions.get_current_region_id())
		FifthQuestYard.refresh(region as RegionBase, _regions.get_current_region_id())
	if region is RegionBase and YouthYard.refresh(region as RegionBase, _regions.get_current_region_id(), _clock.day):
		_town_life.snap.call_deferred()
	if region is RegionBase and VillageYard.refresh(region as RegionBase, _regions.get_current_region_id()):
		_regions.connect_exits(region)
		# Obra nova no caminho dos moradores: eles refazem a rota.
		_town_life.snap.call_deferred()
	var field := region.find_child(FARM_FIELD_NODE, true, false)
	if field != null and field.has_signal("harvested"):
		var on_harvested := Callable(self, "_on_harvested")
		if not field.is_connected(&"harvested", on_harvested):
			field.connect(&"harvested", on_harvested)
		if field.has_method("bind_player"):
			field.call("bind_player", get_tree().get_first_node_in_group(PLAYER_GROUP))
		if field.has_method("bind_inventory"):
			field.call("bind_inventory", _inventory)
		field.set("selected_item", func() -> StringName:
			var bar := get_hotbar()
			return bar.get_selected_item() if bar != null else &"")
		var on_field_message := Callable(_ui, "show_notice").bind(3.5)
		if field.has_signal("message") and not field.is_connected(&"message", on_field_message):
			field.connect(&"message", on_field_message)
	var on_pickup := Callable(self, "_on_pickup_requested")
	for node in get_tree().get_nodes_in_group(TablePickup.GROUP):
		if region.is_ancestor_of(node) and not node.is_connected(&"pickup_requested", on_pickup):
			node.connect(&"pickup_requested", on_pickup)
	var open_totem := Callable(_ui, "open_totem_panel")
	for node in get_tree().get_nodes_in_group(FarmTotemScript.GROUP):
		if region.is_ancestor_of(node) and not node.is_connected(&"interaction_requested", open_totem):
			node.connect(&"interaction_requested", open_totem)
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
	var open_craft := Callable(_ui, "open_craft_panel")
	for node in get_tree().get_nodes_in_group(Workbench.GROUP):
		if region.is_ancestor_of(node) and not node.is_connected(&"interaction_requested", open_craft):
			node.connect(&"interaction_requested", open_craft)
	var on_sleep := Callable(self, "_on_bed_sleep_requested")
	for node in get_tree().get_nodes_in_group(BED_GROUP):
		if region.is_ancestor_of(node) and not node.is_connected(&"sleep_requested", on_sleep):
			node.connect(&"sleep_requested", on_sleep)
	var on_cave := Callable(self, "_on_cave_message")
	var on_enter := Callable(self, "_on_cave_enter_requested")
	for node in get_tree().get_nodes_in_group(CaveEntrance.GROUP):
		if region.is_ancestor_of(node) and not node.is_connected(&"message", on_cave):
			node.connect(&"message", on_cave)
		if region.is_ancestor_of(node) and not node.is_connected(&"enter_requested", on_enter):
			node.connect(&"enter_requested", on_enter)
	for node in get_tree().get_nodes_in_group(NoticeSign.GROUP):
		if region.is_ancestor_of(node) and not node.is_connected(&"message", on_cave):
			node.connect(&"message", on_cave)
	# A casa refeita (reforma) traz um fogao novo, ainda sem ligacao.
	if region is CabinInterior and not (region as CabinInterior).rebuilt.is_connected(_connect_region):
		(region as CabinInterior).rebuilt.connect(_connect_region.bind(region))
	var on_spot := Callable(self, "_on_spot_used")
	for node in get_tree().get_nodes_in_group(InteractSpot.GROUP):
		if region.is_ancestor_of(node) and not node.is_connected(&"used", on_spot):
			node.connect(&"used", on_spot)
	_refresh_quest_spots()
	if region is CaveFloor:
		var floor_node := region as CaveFloor
		if not floor_node.message.is_connected(_on_cave_message):
			floor_node.message.connect(_on_cave_message)
		if not floor_node.climb_requested.is_connected(climb_cave):
			floor_node.climb_requested.connect(climb_cave)
		if not floor_node.leave_requested.is_connected(leave_cave):
			floor_node.leave_requested.connect(leave_cave)
		if not floor_node.summit_requested.is_connected(go_to_summit):
			floor_node.summit_requested.connect(go_to_summit)
	if region is VolcanoRegion:
		var volcano := region as VolcanoRegion
		if not volcano.leave_requested.is_connected(leave_volcano):
			volcano.leave_requested.connect(leave_volcano)
		volcano.refresh_rocks(_clock.day)
		MainQuestYard.clear_rocks(volcano)
	var on_talk := Callable(self, "_on_npc_talk_requested")
	for node in get_tree().get_nodes_in_group(Npc.GROUP):
		if region.is_ancestor_of(node) and not node.is_connected(&"talk_requested", on_talk):
			node.connect(&"talk_requested", on_talk)
	var encounters := region.find_child(ENCOUNTER_NODE_NAME, true, false)
	if encounters != null and encounters.has_signal("encounter_triggered"):
		var on_encounter := Callable(self, "_on_wild_encounter_requested")
		if not encounters.is_connected(&"encounter_triggered", on_encounter):
			encounters.connect(&"encounter_triggered", on_encounter)


## Conversa com um morador: o jogador para, a caixa mostra as falas e, se o
## morador tiver um servico (venda/hospital), o painel abre em seguida.
func _on_npc_talk_requested(npc: Npc) -> void:
	if npc == null or has_active_battle() or _ui.is_panel_open() or _ui.is_monster_selection_open():
		if npc != null:
			npc.end_talk()
		return
	_set_player_control(false)
	_talking_npc = npc
	if YouthYard.has(npc.routine_id):
		var hotbar := get_hotbar()
		_friend_talk.start(npc, hotbar.get_selected_item() if hotbar != null else &"")
		return
	var box: Control = _ui.get_dialog_box()
	if not box.is_connected(&"finished", _on_dialog_finished):
		box.connect(&"finished", _on_dialog_finished)
	var lines := npc.lines
	if npc.service == Npc.SERVICE_RESEARCH and GameState.is_selection_confirmed() \
			and not npc.lines_after.is_empty():
		lines = npc.lines_after
	_telling_iara = npc.service == Npc.SERVICE_RESEARCH and GameState.is_selection_confirmed() \
		and MainQuest.step() == MainQuest.Step.TELL
	if _telling_iara:
		lines = PackedStringArray(MainQuest.LINES_IARA)
	_gifting = npc.service == Npc.SERVICE_RESEARCH and not _telling_iara and SecondLumon.is_ready()
	if _gifting:
		_ui.open_dialog(npc.npc_name, PlayerProfile.fmt_lines(SecondLumon.lines()), SecondLumon.choices(), true)
		return
	if npc.service == Npc.SERVICE_FISHER:
		if GameState.get_thalassor_stage() == ThalassorQuest.Stage.LETTER:
			# Veio pela carta: a conversa e' a cutscene do conserto do barco.
			npc.end_talk()
			_talking_npc = null
			_set_player_control(true)
			play_boat_repair()
			return
		lines = ThalassorQuest.lines_for(GameState.get_thalassor_stage(), _clock.day, GameState.get_thalassor_day())
		if not FifthQuest.fisher_lines().is_empty():
			lines = PackedStringArray(FifthQuest.fisher_lines())
		if not GameState.is_rod_given():
			lines = lines + PackedStringArray(ThalassorQuest.LINES_ROD)
	_ui.open_dialog(npc.npc_name, PlayerProfile.fmt_lines(lines))


## Avisos da caverna (escada trancada, chave achada, topo).
func _on_cave_message(text: String) -> void:
	_ui.show_notice(PlayerProfile.fmt(text), 4.0)


## E na boca da caverna: com paradas alem do andar 1, abre o elevador; senao
## entra direto no andar 1.
func _on_cave_enter_requested() -> void:
	if _cave_moving or _ui.is_panel_open() or has_active_battle():
		return
	var stops := CaveRules.elevator_stops(GameState.get_cave_best_floor(), CAVE_CONFIG)
	if GameState.is_volcano_visited():
		stops.append(CaveRules.summit_stop(CAVE_CONFIG))
	if stops.size() > 1:
		_ui.open_elevator_panel(stops)
		return
	enter_cave(1)


## Entra (ou sobe) no andar `floor_number`: escurece, sorteia o andar novo e
## clareia com o jogador na escada de chegada.
func enter_cave(floor_number: int) -> void:
	if _cave_moving:
		return
	_cave_moving = true
	_set_player_control(false)
	await _fade_to(1.0)
	GameState.set_cave_floor(CaveRules.clamp_floor(floor_number, CAVE_CONFIG))
	_regions.change_region(CAVE_REGION, &"default")
	_ui.show_notice(CAVE_FLOOR_NOTICE % GameState.get_cave_floor(), 2.5)
	await _fade_to(0.0)
	_set_player_control(true)
	_cave_moving = false


## Elevador: um andar da caverna, ou o topo (a parada depois do ultimo andar).
func _on_elevator_floor_chosen(floor_number: int) -> void:
	SfxPlayer.play(&"elevator")
	if floor_number >= CaveRules.summit_stop(CAVE_CONFIG):
		go_to_summit()
	else:
		enter_cave(floor_number)


## Escada do ultimo andar (ou o elevador): chega ao topo da montanha, o vulcao.
func go_to_summit() -> void:
	if _cave_moving:
		return
	_cave_moving = true
	_set_player_control(false)
	await _fade_to(1.0)
	GameState.set_volcano_visited(true)
	_regions.change_region(RegionCatalog.VOLCANO_ID, &"from_cave")
	_ui.show_notice(VOLCANO_NOTICE, 2.5)
	await _fade_to(0.0)
	_set_player_control(true)
	_cave_moving = false


## TEMPORARIO: o elevador de teste (um buraco com degraus e uma placa).
func _add_test_elevator(region: Node2D) -> void:
	var entities := region.get_node_or_null(^"Entities")
	if entities == null or entities.has_node(TEST_ELEVATOR_NODE):
		return
	var spot := InteractSpot.new()
	spot.name = TEST_ELEVATOR_NODE
	spot.kind = InteractSpot.KIND_TEST_ELEVATOR
	spot.collision_mask = 0
	spot.position = TEST_ELEVATOR_POSITION
	var sprite := Sprite2D.new()
	sprite.texture = load(TEST_ELEVATOR_TEXTURE)
	sprite.scale = FineSprite.SCALE
	spot.add_child(sprite)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(22, 14)
	shape.shape = rect
	spot.add_child(shape)
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.text = "E: Vulcão (teste)"
	prompt.add_theme_font_size_override("font_size", 8)
	prompt.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	prompt.add_theme_color_override("font_outline_color", Palette.TEXT_OUTLINE)
	prompt.add_theme_constant_override("outline_size", 2)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.position = Vector2(-40, -26)
	prompt.size = Vector2(80, 12)
	prompt.z_index = 2
	spot.add_child(prompt)
	entities.add_child(spot)


## Escada do vulcao: desce para o ultimo andar da caverna.
func leave_volcano() -> void:
	await enter_cave(CAVE_CONFIG.floors)


## Escada destrancada: proximo andar.
func climb_cave() -> void:
	await enter_cave(GameState.get_cave_floor() + 1)


## Escada de chegada: volta para a frente da caverna, na trilha da montanha.
func leave_cave() -> void:
	if _cave_moving:
		return
	_cave_moving = true
	_set_player_control(false)
	await _fade_to(1.0)
	_regions.change_region(MOUNTAIN_REGION, FROM_CAVE_SPAWN)
	await _fade_to(0.0)
	_set_player_control(true)
	_cave_moving = false


func is_cave_moving() -> bool:
	return _cave_moving


## Halo de luz do jogador: so' na caverna.
func _refresh_cave_light(on: bool) -> void:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if player == null:
		return
	if _cave_light == null or not is_instance_valid(_cave_light):
		_cave_light = GlowLight.make(CAVE_LIGHT_NODE, int(CAVE_CONFIG.light_radius * 2.0), CAVE_CONFIG.light_color, CAVE_CONFIG.light_energy)
		_cave_light.position = PLAYER_LIGHT_AT
		player.add_child(_cave_light)
	_cave_light.enabled = on


func get_cave_light() -> PointLight2D:
	return _cave_light


func _on_dialog_finished() -> void:
	# As conversas com os jovens da vila tem varias caixas: FriendTalk cuida.
	if _friend_talk.is_busy():
		return
	var npc := _talking_npc
	if _telling_iara:
		_telling_iara = false
		MainQuest.advance()
		_refresh_quest()
		_on_service_closed()
		return
	if _gifting:
		_gifting = false
		var notice := SecondLumon.give(int(_ui.get_dialog_box().call("get_choice")))
		SfxPlayer.play(&"soul")
		_refresh_quest()
		_ui.show_notice(notice, 5.0)
		_on_service_closed()
		return
	if npc != null and is_instance_valid(npc) and npc.service == Npc.SERVICE_FISHER:
		_advance_thalassor_quest()
		if FifthQuest.at_step(FifthQuest.Step.CALL):
			FifthQuest.advance()
			_refresh_quest()
			_ui.show_notice(FifthQuest.NOTICE_START, 4.5)
		_give_rod()
		_on_service_closed()
		return
	if npc != null and is_instance_valid(npc) and npc.service == Npc.SERVICE_RESEARCH:
		# Pesquisadora: na primeira conversa abre a escolha do inicial; o
		# jogador fica parado ate escolher (_on_monster_selected libera).
		if not GameState.is_selection_confirmed():
			_ui.open_monster_selection()
			return
		# Depois do inicial, a Iara desperta os rubis de alma (2026-12-22).
		var awaken: Control = _ui.get_awaken_panel()
		if not awaken.is_connected(&"closed", _on_service_closed):
			awaken.connect(&"closed", _on_service_closed)
		_ui.open_awaken_panel(npc.npc_name)
		return
	if npc != null and is_instance_valid(npc) and npc.service == Npc.SERVICE_SMITH:
		var smith: Control = _ui.get_smith_panel()
		if not smith.is_connected(&"closed", _on_service_closed):
			smith.connect(&"closed", _on_service_closed)
		_ui.open_smith_panel(npc.service_title)
		return
	if npc != null and is_instance_valid(npc) and npc.service == Npc.SERVICE_CARPENTER:
		var house: Control = _ui.get_house_panel()
		if not house.is_connected(&"closed", _on_service_closed):
			house.connect(&"closed", _on_service_closed)
		_ui.open_house_panel(npc.service_title)
		return
	if npc != null and is_instance_valid(npc) and npc.service == Npc.SERVICE_RANCHER:
		var rancher: Control = _ui.get_rancher_panel()
		if not rancher.is_connected(&"closed", _on_service_closed):
			rancher.connect(&"closed", _on_service_closed)
		_ui.open_rancher_panel(npc.service_title)
		return
	if npc != null and is_instance_valid(npc) and npc.service == Npc.SERVICE_TAVERN:
		var recipes: Control = _ui.get_recipe_panel()
		if not recipes.is_connected(&"closed", _on_service_closed):
			recipes.connect(&"closed", _on_service_closed)
		_ui.open_recipe_panel(npc.service_title, _clock.day)
		return
	if npc != null and is_instance_valid(npc) and npc.has_service():
		var panel: Control = _ui.get_shop_panel()
		if not panel.is_connected(&"closed", _on_service_closed):
			panel.connect(&"closed", _on_service_closed)
		_ui.open_shop_panel(npc.service_title, _season_stock(npc.stock), npc.service == Npc.SERVICE_HOSPITAL)
		return
	_on_service_closed()


## O que a historia muda no lugar aparece na hora (o violao do Ravi na parede).
func _on_friend_scene_lived() -> void:
	var region := _regions.get_current_instance() as RegionBase
	if region != null:
		YouthYard.refresh(region, _regions.get_current_region_id(), _clock.day)


## Depois de um encontro o jogador volta mais leve.
func _on_date_ended() -> void:
	_energy.restore(FriendshipConfig.shared().date_energy)


## Fim da conversa com um jovem da vila ou com o Valentim, que no atelie abre o provador.
func _on_friend_talk_ended() -> void:
	if _talking_npc != null and is_instance_valid(_talking_npc) and _talking_npc.service == Npc.SERVICE_TAILOR:
		_ui.open_wardrobe_panel(_talking_npc.service_title)
		return
	_on_service_closed()


## Desafio da semana: a luta e' ao ar livre, mesmo se o convite foi dentro de casa.
func _on_challenge_accepted(id: StringName) -> void:
	var team := FriendChallenge.roll_team(id, GameState.get_team(), _wild_rng)
	if not _can_start_wild_battle(team[0]["id"]):
		return
	_pending_challenge = {"friend": id, "name": YouthYard.data_of(id).npc_name, "team": team}
	_on_wild_encounter_requested(team[0]["id"], team[0]["level"])
	if has_active_battle():
		FriendChallenge.begin(id, _clock.day)


func _on_look_changed() -> void:
	_regions.get_player().apply_look(PlayerProfile.look)


func _on_service_closed() -> void:
	if _talking_npc != null and is_instance_valid(_talking_npc):
		_talking_npc.end_talk()
	_talking_npc = null
	if not has_active_battle() and not _sleeping:
		_set_player_control(true)


## Morador conversando agora (null fora de conversa).
func get_talking_npc() -> Npc:
	return _talking_npc


## Itens em cima da mesa (sementes e totem) vao para a mochila.
func _on_pickup_requested(pickup: TablePickup) -> void:
	if pickup == null or pickup.is_collected():
		return
	var names: Array[String] = []
	for item_id: StringName in pickup.items.keys():
		var amount: int = int(pickup.items[item_id])
		var added: int = _inventory.add_item(item_id, amount)
		if added > 0:
			names.append("%d %s" % [added, ItemData.display_name(item_id)])
	pickup.collect()
	SfxPlayer.play(&"pickup")
	_ui.show_notice("Pegou: %s." % ", ".join(names) if not names.is_empty() else "Mochila cheia!")


## "Usar" na mochila: fincar o totem ou dar uma pocao ao parceiro.
func _on_item_use_requested(item_id: StringName) -> void:
	if item_id == ItemData.POTION:
		_ui.show_notice(String(PartnerCare.use_potion(_inventory).get("message", "")))
		return
	if FarmingConfig.shared().fertilizers.has(item_id):
		_ui.show_notice(FERTILIZER_NOTICE)
		return
	if CookingConfig.shared().is_food(item_id):
		_ui.open_feed_panel(item_id)
		return
	if PlaceableCatalog.has_placeable(item_id):
		_placer.hold(item_id)
		_ui.close_panels()
		_ui.show_notice("Clique para colocar (ou F, a frente).")
		return
	if item_id in ItemData.TOTEMS:
		# Escolher o lugar com o mouse (2026-12-21): a area segue o mouse.
		_start_totem_aim(item_id)


## Mira do totem com o mouse (null antes do _ready).
func get_totem_aim() -> TotemAim:
	return _totem_aim


## Campo da fazenda da regiao atual (null fora da fazenda e na estufa).
func _farm_field() -> Node2D:
	var field := _current_farming_field() as Node2D
	return null if field == null or field.get("any_season") == true else field


func _totem_blocker_here(center: Vector2i) -> String:
	var field := _farm_field()
	if field == null:
		return "O totem só pode ser fincado na fazenda."
	return _totem_area_blocker(_regions.get_current_instance(), field, center, _totem_radius(_aimed_totem))


## Casas livres de cada lado que o totem pede.
static func _totem_radius(item: StringName) -> int:
	return FarmTotemScript.RADIUS if item == ItemData.FARM_TOTEM else WorkTotem.WORK_RADIUS


## Celula onde o totem seria fincado (TOTEM_DISTANCE a frente do jogador).
func get_totem_target_cell() -> Vector2i:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if player == null:
		return Vector2i.ZERO
	var cell := Vector2i(floori(player.global_position.x / TOTEM_TILE), floori(player.global_position.y / TOTEM_TILE))
	return cell + _player_facing_cell(player) * TOTEM_DISTANCE


## Finca o totem a frente do jogador: precisa estar na fazenda, ter um totem
## na mochila e um espaco 5x5 livre (sem lotes, totens ou obstaculos).
func place_totem() -> Dictionary:
	_aimed_totem = ItemData.FARM_TOTEM
	if not _inventory.has_item(ItemData.FARM_TOTEM):
		return {"performed": false, "message": "Você não tem um totem."}
	if _farm_field() == null:
		return {"performed": false, "message": "O totem só pode ser fincado na fazenda."}
	return place_totem_at(get_totem_target_cell())


## Finca o totem com o meio da area 5x5 em `center` (a mira do mouse usa).
func place_totem_at(center: Vector2i) -> Dictionary:
	if not _inventory.has_item(_aimed_totem):
		return {"performed": false, "message": "Você não tem um totem."}
	var region := _regions.get_current_instance()
	var field := _farm_field()
	if field == null:
		return {"performed": false, "message": "O totem só pode ser fincado na fazenda."}
	var reason := _totem_area_blocker(region, field, center, _totem_radius(_aimed_totem))
	if not reason.is_empty():
		return {"performed": false, "message": reason}
	var type := &""
	for id: StringName in WorkTotem.TYPES:
		if WorkTotem.TYPES[id]["item"] == _aimed_totem:
			type = id
	var totem := _spawn_totem(region, field, center, type)
	_inventory.remove_item(_aimed_totem, 1)
	Achievements.unlock(&"first_totem")
	return {"performed": true, "message": "Totem fincado! Coloque um rubi %s nele." % totem.needs_text(), "totem": totem}


## Cria o totem na celula `center` do canteiro e liga o painel dele.
func _spawn_totem(region: Node2D, field: Node2D, center: Vector2i, type: StringName = &"") -> FarmTotem:
	var totem: FarmTotem = FarmTotemScript.new() if type == &"" else WorkTotem.create(type)
	totem.name = "FarmTotem_%d_%d" % [center.x, center.y]
	var entities := region.get_node_or_null(RegionBase.ENTITIES_NODE)
	(entities if entities != null else region).add_child(totem)
	totem.setup(field, center)
	totem.interaction_requested.connect(Callable(_ui, "open_totem_panel"))
	return totem


## Motivo para nao fincar o totem em `center` ("" quando o espaco em volta, de
## `r` casas para cada lado, esta livre).
func _totem_area_blocker(region: Node2D, field: Node2D, center: Vector2i, r: int = FarmTotemScript.RADIUS) -> String:
	var map_rect: Rect2 = region.call("get_map_rect") if region.has_method("get_map_rect") else Rect2()
	var space := region.get_world_2d().direct_space_state
	var shape := RectangleShape2D.new()
	shape.size = Vector2(TOTEM_TILE - 2, TOTEM_TILE - 2)
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP)
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var cell := center + Vector2i(dx, dy)
			var middle := Vector2(cell * TOTEM_TILE) + Vector2(TOTEM_TILE, TOTEM_TILE) * 0.5
			if map_rect.size != Vector2.ZERO and not map_rect.grow(-TOTEM_TILE).has_point(middle):
				return "Muito perto da borda da fazenda."
			if field.call("get_plot_at", cell) != null:
				return "Já existe plantação aqui."
			if StonePathLayer.has_path(region, cell):
				return "Tem um caminho de pedra aqui."
			var query := PhysicsShapeQueryParameters2D.new()
			query.shape = shape
			query.transform = Transform2D(0.0, middle)
			query.collision_mask = 1
			query.collide_with_areas = false
			if player is CollisionObject2D:
				query.exclude = [(player as CollisionObject2D).get_rid()]
			if not space.intersect_shape(query, 1).is_empty():
				return "Precisa de um espaço livre de %dx%d." % [r * 2 + 1, r * 2 + 1]
	return ""


func _player_facing_cell(player: Node2D) -> Vector2i:
	var animator := player.get_node_or_null("Sprite")
	var facing := "down"
	if animator != null and animator.has_method("get_facing"):
		facing = String(animator.call("get_facing"))
	match facing:
		"up":
			return Vector2i.UP
		"left":
			return Vector2i.LEFT
		"right":
			return Vector2i.RIGHT
	return Vector2i.DOWN


## Arranca um totem vazio: o campo some e o totem volta para a mochila.
func _on_totem_pull_requested(totem: FarmTotem) -> void:
	if totem == null or not is_instance_valid(totem) or not totem.can_pull():
		return
	if _inventory.add_item(totem.item_id(), 1) < 1:
		_ui.show_notice("Mochila cheia! Libere um espaco para guardar o totem.")
		return
	totem.pull()
	SfxPlayer.play(&"lift")
	_ui.close_totem_panel()
	totem.get_parent().remove_child(totem)
	totem.queue_free()
	_ui.show_notice("Totem arrancado. O chão voltou ao normal.")


func _on_harvested(item_id: StringName, amount: int) -> void:
	SfxPlayer.play(&"harvest")
	var added: int = _inventory.add_item(item_id, amount)
	if added > 0:
		Achievements.unlock(&"first_harvest")
	if added < amount and _ui != null:
		_ui.show_notice("Mochila cheia! %d item(ns) ficaram de fora." % (amount - added))
	elif not _companion_harvests:
		_companion_harvest.call_deferred()


## Companheiro de Grama: colhe junto os lotes maduros em volta do jogador.
func _companion_harvest() -> void:
	var field := _current_farming_field()
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if field == null or player == null or _companion_harvests:
		return
	var cells: Array[Vector2i] = []
	for plot in _farm_lumons.ripe_to_help(field, player.global_position):
		cells.append(Vector2i((plot.global_position / PlacementGrid.CELL).floor()))
	_companion_harvests = true
	if not cells.is_empty():
		field.call("harvest_cells", cells)
	_companion_harvests = false


## True enquanto a cena de batalha selvagem esta aberta por cima do mapa.
func has_active_battle() -> bool:
	return _battle != null and is_instance_valid(_battle)


func get_active_battle() -> Control:
	return _battle if has_active_battle() else null


func get_reward_manager() -> SoulRewardManager:
	return _reward_manager


## Fixa a semente do sorteio do nivel dos selvagens (testes deterministicos).
func set_wild_level_seed(seed_value: int) -> void:
	_wild_rng.seed = seed_value


## No de encontros (GrassEncounter) da regiao atual, ou null.
func _current_encounter_node() -> Node:
	var region := _regions.get_current_instance()
	if region == null:
		return null
	var node := region.find_child(ENCOUNTER_NODE_NAME, true, false)
	if node != null and node.has_method("notify_battle_finished"):
		return node
	return null


## Chave da faixa de nivel dos selvagens: a regiao, ou a entrada dela no capim
## de la' (GrassEncounter.zone_id).
func _encounter_zone() -> StringName:
	var grass := _current_encounter_node() as GrassEncounter
	return grass.zone_id() if grass != null else _regions.get_current_region_id()


## Encontro sorteado pelo capim alto: abre a batalha contra o selvagem.
## Picaretada numa pedra com um Lumon dormindo (Rokthar, Veydrak): a pedra se
## levanta e a batalha comeca (sem parceiro em condicoes, segue so' uma pedra).
func _wake_sleeper(target: Node2D) -> bool:
	var sleeper: Dictionary = target.get_meta(CaveFloor.SLEEPER_META)
	var monster_id := StringName(sleeper.get("id", &""))
	if not _can_start_wild_battle(monster_id):
		return false
	var level := int(sleeper.get("level", 0))
	monster_id = _sleeper_form(monster_id)
	target.remove_meta(CaveFloor.SLEEPER_META)
	ToolFx.spawn(target.get_parent(), target.global_position + Vector2(0, -6), ToolFx.KIND_STONE)
	target.queue_free()
	_on_wild_encounter_requested(monster_id, level)
	return has_active_battle()


## De noite, quem dorme na pedra pode acordar na versao Dark (DarkForms).
func _sleeper_form(monster_id: StringName) -> StringName:
	var dark := DarkForms.id_of(monster_id)
	if dark == &"" or not _is_night_here() or _wild_rng.randf() >= CAVE_CONFIG.dark_chance:
		return monster_id
	return dark


## `level` > 0 fixa o nivel do adversario (Rokthar da caverna); 0 sorteia
## como no capim alto.
func _on_wild_encounter_requested(monster_id: StringName, level: int = 0) -> void:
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
	_active_boss = _pending_boss
	_pending_boss = {}
	_active_challenge = _pending_challenge
	_pending_challenge = {}
	_battle = battle
	battle.name = WILD_BATTLE_NODE_NAME
	# Chefe tem sempre a aparencia normal da especie.
	_active_opponent_look = MonsterCatalog.get_monster(monster_id).roll_variant(_wild_rng) if _active_boss.is_empty() and _active_challenge.is_empty() else 0
	battle.set("opponent_id", monster_id)
	battle.set("opponent_look", _active_opponent_look)
	battle.set("opponent_level", LumonProgression.clamp_level(level) if level > 0
		else LumonProgression.roll_wild_level(_wild_rng, _is_night_here(), _encounter_zone()))
	battle.set("action_delay", BATTLE_ACTION_DELAY)
	battle.set("intro", true)
	battle.set("field_style", BattleField.style_for(_battle_region()))
	battle.set("light", _battle_light())
	battle.set("challenge", _active_challenge)
	if not _active_boss.is_empty():
		battle.set("boss", _active_boss)
	battle.set("inventory", _inventory)
	battle.connect(&"return_requested", _on_wild_battle_return_requested)
	_set_player_control(false)
	_ui.add_child(battle)
	SfxPlayer.play(&"encounter")
	if _active_boss.is_empty():
		MusicPlayer.request_battle(self, BATTLE_MUSIC_FADE)


## Onde a luta acontece: o desafio dentro de casa vai para a cidade.
func _battle_region() -> StringName:
	var region := _regions.get_current_region_id()
	return RegionCatalog.TOWN_ID if not _active_challenge.is_empty() and INDOOR_REGIONS.has(region) else region


## Luz da luta: a da hora, so' ao ar livre (caverna, gruta e casas nao mudam).
func _battle_light() -> BattleLight:
	var region := _battle_region()
	if INDOOR_REGIONS.has(region) or region in [RegionCatalog.TIDAL_GROTTO_ID, RegionCatalog.CRYPT_ID] or _regions.get_current_instance() is CaveFloor:
		return null
	return BattleLight.at(_outdoor_tint(), _clock.config, BattleField.style_for(region))


func _can_start_wild_battle(monster_id: StringName) -> bool:
	if has_active_battle():
		return false
	if not MonsterCatalog.has_monster(monster_id):
		return false
	if not GameState.is_selection_confirmed() or GameState.get_selected_monster() == null:
		_notify_no_lumon()
		return false
	if _ui.is_monster_selection_open() or _ui.is_panel_open():
		return false
	if GameState.is_team_fainted():
		_notify_fainted()
		return false
	return true


## Aviso (no maximo a cada FAINTED_NOTICE_COOLDOWN s) de que o parceiro esta
## sem forcas e por isso o capim nao abre batalha.
func _notify_fainted() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_fainted_notice < FAINTED_NOTICE_COOLDOWN:
		return
	_last_fainted_notice = now
	if GameState.get_team_size() > 1:
		_ui.show_notice("Sua equipe está sem forças! Durma ou cure-a no hospital da cidade.")
	else:
		_ui.show_notice("%s está sem forças! Durma ou cure-o no hospital da cidade." % GameState.get_selected_monster().display_name)


## Aviso (com o mesmo intervalo do de "sem forcas") de que, sem Lumon, o
## capim alto nao abre batalha.
func _notify_no_lumon() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_fainted_notice < FAINTED_NOTICE_COOLDOWN:
		return
	_last_fainted_notice = now
	_ui.show_notice(NO_LUMON_NOTICE)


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
	var was_boss := not _active_boss.is_empty()
	var lamp := _lamp_fight
	_lamp_fight = NO_LAMP
	var retry: String = _active_boss.get("retry", ThalassorQuest.BOSS_RETRY)
	_active_boss = {}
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
	if not _active_challenge.is_empty():
		var friend: StringName = _active_challenge["friend"]
		_active_challenge = {}
		_set_player_control(false)
		_friend_talk.finish_challenge(friend, outcome == BattleManager.Outcome.PLAYER_VICTORY)
		return
	if outcome == BattleManager.Outcome.PLAYER_VICTORY:
		Achievements.unlock(&"first_victory")
		if _clock.is_night():
			Achievements.unlock(&"night_victory")
		if was_boss:
			_resolve_boss_victory(monster_id)
		else:
			_resolve_wild_victory(monster_id)
			if _regions.get_current_region_id() == RegionCatalog.FOREST_ID and SecondLumon.count_win():
				_refresh_quest()
			_light_vigil_lamp(lamp)
	elif outcome == BattleManager.Outcome.FLED:
		Achievements.unlock(&"first_flee")
	var node := _current_encounter_node()
	if node != null and node.has_method("notify_battle_finished"):
		node.call("notify_battle_finished")
	if outcome == BattleManager.Outcome.PLAYER_DEFEAT and GameState.is_team_fainted():
		faint_to_hospital(" " + retry if was_boss else "")


## Vitoria: XP entra em GameState (aumenta a chance de alma do proximo
## sorteio) e um unico sorteio define o rubi de alma da batalha.
func _resolve_wild_victory(monster_id: StringName) -> void:
	var monster: MonsterData = MonsterCatalog.get_monster(monster_id)
	if monster == null:
		return
	var result: Dictionary = _reward_manager.roll_reward(
			monster_id, GameState.get_soul_inventory(), GameState.get_player_level(), _active_opponent_look)
	GameState.add_battle_xp(SoulRewardManager.xp_reward_for(monster))
	if bool(result.get("found", false)):
		SfxPlayer.play_later(&"soul", 0.5)
		Achievements.unlock(&"first_soul")
	if GameState.get_soul_inventory().is_full():
		Achievements.unlock(&"full_chest")
	if _ui.has_method("show_soul_reward"):
		_ui.call("show_soul_reward", result)

# ---------------------------------------------------------------- missao do Thalassor
# (2026-12-22) Pescador Anselmo na praia -> fica forte -> barco -> Gruta das
# Mares -> pedestal -> chefe Thalassor. Etapas em GameState, textos e regras
# em ThalassorQuest; aqui so' a ligacao com a HUD, a cutscene e a batalha.

## O Anselmo da' a vara uma vez so' (mochila cheia: fica para a proxima conversa).
func _give_rod() -> void:
	if GameState.is_rod_given():
		return
	if _inventory.add_item(ItemData.FISHING_ROD, 1) < 1:
		_ui.show_notice(ThalassorQuest.NOTICE_ROD_FULL, 4.5)
		return
	GameState.set_rod_given(true)
	_ui.show_notice(ThalassorQuest.NOTICE_ROD, 6.0)


## Fim da conversa com o pescador: avanca a etapa e avisa.
func _advance_thalassor_quest() -> void:
	var before := GameState.get_thalassor_stage()
	var next := ThalassorQuest.after_talk(before, _clock.day, GameState.get_thalassor_day())
	GameState.set_thalassor_day(int(next["day"]))
	if int(next["stage"]) == before:
		return
	GameState.set_thalassor_stage(int(next["stage"]))
	_refresh_quest()
	if before == ThalassorQuest.Stage.NONE:
		_ui.show_notice(ThalassorQuest.NOTICE_STARTED, 4.5)


## De manha: 3 dias depois do silencio, a carta do Anselmo chega.
func _deliver_thalassor_letter() -> void:
	if not ThalassorQuest.letter_due(GameState.get_thalassor_stage(), _clock.day, GameState.get_thalassor_day()):
		return
	GameState.set_thalassor_stage(ThalassorQuest.Stage.LETTER)
	_refresh_quest()
	_ui.show_notice(ThalassorQuest.NOTICE_LETTER, 4.0)
	_set_player_control(false)
	var box: Control = _ui.get_dialog_box()
	if not box.is_connected(&"finished", _on_dialog_finished):
		box.connect(&"finished", _on_dialog_finished)
	_ui.open_dialog(ThalassorQuest.LETTER_TITLE, PackedStringArray(ThalassorQuest.LETTER_LINES))


## Barco liberado so' depois do conserto (antes, sem "E" e sem resposta).
func _refresh_quest_spots() -> void:
	var region := _regions.get_current_instance()
	if region == null:
		return
	var sail := ThalassorQuest.can_sail(GameState.get_thalassor_stage())
	for node in get_tree().get_nodes_in_group(InteractSpot.GROUP):
		var spot := node as InteractSpot
		if region.is_ancestor_of(spot) and spot.kind == InteractSpot.KIND_BOAT \
				and spot.target_region == RegionCatalog.TIDAL_GROTTO_ID:
			spot.enabled = sail


## Cutscene na praia: o Anselmo consertando o barco conta do Thalassor e de
## como chegar ate' ele; no fim o barco fica livre.
func play_boat_repair() -> void:
	var cutscene := _ensure_cutscene()
	if cutscene.is_running() or GameState.get_thalassor_stage() != ThalassorQuest.Stage.LETTER:
		return
	_quest_busy = true
	var steps: Array = [
		{"do": "fade", "alpha": 1.0},
		{"do": "region", "id": RegionCatalog.BEACH_ID, "spawn": &"from_boat", "facing": Vector2.DOWN},
		{"do": "call", "fn": _show_fisher.bind(false)},
		{"do": "spawn", "id": &"anselmo", "frames": REPAIR_FISHER_FRAMES, "at": REPAIR_FISHER_AT, "facing": Vector2.LEFT},
		{"do": "fade", "alpha": 0.0},
		{"do": "wait", "time": 0.4},
		{"do": "say", "speaker": ThalassorQuest.FISHER_NAME, "lines": ThalassorQuest.REPAIR_HAMMER},
		{"do": "face", "who": &"anselmo", "dir": Vector2.UP},
		{"do": "say", "speaker": ThalassorQuest.FISHER_NAME, "lines": ThalassorQuest.REPAIR_LINES},
		{"do": "face", "who": &"anselmo", "dir": Vector2.LEFT},
		{"do": "wait", "time": 0.3},
	]
	cutscene.finished.connect(_on_boat_repair_finished, CONNECT_ONE_SHOT)
	cutscene.play(steps)


## O pescador de verdade (e a vara) somem durante a cutscene do conserto.
func _show_fisher(show: bool) -> void:
	var region := _regions.get_current_instance()
	if region == null:
		return
	var fisher := region.find_child("Npc_Anselmo", true, false) as Npc
	if fisher != null:
		fisher.set_present(show)
	var rod := region.find_child("FishingRod", true, false) as CanvasItem
	if rod != null:
		rod.visible = show


func _on_boat_repair_finished(skipped: bool) -> void:
	_show_fisher(true)
	GameState.set_thalassor_stage(ThalassorQuest.Stage.BOAT)
	_refresh_quest()
	_refresh_quest_spots()
	_ui.set_cutscene_mode(false)
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	if player != null:
		player.visible = true
		player.set_puppet(false)
	if skipped:
		await _fade_to(0.0)
	_set_player_control(true)
	_ui.show_notice(ThalassorQuest.NOTICE_BOAT, 4.5)
	_quest_busy = false


## Barco liberado: o alerta de missao pergunta se quer MESMO ir.
func ask_to_sail(boat: InteractSpot) -> void:
	_set_player_control(false)
	var panel: Control = _ui.get_confirm_panel()
	panel.answered.connect(_on_sail_answered.bind(boat), CONNECT_ONE_SHOT)
	_ui.open_confirm(ThalassorQuest.CONFIRM_TITLE, ThalassorQuest.CONFIRM_TEXT,
		ThalassorQuest.CONFIRM_YES, ThalassorQuest.CONFIRM_NO)


## Resposta do alerta: "Sim" comeca a viagem ate' a gruta.
func _on_sail_answered(yes: bool, boat: InteractSpot) -> void:
	if yes:
		sail_to_grotto(boat)
	else:
		_set_player_control(true)


## E (ou botao direito) num InteractSpot (barco ou pedestal).
func _on_spot_used(spot: InteractSpot) -> void:
	if spot == null or _quest_busy or has_active_battle() or is_cutscene_running() \
			or _ui.is_panel_open() or _talking_npc != null:
		return
	var stage := GameState.get_thalassor_stage()
	match spot.kind:
		InteractSpot.KIND_BOAT:
			if spot.target_region == RegionCatalog.TIDAL_GROTTO_ID:
				if ThalassorQuest.can_sail(stage):
					ask_to_sail(spot)
			else:
				sail_back(spot)
		InteractSpot.KIND_COMPUTER:
			_ui.open_computer_panel()
		InteractSpot.KIND_PROJECTS:
			open_projects_board()
		InteractSpot.KIND_LUMON_BOARD:
			open_lumon_board()
		InteractSpot.KIND_STOVE, InteractSpot.KIND_KITCHEN:
			_ui.open_cook_panel(spot.kind == InteractSpot.KIND_KITCHEN)
		InteractSpot.KIND_PRODUCTS:
			collect_products()
		InteractSpot.KIND_TROUGH:
			fill_trough()
		InteractSpot.KIND_TEST_ELEVATOR:
			go_to_summit()
		InteractSpot.KIND_HEART_TREE:
			use_heart_tree()
		InteractSpot.KIND_DIARY_PAGE:
			take_diary_page()
		InteractSpot.KIND_GUARDIAN:
			use_guardian_altar(spot)
		InteractSpot.KIND_AURORA_GRAVE:
			use_aurora_grave()
		InteractSpot.KIND_VIGIL_LAMP:
			use_vigil_lamp(int(spot.get_meta(FifthQuestYard.LAMP_META, 0)))
		InteractSpot.KIND_CRYPT_DOOR:
			use_crypt_door()
		InteractSpot.KIND_SARCOPHAGUS:
			use_sarcophagus(spot)
		InteractSpot.KIND_ALTAR:
			if not ThalassorQuest.can_summon(stage):
				_ui.show_notice(ThalassorQuest.ALTAR_SILENT, 3.5)
			elif _can_start_wild_battle(MonsterCatalog.THALASSOR_ID):
				summon_thalassor(spot)


## Quadro dos Lumons: ao fechar, os ajudantes aparecem (ou somem) na fazenda.
func open_lumon_board() -> void:
	var panel: Control = _ui.get_lumon_board_panel()
	if not panel.is_connected(&"closed", _farm_lumons.sync):
		panel.connect(&"closed", _farm_lumons.sync)
	_ui.open_lumon_board()


func get_farm_lumons() -> FarmLumons:
	return _farm_lumons


## Abre o quadro dos projetos da vila.
func open_projects_board() -> void:
	var panel: Control = _ui.get_projects_panel()
	if not panel.is_connected(&"project_started", _on_project_started):
		panel.connect(&"project_started", _on_project_started)
	_ui.open_projects_panel()


## Tudo entregue: o canteiro de obra aparece na hora.
func _on_project_started(_id: StringName) -> void:
	_connect_region(_regions.get_current_instance())


## Poe a racao da mochila no cocho do predio em que o jogador esta'. Devolve quantas.
func fill_trough() -> int:
	var house := _regions.get_current_instance() as RanchInterior
	if house == null:
		return 0
	var config := house.config
	var added := Ranch.fill_trough(config.id, _inventory)
	if added > 0:
		house.refresh_trough()
		_ui.show_notice("Ração no cocho: %d de %d." % [Ranch.feed(config.id), config.trough_size])
	else:
		_ui.show_notice("O cocho está cheio." if Ranch.feed(config.id) >= config.trough_size else NO_FEED_NOTICE)
	return added


## Pega os produtos do predio de criacao em que o jogador esta' (ovos, leite).
## Devolve quantos foram para a mochila.
func collect_products() -> int:
	var house := _regions.get_current_instance() as RanchInterior
	if house == null:
		return 0
	var config := house.config
	if Ranch.stock(config.id) <= 0:
		_ui.show_notice(config.notice_empty if Ranch.lumons(config.id) > 0 else EMPTY_HOUSE_NOTICE)
		return 0
	var added := Ranch.collect(config.id, _inventory)
	var notice := config.notice_one if added == 1 else config.notice_many % added
	_ui.show_notice(notice if added > 0 else FULL_BAG_NOTICE)
	house.refresh_products()
	return added


func _ensure_cutscene() -> CutscenePlayer:
	if _cutscene == null:
		_cutscene = CutscenePlayer.new()
		_cutscene.name = "Cutscene"
		add_child(_cutscene)
		_cutscene.bind(_regions, _ui, _clock, _fade_to)
	return _cutscene


## Cena da amizade com `npc` (FriendTalk espera ela acabar). Quando a cena traz a
## propria pessoa como figurante, a do mapa some enquanto isso.
func _play_friend_scene(steps: Array, npc: Npc) -> void:
	var cutscene := _ensure_cutscene()
	if cutscene.is_running():
		return
	_quest_busy = true
	var staged: Array = []
	# Quem entra na cena como figurante some do lugar onde estava.
	var doubles: Array[StringName] = [npc.routine_id]
	for step: Dictionary in steps:
		if step["do"] == "spawn" and NpcSchedule.DAYS.has(step["id"]):
			doubles.append(step["id"])
			staged.append({"do": "call", "fn": _hide_villager.bind(step["id"], true)})
		staged.append(step)
		if step.get("alone", false):
			staged.append({"do": "call", "fn": _hide_everyone.bind(true)})
	cutscene.play(staged)
	if cutscene.is_running():
		await cutscene.finished
	# A cena pode ter mudado de lugar: volta a pessoa daqui e a de onde comecou.
	for id in doubles:
		_hide_villager(id, false)
	_hide_everyone(false)
	npc.modulate = Color.WHITE
	await _leave_quest_scene(true)
	# O controle so' volta no fim da conversa.
	_set_player_control(false)
	_quest_busy = false
	_play_region_music()


## Rua vazia: esconde ou mostra todos os moradores da regiao atual.
func _hide_everyone(hidden: bool) -> void:
	for npc in _town_life.residents():
		npc.modulate = Color.TRANSPARENT if hidden else Color.WHITE


## Esconde ou mostra `id` na regiao atual, sem mexer na rotina.
func _hide_villager(id: StringName, hidden: bool) -> void:
	for npc in _town_life.residents():
		if npc.routine_id == id:
			npc.modulate = Color.TRANSPARENT if hidden else Color.WHITE


## Cutscene do barco: o jogador entra no barco no fim do pier, rema mar
## adentro, a nevoa abre na ilha e ele chega na Gruta das Mares.
func sail_to_grotto(boat: Node2D) -> void:
	var cutscene := _ensure_cutscene()
	if cutscene.is_running():
		return
	_quest_busy = true
	var seat := boat.global_position + Vector2(0, -6)
	var steps: Array = [
		{"do": "walk", "to": boat.global_position + Vector2(24, -26)},
		{"do": "face", "dir": Vector2.LEFT},
		{"do": "say", "speaker": ThalassorQuest.FISHER_NAME, "lines": ThalassorQuest.SAIL_FISHER_LINE},
		{"do": "call", "fn": _board_boat.bind(boat)},
		{"do": "move", "to": seat, "time": 0.45},
		{"do": "face", "dir": Vector2.DOWN},
		{"do": "wait", "time": 0.3},
		{"do": "move", "to": seat + Vector2(0, 150), "time": 2.6},
		{"do": "fade", "alpha": 1.0},
	]
	for text: String in ThalassorQuest.SAIL_CARDS:
		steps.append({"do": "card", "text": text, "time": 2.4})
	steps.append_array([
		{"do": "call", "fn": _unboard_boat.bind(boat)},
		{"do": "region", "id": RegionCatalog.TIDAL_GROTTO_ID, "spawn": &"from_boat", "facing": Vector2.UP},
		{"do": "fade", "alpha": 0.0},
		{"do": "say", "speaker": "{nome}", "lines": ThalassorQuest.ARRIVE_LINES},
	])
	cutscene.finished.connect(_on_sail_finished.bind(boat), CONNECT_ONE_SHOT)
	cutscene.play(steps)


## O barco da praia some e um igual vai junto com o jogador (atras dele).
func _board_boat(boat: Node2D) -> void:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if player == null:
		return
	if is_instance_valid(boat):
		boat.visible = false
	var ride := Sprite2D.new()
	ride.name = "BoatRide"
	var sprite := boat.get_node_or_null(^"Sprite") as Sprite2D if is_instance_valid(boat) else null
	if sprite != null:
		ride.texture = sprite.texture
	ride.show_behind_parent = true
	ride.position = Vector2(0, -8)
	player.add_child(ride)


func _unboard_boat(boat: Node2D) -> void:
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if player != null:
		var ride := player.get_node_or_null(^"BoatRide")
		if ride != null:
			player.remove_child(ride)
			ride.queue_free()
	if is_instance_valid(boat):
		boat.visible = true


func _on_sail_finished(skipped: bool, boat: Node2D) -> void:
	if skipped:
		_unboard_boat(boat)
		if _regions.get_current_region_id() != RegionCatalog.TIDAL_GROTTO_ID:
			await _fade_to(1.0)
			_regions.change_region(RegionCatalog.TIDAL_GROTTO_ID, &"from_boat")
		await _fade_to(0.0)
	_ui.set_cutscene_mode(false)
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	if player != null:
		player.visible = true
		player.set_puppet(false)
	_set_player_control(true)
	_play_region_music()
	_quest_busy = false


## Barco da gruta: volta para o pier da praia (so' um escurecer).
func sail_back(boat: InteractSpot) -> void:
	_quest_busy = true
	_set_player_control(false)
	await _fade_to(1.0)
	_regions.change_region(boat.target_region, boat.target_spawn)
	await _fade_to(0.0)
	_set_player_control(true)
	_play_region_music()
	_ui.show_notice(ThalassorQuest.BACK_TO_BEACH, 3.0)
	_quest_busy = false


## Pedestal: a musica fica epica, as aguas tremem, o Thalassor sobe do lago e
## a batalha de chefe comeca.
func summon_thalassor(altar: Node2D) -> void:
	var region: Node2D = _regions.get_current_instance()
	var spot := region.find_child("ThalassorSpot", true, false) as Node2D if region != null else null
	await _summon_boss(ThalassorQuest.BOSS, spot.global_position if spot != null else altar.global_position + Vector2(0, -60),
		THALASSOR_WORLD_FRAMES, ThalassorQuest.BOSS_RISING)


## Um chefe surge em `at` (musica, tremor, camera) e a batalha comeca.
func _summon_boss(boss: Dictionary, at: Vector2, frames: String, text: String) -> void:
	_quest_busy = true
	_set_player_control(false)
	MusicPlayer.request(self, &"boss", 0.5)
	SfxPlayer.play(&"quake")
	SfxPlayer.play_later(&"roar", 0.9)
	_ui.show_notice(text, 3.0)
	var region: Node2D = _regions.get_current_instance()
	var rising := AnimatedSprite2D.new()
	rising.name = "BossRising"
	rising.sprite_frames = load(frames) as SpriteFrames
	if rising.sprite_frames != null and not rising.sprite_frames.get_animation_names().is_empty():
		rising.play(rising.sprite_frames.get_animation_names()[0])
	var fine := FineSprite.is_fine(rising.sprite_frames)
	LumonArt.sharpen(rising, fine)
	rising.scale = Vector2.ONE * THALASSOR_WORLD_SCALE * float(boss.get("scale", 1.0)) * (FineBox.UNIT if fine else 1.0)
	rising.modulate.a = 0.0
	rising.z_index = 1
	if region != null:
		region.add_child(rising)
	rising.global_position = at + Vector2(0, 26)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(rising, "modulate:a", 1.0, 1.2)
	tween.tween_property(rising, "global_position", at, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# A camera sobe ate' o lago para mostrar o chefe surgindo, tremendo.
	var camera := get_viewport().get_camera_2d()
	var focus := Vector2.ZERO
	if camera != null:
		focus = ((at - camera.get_screen_center_position()) * 0.75).round()
	_shake_camera(2.4, 3.0, focus)
	await get_tree().create_timer(2.6).timeout
	if is_instance_valid(rising):
		rising.queue_free()
	if is_instance_valid(camera):
		camera.offset = Vector2.ZERO
	_quest_busy = false
	_pending_boss = boss
	_on_wild_encounter_requested(StringName(boss["id"]), int(boss["level"]))
	if not has_active_battle():
		_pending_boss = {}
		_set_player_control(true)
		_play_region_music()


## Tremor da camera (offset com ruido que diminui), indo do ponto atual ate'
## `focus` no primeiro terco do tempo (e ficando la').
func _shake_camera(seconds: float, strength: float, focus: Vector2 = Vector2.ZERO) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var rng := RandomNumberGenerator.new()
	var t := 0.0
	while t < seconds and is_instance_valid(camera):
		await get_tree().process_frame
		t += get_process_delta_time()
		var amount := strength * (1.0 - t / seconds)
		var base := Vector2.ZERO.lerp(focus, smoothstep(0.0, seconds / 3.0, t))
		camera.offset = (base + Vector2(rng.randf_range(-amount, amount), rng.randf_range(-amount, amount))).round()
	if is_instance_valid(camera):
		camera.offset = focus


## Vitoria sobre um chefe: o rubi dele sempre cai (100%). Sem lugar no bau, a
## arvore guarda e devolve depois.
func _resolve_boss_victory(monster_id: StringName) -> void:
	var monster: MonsterData = MonsterCatalog.get_monster(monster_id)
	if monster == null:
		return
	var result: Dictionary = _reward_manager.resolve_reward(
			monster_id, GameState.get_soul_inventory(), GameState.get_player_level(), 0.0)
	GameState.add_battle_xp(SoulRewardManager.xp_reward_for(monster))
	var notice := ThalassorQuest.NOTICE_DONE
	if monster_id == ThalassorQuest.BOSS["id"]:
		GameState.set_thalassor_stage(ThalassorQuest.Stage.DONE)
	elif MainQuest.step() == MainQuest.Step.GUARDIAN and monster_id == MainQuest.boss()["id"]:
		MainQuest.advance()
		notice = MainQuest.quest_text()
	elif FifthQuest.at_step(FifthQuest.Step.GUARDIAN) and monster_id == FifthQuest.boss()["id"]:
		FifthQuest.advance()
		_refresh_heart_map()
		notice = FifthQuest.quest_text()
	if bool(result.get("found", false)):
		SfxPlayer.play_later(&"soul", 0.5)
		Achievements.unlock(&"first_soul")
	else:
		MainQuest.hold_ruby(monster_id)
		# Quem ja' tem o rubi nao precisa do aviso de bau cheio.
		if result.get("reason", &"") != SoulRewardManager.RESULT_DUPLICATE:
			notice = MainQuest.NOTICE_RUBY_HELD % monster.display_name
	_refresh_quest()
	_ui.show_notice(notice, 5.0)
	if _ui.has_method("show_soul_reward"):
		_ui.call("show_soul_reward", result)


# ------------------------------------------------------------ missao principal
# (2026-12-23) "O Coracao do Vale": regras em MainQuest, mapa em MainQuestYard,
# cenas em HeartCutscene, diario em diary_panel.gd. Aqui so' a ligacao.

## E na arvore de pedra: a conversa, a oferenda ou o galho que floresce.
func use_heart_tree() -> void:
	match MainQuest.step():
		MainQuest.Step.TREE:
			MainQuest.advance()
			_refresh_quest()
			_say_quest("{nome}", MainQuest.LINES_TREE)
		MainQuest.Step.DIARY:
			_say_quest(MainQuest.TREE_NAME, MainQuest.LINES_TREE_WAIT_DIARY)
		MainQuest.Step.TELL:
			_say_quest(MainQuest.TREE_NAME, MainQuest.LINES_TREE_WAIT_IARA)
		MainQuest.Step.OFFER:
			_open_offering()
		MainQuest.Step.PAGE:
			_say_quest(MainQuest.TREE_NAME, MainQuest.LINES_TREE_WAIT_PAGE)
		MainQuest.Step.GUARDIAN:
			_say_quest(MainQuest.TREE_NAME, MainQuest.LINES_TREE_WAIT_GUARDIAN)
		MainQuest.Step.RETURN:
			play_heart_awaken()
		MainQuest.Step.DONE:
			_say_quest(MainQuest.TREE_NAME, MainQuest.LINES_TREE_DONE)


## Diario com os botoes de entrega ligados (na arvore ou na porta da cripta).
func _open_offering() -> void:
	var panel: Control = _ui.get_diary_panel()
	if not panel.is_connected(&"offering_finished", _on_offering_finished):
		panel.connect(&"offering_finished", _on_offering_finished)
	_ui.open_diary_panel(true)


## Pagina perdida: vai para o diario e abre para ler.
func take_diary_page() -> void:
	if not MainQuest.step() in [MainQuest.Step.DIARY, MainQuest.Step.PAGE]:
		return
	MainQuest.advance()
	_refresh_quest()
	_refresh_heart_map()
	SfxPlayer.play(&"paper")
	SfxPlayer.play_later(&"quest", 0.4)
	_ui.show_notice(MainQuest.NOTICE_PAGE, 4.0)
	_say_quest(MainQuest.DIARY_NAME, MainQuest.page_lines(MainQuest.pages().back()["text"]))


## Altar: chama o Guardiao quando a missao chega nele.
func use_guardian_altar(altar: InteractSpot) -> void:
	var index := int(altar.get_meta(MainQuestYard.CHAPTER_META, 0))
	var here := MainQuest.in_chapters() and MainQuest.chapter() == index
	if index < MainQuest.awakened_count() or (here and MainQuest.step() == MainQuest.Step.RETURN):
		_ui.show_notice(MainQuest.ALTAR_DONE, 3.5)
	elif not here or MainQuest.step() != MainQuest.Step.GUARDIAN:
		_ui.show_notice(MainQuest.ALTAR_SLEEPS, 3.5)
	else:
		var boss := MainQuest.boss()
		if _can_start_wild_battle(boss["id"]):
			_summon_boss(boss, altar.global_position + Vector2(0, -44), "res://art/%s/%s_frames.tres" % [boss["id"], boss["id"]],
				MainQuest.chapter_data()["summon"])


## Falas da missao na caixa de dialogo, com o jogador parado.
func _say_quest(speaker: String, lines: Variant) -> void:
	_set_player_control(false)
	var box: Control = _ui.get_dialog_box()
	if not box.is_connected(&"finished", _on_dialog_finished):
		box.connect(&"finished", _on_dialog_finished)
	_ui.open_dialog(PlayerProfile.fmt(speaker), PlayerProfile.fmt_lines(PackedStringArray(lines)))


func _on_offering_finished() -> void:
	_refresh_quest()
	_refresh_heart_map()
	SfxPlayer.play(&"quest")
	if FifthQuest.at_step(FifthQuest.Step.GUARDIAN):
		SfxPlayer.play(&"quake")
		_shake_camera(1.2, 2.0)
		_ui.show_notice("%s %s" % [FifthQuest.NOTICE_OPEN, _quest_text()], 5.0)
		return
	_ui.show_notice("Oferenda completa! " + _quest_text(), 5.0)


## O Guardiao voltou: o galho dele floresce (no ultimo, o final com a Aurora).
func play_heart_awaken() -> void:
	var cutscene := _ensure_cutscene()
	if cutscene.is_running() or MainQuest.step() != MainQuest.Step.RETURN:
		return
	_quest_busy = true
	_set_tree_enabled(false)
	var index := MainQuest.chapter()
	var last := index == MainQuestConfig.shared().chapters.size() - 1
	cutscene.finished.connect(_on_heart_awakened.bind(index), CONNECT_ONE_SHOT)
	if last:
		cutscene.play(HeartCutscene.finale(_bloom_heart.bind(index), _fade_aurora.bind(AURORA_ALPHA), _fade_aurora.bind(0.0)))
	else:
		cutscene.play(HeartCutscene.awaken(MainQuest.chapter_data(), _bloom_heart.bind(index)))


## Durante a cena, sem o "E" em cima da arvore.
func _set_tree_enabled(on: bool) -> void:
	var farm := _regions.get_instance(RegionCatalog.FARM_ID)
	var tree := MainQuestYard.tree_of(farm) if farm != null else null
	if tree != null:
		tree.enabled = on


## Avanca a missao e troca o desenho da arvore, com um clarao e um tremor.
func _bloom_heart(index: int) -> void:
	if MainQuest.step() != MainQuest.Step.RETURN or MainQuest.chapter() != index:
		return
	MainQuest.advance()
	SfxPlayer.play(&"heart_bloom")
	_refresh_heart_map()
	var region := _regions.get_current_instance()
	var tree := MainQuestYard.tree_of(region) if region != null else null
	if tree != null:
		var sprite := tree.get_node(^"Sprite") as Sprite2D
		sprite.self_modulate = Color.WHITE * 2.5
		create_tween().tween_property(sprite, "self_modulate", Color.WHITE, 1.2)
	# A camera sobe para mostrar a copa inteira.
	_shake_camera(1.0, 2.0, HEART_CAMERA)


## A Aurora aparece (1) ou some (0) aos poucos.
func _fade_aurora(alpha: float) -> void:
	var aurora := _ensure_cutscene().get_actor(HeartCutscene.AURORA)
	if aurora == null:
		return
	aurora.visible = true
	aurora.modulate.a = AURORA_ALPHA - alpha
	var tween := create_tween()
	tween.tween_property(aurora, "modulate:a", alpha, 1.4)
	await tween.finished


func _on_heart_awakened(skipped: bool, index: int) -> void:
	_bloom_heart(index)
	_set_tree_enabled(true)
	var last := MainQuest.is_done()
	await _leave_quest_scene(skipped or last)
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		create_tween().tween_property(camera, "offset", Vector2.ZERO, 0.4)
	_quest_busy = false
	_refresh_quest()
	Achievements.unlock(&"first_guardian")
	if last:
		Achievements.unlock(&"valley_heart")
	_ui.show_notice(MainQuest.NOTICE_FINISHED if last else "Um galho floresceu! A fazenda ganhou: %s" % MainQuestConfig.shared().chapters[index]["reward"], 6.0)


## Fim de uma cena da historia: clareia (se escureceu) e devolve o controle.
func _leave_quest_scene(dark: bool) -> void:
	if dark:
		await _fade_to(0.0)
	_ui.set_cutscene_mode(false)
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Player
	if player != null:
		player.visible = true
		player.set_puppet(false)
	_set_player_control(true)


# ------------------------------------------------------------ quinto guardiao
# (2026-12-27) Regras em FifthQuest, mapa em FifthQuestYard, cena em
# FifthCutscene; a oferenda usa o mesmo diario.

## E na lapide da Aurora: a meia pagina, a despedida ou so' a inscricao.
func use_aurora_grave() -> void:
	match FifthQuest.step():
		FifthQuest.Step.GRAVE:
			FifthQuest.advance()
			_refresh_quest()
			SfxPlayer.play(&"paper")
			SfxPlayer.play_later(&"quest", 0.4)
			_ui.show_notice(MainQuest.NOTICE_PAGE, 4.0)
			var lines := PackedStringArray(FifthQuest.LINES_GRAVE)
			lines.append_array(MainQuest.page_lines(FifthQuestConfig.shared().page_torn))
			lines.append_array(PackedStringArray(FifthQuest.LINES_GRAVE_AFTER))
			_say_quest(FifthQuest.GRAVE_NAME, lines)
		FifthQuest.Step.FAREWELL:
			play_farewell()
		FifthQuest.Step.DONE:
			_say_quest(FifthQuest.GRAVE_NAME, FifthQuest.LINES_GRAVE_DONE)
		_:
			_say_quest(FifthQuest.GRAVE_NAME, FifthQuest.LINES_GRAVE_WAIT)


## Lampiao da vigilia: quem o guarda sai da nevoa; a vitoria o acende.
func use_vigil_lamp(index: int) -> void:
	if FifthQuest.is_lit(index):
		_ui.show_notice(FifthQuest.NOTICE_LAMP_LIT, 3.0)
		return
	if not FifthQuest.at_step(FifthQuest.Step.LAMPS):
		_ui.show_notice(FifthQuest.NOTICE_LAMP_COLD, 3.0)
		return
	var lamp := FifthQuestConfig.shared().lamps[index]
	if not _can_start_wild_battle(lamp["lumon"]):
		return
	_ui.show_notice(lamp["text"], 3.0)
	_lamp_fight = index
	_on_wild_encounter_requested(lamp["lumon"], int(lamp["level"]))
	if not has_active_battle():
		_lamp_fight = NO_LAMP


func _light_vigil_lamp(index: int) -> void:
	if not FifthQuest.light_lamp(index):
		return
	_refresh_quest()
	_refresh_heart_map()
	SfxPlayer.play(&"heart_bloom")
	var left := FifthQuest.lamp_count() - FifthQuest.lit_count()
	_ui.show_notice(FifthQuest.NOTICE_LAMP % left if left > 0 else FifthQuest.NOTICE_LAMP_LAST, 5.0)


## Porta da cripta: a oferenda e, depois dela, a escada.
func use_crypt_door() -> void:
	if FifthQuest.at_step(FifthQuest.Step.OFFER):
		_open_offering()
	elif FifthQuestYard.is_crypt_open():
		_quest_busy = true
		_set_player_control(false)
		SfxPlayer.play(&"stairs")
		await _fade_to(1.0)
		_regions.change_region(RegionCatalog.CRYPT_ID, &"from_cemetery")
		await _fade_to(0.0)
		_set_player_control(true)
		_quest_busy = false
		_play_region_music()


func use_sarcophagus(coffin: InteractSpot) -> void:
	var boss := FifthQuest.boss()
	if not FifthQuest.at_step(FifthQuest.Step.GUARDIAN):
		_ui.show_notice(FifthQuest.NOTICE_SLEEPS, 3.5)
	elif _can_start_wild_battle(boss["id"]):
		coffin.enabled = false
		await _summon_boss(boss, coffin.global_position + Vector2(0, -44), FifthCutscene.UMBRAX_FRAMES, FifthQuest.SUMMON)
		if is_instance_valid(coffin):
			coffin.enabled = true


## A despedida na lapide. A Aurora e o Umbrax vao embora juntos.
func play_farewell() -> void:
	var cutscene := _ensure_cutscene()
	if cutscene.is_running() or not FifthQuest.at_step(FifthQuest.Step.FAREWELL):
		return
	_quest_busy = true
	_set_grave_enabled(false)
	cutscene.finished.connect(_on_farewell_finished, CONNECT_ONE_SHOT)
	cutscene.play(FifthCutscene.farewell(_show_aurora_light, _fade_aurora.bind(0.0), _fade_umbrax))


## No cemiterio e' sempre noite: a Aurora chega com luz propria.
func _show_aurora_light() -> void:
	var aurora := _ensure_cutscene().get_actor(HeartCutscene.AURORA)
	if aurora != null:
		var config := FifthQuestConfig.shared()
		var glow := GlowLight.make("Glow", config.lamp_size, config.lantern_color, 0.0)
		glow.position = PLAYER_LIGHT_AT
		aurora.add_child(glow)
		create_tween().tween_property(glow, "energy", config.lamp_energy, 1.4)
	await _fade_aurora(AURORA_ALPHA)


## O Umbrax e a luz dela somem junto (sem esperar: tudo ao mesmo tempo).
func _fade_umbrax() -> void:
	var aurora := _ensure_cutscene().get_actor(HeartCutscene.AURORA)
	if aurora != null and aurora.has_node(^"Glow"):
		create_tween().tween_property(aurora.get_node(^"Glow"), "energy", 0.0, 1.4)
	var umbrax := _ensure_cutscene().get_actor(FifthCutscene.UMBRAX)
	if umbrax != null:
		create_tween().tween_property(umbrax, "modulate:a", 0.0, 1.4)


func _set_grave_enabled(on: bool) -> void:
	var cemetery := _regions.get_instance(RegionCatalog.CEMETERY_ID)
	var grave := FifthQuestYard.grave_of(cemetery) if cemetery != null else null
	if grave != null:
		grave.enabled = on


func _on_farewell_finished(_skipped: bool) -> void:
	FifthQuest.advance()
	_set_grave_enabled(true)
	_refresh_time_of_day()
	await _leave_quest_scene(true)
	_quest_busy = false
	_refresh_quest()
	_play_region_music()
	SfxPlayer.play(&"heart_bloom")
	Achievements.unlock(&"fifth_guardian")
	_ui.show_notice(FifthQuest.NOTICE_DONE, 6.0)


## Lamparina da Aurora: acesa a' noite, ao ar livre e na cripta.
func _refresh_lantern() -> void:
	var region := _regions.get_current_instance()
	var on := FifthQuest.has_lantern() and _is_night_here() and not region is CaveFloor \
		and not INDOOR_REGIONS.has(_regions.get_current_region_id())
	var config := FifthQuestConfig.shared()
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if on and player != null and not is_instance_valid(_lantern):
		_lantern = GlowLight.make(LANTERN_NODE, int(config.lantern_radius * 2.0), config.lantern_color, config.lantern_energy)
		_lantern.position = PLAYER_LIGHT_AT
		player.add_child(_lantern)
	if is_instance_valid(_lantern):
		_lantern.enabled = on
	var fog := region.get_node_or_null(^"Fog") as CemeteryFog if region != null else null
	if fog != null:
		fog.set_clear(config.lantern_clear if on else CemeteryFog.CLEAR)


## Guardiao de Pedra acordado: as pedras de minerio do dia, quando o mapa ja'
## esta' ativo (a procura de lugar livre usa a fisica).
func _grow_farm_ores(region: RegionBase) -> void:
	if not MainQuest.is_awake(MainQuest.STONE):
		return
	await get_tree().physics_frame
	await get_tree().physics_frame
	var player := get_tree().get_first_node_in_group(PLAYER_GROUP) as Node2D
	if _regions.get_current_instance() == region and player != null:
		MainQuestYard.grow_ores(region, _clock.day, player.global_position)


# ------------------------------------------------------------------ salvamento

## Aplica o mundo do jogo salvo (mochila, moedas, relogio, energia, ferramentas).
## As regioes recebem o retrato delas quando sao criadas (_on_region_instance_created).
func _apply_loaded_world() -> void:
	if not SaveGame.is_loading():
		return
	var world := SaveGame.pending_world
	SaveGame.pending_world = {}
	_loaded_game = true
	_saved_regions = (world.get("regioes", {}) as Dictionary).duplicate(true)
	_inventory.load_save(world.get("mochila", []) as Array)
	var coins := int(world.get("moedas", _economy.get_coins()))
	if coins > _economy.get_coins():
		_economy.add_coins(coins - _economy.get_coins())
	elif coins < _economy.get_coins():
		_economy.remove_coins(_economy.get_coins() - coins)
	_economy.load_shipped(world.get("caixa", {}) as Dictionary)
	_clock.set_time(int(world.get("dia", 1)), int(world.get("minuto", _clock.minute)))
	if world.has("energia"):
		_energy.load_saved(int(world["energia"]), int(world.get("energia_max", 0)))
	else:
		_energy.refill()
	_upgrades.load_save(world.get("ferramentas", {}) as Dictionary)
	_can_water = int(world.get("regador", _can_water))
	var hotbar := get_hotbar()
	if hotbar != null:
		hotbar.set_water_ratio(get_can_water_ratio())
	# Regioes que ja existem (a fazenda vem montada em main.tscn).
	for region_id: StringName in [RegionCatalog.FARM_ID, RegionCatalog.CABIN_ID]:
		var instance := _regions.get_instance(region_id)
		if instance != null:
			_on_region_instance_created(region_id, instance)


func _on_region_instance_created(region_id: StringName, instance: Node2D) -> void:
	var key := String(region_id)
	if not _saved_regions.has(key):
		return
	var snapshot := _saved_regions[key] as Dictionary
	_saved_regions.erase(key)
	var field := instance.find_child("FarmingField", true, false) as Node2D
	SaveGame.restore_region(instance, snapshot, func(data: Dictionary) -> void:
		if field == null:
			return
		var totem := _spawn_totem(instance, field, Vector2i(int(data.get("x", 0)), int(data.get("y", 0))),
			StringName(str(data.get("tipo", ""))))
		totem.load_state(data))
	if bool(snapshot.get(SaveGame.SHORT_BEDS, false)):
		_furniture.refit_beds(instance)


## Mundo desta partida para o arquivo (o resto vem dos estaticos, em SaveGame).
func build_save_world() -> Dictionary:
	var regions := _saved_regions.duplicate(true)
	for region_id: StringName in SaveGame.PERSISTENT_REGIONS:
		var instance := _regions.get_instance(region_id)
		var data := _regions.get_region_data(region_id)
		if instance != null and data != null:
			regions[String(region_id)] = SaveGame.snapshot_region(instance, data.scene_path)
	return {"mochila": _inventory.to_save(), "moedas": _economy.get_coins(), "caixa": _economy.get_shipped(),
		"dia": _clock.day, "minuto": _clock.minute, "energia": _energy.get_energy(), "energia_max": _energy.get_max(), "ferramentas": _upgrades.to_save(),
		"regador": _can_water, "regioes": regions}


## Salva no espaco da partida. Sem espaco (testes, cena aberta direto): nao salva.
func save_game() -> Error:
	if SaveGame.current_slot < 0:
		return ERR_UNCONFIGURED
	return SaveGame.write_slot(SaveGame.current_slot, build_save_world(), _clock.day, _economy.get_coins())
