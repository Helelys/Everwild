class_name RecipeShop
extends RefCounted
## Receitas da taverna (2026-12-23): algumas por dia (cooking.tres), em ordem
## aleatoria, sem repetir nenhuma ate' todas terem aparecido.
##
## A ordem sai de uma semente guardada no jogo salvo (GameState): cada volta e'
## um embaralhamento das receitas, uma volta atras da outra, e o dia N mostra a
## N-esima fatia. Assim o cardapio do dia nao muda ao reabrir o jogo. Quando uma
## volta acaba no meio do dia, a seguinte comeca por receitas que ainda nao estao
## no cardapio daquele dia.


## Receitas a' venda no dia (1 = primeiro dia).
static func offers(day: int) -> Array[StringName]:
	var per_day := _per_day()
	var order := _order(maxi(1, day) * per_day)
	return order.slice((maxi(1, day) - 1) * per_day, maxi(1, day) * per_day)


static func price(id: StringName) -> int:
	var config := CookingConfig.shared()
	return roundi(float(config.dish(id).get("sell", 0)) * config.recipe_price_factor / 10.0) * 10


## Por que nao da' para comprar agora ("" = pode).
static func blocker(id: StringName, day: int, economy: Economy) -> String:
	if GameState.knows_recipe(id):
		return "Você já sabe essa."
	if not offers(day).has(id):
		return "Essa não está no cardápio de hoje."
	if economy == null or economy.get_coins() < price(id):
		return "Faltam moedas."
	return ""


## Compra a receita: ela vai para o caderno do fogao. {performed, message}.
static func buy(id: StringName, day: int, economy: Economy) -> Dictionary:
	var reason := blocker(id, day, economy)
	if not reason.is_empty():
		return {"performed": false, "message": reason}
	economy.remove_coins(price(id))
	GameState.learn_recipe(id)
	return {"performed": true, "message": "Aprendeu! %s" % mix_text(id)}


## Ingredientes em uma linha: "2 Milho" ou "Tomate + Ovo de Haxe".
static func mix_text(id: StringName) -> String:
	var mix: Array = CookingConfig.shared().dish(id).get("mix", [])
	var parts: Array[String] = []
	for item: StringName in mix:
		var amount := mix.count(item)
		var text := Cooking.ItemData.display_name(item) if amount == 1 \
			else "%d %s" % [amount, Cooking.ItemData.display_name(item)]
		if not parts.has(text):
			parts.append(text)
	return " + ".join(parts)


static func _per_day() -> int:
	var config := CookingConfig.shared()
	return clampi(config.recipes_per_day, 1, config.recipe_ids().size())


## As primeiras `count` receitas (ou mais) da ordem desta partida.
static func _order(count: int) -> Array[StringName]:
	var per_day := _per_day()
	var out: Array[StringName] = []
	var cycle := 0
	while out.size() < count:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([GameState.get_tavern_seed(), cycle])
		var round_ids := CookingConfig.shared().recipe_ids()
		for i in range(round_ids.size() - 1, 0, -1):
			_swap(round_ids, i, rng.randi_range(0, i))
		# Dia dividido entre duas voltas: nada repetido nele.
		var used := out.size() % per_day
		if used > 0:
			var today := out.slice(out.size() - used)
			var free := per_day - used
			for i in free:
				var other := free
				while today.has(round_ids[i]) and other < round_ids.size():
					if not today.has(round_ids[other]):
						_swap(round_ids, i, other)
					other += 1
		out.append_array(round_ids)
		cycle += 1
	return out


static func _swap(ids: Array[StringName], a: int, b: int) -> void:
	var held := ids[a]
	ids[a] = ids[b]
	ids[b] = held
