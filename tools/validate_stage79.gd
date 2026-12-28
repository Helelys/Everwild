extends "res://tools/validate_stage78.gd"
## Etapa 79 (2026-12-27): historias do Martim, do Caique, do Davi e do Ravi: as
## mesmas verificacoes do teste 78, o violao na parede e a rua vazia da madrugada.
##   godot --headless --path . --script res://tools/validate_stage79.gd


func _who() -> Array[StringName]:
	return [&"martim", &"caique", &"davi", &"ravi"]


func _check_more() -> void:
	print("--- Violão e rua vazia ---")
	_check(_guitars() == 1, "o violão do Ravi está na parede logo depois da cena")
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_tavern")
	await _wait(4)
	_main.call("_hide_everyone", true)
	var seen: Array = _town_life().call("residents").filter(func(npc: Npc) -> bool: return npc.modulate.a > 0.0)
	_main.call("_hide_everyone", false)
	_check(seen.is_empty() and _all_visible(), "a rua esvazia para a cena e volta depois")
	_regions.change_region(RegionCatalog.TAVERN_ID, &"from_town")
	await _wait(4)
	_check(_guitars() == 1, "o violão continua lá ao voltar à taverna")
	GameState.friend_record(&"ravi")["cenas"] = 4
	_regions.change_region(RegionCatalog.TOWN_ID, &"from_tavern")
	await _wait(4)
	_regions.change_region(RegionCatalog.TAVERN_ID, &"from_town")
	await _wait(4)
	_check(_guitars() == 0, "antes da última cena não há violão na parede")


func _guitars() -> int:
	return _regions.get_current_instance().get_entities().get_children().filter(func(node: Node) -> bool:
		return String(node.name).begins_with(YouthYard.GUITAR_NAME)).size()
