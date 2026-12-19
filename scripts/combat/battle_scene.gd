extends Control
## Cena de batalha por turnos (Etapa 6).
##
## A interface apenas exibe o estado de BattleManager e encaminha os cliques
## dos botoes Atacar/Defender; toda regra (dano, defesa, turnos, vitoria e
## derrota) vive em scripts/combat/battle_manager.gd e a decisao do adversario
## em scripts/combat/battle_ai.gd. O monstro do jogador vem de GameState
## (escolha da Etapa 5); o adversario e' configurado por opponent_id.
##
## Fluxo: ao carregar, inicia a batalha (sem escolha em GameState apenas mostra
## um aviso). Durante uma acao os botoes ficam desabilitados e _resolving
## bloqueia cliques repetidos; o turno do adversario roda sozinho apos
## action_delay. No fim, os botoes ficam desabilitados e ocultos, e o painel
## de comandos mostra o resultado e "Voltar" (emite return_requested; quem
## instanciou a cena decide o retorno).
##
## Layout (so' visual): campo de batalha desenhado por battle_field.gd (mata ao
## fundo, gramado em faixas e duas arenas de terra); a criatura adversaria fica
## na arena do alto a direita e a do jogador na arena de baixo a esquerda, com
## as caixas de informacoes nos cantos opostos; embaixo, mensagens a esquerda e
## comandos a direita. As criaturas continuam filhas de EnemyPanel/PlayerPanel
## (caminhos estaveis para os validadores) e sao posicionadas por _arena_point.
##
## Animacao (so' visual): quando o monstro de um lado tem SpriteFrames proprio
## (ANIM_SETS abaixo: Varkhan, o Lote 1 da V2 - Nerith, Sylvarn, Kaedron e
## Thalassor -, o Lote 2 - Nymbryalis, Zarveth e Caldrak -, o Lote 3 -
## Verdaryn, Elarion e Morvane - e o Lote 4 - Ravok, Myrthalis e Draeven), o
## AnimatedSprite2D
## do painel cobre o slot do TextureRect e toca entrada -> idle ->
## ataque/dano/derrota. O TextureRect continua com o PNG 32x32 do catalogo (so'
## fica transparente) e os demais monstros seguem exatamente como antes. O
## encaixe de escala/posicao do AnimatedSprite2D no painel vem de ANIM_LAYOUT
## (por criatura, pela massa de cada uma). Nada aqui altera regras.
## Depois do Lote 4 os 14 monstros do catalogo tem SpriteFrames proprio; o
## caminho antigo do PNG 32x32 continua no codigo para qualquer id fora de
## ANIM_SETS (e' o que os rascunhos de conferencia exercitam com um id falso).

## Emitido ao clicar em "Voltar" depois do fim da batalha.
signal return_requested(outcome: int)

