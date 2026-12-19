class_name RegionData
extends Resource
## Identificacao de uma regiao do mundo.
##
## Descreve apenas o que o RegionManager precisa para localizar e carregar a
## regiao. Os pontos de entrada/saida vivem na propria cena (nos "Spawns" e
## "region_exits") e a configuracao de encontros (donde saem as listas de
## monstros de dia/noite) fica em encounter_config.gd; nenhum encontro e'
## executado na Etapa 5.

## Identificador unico da regiao (usado em transicoes e no catalogo).
@export var id: StringName = &""
## Nome exibido ao jogador.
@export var display_name: String = ""
## Caminho da cena da regiao (a raiz deve usar RegionBase como script).
@export var scene_path: String = ""
## Configuracao de encontros propria da regiao (arquitetura; sem encontros ativos).
@export var encounters: EncounterConfig
