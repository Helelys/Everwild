extends Control
## Cena de batalha por turnos (Etapa 6).
##
## A interface apenas exibe o estado de BattleManager e encaminha os cliques
## dos comandos Ataque/Itens/Fugir (2026-12-20); toda regra (dano, defesa, turnos, vitoria e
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
## Layout (so' visual, reforma de 2026-12-19): o cenario de battle_field.gd
## ocupa a tela toda e as duas criaturas ficam frente a frente no meio, de
## perfil (o jogador olha para a direita, o adversario para a esquerda). A HUD
## flutua por cima: caixa do adversario no alto a direita e a do jogador embaixo
## a esquerda, cada uma com retrato redondo (BattleHudArt.round_portrait) e
## placa escura com nome, elemento e vida; mensagens no alto a esquerda; e o
## painel de comandos angular no canto de baixo a direita. Os nos mantem os
## mesmos nomes e caminhos (validadores); _apply_layout() reposiciona tudo.
## As criaturas continuam filhas de EnemyPanel/PlayerPanel e sao posicionadas
## por _arena_point.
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
const ItemData := preload("res://scripts/inventory/item_data.gd")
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
	MonsterCatalog.ROKTHAR_ID: "res://art/rokthar/rokthar_frames.tres",
	MonsterCatalog.VEYDRAK_ID: "res://art/veydrak/veydrak_frames.tres",
	MonsterCatalog.DRAKNID_ID: "res://art/draknid/draknid_frames.tres",
	MonsterCatalog.MARINIX_ID: "res://art/marinix/marinix_frames.tres",
	MonsterCatalog.AQUARION_ID: "res://art/aquarion/aquarion_frames.tres",
	MonsterCatalog.TIDEPUFF_ID: "res://art/tidepuff/tidepuff_frames.tres",
	MonsterCatalog.SYLVANIN_ID: "res://art/sylvanin/sylvanin_frames.tres",
	MonsterCatalog.SPECTRION_ID: "res://art/spectrion/spectrion_frames.tres",
	MonsterCatalog.UMBRAX_ID: "res://art/umbrax/umbrax_frames.tres",
	MonsterCatalog.MARIONYX_ID: "res://art/marionyx/marionyx_frames.tres",
	MonsterCatalog.NOCTALIS_ID: "res://art/noctalis/noctalis_frames.tres",
	MonsterCatalog.CORVRAX_ID: "res://art/corvrax/corvrax_frames.tres",
	MonsterCatalog.VARKOTH_ID: "res://art/varkoth/varkoth_frames.tres",
	MonsterCatalog.NYXUNE_ID: "res://art/nyxune/nyxune_frames.tres",
	# Versoes Dark (DarkForms); encaixe e rosto sao os do original.
	&"ravok_dark": "res://art/ravok_dark/ravok_dark_frames.tres",
	&"elarion_dark": "res://art/elarion_dark/elarion_dark_frames.tres",
	&"tidepuff_dark": "res://art/tidepuff_dark/tidepuff_dark_frames.tres",
	&"marinix_dark": "res://art/marinix_dark/marinix_dark_frames.tres",
	&"rokthar_dark": "res://art/rokthar_dark/rokthar_dark_frames.tres",
	&"veydrak_dark": "res://art/veydrak_dark/veydrak_dark_frames.tres",
	&"caldrak_dark": "res://art/caldrak_dark/caldrak_dark_frames.tres",
	&"zarveth_dark": "res://art/zarveth_dark/zarveth_dark_frames.tres",
	# Outra aparencia do Spectrion (MonsterData.variants).
	&"spectrion_b": "res://art/spectrion_b/spectrion_b_frames.tres",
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
	# Thalassor (arte de referencia, 2026-12-20): quadro 128x128 como Caldrak.
	MonsterCatalog.THALASSOR_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Nymbryalis (arte de referencia, 2026-12-20): quadro 128x128 como Caldrak.
	MonsterCatalog.NYMBRYALIS_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Zarveth (arte de referencia, 2026-12-20): quadro 128x128 como Caldrak.
	MonsterCatalog.ZARVETH_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Rokthar (arte de referencia, 2026-12-21): quadro 128x128 como Zarveth.
	MonsterCatalog.ROKTHAR_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Veydrak (arte de referencia, 2026-12-21): quadro 128x128 como Rokthar.
	MonsterCatalog.VEYDRAK_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Draknid (arte de referencia, 2026-12-21): quadro 128x128 como Rokthar.
	MonsterCatalog.DRAKNID_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Marinix, Aquarion e Tidepuff (folha do usuario, 2026-12-23): quadro 128x128.
	MonsterCatalog.MARINIX_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	MonsterCatalog.AQUARION_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	MonsterCatalog.TIDEPUFF_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Sylvanin (folha do usuario, 2026-12-23): quadro 128x128.
	MonsterCatalog.SYLVANIN_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Lumons do cemiterio (folhas do usuario, 2026-12-27): quadro 128x128; os
	# que flutuam ja' vem erguidos na propria folha.
	MonsterCatalog.SPECTRION_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	MonsterCatalog.UMBRAX_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	MonsterCatalog.MARIONYX_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	MonsterCatalog.NOCTALIS_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	MonsterCatalog.CORVRAX_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	MonsterCatalog.VARKOTH_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	MonsterCatalog.NYXUNE_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Caldrak (arte de referencia, 2026-12-20): quadro 128x128 como Nerith.
	MonsterCatalog.CALDRAK_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Morvane (arte de referencia, 2026-12-20): quadro 128x128 como Caldrak.
	MonsterCatalog.MORVANE_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Verdaryn (arte de referencia, 2026-12-20): quadro 128x128 como Caldrak.
	MonsterCatalog.VERDARYN_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Ravok (arte de referencia, 2026-12-20): quadro 128x128 como Caldrak.
	MonsterCatalog.RAVOK_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Elarion (arte de referencia, 2026-12-20): quadro 128x128 como Caldrak.
	MonsterCatalog.ELARION_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Myrthalis (arte de referencia, 2026-12-20): quadro 128x128 como Caldrak.
	MonsterCatalog.MYRTHALIS_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
	# Draeven (arte de referencia, 2026-12-20): quadro 128x128 como Caldrak.
	MonsterCatalog.DRAEVEN_ID: {"scale": 1.0, "position": Vector2(120.0, 6.0)},
}
## Criaturas desenhadas de perfil, olhando para a direita (para o adversario
## quando estao do lado do jogador). Do lado do adversario elas sao espelhadas
## com flip_h (PX-09 permite) para olharem para o jogador.
const FACES_RIGHT := {
}
## HUD flutuante (coordenadas da tela base 640x360).
const ENEMY_PANEL_RECT := Rect2(396, 8, 236, 60)
const PLAYER_PANEL_RECT := Rect2(8, 292, 236, 60)
const LOG_PANEL_RECT := Rect2(8, 8, 300, 58)
const ACTION_PANEL_RECT := Rect2(444, 262, 188, 90)
## Diametro do retrato redondo e largura da placa de informacoes.
const PORTRAIT_SIZE := 56
const PLATE_HEIGHT := 48
## Rosto de cada criatura no quadro idle (centro do retrato redondo). Quem nao
## esta aqui usa BattleHudArt.default_focus (chibi: cabeca no alto do desenho).
const PORTRAIT_FOCUS := {
	MonsterCatalog.VARKHAN_ID: Vector2i(26, 46),
	MonsterCatalog.NERITH_ID: Vector2i(64, 82),
	MonsterCatalog.SYLVARN_ID: Vector2i(48, 86),
	MonsterCatalog.KAEDRON_ID: Vector2i(47, 36),
	MonsterCatalog.MARINIX_ID: Vector2i(60, 66),
	MonsterCatalog.AQUARION_ID: Vector2i(42, 56),
	MonsterCatalog.TIDEPUFF_ID: Vector2i(56, 72),
	MonsterCatalog.SYLVANIN_ID: Vector2i(56, 69),
	MonsterCatalog.SPECTRION_ID: Vector2i(40, 72),
	&"spectrion_b": Vector2i(52, 64),
	MonsterCatalog.UMBRAX_ID: Vector2i(32, 86),
	MonsterCatalog.MARIONYX_ID: Vector2i(50, 62),
	MonsterCatalog.NOCTALIS_ID: Vector2i(58, 56),
	MonsterCatalog.CORVRAX_ID: Vector2i(42, 64),
	MonsterCatalog.VARKOTH_ID: Vector2i(40, 84),
	MonsterCatalog.NYXUNE_ID: Vector2i(40, 78),
	MonsterCatalog.CALDRAK_ID: Vector2i(42, 86),
	MonsterCatalog.DRAEVEN_ID: Vector2i(38, 78),
	MonsterCatalog.DRAKNID_ID: Vector2i(60, 80),
	MonsterCatalog.ELARION_ID: Vector2i(42, 74),
	MonsterCatalog.MORVANE_ID: Vector2i(42, 86),
	MonsterCatalog.MYRTHALIS_ID: Vector2i(40, 76),
	MonsterCatalog.NYMBRYALIS_ID: Vector2i(58, 79),
	MonsterCatalog.RAVOK_ID: Vector2i(60, 70),
	MonsterCatalog.ROKTHAR_ID: Vector2i(52, 76),
	MonsterCatalog.THALASSOR_ID: Vector2i(38, 92),
	MonsterCatalog.VERDARYN_ID: Vector2i(42, 70),
	MonsterCatalog.VEYDRAK_ID: Vector2i(73, 73),
	MonsterCatalog.ZARVETH_ID: Vector2i(43, 84),
}
## Altura de cada opcao do painel de comandos.
const COMMAND_ROW := 27
const ELEMENT_COLORS := {
	MonsterData.Element.FIRE: Palette.ELEM_FIRE,
	MonsterData.Element.GRASS: Palette.ELEM_GRASS,
	MonsterData.Element.WATER: Palette.ELEM_WATER,
	MonsterData.Element.NORMAL: Palette.ELEM_NORMAL,
	MonsterData.Element.STONE: Palette.ROCK_LIGHT,
	MonsterData.Element.GHOST: Palette.BUSH_BERRY_LIGHT,
	MonsterData.Element.DARK: Palette.ORE_VIOLET_MID,
}

