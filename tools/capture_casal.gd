extends "res://tools/capture_atelier.gd"
## Fotografa os encontros e a visita de quem o jogador namora. Com janela:
##   godot --path . --script res://tools/capture_casal.gd -- sandy|...|ravi [pasta]


func _story(id: StringName, _only: int) -> void:
	var record := GameState.friend_record(id)
	GameState.meet(id)
	record["cenas"] = FriendshipConfig.shared().scene_levels.size()
	record["laco"] = Friendship.BOND_ROMANCE
	var visit_day := FriendshipConfig.shared().visit_every_days * 2
	await _go(&"farm", visit_day, 400, Vector2(398, 184))
	var npc := _npc(id)
	await _frames(20)
	await _small("%s-visita-0" % id)
	_main.call("_on_npc_talk_requested", npc)
	await _follow("%s-visita" % id)
	await _small("%s-visita-9" % id)
	for index in YouthYard.data_of(id).dates.size():
		var date: Dictionary = YouthYard.data_of(id).dates[index]
		var minute := int(date["from"]) + 60
		var where := NpcSchedule.region_of(id, NpcSchedule.entry_at(id, minute)["spot"])
		await _go(where, 14 + index * 7, minute, Vector2(200, 160))
		_main.call("_set_player_control", false)
		_main.get("_friend_talk").call("_go_out", _npc(id), YouthYard.data_of(id).npc_name, date)
		await _frames(4)
		await _follow("%s-encontro%d" % [id, index + 1])
		_main.call("_set_player_control", true)


func _npc(id: StringName) -> Npc:
	return _regions.get_current_instance().find_child("Npc_%s" % String(id).capitalize(), true, false) as Npc
