class_name VillagerData
extends Resource
## Um jovem da vila (ou o Valentim): quem e' e o que diz no dia a dia (2026-12-27).
## Um .tres por pessoa em assets/data/villagers/; a historia de cada um esta' em
## design/personagens/jovens-da-vila.md. Casa e horarios ficam em NpcSchedule.

@export var id: StringName = &""
## Nome na caixa de dialogo; e' tambem a chave do retrato (Portraits).
@export var npc_name: String = ""
@export var frames: SpriteFrames
## Lugar em casa (px, os pes).
@export var home_position: Vector2 = Vector2.ZERO
## Distancia para conversar: maior para quem fica atras de um balcao.
@export var talk_range: float = 26.0
## Servico aberto depois da conversa, so' em casa (Npc.SERVICE_*), e o titulo do painel.
@export var service: StringName = &""
@export var service_title: String = ""
@export_group("Falas")
## So' na primeira conversa.
@export var intro: PackedStringArray = PackedStringArray()
## Uma conversa por dia, em rodizio.
@export var daily: Array[PackedStringArray] = []
## No lugar das do dia a dia quando a pessoa esta' sentada na taverna.
@export var tavern: Array[PackedStringArray] = []
@export_group("Amizade")
## Faz parte do sistema de amizade (o Valentim nao).
@export var befriendable: bool = true
@export var loves: Array[StringName] = []
@export var likes: Array[StringName] = []
@export var hates: Array[StringName] = []
## Resposta ao presente: "loved", "liked", "common" e "hated" -> falas. Um id
## de item no lugar troca a resposta so' dele.
@export var gift_lines: Dictionary = {}
## Entram no rodizio do dia: proximos, amizade para a vida, namoro, e namoro
## de quem namora mais de uma pessoa.
@export var close: Array[PackedStringArray] = []
@export var friend: Array[PackedStringArray] = []
@export var romance: Array[PackedStringArray] = []
@export var several: Array[PackedStringArray] = []
@export_group("Desafio")
## Os tres Lumons do desafio da semana, sempre os mesmos e nesta ordem.
@export var challenge_team: Array[StringName] = []
## O convite (depois da conversa do dia) e o que diz quando o jogador vence ou perde.
@export var challenge_ask: PackedStringArray = PackedStringArray()
@export var challenge_won: PackedStringArray = PackedStringArray()
@export var challenge_lost: PackedStringArray = PackedStringArray()
@export_group("Historia")
## Uma cena por nivel de FriendshipConfig.scene_levels, em ordem: "title", "hint"
## (onde e quando), "region", "from" e "to" (minutos), "steps" (passos do
## CutscenePlayer) e "after" (falas do primeiro dia seguinte).
@export var scenes: Array[Dictionary] = []
## Depois da ultima cena: "ask", "romance" e "friend" (falas), "romance_option" e
## "friend_option" (botoes); "again_option", "again_ask" e "again" para quem
## escolheu amizade e mudou de ideia.
@export var ending: Dictionary = {}
@export_group("Namoro")
## Encontros: "title", "from" e "to" (quando da' para convidar) e "steps".
@export var dates: Array[Dictionary] = []
## Visitas a' fazenda, em rodizio: "lines", "item" e "amount" (o que a pessoa traz).
@export var visits: Array[Dictionary] = []


## Falas de hoje. `met`: ja' se conhecem; `at_tavern`: sentada numa mesa da
## taverna; `extra`: conversas que a amizade abriu.
func lines_for(day: int, met: bool, at_tavern: bool, extra: Array[PackedStringArray] = []) -> PackedStringArray:
	if not met:
		return intro
	var pool := (tavern if at_tavern and not tavern.is_empty() else daily) + extra
	return pool[posmod(day, pool.size())] if not pool.is_empty() else intro