## Monstro adversario (id do catalogo). Controlado nos testes e pelos encontros da floresta.
@export var opponent_id: StringName = MonsterCatalog.KAEDRON_ID
## Nivel do Lumon adversario (main.gd sorteia pelos selvagens de dia/noite).
@export var opponent_level: int = 1
## Aparencia do adversario (MonsterData.variants), sorteada por main.gd.
@export var opponent_look: int = 0
## Intervalo (segundos) antes do turno automatico do adversario.
@export var action_delay: float = 0.6
## Mochila do jogador (main.gd passa antes de abrir): o comando "Itens" gasta
## pocoes dela. Sem mochila (testes da batalha), "Itens" fica desativado.
var inventory: Inventory
## Cenario (BattleField.STYLE_*): main.gd escolhe o da regiao onde a luta comeca.
var field_style: StringName = &"forest"
## Luz da hora em que a luta comeca (main.gd); null = dia.
var light: BattleLight
## Entrada animada (BattleIntro): main.gd liga; a cena aberta sozinha comeca direto.
var intro: bool = false
## Batalha de chefe (2026-12-22, ThalassorQuest.BOSS): {"hp_mult", "stat_mult",
## "def_mult" (igual ao stat_mult), "moves", "enrage_at", "heals" (1), "title"}. Vazio = batalha comum. Chefe nao deixa fugir.
var boss: Dictionary = {}
## Desafio de um morador (2026-12-28, FriendChallenge): {"name", "team": [{"id",
## "level"}]}. Vazio = batalha comum. Os Lumons dele entram um de cada vez; e'
## amistoso: a vida da equipe do jogador volta ao que era, e da' para desistir.
var challenge: Dictionary = {}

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
@onready var _flee_button: Button = $ActionPanel/FleeButton
@onready var _result_label: Label = $ActionPanel/ResultLabel
@onready var _return_button: Button = $ActionPanel/ReturnButton

var _manager: BattleManager = BattleManager.new()
var _resolving: bool = false
var _error_message: String = ""
## Cache dos SpriteFrames das criaturas animadas (caminho -> SpriteFrames).
var _frames_cache: Dictionary = {}
## Retratos redondos de cada lado (TextureRect) e o monstro que cada um mostra.
var _enemy_portrait: TextureRect
var _player_portrait: TextureRect
var _portrait_keys: Dictionary = {}
## Comando "Itens" (criado por codigo, abaixo de Atacar e Defender).
var _item_button: Button
## True quando o monstro do jogador veio de GameState: a vida dele volta para
## GameState no fim da batalha.
var _uses_game_state: bool = false
## Lista de ataques (aberta por "Atacar" quando o Lumon sabe mais de um).
var _move_buttons: Array[Button] = []
var _move_back_button: Button
var _moves_open: bool = false
## Nivel ao lado da vida de cada lado e a barra de XP do jogador.
var _enemy_level_label: Label
var _player_level_label: Label
var _xp_bar: ProgressBar
## Resultado do XP da vitoria (do Lumon em campo no fim).
var _xp_result: Dictionary = {}
## Equipe (2026-12-22): copia de batalha -> Lumon da equipe (LumonInstance).
var _team_map: Dictionary = {}
## Todos os Lumons do adversario, na ordem em que entram (so' no desafio).
var _rivals: Array[BattleMonster] = []
var _rival_pips: RivalPips
## Comando "Trocar" e a lista da equipe no painel de comandos.
var _switch_button: Button
var _switch_buttons: Array[Button] = []
var _switch_back_button: Button
var _switch_open: bool = false
## Efeitos por cima da batalha e a entrada (null sem entrada ou ja' terminada).
var _fx: BattleFx
var _intro: BattleIntro
var _anim_tweens: Dictionary = {}
var _shake_tween: Tween


## Quantos Lumons o morador do desafio ainda tem de pe'.
class RivalPips extends Control:
	const STEP := 11.0
	var standing: Array[bool] = []

	func _draw() -> void:
		for index in standing.size():
			var at := Vector2(4.5 + index * STEP, 4.5)
			draw_circle(at, 4.5, Palette.INK_DARK)
			draw_circle(at, 3.0, Palette.GOLD_BRIGHT if standing[index] else Palette.WOOD_SHADE)


