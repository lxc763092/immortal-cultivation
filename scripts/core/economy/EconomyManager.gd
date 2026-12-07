extends Node

# 经济管理器（GDScript 3 语法，数据来自 data/economy.json）

signal price_updated(item_id, price)

const ECONOMY_DATA_PATH = "res://data/economy.json"

var shop_prices = {}
var price_fluctuation = {}

func _ready():
    load_economy_data()

func load_economy_data():
    var file = File.new()
    if not file.file_exists(ECONOMY_DATA_PATH):
        push_error("缺少经济数据: " + ECONOMY_DATA_PATH)
        return
    if file.open(ECONOMY_DATA_PATH, File.READ) != OK:
        push_error("无法打开经济数据")
        return
    var text = file.get_as_text()
    file.close()
    var json = JSON.parse(text)
    if json.error != OK:
        push_error("经济 JSON 解析失败: " + str(json.error_line))
        return
    var data = json.result
    if typeof(data) != TYPE_DICTIONARY:
        push_error("经济数据顶层必须是字典")
        return
    shop_prices = data.get("shops", {})
    price_fluctuation = data.get("price_fluctuation", {})

func get_price(item_id, shop_id):
    var base = int(shop_prices.get(shop_id, {}).get("items", {}).get(item_id, {}).get("price", 0))
    var fluct = price_fluctuation.get(item_id, {})
    if not fluct.empty():
        var min_p = int(fluct.get("min", base))
        var max_p = int(fluct.get("max", base))
        var vol = float(fluct.get("volatility", 0.0))
        var random_factor = 1.0 + (randf() - 0.5) * vol * 2.0
        base = int(base * random_factor)
        base = int(clamp(base, min_p, max_p))
    return base

func get_shop_stock(item_id, shop_id):
    return int(shop_prices.get(shop_id, {}).get("items", {}).get(item_id, {}).get("stock", 0))

func buy(item_id, shop_id, count=1):
    var price = get_price(item_id, shop_id) * count
    var gs = get_node("/root/GameState")
    if gs.spirit_stones < price:
        return false
    gs.spirit_stones -= price
    get_node("/root/InventoryManager").add_item(item_id, count)
    return true

func sell(item_id, shop_id, count=1):
    var inv = get_node("/root/InventoryManager")
    if not inv.has_item(item_id, count):
        return false
    var price = int(get_price(item_id, shop_id) * 0.6) * count
    if not inv.remove_item(item_id, count):
        return false
    get_node("/root/GameState").spirit_stones += price
    return true
