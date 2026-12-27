class_name DayCycleConfig
extends Resource
## Regras do ciclo de dia e noite (valores de jogo ficam no .tres, nao no codigo).
##
## Instancia padrao: res://assets/data/day_cycle.tres. Horarios em minutos
## desde a meia-noite do dia corrente; passar de 24:00 continua contando
## (2:00 da madrugada = 26 * 60 = 1560), como no relogio de Stardew.
##
## Ritmo padrao: 10 minutos do jogo a cada 7 segundos reais -> o dia das 6:00
## as 2:00 (20 horas = 120 passos) dura 120 * 7 s = 14 minutos reais.

## Hora em que o dia comeca (acordar). 360 = 6:00.
@export var start_minute: int = 360
## Hora limite: quem nao dormiu desmaia. 1560 = 2:00 do dia seguinte.
@export var end_minute: int = 1560
## Quanto o relogio anda em cada passo (minutos do jogo).
@export var tick_minutes: int = 10
## Segundos reais entre dois passos do relogio.
@export var seconds_per_tick: float = 7.0
## A partir desta hora a floresta usa a lista de encontros da noite. 1200 = 20:00.
@export var night_start_minute: int = 1200
## Dias de cada estacao (2026-12-22): primavera, verao, outono e inverno se
## revezam a cada `season_length` dias; o dia 1 e' o 1o da primavera.
@export var season_length: int = 30
## Penalidade do desmaio: porcentagem das moedas, com teto.
@export var pass_out_penalty_percent: int = 10
@export var pass_out_penalty_max: int = 1000
## Cor de iluminacao do mundo ao longo do dia (multiplicador do CanvasModulate):
## pares [minuto, cor], em ordem; entre dois pares a cor e' interpolada. Os
## valores ficam so' no .tres (assets/data/day_cycle.tres); sem pares, luz plena.
@export var tint_minutes: PackedInt32Array = PackedInt32Array()
@export var tint_colors: PackedColorArray = PackedColorArray()
## Iluminacao dentro de casa (a lareira e as janelas seguram a luz).
@export var indoor_tint: Color = Color.WHITE
## Vulcao (2026-12-22): a lava ilumina a noite; a luz do mundo nunca fica
## abaixo desta cor, canal a canal.
@export var volcano_min_tint: Color = Color.BLACK
## Cemiterio (2026-12-27): a mesma noite o dia inteiro, um pouco mais clara que
## a do mundo porque a nevoa ja' esconde o que esta' longe.
@export var cemetery_tint: Color = Color.BLACK
## Batalha na noite cheia (2026-12-27, BattleLight): cor do cenario, do chao onde
## lutam e dos Lumons. Mais claras que a noite do mundo, para a luta ser legivel.
@export var battle_night: PackedColorArray = PackedColorArray()
## O mesmo no vulcao, com a luz da lava.
@export var battle_lava_night: PackedColorArray = PackedColorArray()
## O mesmo no cemiterio, cujo cenario ja' foi pintado escuro.
@export var battle_cemetery_night: PackedColorArray = PackedColorArray()


## Claridade da hora mais escura do dia.
func darkest_luminance() -> float:
	var darkest := 1.0
	for color in tint_colors:
		darkest = minf(darkest, color.get_luminance())
	return minf(darkest, 0.99)
