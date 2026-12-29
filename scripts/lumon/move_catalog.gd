class_name MoveCatalog
extends RefCounted
## Catalogo de ataques dos Lumons e o que cada Lumon aprende por nivel.
##
## Cada Lumon tem a propria lista (LUMON_LEARNSETS, 2026-12-20): comeca com 2
## golpes no nivel 1 (um Normal e um do elemento; os defensores trocam um deles
## por uma defesa de 5 turnos) e aprende mais 6 ate' o nivel 45. Lumons
## fora da lista usam a lista antiga do elemento (LEARNSETS). Na batalha o
## Lumon leva no maximo ProgressionConfig.max_moves ataques; ao aprender mais
## um, sai o de menor `rank` (ver LumonProgression.learn).
##
## Tipos: DAMAGE (dano pelo poder, ver BattleManager.move_damage), HEAL
## (cura ProgressionConfig.heal_ratio da vida maxima), GUARD (+1 estagio de
## defesa), WEAKEN (-1 estagio de ataque no adversario) e FORTIFY (defesa e
## defesa especial x ProgressionConfig.fortify_multiplier por
## ProgressionConfig.fortify_turns turnos do proprio Lumon).
## Categoria: PHYSICAL usa ATK contra DEF; SPECIAL usa ATK SP contra DEF SP.

enum Kind { DAMAGE, HEAL, GUARD, WEAKEN, FORTIFY }
enum Category { PHYSICAL, SPECIAL, STATUS }

const TACKLE: StringName = &"tackle"

