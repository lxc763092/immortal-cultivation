extends Reference

var shop_prices = {}
var price_fluctuation = {}

func _init():
    load_economy_data()

func load_economy_data():
    var file = FileAccess.open("res://data/economy.json", FileAccess.READ)
    if file:
        var json = JSON.new()
        var err = json.parse(file.get_as_text())
        if err == OK:
            shop_prices = json.data.get("shops", {})
            price_fluctuation = json.data.get("price_fluctuation", {})
        file.close()

func get_price(item_id, shop_id):
    var base = shop_prices.get(shop_id, {}).get("items", {}).get(item_id, {}).get("price", 0)
    var fluct = price_fluctuation.get(item_id, {})
    if not fluct.empty():
        var min_p = fluct.get("min", base)
        var max_p = fluct.get("max", base)
        var vol = fluct.get("volatility", 0.0)
        var random_factor = 1.0 + (randf() - 0.5) * vol * 2
        base = int(base * random_factor)
        base = clamp(base, min_p, max_p)
    return base

func get_shop_stock(item_id, shop_id):
    return shop_prices.get(shop_id, {}).get("items", {}).get(item_id, {}).get("stock", 0)
