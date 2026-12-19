extends Control
## Acesso temporario para testar a batalha da Etapa 6 (fora do fluxo normal).
##
## Esta cena de desenvolvimento abre a batalha isolada sem alterar a exploracao
## nem a selecao inicial. A batalha continua recebendo o monstro do jogador por
## GameState: se a partida ainda nao tem escolha confirmada, este teste registra
## uma escolha controlada (Varkhan) apenas para conseguir abrir a luta; com
## escolha ja confirmada, usa a escolha real. O adversario e' opponent_id
## (Kaedron por padrao).
##
## Executar esta cena diretamente no editor/linha de comando (nao e' a cena
## principal do jogo). Ao clicar em "Voltar" na batalha, o teste retorna ao hub.

const BATTLE_SCENE_PATH := "res://scenes/combat/battle_scene.tscn"
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
## Monstro usado somente quando a cena de teste abre sem escolha confirmada.
const TEST_PLAYER_ID: StringName = MonsterCatalog.VARKHAN_ID

## Adversario configurado para o teste (id do catalogo).
@export var opponent_id: StringName = MonsterCatalog.KAEDRON_ID

@onready var _frame: Control = $Frame
@onready var _info_label: Label = $Frame/InfoLabel
@onready var _start_button: Button = $Frame/StartButton

var _battle: Control


func _ready() -> void:
	theme = UiTheme.shared()
	UiTheme.style_button(_start_button, 9, UiTheme.BUTTON_RADIUS_ROUNDED)
	_start_button.pressed.connect(_on_start_pressed)
	_ensure_test_selection()
	_refresh_hub()


func get_battle() -> Control:
	return _battle


func _ensure_test_selection() -> void:
	if GameState.is_selection_confirmed():
		return
	GameState.confirm_monster_selection(TEST_PLAYER_ID)


func _refresh_hub() -> void:
	_frame.visible = _battle == null
	if _battle != null:
		return
	var player_monster: MonsterData = GameState.get_selected_monster()
	var opponent_monster: MonsterData = MonsterCatalog.get_monster(opponent_id)
	var player_text: String = "Monstro do jogador: nenhum"
	if player_monster != null:
		player_text = "Monstro do jogador: %s (%s)" % [player_monster.display_name, player_monster.get_element_name()]
	var opponent_text: String = "Adversario: indefinido"
	if opponent_monster != null:
		opponent_text = "Adversario: %s (%s)" % [opponent_monster.display_name, opponent_monster.get_element_name()]
	_info_label.text = "%s\n%s\nA batalha le o monstro do jogador em GameState." % [player_text, opponent_text]


func _on_start_pressed() -> void:
	if _battle != null:
		return
	_ensure_test_selection()
	var packed: PackedScene = load(BATTLE_SCENE_PATH) as PackedScene
	if packed == null:
		push_error("BattleTest: cena de batalha nao encontrada.")
		return
	_battle = packed.instantiate() as Control
	if _battle == null:
		return
	_battle.name = "Battle"
	_battle.set("opponent_id", opponent_id)
	_battle.connect(&"return_requested", _on_battle_return_requested)
	_frame.visible = false
	add_child(_battle)


func _on_battle_return_requested(_outcome: int) -> void:
	if _battle != null and is_instance_valid(_battle):
		_battle.visible = false
		_battle.queue_free()
	_battle = null
	_refresh_hub()