## id -> {name, element, kind, category, power, rank}. `rank` decide quem sai
## quando ha ataques demais (dano: o proprio power; status: 115; defesas de 5
## turnos: 999, nunca saem).
const MOVES := {
	# Normal
	&"tackle": {"name": "Investida", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 100, "rank": 100},
	&"scratch": {"name": "Arranhão", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 100, "rank": 100},
	&"sting": {"name": "Ferroada", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 100, "rank": 100},
	&"quick_strike": {"name": "Investida Rápida", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 100, "rank": 100},
	&"bite": {"name": "Mordida", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 110, "rank": 110},
	&"claw": {"name": "Garra", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 110, "rank": 110},
	&"headbutt": {"name": "Cabeçada", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 110, "rank": 110},
	&"wood_punch": {"name": "Soco de Madeira", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 110, "rank": 110},
	&"bamboo_strike": {"name": "Golpe de Bambu", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 110, "rank": 110},
	&"roll": {"name": "Rolamento", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 130, "rank": 130},
	&"night_pounce": {"name": "Bote Noturno", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 140, "rank": 140},
	&"slam": {"name": "Pancada", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 150, "rank": 150},
	&"mega_impact": {"name": "Impacto Total", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 200, "rank": 200},
	&"fury_strike": {"name": "Golpe Feroz", "element": MonsterData.Element.NORMAL, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 190, "rank": 190},
	&"roar": {"name": "Rugido", "element": MonsterData.Element.NORMAL, "kind": Kind.WEAKEN, "category": Category.STATUS, "power": 0, "rank": 115},
	&"trunk_stance": {"name": "Postura de Tronco", "element": MonsterData.Element.NORMAL, "kind": Kind.FORTIFY, "category": Category.STATUS, "power": 0, "rank": 999},
	# Fogo
	&"ember": {"name": "Brasa", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"fireball": {"name": "Bola de Fogo", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"fire_breath": {"name": "Sopro de Fogo", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"ember_fangs": {"name": "Presas em Brasa", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"flame_claw": {"name": "Garra Flamejante", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"magma_spit": {"name": "Cuspe de Magma", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 150, "rank": 150},
	&"flame": {"name": "Labareda", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 160, "rank": 160},
	&"flamethrower": {"name": "Lança-chamas", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 160, "rank": 160},
	&"blazing_rush": {"name": "Investida Flamejante", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 170, "rank": 170},
	&"eruption_dig": {"name": "Erupção Subterrânea", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 190, "rank": 190},
	&"inferno": {"name": "Inferno", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 200, "rank": 200},
	&"fire_blast": {"name": "Explosão de Fogo", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 200, "rank": 200},
	&"smoke": {"name": "Fumaça", "element": MonsterData.Element.FIRE, "kind": Kind.WEAKEN, "category": Category.STATUS, "power": 0, "rank": 115},
	# Agua
	&"water_jet": {"name": "Jato d'Água", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"surge": {"name": "Onda", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"whirlpool": {"name": "Redemoinho", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"pincer": {"name": "Pinça d'Água", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 150, "rank": 150},
	&"wave": {"name": "Vagalhao", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 160, "rank": 160},
	&"crushing_claw": {"name": "Pinça Esmagadora", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 190, "rank": 190},
	&"tidal": {"name": "Maremoto", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 200, "rank": 200},
	&"mist": {"name": "Névoa", "element": MonsterData.Element.WATER, "kind": Kind.HEAL, "category": Category.STATUS, "power": 0, "rank": 115},
	&"shell": {"name": "Carapaça", "element": MonsterData.Element.WATER, "kind": Kind.FORTIFY, "category": Category.STATUS, "power": 0, "rank": 999},
	# Agua, dos Lumons da praia (2026-12-23)
	&"splash_tackle": {"name": "Investida d'Água", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"bubble_burst": {"name": "Explosão de Bolhas", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 190, "rank": 190},
	&"spike_burst": {"name": "Rajada de Espinhos", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 190, "rank": 190},
	&"serpent_tide": {"name": "Maré da Serpente", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 200, "rank": 200},
	&"inflate": {"name": "Inflar", "element": MonsterData.Element.WATER, "kind": Kind.FORTIFY, "category": Category.STATUS, "power": 0, "rank": 999},
	# Grama
	&"razor_leaf": {"name": "Folha Navalha", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"leaf_cut": {"name": "Corte de Folha", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"leaf_gust": {"name": "Rajada de Folhas", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"petal_rain": {"name": "Chuva de Pétalas", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"vine_whip": {"name": "Chicote de Cipó", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 160, "rank": 160},
	&"leaf_blade": {"name": "Lâmina de Folha", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 160, "rank": 160},
	&"green_beam": {"name": "Raio Verde", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 160, "rank": 160},
	&"razor_storm": {"name": "Tempestade Cortante", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 200, "rank": 200},
	&"leaf_storm": {"name": "Tempestade de Folhas", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 200, "rank": 200},
	&"flower_antlers": {"name": "Galhada Florida", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 190, "rank": 190},
	&"bark": {"name": "Casca Dura", "element": MonsterData.Element.GRASS, "kind": Kind.GUARD, "category": Category.STATUS, "power": 0, "rank": 115},
	&"photosynthesis": {"name": "Fotossíntese", "element": MonsterData.Element.GRASS, "kind": Kind.HEAL, "category": Category.STATUS, "power": 0, "rank": 115},
	# Pedra (2026-12-21)
	&"rock_throw": {"name": "Pedrada", "element": MonsterData.Element.STONE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"rockslide": {"name": "Desmoronamento", "element": MonsterData.Element.STONE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 160, "rank": 160},
	&"avalanche": {"name": "Avalanche", "element": MonsterData.Element.STONE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 200, "rank": 200},
	&"pick_strike": {"name": "Golpe de Picareta", "element": MonsterData.Element.STONE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"crystal_slash": {"name": "Corte Cristalino", "element": MonsterData.Element.STONE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 160, "rank": 160},
	&"crystal_fury": {"name": "Fúria de Cristal", "element": MonsterData.Element.STONE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 200, "rank": 200},
	&"rock_fangs": {"name": "Presas de Rocha", "element": MonsterData.Element.STONE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"stone_web": {"name": "Teia de Pedra", "element": MonsterData.Element.STONE, "kind": Kind.WEAKEN, "category": Category.STATUS, "power": 0, "rank": 115},
	&"stone_skin": {"name": "Couraça de Pedra", "element": MonsterData.Element.STONE, "kind": Kind.FORTIFY, "category": Category.STATUS, "power": 0, "rank": 999},
	# Fantasma (2026-12-27)
	&"wisp": {"name": "Fogo-Fátuo", "element": MonsterData.Element.GHOST, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"cold_touch": {"name": "Toque Gélido", "element": MonsterData.Element.GHOST, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"spectral_flight": {"name": "Voo Espectral", "element": MonsterData.Element.GHOST, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"soul_flare": {"name": "Chama da Alma", "element": MonsterData.Element.GHOST, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 160, "rank": 160},
	&"puppet_strings": {"name": "Fios da Marionete", "element": MonsterData.Element.GHOST, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 160, "rank": 160},
	&"phantom_feathers": {"name": "Plumas Fantasmas", "element": MonsterData.Element.GHOST, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 160, "rank": 160},
	&"ghost_orb": {"name": "Orbe Fantasma", "element": MonsterData.Element.GHOST, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 190, "rank": 190},
	&"midnight_dive": {"name": "Rasante da Meia-Noite", "element": MonsterData.Element.GHOST, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 190, "rank": 190},
	&"broken_doll": {"name": "Abraço da Marionete", "element": MonsterData.Element.GHOST, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 200, "rank": 200},
	&"beyond_blaze": {"name": "Chamas do Além", "element": MonsterData.Element.GHOST, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 200, "rank": 200},
	&"haunt": {"name": "Assombrar", "element": MonsterData.Element.GHOST, "kind": Kind.WEAKEN, "category": Category.STATUS, "power": 0, "rank": 115},
	&"soul_echo": {"name": "Eco da Alma", "element": MonsterData.Element.GHOST, "kind": Kind.HEAL, "category": Category.STATUS, "power": 0, "rank": 115},
	&"ethereal": {"name": "Corpo Etéreo", "element": MonsterData.Element.GHOST, "kind": Kind.FORTIFY, "category": Category.STATUS, "power": 0, "rank": 999},
	# Dark (2026-12-27)
	&"shadow_bite": {"name": "Mordida Sombria", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"dark_claw": {"name": "Garra das Trevas", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 120, "rank": 120},
	&"night_blade": {"name": "Lâmina Noturna", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 160, "rank": 160},
	&"crescent_cut": {"name": "Corte Crescente", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 190, "rank": 190},
	&"eclipse_fury": {"name": "Fúria do Eclipse", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 200, "rank": 200},
	&"dark_howl": {"name": "Uivo Sombrio", "element": MonsterData.Element.DARK, "kind": Kind.WEAKEN, "category": Category.STATUS, "power": 0, "rank": 115},
	&"black_flame": {"name": "Chama Negra", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"shadow_orb": {"name": "Orbe Sombrio", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 120, "rank": 120},
	&"dark_dive": {"name": "Rasante Sombrio", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 160, "rank": 160},
	&"moon_tusks": {"name": "Presas da Lua", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 160, "rank": 160},
	&"night_wave": {"name": "Onda das Trevas", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 160, "rank": 160},
	&"midnight_blaze": {"name": "Fogo da Meia-Noite", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 190, "rank": 190},
	&"void_burst": {"name": "Eclipse Total", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 200, "rank": 200},
	&"moon_rest": {"name": "Repouso Lunar", "element": MonsterData.Element.DARK, "kind": Kind.HEAL, "category": Category.STATUS, "power": 0, "rank": 115},
	&"dark_veil": {"name": "Véu da Noite", "element": MonsterData.Element.DARK, "kind": Kind.FORTIFY, "category": Category.STATUS, "power": 0, "rank": 999},
	# Chefe (2026-12-22): golpes do Thalassor da gruta da ilha (ThalassorQuest.BOSS).
	# Nenhum Lumon aprende estes; so' o chefe os usa.
	&"abyssal_tide": {"name": "Maré Abissal", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 230, "rank": 230},
	&"trident_lance": {"name": "Lança do Tridente", "element": MonsterData.Element.WATER, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 200, "rank": 200},
	&"tide_roar": {"name": "Rugido das Marés", "element": MonsterData.Element.WATER, "kind": Kind.WEAKEN, "category": Category.STATUS, "power": 0, "rank": 115},
	&"ocean_blessing": {"name": "Bênção do Oceano", "element": MonsterData.Element.WATER, "kind": Kind.HEAL, "category": Category.STATUS, "power": 0, "rank": 115},
	# Guardioes da missao principal (2026-12-23, assets/data/main_quest.tres).
	&"ancient_thorns": {"name": "Espinhos Antigos", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 170, "rank": 170},
	&"forest_charge": {"name": "Carga da Floresta", "element": MonsterData.Element.GRASS, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 150, "rank": 150},
	&"root_grip": {"name": "Aperto de Raízes", "element": MonsterData.Element.GRASS, "kind": Kind.WEAKEN, "category": Category.STATUS, "power": 0, "rank": 115},
	&"spring_breath": {"name": "Sopro da Primavera", "element": MonsterData.Element.GRASS, "kind": Kind.HEAL, "category": Category.STATUS, "power": 0, "rank": 115},
	&"mountain_fall": {"name": "Queda da Montanha", "element": MonsterData.Element.STONE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 230, "rank": 230},
	&"colossus_fist": {"name": "Punho do Colosso", "element": MonsterData.Element.STONE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 200, "rank": 200},
	&"earth_groan": {"name": "Gemido da Terra", "element": MonsterData.Element.STONE, "kind": Kind.WEAKEN, "category": Category.STATUS, "power": 0, "rank": 115},
	&"living_rock": {"name": "Rocha Viva", "element": MonsterData.Element.STONE, "kind": Kind.HEAL, "category": Category.STATUS, "power": 0, "rank": 115},
	&"volcano_heart": {"name": "Coração do Vulcão", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.SPECIAL, "power": 240, "rank": 240},
	&"ember_storm": {"name": "Tempestade de Brasas", "element": MonsterData.Element.FIRE, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 210, "rank": 210},
	&"crater_howl": {"name": "Uivo da Cratera", "element": MonsterData.Element.FIRE, "kind": Kind.WEAKEN, "category": Category.STATUS, "power": 0, "rank": 115},
	&"undying_flame": {"name": "Chama Eterna", "element": MonsterData.Element.FIRE, "kind": Kind.HEAL, "category": Category.STATUS, "power": 0, "rank": 115},
	# Quinto Guardiao (2026-12-27, assets/data/fifth_quest.tres).
	&"last_night": {"name": "Última Noite", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 240, "rank": 240},
	&"crypt_claws": {"name": "Garras da Cripta", "element": MonsterData.Element.DARK, "kind": Kind.DAMAGE, "category": Category.PHYSICAL, "power": 210, "rank": 210},
	&"endless_howl": {"name": "Uivo Sem Fim", "element": MonsterData.Element.DARK, "kind": Kind.WEAKEN, "category": Category.STATUS, "power": 0, "rank": 115},
	&"grave_silence": {"name": "Silêncio da Cripta", "element": MonsterData.Element.DARK, "kind": Kind.HEAL, "category": Category.STATUS, "power": 0, "rank": 115},
}

## Lumon -> [[nivel, ataque], ...] (em ordem de nivel). Desde 2026-12-21
## cada um aprende 8 ataques, espalhados ate' o nivel maximo 50 (niveis 1, 1, 4,
## 9, 16, 25, 35 e 45, do mais fraco ao mais forte; 2026-12-23); nenhum e'
## esquecido: os 4 primeiros da ficha vao para a batalha e o resto fica na
## reserva (GameState.get_monster_known_moves).
const LUMON_LEARNSETS := {
	&"varkhan": [[1, &"scratch"], [1, &"fireball"], [4, &"ember"], [9, &"smoke"], [16, &"flame_claw"], [25, &"flamethrower"], [35, &"fire_blast"], [45, &"inferno"]],
	&"sylvarn": [[1, &"tackle"], [1, &"leaf_cut"], [4, &"razor_leaf"], [9, &"bark"], [16, &"slam"], [25, &"leaf_blade"], [35, &"razor_storm"], [45, &"leaf_storm"]],
	&"nerith": [[1, &"sting"], [1, &"water_jet"], [4, &"surge"], [9, &"mist"], [16, &"shell"], [25, &"pincer"], [35, &"wave"], [45, &"tidal"]],
	&"kaedron": [[1, &"wood_punch"], [1, &"trunk_stance"], [4, &"headbutt"], [9, &"bark"], [16, &"roar"], [25, &"slam"], [35, &"fury_strike"], [45, &"mega_impact"]],
	&"caldrak": [[1, &"bite"], [1, &"ember_fangs"], [4, &"smoke"], [9, &"slam"], [16, &"magma_spit"], [25, &"flame"], [35, &"eruption_dig"], [45, &"inferno"]],
	&"zarveth": [[1, &"quick_strike"], [1, &"fire_breath"], [4, &"ember"], [9, &"smoke"], [16, &"flame_claw"], [25, &"flamethrower"], [35, &"inferno"], [45, &"fire_blast"]],
	&"draeven": [[1, &"bite"], [1, &"flame_claw"], [4, &"ember"], [9, &"roar"], [16, &"smoke"], [25, &"slam"], [35, &"blazing_rush"], [45, &"eruption_dig"]],
	&"verdaryn": [[1, &"tackle"], [1, &"leaf_gust"], [4, &"razor_leaf"], [9, &"photosynthesis"], [16, &"bark"], [25, &"green_beam"], [35, &"leaf_storm"], [45, &"razor_storm"]],
	&"elarion": [[1, &"tackle"], [1, &"petal_rain"], [4, &"leaf_cut"], [9, &"photosynthesis"], [16, &"bark"], [25, &"green_beam"], [35, &"leaf_storm"], [45, &"razor_storm"]],
	&"thalassor": [[1, &"headbutt"], [1, &"surge"], [4, &"water_jet"], [9, &"mist"], [16, &"slam"], [25, &"wave"], [35, &"crushing_claw"], [45, &"tidal"]],
	&"nymbryalis": [[1, &"claw"], [1, &"shell"], [4, &"water_jet"], [9, &"mist"], [16, &"pincer"], [25, &"slam"], [35, &"crushing_claw"], [45, &"tidal"]],
	&"myrthalis": [[1, &"tackle"], [1, &"whirlpool"], [4, &"leaf_gust"], [9, &"water_jet"], [16, &"mist"], [25, &"wave"], [35, &"tidal"], [45, &"leaf_storm"]],
	&"morvane": [[1, &"claw"], [1, &"night_pounce"], [4, &"bite"], [9, &"roar"], [16, &"roll"], [25, &"slam"], [35, &"fury_strike"], [45, &"mega_impact"]],
	&"ravok": [[1, &"bamboo_strike"], [1, &"roll"], [4, &"headbutt"], [9, &"claw"], [16, &"roar"], [25, &"slam"], [35, &"fury_strike"], [45, &"mega_impact"]],
	&"rokthar": [[1, &"tackle"], [1, &"rock_throw"], [4, &"headbutt"], [9, &"stone_skin"], [16, &"rock_fangs"], [25, &"rockslide"], [35, &"avalanche"], [45, &"mega_impact"]],
	&"draknid": [[1, &"bite"], [1, &"rock_fangs"], [4, &"claw"], [9, &"stone_web"], [16, &"pick_strike"], [25, &"rockslide"], [35, &"avalanche"], [45, &"crystal_fury"]],
	&"veydrak": [[1, &"quick_strike"], [1, &"pick_strike"], [4, &"rock_throw"], [9, &"roar"], [16, &"stone_skin"], [25, &"crystal_slash"], [35, &"avalanche"], [45, &"crystal_fury"]],
	&"marinix": [[1, &"sting"], [1, &"whirlpool"], [4, &"water_jet"], [9, &"mist"], [16, &"surge"], [25, &"wave"], [35, &"bubble_burst"], [45, &"tidal"]],
	&"aquarion": [[1, &"bite"], [1, &"water_jet"], [4, &"surge"], [9, &"roar"], [16, &"slam"], [25, &"wave"], [35, &"tidal"], [45, &"serpent_tide"]],
	&"tidepuff": [[1, &"tackle"], [1, &"splash_tackle"], [4, &"sting"], [9, &"inflate"], [16, &"roll"], [25, &"slam"], [35, &"spike_burst"], [45, &"mega_impact"]],
	&"sylvanin": [[1, &"tackle"], [1, &"petal_rain"], [4, &"leaf_gust"], [9, &"photosynthesis"], [16, &"vine_whip"], [25, &"green_beam"], [35, &"flower_antlers"], [45, &"leaf_storm"]],
	&"spectrion": [[1, &"quick_strike"], [1, &"wisp"], [4, &"cold_touch"], [9, &"haunt"], [16, &"ethereal"], [25, &"soul_flare"], [35, &"ghost_orb"], [45, &"beyond_blaze"]],
	&"umbrax": [[1, &"bite"], [1, &"shadow_bite"], [4, &"dark_claw"], [9, &"dark_howl"], [16, &"slam"], [25, &"night_blade"], [35, &"crescent_cut"], [45, &"eclipse_fury"]],
	&"marionyx": [[1, &"wood_punch"], [1, &"cold_touch"], [4, &"headbutt"], [9, &"ethereal"], [16, &"haunt"], [25, &"puppet_strings"], [35, &"fury_strike"], [45, &"broken_doll"]],
	&"corvrax": [[1, &"quick_strike"], [1, &"dark_claw"], [4, &"shadow_orb"], [9, &"dark_howl"], [16, &"night_pounce"], [25, &"dark_dive"], [35, &"crescent_cut"], [45, &"eclipse_fury"]],
	&"varkoth": [[1, &"headbutt"], [1, &"shadow_bite"], [4, &"dark_claw"], [9, &"dark_veil"], [16, &"slam"], [25, &"moon_tusks"], [35, &"fury_strike"], [45, &"eclipse_fury"]],
	&"nyxune": [[1, &"bite"], [1, &"black_flame"], [4, &"shadow_orb"], [9, &"moon_rest"], [16, &"dark_howl"], [25, &"night_wave"], [35, &"midnight_blaze"], [45, &"void_burst"]],
	&"noctalis": [[1, &"claw"], [1, &"spectral_flight"], [4, &"wisp"], [9, &"soul_echo"], [16, &"haunt"], [25, &"phantom_feathers"], [35, &"midnight_dive"], [45, &"beyond_blaze"]],
}

## Elemento -> [[nivel, ataque], ...]: lista antiga, para Lumons fora de
## LUMON_LEARNSETS (em ordem de nivel).
const LEARNSETS := {
	MonsterData.Element.NORMAL: [[9, &"roar"], [25, &"slam"], [40, &"fury_strike"]],
	MonsterData.Element.FIRE: [[4, &"ember"], [9, &"smoke"], [25, &"flame"], [40, &"inferno"]],
	MonsterData.Element.WATER: [[4, &"water_jet"], [9, &"mist"], [25, &"wave"], [40, &"tidal"]],
	MonsterData.Element.GRASS: [[4, &"razor_leaf"], [9, &"bark"], [25, &"vine_whip"], [40, &"leaf_storm"]],
	MonsterData.Element.STONE: [[4, &"rock_throw"], [9, &"stone_skin"], [25, &"rockslide"], [40, &"avalanche"]],
	MonsterData.Element.GHOST: [[4, &"wisp"], [9, &"haunt"], [25, &"soul_flare"], [40, &"beyond_blaze"]],
	MonsterData.Element.DARK: [[4, &"shadow_bite"], [9, &"dark_howl"], [25, &"night_blade"], [40, &"eclipse_fury"]],
}


## Desligado so' pelos validadores antigos (tools/legacy_combat_fixture.gd):
## sem as listas por Lumon, todos usam Investida + a lista do elemento.
static var lumon_learnsets_enabled: bool = true


static func has_move(move_id: StringName) -> bool:
	return MOVES.has(move_id)


static func get_move(move_id: StringName) -> Dictionary:
	return MOVES.get(move_id, {})


static func move_name(move_id: StringName) -> String:
	return String(get_move(move_id).get("name", String(move_id)))


static func move_element(move_id: StringName) -> MonsterData.Element:
	return get_move(move_id).get("element", MonsterData.Element.NORMAL)


static func move_kind(move_id: StringName) -> Kind:
	return get_move(move_id).get("kind", Kind.DAMAGE)


static func move_power(move_id: StringName) -> int:
	return int(get_move(move_id).get("power", 0))


static func move_rank(move_id: StringName) -> int:
	return int(get_move(move_id).get("rank", 0))


## Categoria do golpe (fisico, especial ou de status).
static func move_category(move_id: StringName) -> Category:
	return get_move(move_id).get("category", Category.PHYSICAL)


static func is_special(move_id: StringName) -> bool:
	return move_category(move_id) == Category.SPECIAL


static func is_damage(move_id: StringName) -> bool:
	return move_kind(move_id) == Kind.DAMAGE


## Descricao curta para a interface (ex.: "Fogo  Poder 120" / "Agua  Cura").
static func move_summary(move_id: StringName, short: bool = false) -> String:
	var element := MonsterData.element_name(move_element(move_id))
	match move_kind(move_id):
		Kind.HEAL:
			return "%s  Cura" % element
		Kind.GUARD:
			return "%s  Defesa +" % element
		Kind.WEAKEN:
			return "%s  Ataque -" % element
		Kind.FORTIFY:
			return ("%s  Defesa + (%dt)" if short else "%s  Defesa + (%d turnos)") % [element, LumonProgression.config().fortify_turns]
	return "%s  %s %d" % [element, "Esp." if is_special(move_id) else "Fis.", move_power(move_id)]


## Ataques que um Lumon aprende em cada nivel: [[nivel, ataque], ...] em ordem.
## A lista propria do Lumon (LUMON_LEARNSETS) ou, sem ela, Investida no nivel
## 1 e as listas dos elementos (principal -> secundario).
static func learnset(monster: MonsterData) -> Array:
	if lumon_learnsets_enabled and monster != null and LUMON_LEARNSETS.has(monster.id):
		return (LUMON_LEARNSETS[monster.id] as Array).duplicate(true)
	if lumon_learnsets_enabled and monster != null and DarkForms.is_dark(monster.id):
		return DarkForms.learnset(monster.id, LUMON_LEARNSETS[DarkForms.base_of(monster.id)])
	var entries: Array = [[1, TACKLE]]
	if monster == null:
		return entries
	for element: MonsterData.Element in monster.get_elements():
		for entry: Array in LEARNSETS.get(element, []):
			entries.append(entry)
	# Ordena por nivel mantendo a ordem principal -> secundario no empate
	# (sort_custom nao e' estavel).
	var ordered: Array = []
	for level in range(1, 100):
		for entry: Array in entries:
			if int(entry[0]) == level:
				ordered.append(entry)
	return ordered
