class_name FriendTalk
extends Node
## Conversa com um jovem da vila (2026-12-27), do E ate' devolver o controle: a
## cena da historia, o presente que o jogador segura, a conversa do dia e a
## escolha entre amizade e romance. Regras em Friendship, textos em VillagerData;
## main.gd so' chama start() e espera `ended`.

## A conversa acabou (main.gd devolve o controle e solta o morador).
signal ended
## Uma cena da historia acabou de ser vivida (antes da pergunta final).
signal scene_lived
## Voltaram de um encontro (main.gd devolve energia).
signal date_ended
## O jogador aceitou o desafio da semana (depois de `ended`): main.gd abre a batalha.
signal challenge_accepted(id: StringName)

const ItemData := preload("res://scripts/inventory/item_data.gd")
const GIVE := "Dar de presente: %s"
const JUST_TALK := "Só conversar"
const HOLDING := "(Você está segurando: %s.)"
const NOTICE_WEEK := "%s já ganhou %d presentes esta semana."
const NOTICE_LEVEL := "Amizade com %s: nível %d!"
const NOTICE_WAITING := "Amizade com %s: nível %d! Tem algo a mais para viver. Veja em Amizades (K)."
const NOTICE_FRIEND := "%s: amizade para a vida toda."
const NOTICE_ROMANCE := "Você e %s estão namorando!"
const BYE := "Até mais."
const DATE_ASK := "Vamos sair juntos?"
const DATE_BYE := "Tenho que ir. Até mais."
const NOTICE_DATE := "Um tempo com %s. Você está se sentindo melhor."
const NOTICE_VISIT := "%s trouxe: %s x%d."
const NOTICE_BAG_FULL := "Mochila cheia. Abra espaço e fale com %s de novo."
const SCENE_NOTICE_TIME := 4.5
const CHALLENGE := "Aceitar o desafio"
const NOTICE_HEART := "Você venceu o desafio! +1 coração com %s."
const NOTICE_HEART_KEPT := "Você venceu! O coração de %s fica guardado até a próxima cena de vocês."
const NOTICE_WON := "Você venceu o desafio de %s!"

var _ui: Node
var _inventory: Inventory
var _clock: DayClock
var _region: Callable
var _play_steps: Callable
var _busy := false
var _challenged := false


## `region()` devolve o id da regiao atual; `play_steps(steps, npc)` toca uma cena e
## so' volta quando ela acaba.
func bind(ui: Node, inventory: Inventory, clock: DayClock, region: Callable, play_steps: Callable) -> void:
	_ui = ui
	_inventory = inventory
	_clock = clock
	_region = region
	_play_steps = play_steps


func is_busy() -> bool:
	return _busy


## `item`: o que o jogador segura na barra (&"" = nada).
func start(npc: Npc, item: StringName) -> void:
	if _busy:
		return
	_busy = true
	_challenged = false
	await _run(npc, item)
	_busy = false
	ended.emit()
	if _challenged:
		challenge_accepted.emit(npc.routine_id)


## Volta do desafio: o que a pessoa diz e, na vitoria, o coracao.
func finish_challenge(id: StringName, won: bool) -> void:
	_busy = true
	var data := YouthYard.data_of(id)
	await _say(data.npc_name, data.challenge_won if won else data.challenge_lost)
	var heart := FriendChallenge.finish(id, won)
	if won:
		SfxPlayer.play(&"heart_bloom")
		var notice := NOTICE_HEART_KEPT if heart["kept"] > 0 else (NOTICE_HEART if heart["gained"] > 0 else NOTICE_WON)
		_ui.call("show_notice", notice % data.npc_name, SCENE_NOTICE_TIME)
	_busy = false
	ended.emit()


func _run(npc: Npc, item: StringName) -> void:
	var id := npc.routine_id
	var speaker := npc.npc_name
	if not Friendship.has(id):
		await _say(speaker, YouthYard.talk(npc, _clock.day))
		return
	var before := Friendship.level(id)
	# A cena espera a pessoa chegar ao lugar dela.
	var scene := {} if npc.is_walking() else Friendship.scene_here(id, _region.call(), _clock.minute)
	if Friendship.must_choose(id):
		await _ask_bond(id, speaker)
	elif not scene.is_empty():
		await _play_steps.call(scene["steps"], npc)
		Friendship.live_scene(id, _clock.day)
		scene_lived.emit()
		if Friendship.must_choose(id):
			await _ask_bond(id, speaker)
	elif npc.routine_spot == NpcSchedule.FARM_VISIT and Couple.visit_pending(id, _clock.day):
		await _receive_visit(id, speaker)
	elif not await _offer_gift(id, speaker, item):
		var met := GameState.has_met(id)
		var lines := YouthYard.talk(npc, _clock.day)
		Friendship.talk(id, _clock.day)
		await _daily(npc, speaker, lines, met and FriendChallenge.is_available(id, _clock.day))
	_tell_level(id, speaker, before)