func _ready() -> void:
	theme = UiTheme.shared()
	$Field.set("style", field_style)
	if light != null:
		$Field.set("light", light)
		# O alfa e o self_modulate sao das animacoes; aqui so' a cor.
		for item: CanvasItem in [_enemy_sprite, _enemy_anim, _player_sprite, _player_anim]:
			item.modulate = Color(light.creatures, item.modulate.a)
	UiTheme.style_button(_attack_button, 9)
	UiTheme.style_button(_flee_button, 9)
	UiTheme.style_button(_return_button, 9)
	_item_button = Button.new()
	_item_button.name = "ItemButton"
	_item_button.focus_mode = Control.FOCUS_NONE
	$ActionPanel.add_child(_item_button)
	# Ordem dos comandos: Ataque, Itens, Fugir.
	$ActionPanel.move_child(_item_button, _attack_button.get_index() + 1)
	UiTheme.style_button(_item_button, 9)
	_item_button.pressed.connect(_on_item_pressed)
	_switch_button = Button.new()
	_switch_button.name = "SwitchButton"
	_switch_button.text = "Trocar"
	_switch_button.focus_mode = Control.FOCUS_NONE
	$ActionPanel.add_child(_switch_button)
	$ActionPanel.move_child(_switch_button, _item_button.get_index() + 1)
	UiTheme.style_button(_switch_button, 9)
	_switch_button.pressed.connect(open_switch)
	for i in GameState.TEAM_SIZE - 1:
		var member_button := Button.new()
		member_button.name = "TeamButton%d" % i
		member_button.focus_mode = Control.FOCUS_NONE
		member_button.visible = false
		$ActionPanel.add_child(member_button)
		member_button.pressed.connect(switch_to.bind(i))
		_switch_buttons.append(member_button)
	_switch_back_button = Button.new()
	_switch_back_button.name = "SwitchBackButton"
	_switch_back_button.text = "Voltar"
	_switch_back_button.focus_mode = Control.FOCUS_NONE
	_switch_back_button.visible = false
	$ActionPanel.add_child(_switch_back_button)
	_switch_back_button.pressed.connect(close_switch)
	for i in LumonProgression.config().max_moves:
		var move_button := Button.new()
		move_button.name = "MoveButton%d" % i
		move_button.focus_mode = Control.FOCUS_NONE
		move_button.visible = false
		$ActionPanel.add_child(move_button)
		move_button.pressed.connect(_on_move_pressed.bind(i))
		_move_buttons.append(move_button)
	_move_back_button = Button.new()
	_move_back_button.name = "MoveBackButton"
	_move_back_button.text = "Voltar"
	_move_back_button.focus_mode = Control.FOCUS_NONE
	_move_back_button.visible = false
	$ActionPanel.add_child(_move_back_button)
	_move_back_button.pressed.connect(close_moves)
	_attack_button.pressed.connect(_on_attack_pressed)
	_flee_button.pressed.connect(_on_flee_pressed)
	_return_button.pressed.connect(_on_return_pressed)
	_apply_layout()
	_setup_sprites()
	_setup_anims()
	_setup_bars()
	_fx = BattleFx.new()
	_fx.name = "Fx"
	add_child(_fx)
	if start_from_game_state() and intro:
		_start_intro()


## Inicia a batalha usando o monstro escolhido em GameState e o adversario
## configurado em opponent_id. Devolve false (com aviso na tela) se faltar algo.
func start_from_game_state() -> bool:
	var player_monster: MonsterData = GameState.get_selected_monster()
	if player_monster == null:
		_show_unavailable("Nenhum Lumon escolhido. Confirme a seleção inicial antes de batalhar.")
		return false
	if GameState.is_team_fainted():
		_show_unavailable("Sua equipe está sem forças. Cure-a no hospital da cidade.")
		return false
	if is_challenge():
		opponent_id = challenge["team"][0]["id"]
		opponent_level = challenge["team"][0]["level"]
	var opponent_monster: MonsterData = MonsterCatalog.get_monster(opponent_id)
	if opponent_monster == null:
		_show_unavailable("Adversário '%s' não existe no catálogo." % opponent_id)
		return false
	_uses_game_state = true
	# Entra o primeiro da equipe que pode lutar; os outros ficam no banco.
	var team := GameState.get_team()
	var first := GameState.first_able_index()
	var active: BattleMonster = null
	var bench: Array[BattleMonster] = []
	_team_map.clear()
	for i in team.size():
		var member := team[i]
		var copy := BattleMonster.from_monster_data(member.get_monster(), member.level, member.battle_moves(), member.variant)
		if copy == null:
			continue
		copy.apply_meal(member)
		copy.hp = member.get_hp()
		_team_map[copy] = member
		if i == first:
			active = copy
		else:
			bench.append(copy)
	var opponent_copy: BattleMonster = BattleMonster.from_monster_data(opponent_monster, opponent_level, [], opponent_look)
	if opponent_copy != null and is_boss():
		_apply_boss(opponent_copy)
	GameState.mark_seen(opponent_id)
	_rivals = [opponent_copy]
	if is_challenge():
		for rival: Dictionary in (challenge["team"] as Array).slice(1):
			_rivals.append(BattleMonster.from_monster_data(MonsterCatalog.get_monster(rival["id"]), rival["level"]))
			GameState.mark_seen(rival["id"])
	return _begin(active, opponent_copy, bench)


## Inicia a batalha com dois monstros do catalogo (usado pelos testes e,
## futuramente, pelos encontros). Cria copias de batalha: o catalogo nao muda.
## `player_hp` >= 1 faz o monstro do jogador entrar com essa vida (a que
## sobrou da batalha anterior); -1 = vida cheia.
func start_battle(player_monster: MonsterData, opponent_monster: MonsterData, player_hp: int = -1,
		player_level: int = 1, player_moves: Array[StringName] = [], enemy_level: int = 1) -> bool:
	var player_copy: BattleMonster = BattleMonster.from_monster_data(player_monster, player_level, player_moves)
	var opponent_copy: BattleMonster = BattleMonster.from_monster_data(opponent_monster, enemy_level)
	if opponent_copy != null and is_boss():
		_apply_boss(opponent_copy)
	if player_copy != null and player_hp >= 1:
		player_copy.hp = mini(player_hp, player_copy.max_hp)
	_team_map.clear()
	_rivals = [opponent_copy]
	return _begin(player_copy, opponent_copy, [])


func _begin(player_copy: BattleMonster, opponent_copy: BattleMonster, bench: Array[BattleMonster]) -> bool:
	_xp_result = {}
	_moves_open = false
	_switch_open = false
	if not _manager.battle_finished.is_connected(_on_battle_finished):
		_manager.battle_finished.connect(_on_battle_finished)
	if not _manager.start(player_copy, opponent_copy, bench, _rivals.slice(1), String(challenge.get("name", ""))):
		_show_unavailable("Não foi possível iniciar a batalha.")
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


func is_boss() -> bool:
	return not boss.is_empty()


func is_challenge() -> bool:
	return not challenge.is_empty()


## Chefe: vida e atributos multiplicados, os golpes proprios e a furia.
func _apply_boss(monster: BattleMonster) -> void:
	var hp_mult := float(boss.get("hp_mult", 1.0))
	var stat_mult := float(boss.get("stat_mult", 1.0))
	# A defesa divide o dano: `def_mult` ajusta a duracao da luta.
	var def_mult := float(boss.get("def_mult", stat_mult))
	monster.max_hp = maxi(1, int(round(float(monster.max_hp) * hp_mult)))
	monster.hp = monster.max_hp
	monster.attack = maxi(1, int(round(float(monster.attack) * stat_mult)))
	monster.defense = maxi(1, int(round(float(monster.defense) * def_mult)))
	monster.sp_attack = maxi(1, int(round(float(monster.sp_attack) * stat_mult)))
	monster.sp_defense = maxi(1, int(round(float(monster.sp_defense) * def_mult)))
	monster.speed = maxi(1, int(round(float(monster.speed) * stat_mult)))
	var moves: Array[StringName] = []
	for move_id in boss.get("moves", []):
		if MoveCatalog.has_move(move_id):
			moves.append(StringName(move_id))
	if not moves.is_empty():
		monster.moves = moves
	monster.enrage_at = float(boss.get("enrage_at", 0.0))
	monster.heals_left = int(boss.get("heals", 1))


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


