extends RefCounted
## Fixture dos validadores das Etapas 6 e 7: elas conferem as regras do combate
## com os numeros da epoca (4 atributos e "Investida" no nivel 1). Desde
## 2026-12-20 os Lumons tem 6 atributos e golpes proprios; este fixture coloca
## os atributos antigos nos recursos JA CARREGADOS (so' na memoria, nada e'
## gravado) e desliga as listas de golpes por Lumon durante o teste.

## id -> [hp, ataque, defesa, velocidade] da Etapa 7.
const LEGACY_STATS := {
	&"varkhan": [20, 9, 4, 7], &"sylvarn": [24, 6, 8, 5], &"nerith": [22, 6, 6, 8],
	&"kaedron": [26, 7, 6, 4], &"caldrak": [20, 9, 3, 6], &"draeven": [28, 10, 5, 7],
	&"elarion": [24, 7, 5, 6], &"morvane": [26, 9, 5, 4], &"myrthalis": [22, 6, 5, 6],
	&"nymbryalis": [20, 6, 4, 9], &"ravok": [22, 8, 4, 7], &"thalassor": [20, 6, 4, 7],
	&"verdaryn": [22, 7, 4, 5], &"zarveth": [24, 8, 4, 5],
}


## Aplica os numeros antigos (ataque/defesa especiais = os fisicos, para os
## golpes especiais darem o mesmo dano de antes).
static func apply() -> void:
	MoveCatalog.lumon_learnsets_enabled = false
	# Sem sorteio de dano nem critico: os numeros destes testes sao fixos.
	LumonProgression.config().damage_roll_min = 1.0
	LumonProgression.config().crit_chance = 0.0
	# O jogo antigo comeca com o parceiro no nivel 1 (a opcao temporaria de
	# comecar no maximo, de 2026-12-21, fica desligada aqui).
	LumonProgression.config().starter_max_level = false
	LumonProgression.config().starter_level = 1
	LumonProgression.config().wild_day_levels = Vector2i(1, 6)
	LumonProgression.config().wild_night_levels = Vector2i(3, 8)
	for id: StringName in LEGACY_STATS:
		var monster: MonsterData = MonsterCatalog.get_monster(id)
		if monster == null:
			continue
		var stats: Array = LEGACY_STATS[id]
		monster.base_hp = stats[0]
		monster.base_attack = stats[1]
		monster.base_sp_attack = stats[1]
		monster.base_defense = stats[2]
		monster.base_sp_defense = stats[2]
		monster.base_speed = stats[3]
