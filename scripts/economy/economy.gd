class_name Economy
extends Node
## Sistema economico do jogador: saldo em moedas e caixa de vendas.
##
## A logica monetaria fica em wallet.gd e os dados/precos em item_data.gd.
## 2026-12-23: a caixa guarda o que o jogador poe (ship), deixa tirar de volta
## (take_back) e so' paga na manha seguinte (settle, chamado por main.gd ao
## dormir). O painel (sell_panel) so' pede; as contas ficam todas aqui.

const WalletScript = preload("res://scripts/economy/wallet.gd")
const ItemData = preload("res://scripts/inventory/item_data.gd")

## Saldo inicial padrao; ajustavel por instancia (export) ou na cena.
## TEMPORARIO (2026-12-21): scenes/main.tscn comeca com 10000 moedas para testar
## a loja de moveis. Para voltar ao normal, apague "starting_coins" de la.
const DEFAULT_STARTING_COINS: int = 0

## Emitido quando o saldo de moedas muda (HUD/UI escutam).
signal coins_changed(coins: int)
## Emitido quando o conteudo da caixa de vendas muda.
signal shipped_changed

## Saldo inicial da carteira (configuravel).
@export var starting_coins: int = DEFAULT_STARTING_COINS

var _wallet: Wallet
var _inventory: Inventory
## Caixa de vendas: item -> quantidade, na ordem em que entraram.
var _shipped: Dictionary = {}


func _ready() -> void:
	_ensure_wallet()


## Liga o inventario usado nas vendas (feito pela cena principal).
func bind_inventory(inventory: Inventory) -> void:
	_inventory = inventory


func get_coins() -> int:
	return _ensure_wallet().get_coins()


func add_coins(amount: int) -> bool:
	return _ensure_wallet().add_coins(amount)


func remove_coins(amount: int) -> bool:
	return _ensure_wallet().remove_coins(amount)


## Preco unitario de venda do item (0 = nao vendavel).
func price_of(item_id: StringName) -> int:
	return ItemData.sell_price(item_id)


func can_sell(item_id: StringName, quantity: int) -> bool:
	if _inventory == null or quantity <= 0 or price_of(item_id) <= 0:
		return false
	return _inventory.can_remove(item_id, quantity)


## Poe "quantity" unidades na caixa de vendas: valida o estoque e tira da mochila.
## As moedas so' vem de manha. Devolve {performed, action, item, quantity, total, message}.
func ship(item_id: StringName, quantity: int = 1) -> Dictionary:
	if _inventory == null:
		return _fail("Inventário indisponível.")
	var price: int = price_of(item_id)
	if price <= 0:
		return _fail("%s não pode ser vendido." % ItemData.display_name(item_id))
	if quantity <= 0:
		return _fail("Quantidade inválida.")
	if not _inventory.can_remove(item_id, quantity):
		return _fail("Estoque insuficiente de %s." % ItemData.display_name(item_id))
	if not _inventory.remove_item(item_id, quantity):
		return _fail("Estoque insuficiente de %s." % ItemData.display_name(item_id))
	var total: int = price * quantity
	_shipped[item_id] = int(_shipped.get(item_id, 0)) + quantity
	shipped_changed.emit()
	return {
		"performed": true,
		"action": &"ship",
		"item": item_id,
		"quantity": quantity,
		"total": total,
		"message": "%s x%d na caixa: +%d moedas de manhã." % [ItemData.display_name(item_id), quantity, total],
	}


## Poe direto na caixa, sem passar pela mochila (o Lumon ajudante traz dos
## totens). Devolve quantos entraram.
func deposit(item_id: StringName, quantity: int) -> int:
	if quantity <= 0 or price_of(item_id) <= 0:
		return 0
	_shipped[item_id] = int(_shipped.get(item_id, 0)) + quantity
	shipped_changed.emit()
	return quantity


## O que esta' na caixa (copia): item -> quantidade.
func get_shipped() -> Dictionary:
	return _shipped.duplicate()


## Quanto a caixa vai pagar de manha.
func shipped_total() -> int:
	var total := 0
	for id: StringName in _shipped:
		total += price_of(id) * int(_shipped[id])
	return total


## Tira da caixa e devolve a' mochila o que couber. Devolve quantos voltaram.
func take_back(item_id: StringName) -> int:
	if _inventory == null or not _shipped.has(item_id):
		return 0
	var waiting := int(_shipped[item_id])
	var added := _inventory.add_item(item_id, waiting)
	if added >= waiting:
		_shipped.erase(item_id)
	else:
		_shipped[item_id] = waiting - added
	if added > 0:
		shipped_changed.emit()
	return added


## De manha: paga e esvazia a caixa. Devolve {total, lines: [{id, count, coins}]}.
func settle() -> Dictionary:
	var lines: Array[Dictionary] = []
	for id: StringName in _shipped:
		lines.append({"id": id, "count": int(_shipped[id]), "coins": price_of(id) * int(_shipped[id])})
	var total := shipped_total()
	if not _shipped.is_empty():
		_shipped.clear()
		shipped_changed.emit()
	if total > 0:
		_ensure_wallet().add_coins(total)
		Achievements.unlock(&"first_sale")
	return {"total": total, "lines": lines}


## Conteudo vindo do jogo salvo (get_shipped() e' o que se salva).
func load_shipped(data: Dictionary) -> void:
	_shipped.clear()
	for id: Variant in data:
		var item := StringName(str(id))
		if price_of(item) > 0 and int(data[id]) > 0:
			_shipped[item] = int(data[id])
	shipped_changed.emit()


func _ensure_wallet() -> Wallet:
	if _wallet == null:
		_wallet = WalletScript.new(starting_coins)
		_wallet.changed.connect(_on_wallet_changed)
	return _wallet


func _on_wallet_changed(coins: int) -> void:
	coins_changed.emit(coins)


func _fail(message: String) -> Dictionary:
	return {"performed": false, "action": &"", "message": message}