## "Ataque": abre a lista de golpes do Lumon (com um golpe so', ataca direto).
func _on_attack_pressed() -> void:
	var player: BattleMonster = _manager.get_player()
	if player != null and player.moves.size() > 1:
		open_moves()
		return
	_request_player_action(BattleManager.ACTION_ATTACK)


## Abre a lista de ataques no painel de comandos (no turno do jogador).
func open_moves() -> void:
	if _resolving or not _manager.is_player_turn():
		return
	_moves_open = true
	_refresh_ui()


func close_moves() -> void:
	_moves_open = false
	_refresh_ui()


func is_moves_open() -> bool:
	return _moves_open


## Usa o ataque da posicao `index` da lista (botao ou testes).
func use_move(index: int) -> void:
	var player: BattleMonster = _manager.get_player()
	if player == null or index < 0 or index >= player.moves.size():
		return
	_moves_open = false
	_request_player_move(player.moves[index])


func _on_move_pressed(index: int) -> void:
	use_move(index)


func _on_flee_pressed() -> void:
	flee()


## Comando "Fugir": tenta sair da batalha. Falhando, o adversario age. No
## desafio e' "Desistir", que sempre funciona.
func flee() -> void:
	if _resolving or _manager == null or not _manager.is_player_turn() or is_boss():
		return
	_resolving = true
	_moves_open = false
	_refresh_ui()
	await _after_player_result(_manager.player_flee(is_challenge()))


## Abre a lista da equipe no painel de comandos (no turno do jogador).
func open_switch() -> void:
	if _resolving or not _manager.is_player_turn() or not _has_switch_target():
		return
	_switch_open = true
	_moves_open = false
	_refresh_ui()


func close_switch() -> void:
	_switch_open = false
	_refresh_ui()


## True com a lista da equipe aberta (por escolha ou depois de um desmaio).
func is_switch_open() -> bool:
	return (_switch_open or _manager.is_awaiting_switch()) and not _manager.is_finished()


## Troca pelo Lumon do banco na posicao `index` (botao ou testes). Por
## escolha, o adversario age depois; apos um desmaio o jogador segue.
func switch_to(index: int) -> void:
	if _resolving or not _manager.can_switch_to(index):
		return
	_switch_open = false
	_resolving = true
	var result := _manager.player_switch(index)
	_play_anim(_player_anim, _manager.get_player(), ANIM_ENTRANCE)
	await _after_player_result(result)


func _has_switch_target() -> bool:
	for member in _manager.get_bench():
		if not member.is_defeated():
			return true
	return false


func _on_item_pressed() -> void:
	use_potion()


## Comando "Itens": gasta 1 pocao da mochila e cura o monstro do jogador (o
## turno passa para o adversario). Devolve false se nao deu para usar.
func use_potion() -> bool:
	if _resolving or not _manager.is_player_turn() or not _can_use_potion():
		return false
	var result: Dictionary = _manager.player_use_item(ItemData.display_name(ItemData.POTION),
		ItemData.heal_amount(ItemData.POTION))
	if not bool(result.get("performed", false)):
		_refresh_ui()
		return false
	inventory.remove_item(ItemData.POTION, 1)
	SfxPlayer.play(&"heal")
	_show_heal(_player_anim, int(result.get("healed", 0)))
	Achievements.unlock(&"first_potion")
	_resolving = true
	_refresh_ui()
	await _wait_delay(action_delay)
	_finish_enemy_turn()
	return true


## Pocoes na mochila (0 sem mochila).
func get_potion_count() -> int:
	return inventory.get_count(ItemData.POTION) if inventory != null else 0


func _can_use_potion() -> bool:
	var player: BattleMonster = _manager.get_player()
	return get_potion_count() > 0 and player != null and player.hp < player.max_hp


## Fim da batalha: a vida que sobrou volta para GameState (0 na derrota) e,
## na vitoria, o parceiro ganha XP (pode subir de nivel e aprender ataques).
func _on_battle_finished(outcome: int) -> void:
	_moves_open = false
	if not _uses_game_state or _manager.get_player() == null:
		return
	var player: BattleMonster = _manager.get_player()
	# A vida de cada um volta para a equipe (0 para quem desmaiou). O desafio e'
	# amistoso: ninguem sai machucado.
	if not is_challenge():
		for copy: BattleMonster in _team_map:
			(_team_map[copy] as LumonInstance).set_hp(copy.hp)
		if _team_map.is_empty():
			GameState.set_monster_hp(player.hp)
	BattleSounds.play_outcome(outcome)
	if outcome != BattleManager.Outcome.PLAYER_VICTORY:
		return
	# A equipe inteira ganha a XP cheia, lute quem lutar (2026-12-24); quem
	# esta' em campo e' anunciado por ultimo, para ficar visivel no historico.
	var total := 0
	for rival in _rivals:
		total += LumonProgression.xp_reward(rival.level)
	var bench_gained := false
	for copy: BattleMonster in _team_map:
		if copy == player:
			continue
		var result := GameState.add_member_xp(_team_map[copy], total)
		bench_gained = bench_gained or int(result["xp"]) > 0
		_note_bench_level(copy.display_name, result)
	var lead: LumonInstance = _team_map.get(player, GameState.get_lead())
	if lead != null:
		_xp_result = GameState.add_member_xp(lead, total)
	if bench_gained:
		_manager.add_note("A equipe toda ganhou %d de XP." % total)
	_note_xp(player.display_name, _xp_result, not bench_gained)


## Quem ficou no banco conta numa linha so' o nivel e os golpes novos.
func _note_bench_level(who: String, result: Dictionary) -> void:
	if int(result.get("levels", 0)) <= 0:
		return
	var text := "%s subiu para o nível %d" % [who, int(result["level"])]
	var learned: Array[String] = []
	for move_id: StringName in result.get("learned", []):
		learned.append(MoveCatalog.move_name(move_id))
	if not learned.is_empty():
		text += " e aprendeu " + ", ".join(learned)
	_manager.add_note(text + "!")


func _note_xp(who: String, result: Dictionary, show_gain: bool = true) -> void:
	if show_gain and int(result.get("xp", 0)) > 0:
		_manager.add_note("%s ganhou %d de XP." % [who, int(result["xp"])])
	if int(result.get("levels", 0)) > 0:
		_manager.add_note("%s subiu para o nível %d!" % [who, int(result["level"])])
		SfxPlayer.play_later(&"level_up", BattleSounds.LEVEL_UP_DELAY)
	for move_id: StringName in result.get("learned", []):
		_manager.add_note("%s aprendeu %s!" % [who, MoveCatalog.move_name(move_id)])
	for move_id: StringName in result.get("benched", []):
		_manager.add_note("%s foi para a reserva (troque na ficha do Lumon)." % MoveCatalog.move_name(move_id))