## Mostra o presente em maos. True se a conversa acabou aqui.
func _offer_gift(id: StringName, speaker: String, item: StringName) -> bool:
	if not GameState.has_met(id) or not Friendship.is_giftable(item) or _inventory.get_count(item) <= 0:
		return false
	match Friendship.gift_block(id, _clock.day):
		Friendship.BLOCK_WEEK:
			_ui.call("show_notice", NOTICE_WEEK % [speaker, FriendshipConfig.shared().gifts_per_week])
			return false
		Friendship.BLOCK_STORY, Friendship.BLOCK_FULL:
			return false
	var item_name := ItemData.display_name(item)
	var picked := await _say(speaker, PackedStringArray([HOLDING % item_name]), PackedStringArray([GIVE % item_name, JUST_TALK]))
	if picked != 0:
		return picked < 0
	if not _inventory.remove_item(item, 1):
		return true
	var result := Friendship.give(id, item, _clock.day)
	Friendship.talk(id, _clock.day)
	SfxPlayer.play(&"pickup")
	var lines := YouthYard.data_of(id).gift_lines
	await _say(speaker, lines.get(String(item), lines[String(result["taste"])]))
	return true


## O par veio a' fazenda: fala e entrega o que trouxe. Com a mochila cheia, o
## presente espera ate' o fim da visita.
func _receive_visit(id: StringName, speaker: String) -> void:
	var visit := Couple.visit_of(id)
	var item := StringName(visit["item"])
	var amount := int(visit["amount"])
	if _inventory.space_for(item) < amount:
		_ui.call("show_notice", NOTICE_BAG_FULL % speaker, SCENE_NOTICE_TIME)
		return
	await _say(speaker, visit["lines"])
	_inventory.add_item(item, amount)
	Couple.receive_visit(id, _clock.day)
	Friendship.talk(id, _clock.day)
	SfxPlayer.play(&"pickup")
	_ui.call("show_notice", NOTICE_VISIT % [speaker, ItemData.display_name(item), amount], SCENE_NOTICE_TIME)


## Um encontro: a cena, o tempo que passou (mesmo pulando a cena) e a lembranca.
func _go_out(npc: Npc, speaker: String, date: Dictionary) -> void:
	var back := _clock.minute + FriendshipConfig.shared().date_minutes
	var day := _clock.day
	await _play_steps.call(date["steps"], npc)
	if _clock.day == day and _clock.minute < back:
		_clock.set_time(day, back)
	Couple.live_date(npc.routine_id, date["title"], day)
	SfxPlayer.play(&"heart_bloom")
	_ui.call("show_notice", NOTICE_DATE % speaker, SCENE_NOTICE_TIME)
	date_ended.emit()


## Conversa do dia. Quem escolheu amizade pode mudar de ideia por aqui; quem
## namora pode convidar para sair. `challenge`: a pessoa propoe o desafio da semana.
func _daily(npc: Npc, speaker: String, lines: PackedStringArray, challenge: bool) -> void:
	var id := npc.routine_id
	var date := Couple.date_now(id, _clock.day, _clock.minute)
	var ending := YouthYard.data_of(id).ending
	var options := PackedStringArray([BYE if date.is_empty() else DATE_BYE])
	if not date.is_empty():
		options.append(DATE_ASK)
	elif Friendship.bond(id) == Friendship.BOND_FRIEND and not ending.is_empty():
		options.append(ending["again_option"])
	if challenge:
		lines = lines + YouthYard.data_of(id).challenge_ask
		options.append(CHALLENGE)
	if options.size() == 1:
		await _say(speaker, lines)
		return
	var picked := await _say(speaker, lines, options)
	if picked <= 0:
		return
	if options[picked] == CHALLENGE:
		_challenged = true
		return
	if not date.is_empty():
		await _go_out(npc, speaker, date)
		return
	if await _say(speaker, ending["again_ask"], PackedStringArray([ending["romance_option"], ending["friend_option"]])) == 0:
		await _say(speaker, ending["again"])
		_bind(id, speaker, Friendship.BOND_ROMANCE)


## Fim da historia: o jogador escolhe. Esc nao pula esta pergunta.
func _ask_bond(id: StringName, speaker: String) -> void:
	var ending := YouthYard.data_of(id).ending
	var picked := await _say(speaker, ending["ask"], PackedStringArray([ending["romance_option"], ending["friend_option"]]), true)
	if picked < 0:
		return
	await _say(speaker, ending["romance"] if picked == 0 else ending["friend"])
	_bind(id, speaker, Friendship.BOND_ROMANCE if picked == 0 else Friendship.BOND_FRIEND)


func _bind(id: StringName, speaker: String, value: StringName) -> void:
	Friendship.set_bond(id, value)
	SfxPlayer.play(&"heart_bloom")
	_ui.call("show_notice", (NOTICE_ROMANCE if value == Friendship.BOND_ROMANCE else NOTICE_FRIEND) % speaker, SCENE_NOTICE_TIME)


func _tell_level(id: StringName, speaker: String, before: int) -> void:
	var now := Friendship.level(id)
	if now <= before:
		return
	SfxPlayer.play(&"quest")
	if Friendship.next_scene(id).is_empty():
		_ui.call("show_notice", NOTICE_LEVEL % [speaker, now])
	else:
		_ui.call("show_notice", NOTICE_WAITING % [speaker, now], SCENE_NOTICE_TIME)


## Fala e espera a caixa fechar. Devolve a escolha (-1 = nenhuma).
func _say(speaker: String, lines: PackedStringArray, choices: PackedStringArray = PackedStringArray(), required: bool = false) -> int:
	_ui.call("open_dialog", speaker, PlayerProfile.fmt_lines(lines), PlayerProfile.fmt_lines(choices), required)
	var box := _ui.call("get_dialog_box") as Node
	await box.finished
	return int(box.call("get_choice"))
