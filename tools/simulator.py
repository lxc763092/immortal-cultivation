#!/usr/bin/env python3
"""修仙模拟器数值模拟器 - 战斗/经济平衡测试"""

import random
import json

# === 战斗模拟 ===
def simulate_battle(player_hp, player_mp, enemy_hp, enemy_atk, enemy_def, strategy="balanced"):
    """模拟一场战斗，返回 (胜负, 回合数, 剩余HP)"""
    hp, mp = player_hp, player_mp
    e_hp = enemy_hp
    turns = 0
    while hp > 0 and e_hp > 0 and turns < 50:
        turns += 1
        # 玩家回合
        if strategy == "spirit" and mp >= 10:
            dmg = max(1, 15 * 2 - enemy_def)
            mp -= 10
        elif strategy == "blood" and hp > 5:
            dmg = max(1, int(15 * 2.5) - enemy_def)
            hp -= 5
        else:
            dmg = max(1, 15 - enemy_def)
        e_hp -= dmg
        if e_hp <= 0:
            return ("win", turns, hp)
        # 敌人回合
        dmg = max(1, enemy_atk - 5)
        hp -= dmg
    if hp <= 0:
        return ("lose", turns, 0)
    return ("draw", turns, hp)

# === 经济模拟 ===
def simulate_economy(days=30, start_stones=1000):
    """模拟经济系统运行"""
    stones = start_stones
    materials = {"spirit_herb": 0, "moon_flower": 0}
    prices = {"spirit_herb": 5, "moon_flower": 15}
    history = []
    for day in range(1, days + 1):
        # 价格波动
        for mat in prices:
            prices[mat] = max(1, prices[mat] + random.randint(-2, 2))
        # 购买材料
        if stones >= 50 and random.random() < 0.3:
            qty = min(5, stones // prices["spirit_herb"])
            stones -= qty * prices["spirit_herb"]
            materials["spirit_herb"] += qty
        # 炼丹卖药
        if materials["spirit_herb"] >= 3 and random.random() < 0.4:
            materials["spirit_herb"] -= 3
            sell_price = random.randint(25, 40)
            stones += sell_price
        history.append({"day": day, "stones": stones, "materials": dict(materials), "prices": dict(prices)})
    return history

# === 运行测试 ===
if __name__ == "__main__":
    print("=== 战斗模拟 ===")
    strategies = ["balanced", "spirit", "blood"]
    for strat in strategies:
        wins = 0
        for _ in range(1000):
            result = simulate_battle(100, 50, 80, 15, 8, strat)
            if result[0] == "win":
                wins += 1
        print(f"策略 {strat}: 胜率 {wins/10:.1f}%")

    print("\n=== 经济模拟 (30天) ===")
    hist = simulate_economy(30, 1000)
    print(f"起始: 1000 灵石")
    print(f"30天后: {hist[-1]['stones']} 灵石")
    print(f"最终材料: {hist[-1]['materials']}")
    print(f"价格范围: spirit_herb {min(h['prices']['spirit_herb'] for h in hist)}-{max(h['prices']['spirit_herb'] for h in hist)}")
