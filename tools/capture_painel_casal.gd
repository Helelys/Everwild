extends "res://tools/capture_atelier.gd"
## Fotografa o painel de amigos com um namoro. Com janela:
##   godot --path . --script res://tools/capture_painel_casal.gd -- sandy [pasta]


func _story(id: StringName, _only: int) -> void:
	GameState.meet(id)
	Friendship.add_points(id, 5000)
	var record := GameState.friend_record(id)
	record["cenas"] = FriendshipConfig.shared().scene_levels.size()
	record["laco"] = Friendship.BOND_ROMANCE
	await _go(&"town", 5, 700, Vector2(574, 420))
	_ui.call("open_friends_panel")
	(_ui.call("get_friends_panel") as Control).call("select", id)
	await _frames(20)
	await _small("painel-casal")
