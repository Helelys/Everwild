class_name Season
extends RefCounted
## Estacoes do ano (2026-12-22). A estacao sai do dia do relogio: o dia 1 e' o
## 1o dia da primavera e cada estacao dura `season_length` dias
## (assets/data/day_cycle.tres). Ordem: primavera, verao, outono, inverno.
##
## `today` guarda o dia atual (main.gd atualiza ao carregar e a cada manha),
## para lotes, totens e lojas saberem a estacao sem receber o relogio.

const CONFIG := preload("res://assets/data/day_cycle.tres")

const SPRING := &"spring"
const SUMMER := &"summer"
const AUTUMN := &"autumn"
const WINTER := &"winter"
const ORDER: Array[StringName] = [SPRING, SUMMER, AUTUMN, WINTER]
const NAMES := {SPRING: "Primavera", SUMMER: "Verão", AUTUMN: "Outono", WINTER: "Inverno"}
## "no verão", "na primavera" (para os avisos).
const IN_NAMES := {SPRING: "na primavera", SUMMER: "no verão", AUTUMN: "no outono", WINTER: "no inverno"}

## Dia atual do relogio (1 = primavera, dia 1).
static var today: int = 1


static func length() -> int:
	return maxi(1, CONFIG.season_length)


## Estacao do dia `day`.
static func of_day(day: int) -> StringName:
	return ORDER[(maxi(day, 1) - 1) / length() % ORDER.size()]


## Dia dentro da estacao (1 a season_length).
static func day_in_season(day: int) -> int:
	return (maxi(day, 1) - 1) % length() + 1


## Ano (1 no comeco do jogo).
static func year(day: int) -> int:
	return (maxi(day, 1) - 1) / (length() * ORDER.size()) + 1


## Estacao de hoje.
static func current() -> StringName:
	return of_day(today)


static func display_name(season: StringName) -> String:
	return NAMES.get(season, "?")


## Texto do relogio: "Primavera 3" (no 2o ano em diante: "Primavera 3, ano 2").
static func label(day: int) -> String:
	var text := "%s %d" % [display_name(of_day(day)), day_in_season(day)]
	return text if year(day) == 1 else "%s, ano %d" % [text, year(day)]
