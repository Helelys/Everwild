class_name ToolUpgradeConfig
extends Resource
## Niveis das ferramentas no ferreiro (2026-12-21). Os valores ficam em
## res://assets/data/tool_upgrades.tres.

## Item -> lista de niveis, em ordem. Cada nivel:
##   "coins": moedas; "materials": {item: quantidade};
##   "effect": texto do painel; "changes": {propriedade de GatheringConfig: valor}.
@export var tools: Dictionary = {}