## XP ganho nesta batalha (vazio antes da vitoria).
func get_xp_result() -> Dictionary:
	return _xp_result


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
	await _after_player_result(result)


## Usa um ataque da lista e, se a batalha continuar, o turno do adversario.
func _request_player_move(move_id: StringName) -> void:
	if _resolving or _manager == null or not _manager.is_player_turn():
		return
	_resolving = true
	_refresh_ui()
	await _after_player_result(_manager.player_use_move(move_id))


func _after_player_result(result: Dictionary) -> void:
	_refresh_ui()
	_play_action_anims(result)
	if not result.get("performed", false) or _manager.is_finished():
		_resolving = false
		_refresh_ui()
		return
	# Turno do adversario: executa sozinho depois do intervalo.
	await _wait_delay(action_delay)
	if _manager.is_opponent_switching():
		# A queda termina antes do proximo entrar.
		await _wait_delay(action_delay)
		if not is_inside_tree():
			_resolving = false
			return
		var sent := _manager.send_next_opponent()
		_refresh_ui()
		_play_anim(_enemy_anim, _manager.get_opponent(), ANIM_ENTRANCE)
		_play_action_anims(sent)
		await _wait_delay(action_delay)
	_finish_enemy_turn()


## Adversario mais rapido: age antes do primeiro turno do jogador.
func _run_enemy_turn() -> void:
	if _intro != null:
		await _intro.finished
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
		FineBox.dress(bar)
		bar.add_theme_stylebox_override("background", UiTheme.hp_background())
		bar.add_theme_stylebox_override("fill", UiTheme.hp_fill(1.0))


func _refresh_ui() -> void:
	if not _manager.has_started():
		return
	_refresh_side(_manager.get_player(), _player_sprite, _player_anim, _player_name, _player_element, _player_hp_bar, _player_hp_label)
	_refresh_side(_manager.get_opponent(), _enemy_sprite, _enemy_anim, _enemy_name, _enemy_element, _enemy_hp_bar, _enemy_hp_label)
	if is_boss() and _manager.get_opponent() != null:
		_enemy_name.text += "  " + String(boss.get("title", ""))
	_rival_pips.visible = is_challenge()
	_rival_pips.standing.assign(_rivals.map(func(rival: BattleMonster) -> bool: return not rival.is_defeated()))
	_rival_pips.queue_redraw()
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
	_refresh_portrait(monster, anim)
	name_label.text = monster.display_name
	element_label.text = monster.get_element_name()
	element_label.add_theme_color_override("font_color", ELEMENT_COLORS.get(monster.element, Palette.TEXT_DIM))
	bar.max_value = float(monster.max_hp)
	bar.value = float(monster.hp)
	bar.add_theme_stylebox_override("fill", UiTheme.hp_fill(monster.get_hp_ratio()))
	hp_label.text = "HP %d/%d" % [monster.hp, monster.max_hp]
	var level_label: Label = _player_level_label if bar == _player_hp_bar else _enemy_level_label
	if level_label != null:
		var shown_level: int = monster.level
		var member: LumonInstance = _team_map.get(monster, null)
		if bar == _player_hp_bar and member != null:
			shown_level = member.level
		level_label.text = "Nv. %d" % shown_level
	if bar == _player_hp_bar and _xp_bar != null:
		var member: LumonInstance = _team_map.get(monster, null)
		var level := member.level if member != null else monster.level
		var needed := LumonProgression.xp_to_next(level)
		_xp_bar.visible = member != null
		_xp_bar.value = float(member.xp) / float(needed) if member != null and needed > 0 else 1.0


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
	elif _manager.is_awaiting_switch():
		_turn_label.text = "Escolha o próximo Lumon"
	elif _manager.is_opponent_switching():
		_turn_label.text = "%s escolhe o próximo Lumon" % challenge.get("name", "O adversário")
	elif _manager.is_player_turn():
		_turn_label.text = "Sua vez: %s" % _manager.get_player().display_name
	else:
		_turn_label.text = "Vez do adversário: %s" % _manager.get_opponent().display_name


func _refresh_actions() -> void:
	var finished: bool = _manager.is_finished()
	var player_can_act: bool = _manager.is_player_turn() and not _resolving
	_attack_button.disabled = not player_can_act
	_flee_button.disabled = not player_can_act or is_boss()
	if is_challenge():
		_flee_button.text = "Desistir"
	_item_button.text = "Itens (%d)" % get_potion_count()
	_item_button.disabled = not player_can_act or not _can_use_potion()
	_switch_button.disabled = not player_can_act or not _has_switch_target()
	# No fim da batalha o painel de comandos mostra so' o resultado e o "Voltar".
	var forced: bool = _manager.is_awaiting_switch()
	var switch_open: bool = (_switch_open or forced) and not finished
	var moves_open: bool = _moves_open and not finished and not switch_open
	var commands: bool = not finished and not moves_open and not switch_open
	_attack_button.visible = commands
	_flee_button.visible = commands
	_item_button.visible = commands
	_switch_button.visible = commands
	var bench := _manager.get_bench()
	for index in _switch_buttons.size():
		var button := _switch_buttons[index]
		var has_member: bool = index < bench.size()
		button.visible = switch_open and has_member
		if has_member:
			var member: BattleMonster = bench[index]
			button.text = "%s Nv.%d\nHP %d/%d" % [member.display_name, member.level, member.hp, member.max_hp]
			button.disabled = _resolving or not _manager.can_switch_to(index)
	_switch_back_button.visible = switch_open and not forced
	var player: BattleMonster = _manager.get_player()
	for index in _move_buttons.size():
		var button := _move_buttons[index]
		var has_move: bool = player != null and index < player.moves.size()
		button.visible = moves_open and has_move
		button.disabled = not player_can_act
		if has_move:
			var move_id: StringName = player.moves[index]
			button.text = "%s\n%s" % [MoveCatalog.move_name(move_id), MoveCatalog.move_summary(move_id, true)]
			button.tooltip_text = MoveCatalog.move_summary(move_id)
			button.add_theme_color_override("font_color",
				ELEMENT_COLORS.get(MoveCatalog.move_element(move_id), Palette.TEXT_LIGHT).lerp(Palette.TEXT_LIGHT, 0.45))
	_move_back_button.visible = moves_open
	_return_button.visible = finished
	_return_button.disabled = not finished
	if finished:
		_result_label.visible = true
		if _manager.get_outcome() == BattleManager.Outcome.PLAYER_VICTORY:
			_result_label.text = "Vitória! %s venceu a batalha." % _manager.get_player().display_name
			if is_challenge():
				_result_label.text = "Vitória! Você venceu o desafio de %s!" % challenge["name"]
			elif int(_xp_result.get("levels", 0)) > 0:
				_result_label.text = "Vitória! %s subiu para o nível %d!" % [_manager.get_player().display_name,
					int(_xp_result["level"])]
			elif int(_xp_result.get("xp", 0)) > 0:
				_result_label.text = "Vitória! %s ganhou %d de XP." % [_manager.get_player().display_name,
					int(_xp_result["xp"])]
			_result_label.add_theme_color_override("font_color", Palette.TEXT_GOLD)
		elif _manager.get_outcome() == BattleManager.Outcome.FLED:
			_result_label.text = "Você desistiu do desafio." if is_challenge() else "Você fugiu da batalha."
			_result_label.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
		else:
			_result_label.text = "Derrota... sua equipe foi derrotada." if _team_map.size() > 1 \
				else "Derrota... %s foi derrotado." % _manager.get_player().display_name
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
	_turn_label.text = "Batalha não iniciada"
	_attack_button.disabled = true
	_flee_button.disabled = true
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


