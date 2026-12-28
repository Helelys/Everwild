class_name FriendshipConfig
extends Resource
## Numeros da amizade com os jovens da vila (2026-12-27), em
## assets/data/friendship.tres. As regras ficam em Friendship; gostos, falas e
## cenas de cada um, em VillagerData.

const PATH := "res://assets/data/friendship.tres"

@export_range(1, 1000) var points_per_level: int = 100
@export_range(1, 20) var max_level: int = 10
@export_group("Pontos")
@export var talk: int = 10
@export var loved: int = 40
@export var liked: int = 20
@export var common: int = 5
@export var hated: int = -15
@export_group("Presentes")
@export_range(1, 7) var gifts_per_week: int = 2
@export_range(1, 30) var week_days: int = 7
@export_group("Historia")
## Niveis em que a amizade espera a proxima cena ser vivida.
@export var scene_levels: Array[int] = [2, 4, 6, 8, 10]
## A partir deste nivel entram as falas de quem ja' e' proximo.
@export_range(0, 10) var close_level: int = 6

@export_group("Namoro")
## Encontros: um por semana com cada par; quanto do dia passa e quanta energia devolve.
@export_range(0, 480) var date_minutes: int = 120
@export_range(0, 100) var date_energy: int = 40
## Um dos pares visita a fazenda a cada tantos dias, entre estes minutos.
@export_range(1, 30) var visit_every_days: int = 3
@export var visit_from: int = 360
@export var visit_to: int = 540

static var _shared: FriendshipConfig


## A configuracao do jogo (lida uma vez).
static func shared() -> FriendshipConfig:
	if _shared == null:
		_shared = load(PATH) as FriendshipConfig
	return _shared


## Pontos de um presente: &"loved", &"liked", &"common" ou &"hated".
func gift_points(taste: StringName) -> int:
	return int(get(taste))
