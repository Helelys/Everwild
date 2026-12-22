class_name HouseUpgradeConfig
extends Resource
## Niveis da casa do jogador (2026-12-21): nome, o que a reforma traz e o
## preco em moedas. O indice e' o nivel (0 = cabana do comeco). Valores em
## assets/data/house_upgrades.tres.
##
## TEMPORARIO: a primeira reforma e' de graca e fica pronta na hora, so' para
## testar. A regra de verdade (preco, materiais e dias de obra) vem depois.

@export var level_names: PackedStringArray = PackedStringArray(["Cabana", "Casa", "Casarao"])
## O que a reforma PARA este nivel traz (o do nivel 0 fica vazio).
@export var descriptions: PackedStringArray = PackedStringArray(["",
	"Um quarto novo a leste da sala e a fachada nova: varanda, floreiras e telhado vermelho.",
	"Uma cozinha a oeste da sala e um casarao de dois andares com sacada."])
## Preco em moedas da reforma PARA este nivel (o do nivel 0 nao conta).
@export var costs: PackedInt32Array = PackedInt32Array([0, 0, 5000])


func max_level() -> int:
	return level_names.size() - 1
