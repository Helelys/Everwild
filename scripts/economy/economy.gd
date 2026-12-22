class_name Economy
extends Node
## Sistema economico do jogador: saldo em moedas e venda de produtos.
##
## A logica monetaria fica em wallet.gd e os dados/precos em item_data.gd.
## A cena de venda (sell_box/sell_panel) apenas solicita sell(item_id, qtd);
## este script confere estoque no inventario, remove os itens e credita o
## saldo, mantendo as duas pontas sempre consistentes.

const WalletScript = preload("res://scripts/economy/wallet.gd")
const ItemData = preload("res://scripts/inventory/item_data.gd")

## Saldo inicial padrao; ajustavel por instancia (export) ou na cena.
## TEMPORARIO (2026-12-21): scenes/main.tscn comeca com 10000 moedas para testar
## a loja de moveis. Para voltar ao normal, apague "starting_coins" de la.
const DEFAULT_STARTING_COINS: int = 0

## Emitido quando o saldo de moedas muda (HUD/UI escutam).
signal coins_changed(coins: int)

## Saldo inicial da carteira (configuravel).
@export var starting_coins: int = DEFAULT_STARTING_COINS

var _wallet: Wallet
var _inventory: Inventory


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


## Vende "quantity" unidades do item: valida estoque, remove do inventario e
## credita as moedas. Devolve {performed, action, item, quantity, total, message}.
func sell(item_id: StringName, quantity: int = 1) -> Dictionary:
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
	_ensure_wallet().add_coins(total)
	Achievements.unlock(&"first_sale")
	return {
		"performed": true,
		"action": &"sell",
		"item": item_id,
		"quantity": quantity,
		"total": total,
		"message": "Vendeu %s x%d (+%d moedas)." % [ItemData.display_name(item_id), quantity, total],
	}


func _ensure_wallet() -> Wallet:
	if _wallet == null:
		_wallet = WalletScript.new(starting_coins)
		_wallet.changed.connect(_on_wallet_changed)
	return _wallet


func _on_wallet_changed(coins: int) -> void:
	coins_changed.emit(coins)


func _fail(message: String) -> Dictionary:
	return {"performed": false, "action": &"", "message": message}