# -------------------------------------------------- layout da HUD (visual)

## Frente a frente: o jogador olha para a direita e o adversario para a
## esquerda. Criaturas de FACES_RIGHT ja' olham para a direita; as demais (arte
## de referencia, de frente para o lado esquerdo) sao espelhadas do lado do jogador.
func _is_mirrored(monster_id: StringName, anim: AnimatedSprite2D) -> bool:
	var faces_right: bool = FACES_RIGHT.has(monster_id)
	return faces_right if anim == _enemy_anim else not faces_right


## Reposiciona paineis, rotulos e botoes da cena na HUD flutuante e cria a arte
## das placas. Os nos sao os mesmos do .tscn; o painel 9-patch antigo some.
func _apply_layout() -> void:
	var enemy_panel := $EnemyPanel as NinePatchRect
	var player_panel := $PlayerPanel as NinePatchRect
	var log_panel := $LogPanel as NinePatchRect
	var action_panel := $ActionPanel as NinePatchRect
	for panel: NinePatchRect in [enemy_panel, player_panel, log_panel, action_panel]:
		panel.texture = null
	_place(enemy_panel, ENEMY_PANEL_RECT)
	_place(player_panel, PLAYER_PANEL_RECT)
	_place(log_panel, LOG_PANEL_RECT)
	_place(action_panel, ACTION_PANEL_RECT)
	var plate_w: float = ENEMY_PANEL_RECT.size.x - PORTRAIT_SIZE + 12.0
	var plate_y: float = (ENEMY_PANEL_RECT.size.y - PLATE_HEIGHT) * 0.5
	# Adversario: placa a esquerda, retrato no canto de fora (direita).
	_enemy_portrait = _build_side(enemy_panel, Rect2(0, plate_y, plate_w, PLATE_HEIGHT),
		Vector2(ENEMY_PANEL_RECT.size.x - PORTRAIT_SIZE, 2))
	_layout_info(_enemy_name, _enemy_element, _enemy_hp_bar, _enemy_hp_label, 12.0, plate_y, plate_w - 30.0)
	# Jogador: retrato no canto de fora (esquerda), placa a direita.
	var px: float = PORTRAIT_SIZE - 12.0
	_player_portrait = _build_side(player_panel, Rect2(px, plate_y, plate_w, PLATE_HEIGHT),
		Vector2(0, 2))
	_layout_info(_player_name, _player_element, _player_hp_bar, _player_hp_label, px + 18.0, plate_y, plate_w - 30.0)
	# Mensagens no alto a esquerda.
	var log_plate := BattleHudArt.Plate.new()
	log_plate.name = "LogPlate"
	log_plate.size = LOG_PANEL_RECT.size
	log_panel.add_child(log_plate)
	log_panel.move_child(log_plate, 0)
	var title := log_panel.get_node_or_null("LogTitle") as Label
	if title != null:
		title.visible = false
	_place(_message_label, Rect2(11, 6, LOG_PANEL_RECT.size.x - 22, 34))
	_message_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	_place(_turn_label, Rect2(11, 40, LOG_PANEL_RECT.size.x - 22, 11))
	_turn_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	_turn_label.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	# Comandos: tabuas com o simbolo de cada acao.
	var command := BattleHudArt.Plate.new()
	command.name = "CommandPlate"
	command.size = ACTION_PANEL_RECT.size
	action_panel.add_child(command)
	action_panel.move_child(command, 0)
	var left := 7.0
	var full_w: float = ACTION_PANEL_RECT.size.x - left * 2.0
	var row_h := COMMAND_ROW - 3.0
	# Itens e Trocar dividem a linha do meio.
	var half_w: float = (full_w - 4.0) * 0.5
	_place(_attack_button, Rect2(left, 6, full_w, row_h))
	_place(_item_button, Rect2(left, 6 + COMMAND_ROW, half_w, row_h))
	_place(_switch_button, Rect2(left + 4 + half_w, 6 + COMMAND_ROW, half_w, row_h))
	_place(_flee_button, Rect2(left, 6 + 2 * COMMAND_ROW, full_w, row_h))
	_style_command(_attack_button, &"cmd_attack")
	_style_command(_item_button, &"tab_bag")
	_style_command(_switch_button, &"cmd_switch")
	_style_command(_flee_button, &"cmd_flee")
	_place(_result_label, Rect2(12, 7, ACTION_PANEL_RECT.size.x - 24, 40))
	_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_BODY)
	_place(_return_button, Rect2(left, 6 + 2 * COMMAND_ROW, full_w, row_h))
	_style_command(_return_button)
	# Lista de ataques: grade 2x2 e "Voltar" embaixo.
	var col_w: float = (ACTION_PANEL_RECT.size.x - 18.0) * 0.5
	for index in _move_buttons.size():
		var button := _move_buttons[index]
		_place(button, Rect2(left + (index % 2) * (col_w + 4.0), 6 + (index / 2) * COMMAND_ROW, col_w, 25))
		_style_move(button)
	_place(_move_back_button, Rect2(left, 62, full_w, 20))
	# Lista da equipe: grade 2x3 (ate' 5 Lumons) e "Voltar" no ultimo lugar.
	for index in _switch_buttons.size():
		var button := _switch_buttons[index]
		_place(button, Rect2(left + (index % 2) * (col_w + 4.0), 5 + (index / 2) * COMMAND_ROW, col_w, 25))
		_style_move(button)
	_place(_switch_back_button, Rect2(left + col_w + 4.0, 5 + 2 * COMMAND_ROW, col_w, 25))
	_style_command(_switch_back_button)
	_switch_back_button.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_BODY)
	_style_command(_move_back_button)
	_move_back_button.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_BODY)
	# Nivel de cada lado (na linha da vida) e a barra de XP do jogador.
	_enemy_level_label = _level_label(enemy_panel, _enemy_hp_label)
	_player_level_label = _level_label(player_panel, _player_hp_label)
	_rival_pips = RivalPips.new()
	_rival_pips.name = "RivalPips"
	_rival_pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_rival_pips, Rect2(12, plate_y + PLATE_HEIGHT + 1, 40, 9))
	enemy_panel.add_child(_rival_pips)
	_xp_bar = ProgressBar.new()
	_xp_bar.name = "XpBar"
	_xp_bar.show_percentage = false
	_xp_bar.min_value = 0.0
	_xp_bar.max_value = 1.0
	_xp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_xp_bar.add_theme_stylebox_override("background", UiTheme.hp_background())
	_xp_bar.add_theme_stylebox_override("fill", FineBox.create(&"bar_xp", Vector2.ZERO))
	FineBox.dress(_xp_bar)
	_place(_xp_bar, Rect2(_player_hp_bar.position.x, _player_hp_bar.position.y + 20, _player_hp_bar.size.x, 4))
	player_panel.add_child(_xp_bar)


## "Nv. N" a esquerda, na mesma linha do texto de vida.
func _level_label(panel: Control, hp_label: Label) -> Label:
	var label := Label.new()
	label.name = "LevelLabel"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(label, Rect2(hp_label.position.x, hp_label.position.y + 1, hp_label.size.x * 0.5, hp_label.size.y))
	label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	label.add_theme_color_override("font_color", Palette.TEXT_GOLD)
	panel.add_child(label)
	return label


