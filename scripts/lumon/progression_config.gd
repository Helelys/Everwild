class_name ProgressionConfig
extends Resource
## Numeros da progressao dos Lumons (XP, nivel, atributos, elementos e o nivel
## dos selvagens). Instancia padrao: res://assets/data/progression.tres.
## Formulas em LumonProgression (scripts/lumon/lumon_progression.gd).

## Nivel maximo de um Lumon.
@export_range(1, 99) var max_level: int = 50
## XP para sair do nivel N: xp_base + xp_per_level * N (nivel 1 -> 2: 20).
@export var xp_base: int = 10
@export var xp_per_level: int = 10
## XP por vitoria contra um Lumon de nivel N: reward_base + reward_per_level * N.
@export var reward_base: int = 8
@export var reward_per_level: int = 6
## Crescimento dos atributos por nivel (fracao do valor base): no nivel N o
## atributo vale base + floor(base * growth * (N - 1)).
@export var stat_growth: float = 0.1
## Multiplicadores de dano: com vantagem e com desvantagem elemental.
@export var super_effective: float = 2.0
@export var not_effective: float = 0.5
## Dano como no Pokemon Black & White (2026-12-28, BattleManager.move_damage):
## poder = power_base + poder do catalogo x power_scale (120 vira 60, 200 vira
## 80, 240 vira 90, a escala de la'), bonus de golpe do proprio
## elemento, sorteio do dano (de damage_roll_min a 1) e golpe critico.
@export var power_base: float = 30.0
@export var power_scale: float = 0.25
@export var same_element_bonus: float = 1.5
@export_range(0.0, 1.0) var damage_roll_min: float = 0.85
@export_range(0.0, 1.0) var crit_chance: float = 0.0625
@export var crit_multiplier: float = 2.0
## Com vantagem elemental, cada nivel do atacante acima do alvo aumenta o dano
## nesta fracao, contando no maximo `advantage_level_cap` niveis.
@export var advantage_per_level: float = 0.1
@export var advantage_level_cap: int = 5
## TEMPORARIO (2026-12-21, para testar as batalhas): o Lumon inicial ja'
## comeca no nivel maximo, com todos os ataques aprendidos. Desligue
## (false) para o jogo normal, em que ele comeca em `starter_level`.
@export var starter_max_level: bool = false
## Nivel do Lumon inicial (2026-12-24). Jogos salvos com Lumons abaixo dele, de
## quando se comecava no 1, sobem ate' aqui ao carregar.
@export_range(1, 50) var starter_level: int = 5
## Ataques que um Lumon carrega na batalha.
@export_range(1, 8) var max_moves: int = 4
## Fracao da vida maxima curada por um ataque de cura.
@export var heal_ratio: float = 0.3
## Defesas de 5 turnos (Carapaca, Postura de Tronco): multiplicam a defesa e a
## defesa especial por `fortify_multiplier` durante `fortify_turns` turnos do
## proprio Lumon.
@export var fortify_multiplier: float = 1.5
@export_range(1, 20) var fortify_turns: int = 5
## Fugir: mais rapido (ou igual) sempre foge; mais lento foge com chance
## velocidade_jogador / velocidade_adversario, nunca abaixo de flee_min_chance.
@export_range(0.0, 1.0) var flee_min_chance: float = 0.25
## Multiplicador de ataque/defesa por estagio (-2..+2) dos ataques de status.
@export var stage_multipliers: PackedFloat32Array = PackedFloat32Array([0.5, 0.75, 1.0, 1.5, 2.0])
## Nivel dos Lumons selvagens da floresta: de dia e de noite (minimo, maximo).
@export var wild_day_levels: Vector2i = Vector2i(2, 4)
@export var wild_night_levels: Vector2i = Vector2i(4, 6)
## Regioes com faixa propria, dia e noite (2026-12-24): entrada da floresta 2-3
## (RegionCatalog.FOREST_EDGE_ID, 2026-12-28), resto da floresta ate' 6, praia
## 6-10, caverna 11-20 (CaveConfig) e vulcao 20-30.
@export var region_levels: Dictionary[StringName, Vector2i] = {&"forest_edge": Vector2i(2, 3), &"beach": Vector2i(6, 10), &"volcano": Vector2i(20, 30), &"cemetery": Vector2i(30, 40)}
## Segundo Lumon, presente da Iara (2026-12-28, SecondLumon): vitorias na
## floresta para ela chamar, nivel dele e o que cada inicial recebe (o tipo que
## vence a fraqueza do inicial; com mais de um, o jogador escolhe).
@export_range(0, 50) var gift_wins: int = 3
@export_range(1, 50) var gift_level: int = 5
@export var gift_options: Dictionary[StringName, PackedStringArray] = {}