const Palette := preload("res://scripts/art/palette.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BattleField := preload("res://scripts/combat/battle_field.gd")
const MAX_LOG_LINES: int = 4
## Animacoes dos SpriteFrames (mesmos nomes em todas as criaturas animadas).
const ANIM_IDLE: StringName = &"idle"
const ANIM_ATTACK: StringName = &"attack"
const ANIM_HIT: StringName = &"hit"
const ANIM_DEFEAT: StringName = &"defeat"
const ANIM_ENTRANCE: StringName = &"entrance"
## SpriteFrames 96x96 por criatura (arte procedural em res://art/<id>/).
## Quem nao esta aqui continua com o PNG 32x32 do catalogo no TextureRect.
const ANIM_SETS := {
	MonsterCatalog.VARKHAN_ID: "res://art/varkhan/varkhan_frames.tres",
	MonsterCatalog.NERITH_ID: "res://art/nerith/nerith_frames.tres",
	MonsterCatalog.SYLVARN_ID: "res://art/sylvarn/sylvarn_frames.tres",
	MonsterCatalog.KAEDRON_ID: "res://art/kaedron/kaedron_frames.tres",
	MonsterCatalog.THALASSOR_ID: "res://art/thalassor/thalassor_frames.tres",
	MonsterCatalog.NYMBRYALIS_ID: "res://art/nymbryalis/nymbryalis_frames.tres",
	MonsterCatalog.ZARVETH_ID: "res://art/zarveth/zarveth_frames.tres",
	MonsterCatalog.CALDRAK_ID: "res://art/caldrak/caldrak_frames.tres",
	MonsterCatalog.VERDARYN_ID: "res://art/verdaryn/verdaryn_frames.tres",
	MonsterCatalog.ELARION_ID: "res://art/elarion/elarion_frames.tres",
	MonsterCatalog.MORVANE_ID: "res://art/morvane/morvane_frames.tres",
	MonsterCatalog.RAVOK_ID: "res://art/ravok/ravok_frames.tres",
	MonsterCatalog.MYRTHALIS_ID: "res://art/myrthalis/myrthalis_frames.tres",
	MonsterCatalog.DRAEVEN_ID: "res://art/draeven/draeven_frames.tres",
}
## Encaixe do AnimatedSprite2D no painel, por criatura (so' visual: nada aqui
## muda regra, dano ou turno). A folha e' 96x96 e, na escala unica do .tscn
## (0.6667 = 64 px), todas as criaturas do Lote 1 ficavam com a mesma caixa.
## A tabela ordena pelo porte que cada criatura deve ler na cena - Morvane
## (quadrupede blindado do Lote 3, o mais largo do elenco) > Caldrak (roedor
## gigante do Lote 2) > Verdaryn (guardiao folhoso do Lote 3) > Thalassor
## (baleia) = Zarveth (salamandra longa e baixa) = Elarion (espirito-gota
## flutuante do Lote 3) > Ravok (urso-panda pesado do Lote 4) = Sylvarn
## (besouro) > Myrthalis (sapo samurai baixo e largo do Lote 4) = Nerith
## (agua-viva) > Varkhan (padrao do .tscn) > Draeven (macaco-aranha robo
## esguio do Lote 4) > Kaedron (totem esguio) > Nymbryalis (caranguejo
## pequeno) - e nao pela area opaca do quadro: cada uma recebe a maior escala
## que ainda cabe na janela util do painel 240x126 (x 0..239, y 0..65, acima do
## nome em y 66) em TODOS os quadros das 5 animacoes, com os pes na mesma linha
## (tools/_preview/fit_check.gd: Morvane 0.82@(120,28), Caldrak 0.78@(120,30.5),
## Verdaryn 0.76@(120,30), Ravok 0.70@(120,32), Thalassor 0.72@(120,34),
## Zarveth 0.72@(120,36), Elarion 0.72@(120,33), Sylvarn 0.70@(120,34),
## Myrthalis 0.68@(120,33), Nerith 0.68@(120,34), Draeven 0.66@(120,34),
## Kaedron 0.62@(120,38), Nymbryalis 0.60@(120,38) - zero estouros; Varkhan
## segue em 0.6667@(120,36), com 4.0 px de folga no topo e 1.3 px na base).
## Ravok, Myrthalis e Draeven (Lote 4) sao os tres desenhos que mais ocupam o
## proprio quadro (90, 86 e 81 das 96 linhas), entao a escala menor ja' enche a
## janela: na tela eles medem 63.0, 58.5 e 53.5 px de altura, e o Draeven fica
## no porte que o .tscn ja' lhe dava (0.6667@(120,36) = 54 px).
## Escala fracionaria aqui e' excecao de UI ja' existente no .tscn desde o
## Lote 1/art_v1 (AnimatedSprite2D dentro de Control, sem rotacao e com filtro
## nearest); GR-03/PX-09 seguem valendo para os sprites do mundo.
## Chave ausente = escala e posicao do .tscn (Varkhan e os monstros do PNG 32x32).
const ANIM_SCALE_DEFAULT: float = 0.6667
const ANIM_POSITION_DEFAULT: Vector2 = Vector2(120.0, 36.0)
## Estilo V5 "chibi" (2026-12-19: Varkhan, Nerith, Sylvarn, Kaedron,
## Thalassor, Nymbryalis, Zarveth, Caldrak e o Lote 3 - todas as 14): folha
## 80x80 desenhada no tamanho de tela, entao escala 1 (sem perder pixels); os
## pes ficam na linha 72, 6 px abaixo do que a folha 96x96 em 0.6667 punha,
## por isso o ponto sobe 6 px. As medidas acima valem para as criaturas V2.
const ANIM_LAYOUT := {
	# Varkhan (arte de referencia do usuario): quadro 96x96 com os pes na
	# linha 88, entao o ponto sobe mais 8 px. A frente ja' olha para o jogador.
	MonsterCatalog.VARKHAN_ID: {"scale": 1.0, "position": Vector2(120.0, 22.0)},
	# Nerith (arte de referencia): quadro 128x128 (o jato d'agua do ataque cabe),
	# pes na linha 120 -> sobe 24 px.
	MonsterCatalog.NERITH_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Sylvarn e Kaedron (arte de referencia): quadros 128 e 96, como Nerith e Varkhan.
	MonsterCatalog.SYLVARN_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	MonsterCatalog.KAEDRON_ID: {"scale": 1.0, "position": Vector2(120.0, 22.0)},
	MonsterCatalog.THALASSOR_ID: {"scale": 1.0, "position": Vector2(120.0, 30.0)},
	MonsterCatalog.NYMBRYALIS_ID: {"scale": 1.0, "position": Vector2(120.0, 30.0)},
	MonsterCatalog.ZARVETH_ID: {"scale": 1.0, "position": Vector2(120.0, 30.0)},
	MonsterCatalog.CALDRAK_ID: {"scale": 1.0, "position": Vector2(120.0, 30.0)},
	MonsterCatalog.MORVANE_ID: {"scale": 1.0, "position": Vector2(120.0, 30.0)},
	MonsterCatalog.VERDARYN_ID: {"scale": 1.0, "position": Vector2(120.0, 30.0)},
	MonsterCatalog.RAVOK_ID: {"scale": 1.0, "position": Vector2(120.0, 30.0)},
	MonsterCatalog.ELARION_ID: {"scale": 1.0, "position": Vector2(120.0, 30.0)},
	MonsterCatalog.MYRTHALIS_ID: {"scale": 1.0, "position": Vector2(120.0, 30.0)},
	MonsterCatalog.DRAEVEN_ID: {"scale": 1.0, "position": Vector2(120.0, 30.0)},
}
## Criaturas desenhadas de perfil, olhando para a direita (para o adversario
## quando estao do lado do jogador). Do lado do adversario elas sao espelhadas
## com flip_h (PX-09 permite) para olharem para o jogador.
const FACES_RIGHT := {
	MonsterCatalog.THALASSOR_ID: true,
	MonsterCatalog.NYMBRYALIS_ID: true,
	MonsterCatalog.ZARVETH_ID: true,
	MonsterCatalog.CALDRAK_ID: true,
	MonsterCatalog.MORVANE_ID: true,
	MonsterCatalog.VERDARYN_ID: true,
	MonsterCatalog.RAVOK_ID: true,
	MonsterCatalog.ELARION_ID: true,
	MonsterCatalog.MYRTHALIS_ID: true,
	MonsterCatalog.DRAEVEN_ID: true,
}
## Criaturas com vista de costas (estilo GBA): do lado do jogador usam este
## SpriteFrames em vez do ANIM_SETS, com os mesmos nomes de animacao.
const BACK_ANIM_SETS := {
	MonsterCatalog.VARKHAN_ID: "res://art/varkhan/varkhan_back_frames.tres",
	MonsterCatalog.NERITH_ID: "res://art/nerith/nerith_back_frames.tres",
	MonsterCatalog.SYLVARN_ID: "res://art/sylvarn/sylvarn_back_frames.tres",
	MonsterCatalog.KAEDRON_ID: "res://art/kaedron/kaedron_back_frames.tres",
}
const ELEMENT_COLORS := {
	MonsterData.Element.FIRE: Palette.ELEM_FIRE,
	MonsterData.Element.GRASS: Palette.ELEM_GRASS,
	MonsterData.Element.WATER: Palette.ELEM_WATER,
	MonsterData.Element.NORMAL: Palette.ELEM_NORMAL,
}

## Monstro adversario (id do catalogo). Controlado nos testes e pelos encontros da floresta.
@export var opponent_id: StringName = MonsterCatalog.KAEDRON_ID
## Intervalo (segundos) antes do turno automatico do adversario.
@export var action_delay: float = 0.6

@onready var _enemy_sprite: TextureRect = $EnemyPanel/EnemySprite
@onready var _enemy_anim: AnimatedSprite2D = $EnemyPanel/EnemyAnim
@onready var _enemy_name: Label = $EnemyPanel/EnemyName
@onready var _enemy_element: Label = $EnemyPanel/EnemyElement
@onready var _enemy_hp_bar: ProgressBar = $EnemyPanel/EnemyHpBar
@onready var _enemy_hp_label: Label = $EnemyPanel/EnemyHpLabel
@onready var _player_sprite: TextureRect = $PlayerPanel/PlayerSprite
@onready var _player_anim: AnimatedSprite2D = $PlayerPanel/PlayerAnim
@onready var _player_name: Label = $PlayerPanel/PlayerName
@onready var _player_element: Label = $PlayerPanel/PlayerElement
@onready var _player_hp_bar: ProgressBar = $PlayerPanel/PlayerHpBar
@onready var _player_hp_label: Label = $PlayerPanel/PlayerHpLabel
@onready var _message_label: Label = $LogPanel/MessageLabel
@onready var _turn_label: Label = $LogPanel/TurnLabel
@onready var _attack_button: Button = $ActionPanel/AttackButton
@onready var _defend_button: Button = $ActionPanel/DefendButton
@onready var _result_label: Label = $ActionPanel/ResultLabel
@onready var _return_button: Button = $ActionPanel/ReturnButton

var _manager: BattleManager = BattleManager.new()
var _resolving: bool = false
var _error_message: String = ""
## Cache dos SpriteFrames das criaturas animadas (caminho -> SpriteFrames).
var _frames_cache: Dictionary = {}


func _ready() -> void:
	theme = UiTheme.shared()
	UiTheme.style_button(_attack_button, 9, UiTheme.BUTTON_RADIUS_ROUNDED)
	UiTheme.style_button(_defend_button, 9, UiTheme.BUTTON_RADIUS_ROUNDED)
	UiTheme.style_button(_return_button, 9, UiTheme.BUTTON_RADIUS_ROUNDED)
	_attack_button.pressed.connect(_on_attack_pressed)
	_defend_button.pressed.connect(_on_defend_pressed)
	_return_button.pressed.connect(_on_return_pressed)
	_setup_sprites()
	_setup_anims()
	_setup_bars()
	start_from_game_state()


## Inicia a batalha usando o monstro escolhido em GameState e o adversario
## configurado em opponent_id. Devolve false (com aviso na tela) se faltar algo.
func start_from_game_state() -> bool:
	var player_monster: MonsterData = GameState.get_selected_monster()
	if player_monster == null:
		_show_unavailable("Nenhum monstro escolhido. Confirme a selecao inicial antes de batalhar.")
		return false
	var opponent_monster: MonsterData = MonsterCatalog.get_monster(opponent_id)
	if opponent_monster == null:
		_show_unavailable("Adversario '%s' nao existe no catalogo." % opponent_id)
		return false
	return start_battle(player_monster, opponent_monster)


## Inicia a batalha com dois monstros do catalogo (usado pelos testes e,
## futuramente, pelos encontros). Cria copias de batalha: o catalogo nao muda.
func start_battle(player_monster: MonsterData, opponent_monster: MonsterData) -> bool:
	var player_copy: BattleMonster = BattleMonster.from_monster_data(player_monster)
	var opponent_copy: BattleMonster = BattleMonster.from_monster_data(opponent_monster)
	if not _manager.start(player_copy, opponent_copy):
		_show_unavailable("Nao foi possivel iniciar a batalha.")
		return false
	_error_message = ""
	_resolving = false
	_refresh_ui()
	_play_entrance()
	if _manager.is_enemy_turn():
		# Adversario mais rapido: ele age sozinho antes do primeiro turno do jogador.
		_resolving = true
		_refresh_ui()
		_run_enemy_turn.call_deferred()
	return true


func get_manager() -> BattleManager:
	return _manager


func is_battle_over() -> bool:
	return _manager.is_finished()


## True enquanto uma acao (jogador ou adversario) esta sendo resolvida.
func is_resolving() -> bool:
	return _resolving


func set_action_delay(seconds: float) -> void:
	action_delay = maxf(0.0, seconds)


func get_action_delay() -> float:
	return action_delay


## Esconde a batalha depois do "Voltar" (o dono da cena decide o descarte).
func close() -> void:
	visible = false


func get_error_message() -> String:
	return _error_message


func _on_attack_pressed() -> void:
	_request_player_action(BattleManager.ACTION_ATTACK)


func _on_defend_pressed() -> void:
	_request_player_action(BattleManager.ACTION_DEFEND)


func _on_return_pressed() -> void:
	if not _manager.is_finished():
		return
	return_requested.emit(_manager.get_outcome())
	close()


## Executa a acao do jogador e, se a batalha continuar, o turno automatico do
## adversario. _resolving bloqueia cliques repetidos durante toda a sequencia.
func _request_player_action(action: StringName) -> void:
	if _resolving or _manager == null or not _manager.is_player_turn():
		return
	_resolving = true
	_refresh_ui()
	var result: Dictionary
	if action == BattleManager.ACTION_ATTACK:
		result = _manager.player_attack()
	else:
		result = _manager.player_defend()
	_refresh_ui()
	_play_action_anims(result)
	if not result.get("performed", false) or _manager.is_finished():
		_resolving = false
		_refresh_ui()
		return
	# Turno do adversario: executa sozinho depois do intervalo.
	await _wait_delay(action_delay)
	_finish_enemy_turn()


## Adversario mais rapido: age antes do primeiro turno do jogador.
func _run_enemy_turn() -> void:
	await _wait_delay(action_delay)
	_finish_enemy_turn()


func _finish_enemy_turn() -> void:
	if not is_inside_tree():
		_resolving = false
		return
	if _manager.is_finished() or not _manager.is_enemy_turn():
		_resolving = false
		_refresh_ui()
		return
	var result: Dictionary = _manager.enemy_take_turn()
	_resolving = false
	_refresh_ui()
	_play_action_anims(result)


func _wait_delay(seconds: float) -> void:
	if seconds <= 0.0:
		await get_tree().process_frame
		return
	await get_tree().create_timer(seconds).timeout


func _setup_sprites() -> void:
	for sprite: TextureRect in [_enemy_sprite, _player_sprite]:
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## Preparo dos AnimatedSprite2D das criaturas animadas (ver doc do arquivo):
## ficam ocultos ate um lado receber uma criatura com SpriteFrames proprio e
## nunca mudam as regras da batalha.
func _setup_anims() -> void:
	for anim: AnimatedSprite2D in [_enemy_anim, _player_anim]:
		anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		anim.visible = false
		anim.stop()
		anim.animation_finished.connect(_on_anim_finished.bind(anim))


func _setup_bars() -> void:
	for bar: ProgressBar in [_enemy_hp_bar, _player_hp_bar]:
		bar.min_value = 0.0
		bar.max_value = 1.0
		bar.value = 0.0
		bar.show_percentage = false
		bar.add_theme_stylebox_override("background", UiTheme.hp_background())
		bar.add_theme_stylebox_override("fill", UiTheme.hp_fill(1.0))


func _refresh_ui() -> void:
	if not _manager.has_started():
		return
	_refresh_side(_manager.get_player(), _player_sprite, _player_anim, _player_name, _player_element, _player_hp_bar, _player_hp_label)
	_refresh_side(_manager.get_opponent(), _enemy_sprite, _enemy_anim, _enemy_name, _enemy_element, _enemy_hp_bar, _enemy_hp_label)
	_refresh_messages()
	_refresh_actions()


func _refresh_side(monster: BattleMonster, sprite: TextureRect, anim: AnimatedSprite2D, name_label: Label,
		element_label: Label, bar: ProgressBar, hp_label: Label) -> void:
	if monster == null:
		return
	sprite.texture = monster.sprite
	var frames: SpriteFrames = _anim_frames(monster, anim)
	var animated: bool = frames != null
	# Criaturas animadas sao desenhadas pelo AnimatedSprite2D; o PNG do catalogo
	# continua no TextureRect (contrato da Etapa 6), apenas transparente.
	sprite.modulate.a = 0.0 if animated else 1.0
	if animated and anim.sprite_frames != frames:
		anim.sprite_frames = frames
	# Sempre reaplica: criatura sem animacao volta para a escala/posicao do .tscn.
	_apply_anim_layout(anim, monster)
	anim.visible = animated
	name_label.text = monster.display_name
	element_label.text = monster.get_element_name()
	element_label.add_theme_color_override("font_color", ELEMENT_COLORS.get(monster.element, Palette.TEXT_DIM))
	bar.max_value = float(monster.max_hp)
	bar.value = float(monster.hp)
	bar.add_theme_stylebox_override("fill", UiTheme.hp_fill(monster.get_hp_ratio()))
	hp_label.text = "HP %d/%d" % [monster.hp, monster.max_hp]


func _refresh_messages() -> void:
	var entries: Array[String] = _manager.get_log()
	var lines: Array[String] = []
	var first: int = maxi(0, entries.size() - MAX_LOG_LINES)
	for i in range(first, entries.size()):
		lines.append(entries[i])
	_message_label.text = "\n".join(lines)
	_message_label.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	if _manager.is_finished():
		_turn_label.text = "Batalha encerrada"
	elif _manager.is_player_turn():
		_turn_label.text = "Sua vez: %s" % _manager.get_player().display_name
	else:
		_turn_label.text = "Vez do adversario: %s" % _manager.get_opponent().display_name


func _refresh_actions() -> void:
	var finished: bool = _manager.is_finished()
	var player_can_act: bool = _manager.is_player_turn() and not _resolving
	_attack_button.disabled = not player_can_act
	_defend_button.disabled = not player_can_act
	# No fim da batalha o painel de comandos mostra so' o resultado e o "Voltar".
	_attack_button.visible = not finished
	_defend_button.visible = not finished
	_return_button.visible = finished
	_return_button.disabled = not finished
	if finished:
		_result_label.visible = true
		if _manager.get_outcome() == BattleManager.Outcome.PLAYER_VICTORY:
			_result_label.text = "Vitoria! %s venceu a batalha." % _manager.get_player().display_name
			_result_label.add_theme_color_override("font_color", Palette.TEXT_GOLD)
		else:
			_result_label.text = "Derrota... %s foi derrotado." % _manager.get_player().display_name
			_result_label.add_theme_color_override("font_color", Palette.TEXT_DANGER)
	else:
		_result_label.visible = false
		_result_label.text = ""


## Estado sem batalha (ex.: cena aberta sem monstro confirmado em GameState).
func _show_unavailable(message: String) -> void:
	_error_message = message
	_clear_side(_enemy_sprite, _enemy_anim, _enemy_name, _enemy_element, _enemy_hp_bar, _enemy_hp_label)
	_clear_side(_player_sprite, _player_anim, _player_name, _player_element, _player_hp_bar, _player_hp_label)
	_message_label.text = message
	_message_label.add_theme_color_override("font_color", Palette.TEXT_DIM)
	_turn_label.text = "Batalha nao iniciada"
	_attack_button.disabled = true
	_defend_button.disabled = true
	_result_label.visible = false
	_result_label.text = ""
	_return_button.visible = false


func _clear_side(sprite: TextureRect, anim: AnimatedSprite2D, name_label: Label,
		element_label: Label, bar: ProgressBar, hp_label: Label) -> void:
	sprite.texture = null
	sprite.modulate.a = 1.0
	anim.visible = false
	anim.stop()
	anim.scale = Vector2.ONE * ANIM_SCALE_DEFAULT
	anim.position = _arena_point(anim)
	name_label.text = ""
	element_label.text = ""
	bar.max_value = 1.0
	bar.value = 0.0
	hp_label.text = ""


# -------------------------------------------------- animacao das criaturas (visual)

## Encaixe de escala e posicao do AnimatedSprite2D da criatura (ANIM_LAYOUT).
## Roda a cada _refresh_side, entao trocar o monstro do painel reaplica o
## encaixe; criatura fora da tabela volta para a escala/posicao do .tscn.
func _apply_anim_layout(anim: AnimatedSprite2D, monster: BattleMonster) -> void:
	var entry: Dictionary = ANIM_LAYOUT.get(monster.monster_id, {})
	var scale_value: float = float(entry.get("scale", ANIM_SCALE_DEFAULT))
	var pos: Vector2 = entry.get("position", ANIM_POSITION_DEFAULT)
	anim.scale = Vector2(scale_value, scale_value)
	anim.flip_h = FACES_RIGHT.has(monster.monster_id) and anim == _enemy_anim
	# ANIM_LAYOUT foi medido no painel antigo (centro em ANIM_POSITION_DEFAULT);
	# aqui so' o ajuste fino por criatura e' somado ao ponto da arena do lado.
	anim.position = _arena_point(anim) + (pos - ANIM_POSITION_DEFAULT)


## Centro da arena do lado deste AnimatedSprite2D, em coordenadas do painel pai
## (a criatura fica no campo, fora da caixa de informacoes).
func _arena_point(anim: AnimatedSprite2D) -> Vector2:
	var spot: Vector2 = BattleField.PLAYER_SPOT if anim == _player_anim else BattleField.ENEMY_SPOT
	var panel := anim.get_parent() as Control
	return spot - (panel.position if panel != null else Vector2.ZERO)


## SpriteFrames da criatura (null quando ela usa o PNG 32x32 do catalogo).
## O recurso e' carregado uma vez por cena e reaproveitado nos dois paineis.
func _anim_frames(monster: BattleMonster, anim: AnimatedSprite2D = null) -> SpriteFrames:
	if monster == null:
		return null
	var path: String = ANIM_SETS.get(monster.monster_id, "")
	if anim != null and anim == _player_anim and BACK_ANIM_SETS.has(monster.monster_id):
		path = BACK_ANIM_SETS[monster.monster_id]
	if path == "":
		return null
	if not _frames_cache.has(path):
		_frames_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _frames_cache[path] as SpriteFrames


## Toca uma animacao naquele lado; ignorado quando o monstro nao tem animacao.
func _play_anim(anim: AnimatedSprite2D, monster: BattleMonster, anim_name: StringName) -> void:
	if anim == null:
		return
	var frames: SpriteFrames = _anim_frames(monster, anim)
	if frames == null:
		return
	if anim.sprite_frames != frames:
		anim.sprite_frames = frames
	anim.visible = true
	anim.play(anim_name)


## Entrada ao abrir a batalha (jogador e/ou adversario com animacao propria).
func _play_entrance() -> void:
	_play_anim(_player_anim, _manager.get_player(), ANIM_ENTRANCE)
	_play_anim(_enemy_anim, _manager.get_opponent(), ANIM_ENTRANCE)


## Ataque/dano/derrota conforme o resultado devolvido por BattleManager.
func _play_action_anims(result: Dictionary) -> void:
	if not result.get("performed", false):
		return
	if result.get("action", &"") != BattleManager.ACTION_ATTACK:
		return
	var player_side: bool = result.get("side", &"") == BattleManager.SIDE_PLAYER
	var actor_anim: AnimatedSprite2D = _player_anim if player_side else _enemy_anim
	var target_anim: AnimatedSprite2D = _enemy_anim if player_side else _player_anim
	var actor: BattleMonster = result.get("actor", null)
	var target: BattleMonster = result.get("target", null)
	_play_anim(actor_anim, actor, ANIM_ATTACK)
	if target != null and target.is_defeated():
		_play_anim(target_anim, target, ANIM_DEFEAT)
	else:
		_play_anim(target_anim, target, ANIM_HIT)


## Entrada, ataque e dano voltam ao idle; a derrota fica parada no ultimo quadro.
func _on_anim_finished(anim: AnimatedSprite2D) -> void:
	if anim.animation == ANIM_DEFEAT:
		return
	anim.play(ANIM_IDLE)