## Botao de ataque: nome em cima e o elemento/poder embaixo, com a cor do elemento.
func _style_move(button: Button) -> void:
	FineBox.dress(button)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var piece: StringName = &"card_dark"
		if state == "hover" or state == "focus":
			piece = &"card_dark_hover"
		elif state == "pressed":
			piece = &"card_dark_on"
		# Margem de 3: os nomes mais longos (77 px) cabem nos 85 do botao.
		var box := FineBox.create(piece, Vector2(3, 1))
		button.add_theme_stylebox_override(state, box)
	button.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	button.add_theme_color_override("font_hover_color", Palette.TEXT_GOLD)
	button.add_theme_color_override("font_disabled_color", Palette.TEXT_DIM)


func _place(control: Control, rect: Rect2) -> void:
	control.position = rect.position
	control.size = rect.size


## Placa de informacoes e retrato de um lado; devolve o TextureRect do retrato.
func _build_side(panel: Control, plate_rect: Rect2, portrait_at: Vector2) -> TextureRect:
	var plate := BattleHudArt.Plate.new()
	plate.name = "InfoPlate"
	_place(plate, plate_rect)
	panel.add_child(plate)
	panel.move_child(plate, 0)
	var portrait := TextureRect.new()
	portrait.name = "Portrait"
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_SCALE
	_place(portrait, Rect2(portrait_at, Vector2(PORTRAIT_SIZE, PORTRAIT_SIZE)))
	panel.add_child(portrait)
	var ring := BattleHudArt.Ring.new()
	ring.name = "Ring"
	_place(ring, portrait.get_rect())
	panel.add_child(ring)
	return portrait


func _layout_info(name_label: Label, element_label: Label, bar: ProgressBar, hp_label: Label,
		x: float, top: float, width: float) -> void:
	_place(name_label, Rect2(x, top + 6, width * 0.62, 12))
	name_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SECTION)
	_place(element_label, Rect2(x + width * 0.5, top + 7, width * 0.5, 11))
	element_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	element_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)
	_place(bar, Rect2(x, top + 19, width, 7))
	_place(hp_label, Rect2(x, top + 26, width, 11))
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hp_label.add_theme_font_size_override("font_size", UiTheme.FONT_SIZE_SMALL)


## Opcao do painel de comandos: tabua com simbolo; clara no foco/mouse.
func _style_command(button: Button, symbol: StringName = &"") -> void:
	UiTheme.style_button(button, UiTheme.FONT_SIZE_TITLE)
	button.add_theme_stylebox_override("focus", UiTheme.make_button_box(UiTheme.BUTTON_HOVER))
	if symbol != &"":
		button.icon = FineBox.texture(symbol)
		button.add_theme_constant_override("icon_max_width", 16)
		button.add_theme_constant_override("h_separation", 5)
	button.add_theme_color_override("font_color", Palette.TEXT_LIGHT)
	button.add_theme_color_override("font_hover_color", Palette.TEXT_GOLD)
	button.add_theme_color_override("font_pressed_color", Palette.GOLD)
	button.add_theme_color_override("font_focus_color", Palette.TEXT_GOLD)
	button.add_theme_color_override("font_disabled_color", Palette.TEXT_DIM)
	button.add_theme_color_override("font_outline_color", Palette.INK_DARK)
	button.add_theme_constant_override("outline_size", 3)


## Retrato redondo da criatura (refeito so' quando muda o monstro ou o lado).
func _refresh_portrait(monster: BattleMonster, anim: AnimatedSprite2D) -> void:
	var portrait: TextureRect = _player_portrait if anim == _player_anim else _enemy_portrait
	if portrait == null:
		return
	var key := String(monster.art_id if monster.art_id != &"" else monster.monster_id)
	if _portrait_keys.get(portrait, "") == key:
		return
	_portrait_keys[portrait] = key
	var source: Texture2D = monster.sprite
	var frames: SpriteFrames = _anim_frames(monster, anim)
	if frames != null and frames.has_animation(ANIM_IDLE) and frames.get_frame_count(ANIM_IDLE) > 0:
		source = frames.get_frame_texture(ANIM_IDLE, 0)
	var fine := FineSprite.is_fine(frames)
	var density := 2 if fine else 1
	var focus := BattleHudArt.default_focus(source, density)
	var face := DarkForms.base_of(StringName(key))
	if PORTRAIT_FOCUS.has(face):
		focus = PORTRAIT_FOCUS[face] * density
	LumonArt.sharpen(portrait, fine)
	portrait.texture = BattleHudArt.round_portrait(source, PORTRAIT_SIZE, Palette.HUD_PAPER_LIGHT,
		_is_mirrored(monster.monster_id, anim), focus, density)


# -------------------------------------------------- animacao das criaturas (visual)

## Encaixe de escala e posicao do AnimatedSprite2D da criatura (ANIM_LAYOUT).
## Roda a cada _refresh_side, entao trocar o monstro do painel reaplica o
## encaixe; criatura fora da tabela volta para a escala/posicao do .tscn.
func _apply_anim_layout(anim: AnimatedSprite2D, monster: BattleMonster) -> void:
	var entry: Dictionary = ANIM_LAYOUT.get(DarkForms.base_of(monster.monster_id), {})
	var scale_value: float = float(entry.get("scale", ANIM_SCALE_DEFAULT))
	var pos: Vector2 = entry.get("position", ANIM_POSITION_DEFAULT)
	# Guardioes sao maiores que os da mesma especie.
	if anim == _enemy_anim and is_boss():
		scale_value *= float(boss.get("scale", 1.0))
	var fine := FineSprite.is_fine(_anim_frames(monster, anim))
	LumonArt.sharpen(anim, fine)
	if fine:
		scale_value *= FineBox.UNIT
	anim.scale = Vector2(scale_value, scale_value)
	anim.flip_h = _is_mirrored(monster.monster_id, anim)
	# ANIM_LAYOUT foi medido no painel antigo (centro em ANIM_POSITION_DEFAULT);
	# aqui so' o ajuste fino por criatura e' somado ao ponto da arena do lado.
	anim.position = _arena_point(anim) + (pos - ANIM_POSITION_DEFAULT)


## Centro da arena do lado deste AnimatedSprite2D, em coordenadas do painel pai
## (a criatura fica no campo, fora da caixa de informacoes).
func _arena_point(anim: AnimatedSprite2D) -> Vector2:
	var spot: Vector2 = BattleField.PLAYER_SPOT if anim == _player_anim else BattleField.ENEMY_SPOT
	# Lugar final do painel: na entrada ele ainda esta' deslizando.
	var home := PLAYER_PANEL_RECT if anim == _player_anim else ENEMY_PANEL_RECT
	return spot - home.position


## SpriteFrames da criatura (null quando ela usa o PNG 32x32 do catalogo).
## O recurso e' carregado uma vez por cena e reaproveitado nos dois paineis.
func _anim_frames(monster: BattleMonster, anim: AnimatedSprite2D = null) -> SpriteFrames:
	if monster == null:
		return null
	var path: String = ANIM_SETS.get(monster.art_id, ANIM_SETS.get(monster.monster_id, ""))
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
	BattleSounds.play_result(result)
	_play_fx(result)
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


# -------------------------------------------------- entrada e efeitos (visual)

