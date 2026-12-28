class_name GatheringConfig
extends Resource
## Regras de cortar arvores e quebrar pedras (2026-12-20). Os valores de jogo
## ficam no .tres (res://assets/data/gathering.tres), nao no codigo.

## Golpes para derrubar uma arvore (qualquer tamanho).
@export var tree_hits: int = 4
## Machadadas para quebrar um arbusto da fazenda (nao cai nada).
@export var bush_hits: int = 1
## Pedras (2026-12-21): golpes e pedras que caem das pedrinhas (linha 1),
## das pequenas (linha 2) e das medias (linha 3). Rochedos nao quebram.
@export var pebble_hits: int = 1
@export var pebble_stone: int = 1
@export var small_rock_hits: int = 1
@export var small_rock_stone: int = 1
@export var medium_rock_hits: int = 3
@export var medium_rock_stone: int = 3
## Rochedos (linhas 4 e 5): so' quebram com a picareta no nivel maximo do
## ferreiro (assets/data/tool_upgrades.tres liga boulders_breakable).
@export var boulders_breakable: bool = false
@export var boulder_hits: int = 5
@export var boulder_stone: int = 6
@export var huge_boulder_hits: int = 8
@export var huge_boulder_stone: int = 10
## Minerio que cai das pedras de minerio da caverna (2026-12-21): pequenas,
## medias, grandes e gigantes (os golpes seguem as linhas 2 a 5 acima).
@export var ore_small_drop: int = 1
@export var ore_medium_drop: int = 2
@export var ore_large_drop: int = 4
@export var ore_giant_drop: int = 6
## Tremor do personagem ao bater num rochedo: duracao (s) e forca (px).
@export var recoil_duration: float = 0.4
@export var recoil_strength: float = 2.0
## Energia gasta em cada golpe (a barra tem 100). Sem energia nao ha' golpe.
@export var energy_per_hit: int = 2
## Quanta madeira cai (sorteio inclusivo).
@export var wood_min: int = 3
@export var wood_max: int = 5
## Sementes que cada arvore derrubada deixa e noites para a muda virar arvore.
@export var seeds_per_tree: int = 1
@export var sapling_days: int = 3
## Duracao do golpe com o corpo inteiro (s); o impacto e' o 5o quadro da
## animacao (tools/player_swing_art.gd).
@export var swing_duration: float = 0.5
## Alcance do golpe: distancia (px) a frente dos pes do jogador.
@export var reach: float = 14.0
## Itens no chao: raio de atracao, raio de coleta, velocidade maxima e
## aceleracao (px, px/s, px/s^2), e o tempo parado antes de poder ser atraido.
@export var magnet_radius: float = 44.0
@export var collect_radius: float = 6.0
@export var magnet_max_speed: float = 240.0
@export var magnet_acceleration: float = 520.0
@export var settle_time: float = 0.45
## Regador (2026-12-20): quantas regadas cabem, energia por regada e duracao
## da animacao de regar (s). Enche no poco da fazenda.
@export var watering_can_capacity: int = 20
@export var water_energy: int = 1
@export var watering_duration: float = 0.7
## Enxada e foice (2026-12-22): energia para arar um lote e por foicada que
## colhe algo; quantos lotes de cada lado do alvo a foice tambem alcanca.
@export var hoe_energy: int = 2
@export var sickle_energy: int = 1
@export var sickle_side_plots: int = 1
## Melhorias do ferreiro: espaços em linha que a enxada ara de uma vez e
## fileiras para a frente que a foice alcanca.
@export var hoe_length: int = 1
## Enxada e regador (2026-12-28): quantos blocos de cada lado do da mira tambem
## entram no mesmo uso. O regador de bronze (melhoria do ferreiro) usa 1 = tres
## blocos lado a lado.
@export var hoe_side_plots: int = 0
@export var water_side_plots: int = 0
## Ate' que distancia (px) dos pes do jogador o mouse escolhe o lado da enxada,
## do regador e da foice (2026-12-28). Mais longe, vale para onde ele olha.
@export var aim_radius: float = 44.0
@export var sickle_rows: int = 1
## Vara de pesca (2026-12-23): nivel dela em FishingConfig.rod_quality.
@export var rod_level: int = 0
