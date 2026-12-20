class_name GatheringConfig
extends Resource
## Regras de cortar arvores e quebrar pedras (2026-12-20). Os valores de jogo
## ficam no .tres (res://assets/data/gathering.tres), nao no codigo.

## Golpes para derrubar uma arvore (qualquer tamanho) e para quebrar uma pedra.
@export var tree_hits: int = 4
@export var rock_hits: int = 2
## Energia gasta em cada golpe (a barra tem 100). Sem energia nao ha' golpe.
@export var energy_per_hit: int = 2
## Quantos itens caem (sorteio inclusivo).
@export var wood_min: int = 3
@export var wood_max: int = 5
@export var stone_min: int = 2
@export var stone_max: int = 3
## Duracao do golpe (s); o impacto acontece em impact_ratio do golpe.
@export var swing_duration: float = 0.32
@export_range(0.0, 1.0, 0.05) var impact_ratio: float = 0.55
## Alcance do golpe: distancia (px) a frente dos pes do jogador.
@export var reach: float = 14.0
## Itens no chao: raio de atracao, raio de coleta, velocidade maxima e
## aceleracao (px, px/s, px/s^2), e o tempo parado antes de poder ser atraido.
@export var magnet_radius: float = 44.0
@export var collect_radius: float = 6.0
@export var magnet_max_speed: float = 240.0
@export var magnet_acceleration: float = 520.0
@export var settle_time: float = 0.45