## Cobre a batalha com a entrada; cada Lumon chega junto com a sua caixa.
func _start_intro() -> void:
	_intro = BattleIntro.new()
	_intro.name = "Intro"
	add_child(_intro)
	var covered: Array[CanvasItem] = [$Backdrop, $Field, $EnemyPanel, $PlayerPanel, $LogPanel, $ActionPanel]
	var slides: Array[Dictionary] = [
		{"node": $EnemyPanel, "from": Vector2(320, 0), "delay": 0.05, "lumon": true},
		{"node": $PlayerPanel, "from": Vector2(-360, 0), "delay": 0.2, "lumon": true},
		{"node": $LogPanel, "from": Vector2(0, -80), "delay": 0.25},
		{"node": $ActionPanel, "from": Vector2(0, 120), "delay": BattleIntro.BOSS_EXTRA + 0.3 if is_boss() or is_challenge() else 0.3},
	]
	var opponent := _manager.get_opponent()
	_intro.revealed.connect(_play_entrance)
	_intro.landed.connect(_on_lumon_landed)
	_intro.finished.connect(func() -> void: _intro = null)
	_intro.play(covered, slides, opponent.display_name if is_boss() else ("Desafio: %s" % challenge["name"] if is_challenge() else ""))


## Entrada animada em andamento (null sem ela).
func get_intro() -> BattleIntro:
	return _intro


func get_fx() -> BattleFx:
	return _fx


func _on_lumon_landed(panel: Control) -> void:
	var enemy := panel == $EnemyPanel
	_fx.dust(_feet(_enemy_anim if enemy else _player_anim), 26 if enemy and is_boss() else 14)
	_shake_field(5.0 if enemy and is_boss() else 2.0)
	if not enemy:
		SfxPlayer.play(&"lumon_in")


## Centro da criatura daquele lado, na tela.
func _spot(anim: AnimatedSprite2D) -> Vector2:
	return BattleField.PLAYER_SPOT if anim == _player_anim else BattleField.ENEMY_SPOT


func _feet(anim: AnimatedSprite2D) -> Vector2:
	return _spot(anim) + Vector2(0.0, BattleField.FEET_OFFSET)


## Efeito de cada acao, no tempo dos sons (BattleSounds).
func _play_fx(result: Dictionary) -> void:
	var player_side: bool = result.get("side", &"") == BattleManager.SIDE_PLAYER
	var actor: AnimatedSprite2D = _player_anim if player_side else _enemy_anim
	var target: AnimatedSprite2D = _enemy_anim if player_side else _player_anim
	var move_id: StringName = result.get("move", MoveCatalog.TACKLE)
	match result.get("action", &""):
		BattleManager.ACTION_ATTACK:
			if MoveCatalog.is_special(move_id):
				_fx.shoot(_spot(actor), _spot(target), MoveCatalog.move_element(move_id), BattleSounds.HIT_DELAY)
			else:
				_lunge(actor, (_spot(target) - _spot(actor)).normalized())
			_fx.after(BattleSounds.HIT_DELAY, _show_hit.bind(target, result))
			var fallen: BattleMonster = result.get("target", null)
			if fallen != null and fallen.is_defeated():
				_fx.after(BattleSounds.DOWN_DELAY, _fx.dust.bind(_feet(target), 22))
		BattleManager.ACTION_MOVE:
			match MoveCatalog.move_kind(move_id):
				MoveCatalog.Kind.HEAL:
					_show_heal(actor, int(result.get("healed", 0)))
				MoveCatalog.Kind.WEAKEN:
					_fx.aura(_spot(target), [Palette.ROCK_VIOLET_LIGHT, Palette.ROCK_VIOLET_MID], false)
				_:
					_fx.ring(_spot(actor), ELEMENT_COLORS.get(MoveCatalog.move_element(move_id), Palette.GOLD_BRIGHT))
		BattleManager.ACTION_DEFEND:
			_fx.ring(_spot(actor), Palette.GOLD_BRIGHT)
		BattleManager.ACTION_SWITCH:
			_fx.ring(_spot(actor), Color.WHITE, 44.0)
			_fx.dust(_feet(actor))


## A pancada: estouro do elemento, numero, tremor e o alvo piscando. Vantagem
## elemental bate maior e em dourado.
func _show_hit(target: AnimatedSprite2D, result: Dictionary) -> void:
	var advantage := float(result.get("effectiveness", 1.0))
	var strong := advantage > 1.0
	var weak := advantage < 1.0 or bool(result.get("defended", false))
	var at := _spot(target)
	_fx.burst(at, MoveCatalog.move_element(result.get("move", MoveCatalog.TACKLE)),
		44 if strong else (14 if weak else 28), 1.4 if strong else 1.0)
	if strong:
		_fx.ring(at, Palette.GOLD_BRIGHT, 48.0)
		_fx.number(at + Vector2(0, -52), "Forte!", Palette.TEXT_GOLD)
	var color: Color = Palette.TEXT_GOLD if strong else (Palette.TEXT_DIM if weak else Color.WHITE)
	_fx.number(at + Vector2(0, -34), str(int(result.get("damage", 0))), color, true)
	_shake_field(5.0 if strong else (1.0 if weak else 3.0))
	var away := (at - _spot(_player_anim if target == _enemy_anim else _enemy_anim)).normalized()
	var tween := _anim_tween(target)
	tween.tween_property(target, "offset", (away * 7.0).round(), 0.04)
	tween.parallel().tween_property(target, "self_modulate:a", 0.25, 0.04)
	tween.tween_property(target, "self_modulate:a", 1.0, 0.06)
	tween.tween_property(target, "self_modulate:a", 0.25, 0.06)
	tween.tween_property(target, "self_modulate:a", 1.0, 0.06)
	tween.parallel().tween_property(target, "offset", Vector2.ZERO, 0.14)


func _show_heal(side: AnimatedSprite2D, amount: int) -> void:
	_fx.aura(_spot(side), [Palette.ELEM_GRASS, Palette.LEAF_HIGHLIGHT, Color.WHITE])
	if amount > 0:
		_fx.number(_spot(side) + Vector2(0, -34), "+%d" % amount, Palette.ELEM_GRASS, true)


## Investida do golpe fisico: recua, avanca e volta.
func _lunge(anim: AnimatedSprite2D, direction: Vector2) -> void:
	var tween := _anim_tween(anim)
	tween.tween_property(anim, "offset", (direction * -6.0).round(), 0.06)
	tween.tween_property(anim, "offset", (direction * 34.0).round(), 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(anim, "offset", Vector2.ZERO, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


## Um movimento por criatura de cada vez: o novo parte do repouso.
func _anim_tween(anim: AnimatedSprite2D) -> Tween:
	var old: Tween = _anim_tweens.get(anim, null)
	if old != null and old.is_valid():
		old.kill()
	anim.offset = Vector2.ZERO
	anim.self_modulate.a = 1.0
	var tween := anim.create_tween()
	_anim_tweens[anim] = tween
	return tween


## Treme so' o cenario; a HUD continua legivel.
func _shake_field(strength: float) -> void:
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	var field := $Field as Control
	_shake_tween = field.create_tween()
	for i in 6:
		var left := strength * (1.0 - float(i) / 6.0)
		var side := -1.0 if i % 2 == 0 else 1.0
		_shake_tween.tween_property(field, "position", Vector2(side * left, side * left * -0.5).round(), 0.035)
	_shake_tween.tween_property(field, "position", Vector2.ZERO, 0.035)
