extends Node

# 经济管理器（Godot 4）

signal price_updated(item_id, price)

const ECONOMY_DATA_PATH := "res://data/economy.json"

var shop_prices: Dictionary = {}
var price_fluctuation: Dictionary = {}

func _ready() -> void:
	load_economy_data()

func load_economy_data() -> void:
	if not FileAccess.file_exists(ECONOMY_DATA_PATH):
		push_error("缺少经济数据: " + ECONOMY_DATA_PATH)
		return
	var file := FileAccess.open(ECONOMY_DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("无法打开经济数据")
		return
	var text := file.get_as_text()
	file.close()
	var data = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		push_error("经济数据顶层必须是字典")
		return
	shop_prices = data.get("shops", {})
	price_fluctuation = data.get("price_fluctuation", {})

func get_price(item_id: String, shop_id: String) -> int:
	var base := int(shop_prices.get(shop_id, {}).get("items", {}).get(item_id, {}).get("price", 0))
	var fluct: Dictionary = price_fluctuation.get(item_id, {})
	if not fluct.is_empty():
		var min_p := int(fluct.get("min", base))
		var max_p := int(fluct.get("max", base))
		var vol := float(fluct.get("volatility", 0.0))
		base = int(base * (1.0 + (randf() - 0.5) * vol * 2.0))
		base = clampi(base, min_p, max_p)
	return base

func get_shop_stock(item_id: String, shop_id: String) -> int:
	return int(shop_prices.get(shop_id, {}).get("items", {}).get(item_id, {}).get("stock", 0))

func buy(item_id: String, shop_id: String, count: int = 1) -> bool:
	var price := get_price(item_id, shop_id) * count
	var gs := get_node("/root/GameState")
	if gs.spirit_stones < price:
		return false
	gs.spirit_stones -= price
	get_node("/root/InventoryManager").add_item(item_id, count)
	return true

func sell(item_id: String, shop_id: String, count: int = 1) -> bool:
	var inv := get_node("/root/InventoryManager")
	if not inv.has_item(item_id, count):
		return false
	var price := int(get_price(item_id, shop_id) * 0.6) * count
	if not inv.remove_item(item_id, count):
		return false
	get_node("/root/GameState").spirit_stones += price
	return true
