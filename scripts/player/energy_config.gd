class_name EnergyConfig
extends Resource
## Regras da energia do jogador (valores de jogo ficam no .tres, nao no codigo).
##
## Instancia padrao: res://assets/data/energy.tres. Andar e correr nao gastam
## energia; quem gasta sao as acoes que chamam PlayerEnergy.spend() (ferramentas,
## cortar arvores etc., a implementar).

## Energia maxima (barra cheia).
@export var max_energy: int = 300
## Energia com que o jogador comeca uma partida nova.
@export var starting_energy: int = 300
## Barra cheia dos jogos salvos antes de 2026-12-28, que nao guardavam o maximo.
@export var old_save_max: int = 100
## Fracao da energia maxima recuperada ao desmaiar as 2:00 (dormir enche tudo).
@export_range(0.0, 1.0, 0.05) var pass_out_restore_ratio: float = 0.5
## Abaixo desta fracao a barra fica amarela; abaixo de low_ratio, vermelha.
@export_range(0.0, 1.0, 0.05) var mid_ratio: float = 0.5
@export_range(0.0, 1.0, 0.05) var low_ratio: float = 0.2
