extends Node

# NPC 对话管理器

signal dialogue_started(npc_id)
signal dialogue_ended()
signal choice_made(choice_id)
signal npc_relationship_changed(npc_id, delta)

# NPC 数据库
var npcs = {
    "master_zhang": {
        "name": "张道长",
        "title": "青云宗长老",
        "relationship": 50,
        "dialogues": {
            "greeting": {
                "text": " young one, you have potential. Would you like to learn the basics of cultivation?",
                "choices": [
                    {"id": "learn", "text": "Yes, please teach me.", "next": "teach"},
                    {"id": "decline", "text": "Not now, thank you.", "next": "end"}
                ]
            },
            "teach": {
                "text": "Good. First, understand the balance between spiritual energy and blood energy. They are mutually exclusive.",
                "choices": [
                    {"id": "understand", "text": "I understand.", "next": "reward", "rel_delta": 5},
                    {"id": "question", "text": "What happens if I mix them?", "next": "warning"}
                ]
            },
            "warning": {
                "text": "Mixing them will cause internal conflict and may damage your cultivation base. Choose wisely.",
                "choices": [
                    {"id": "acknowledge", "text": "I will be careful.", "next": "end", "rel_delta": 3}
                ]
            },
            "reward": {
                "text": "Here is a basic cultivation manual. Practice diligently.",
                "choices": [
                    {"id": "thanks", "text": "Thank you, master.", "next": "end", "rel_delta": 10, "reward": {"item": "basic_manual", "count": 1}}
                ]
            }
        },
        "default_dialogue": "greeting"
    },
    "merchant_li": {
        "name": "李商",
        "title": "云游商人",
        "relationship": 30,
        "dialogues": {
            "greeting": {
                "text": "Welcome, traveler! I have rare materials from across the three realms. Interested?",
                "choices": [
                    {"id": "buy", "text": "Show me your goods.", "next": "shop"},
                    {"id": "sell", "text": "I have items to sell.", "next": "sell_menu"},
                    {"id": "leave", "text": "Just browsing.", "next": "end"}
                ]
            },
            "shop": {
                "text": "Here are my wares: Spirit Herbs, Moon Flowers, Dragon Blood...",
                "choices": [
                    {"id": "buy_herb", "text": "Buy Spirit Herb (50 spirit stones)", "next": "end", "cost": 50, "gain": {"spirit_herb": 5}},
                    {"id": "leave", "text": "Maybe later.", "next": "end"}
                ]
            },
            "sell_menu": {
                "text": "What would you like to sell?",
                "choices": [
                    {"id": "sell_pill", "text": "Sell Healing Pill (30 spirit stones)", "next": "end", "gain_cost": 30, "lose": {"healing_pill": 1}},
                    {"id": "leave", "text": "Nothing today.", "next": "end"}
                ]
            }
        },
        "default_dialogue": "greeting"
    },
    "wandering_sword": {
        "name": "孤狼剑客",
        "title": "独行侠",
        "relationship": 0,
        "dialogues": {
            "greeting": {
                "text": "You dare approach me? State your business.",
                "choices": [
                    {"id": "challenge", "text": "I challenge you to a duel!", "next": "battle", "rel_delta": -5},
                    {"id": "respect", "text": "I mean no harm. I admire your skill.", "next": "respect_reply", "rel_delta": 5},
                    {"id": "leave", "text": "My apologies, I'll go.", "next": "end"}
                ]
            },
            "respect_reply": {
                "text": "Hmph. You have courage. Perhaps we can talk another time.",
                "choices": [
                    {"id": "thanks", "text": "Thank you.", "next": "end", "rel_delta": 3}
                ]
            },
            "battle": {
                "text": "Then let's see what you're made of!",
                "choices": [
                    {"id": "fight", "text": "Fight!", "next": "end", "trigger_battle": true}
                ]
            }
        },
        "default_dialogue": "greeting"
    }
}

var current_npc = ""
var current_dialogue_id = ""
var dialogue_history = []

func start_dialogue(npc_id):
    if not (npc_id in npcs):
        return false
    current_npc = npc_id
    current_dialogue_id = npcs[npc_id]["default_dialogue"]
    dialogue_history.clear()
    emit_signal("dialogue_started", npc_id)
    return true

func get_current_text():
    if current_npc == "" or current_dialogue_id == "":
        return ""
    return npcs[current_npc]["dialogues"][current_dialogue_id]["text"]

func get_current_choices():
    if current_npc == "" or current_dialogue_id == "":
        return []
    return npcs[current_npc]["dialogues"][current_dialogue_id].get("choices", [])

func make_choice(choice_id):
    var choices = get_current_choices()
    var selected = null
    for c in choices:
        if c["id"] == choice_id:
            selected = c
            break
    if selected == null:
        return false
    
    # 处理关系变化
    if selected.has("rel_delta"):
        change_relationship(current_npc, selected["rel_delta"])
    
    # 处理奖励
    if selected.has("reward"):
        _give_reward(selected["reward"])
    
    # 处理战斗触发
    if selected.has("trigger_battle"):
        _trigger_battle(current_npc)
    
    emit_signal("choice_made", choice_id)
    dialogue_history.append({"npc": current_npc, "choice": choice_id})
    
    # 跳转到下一个对话
    var next_id = selected.get("next", "end")
    if next_id == "end":
        end_dialogue()
    else:
        current_dialogue_id = next_id
    
    return true

func change_relationship(npc_id, delta):
    if npc_id in npcs:
        npcs[npc_id]["relationship"] = clamp(npcs[npc_id]["relationship"] + delta, -100, 100)
        emit_signal("npc_relationship_changed", npc_id, delta)

func get_relationship(npc_id):
    if npc_id in npcs:
        return npcs[npc_id]["relationship"]
    return 0

func end_dialogue():
    current_npc = ""
    current_dialogue_id = ""
    emit_signal("dialogue_ended")

func _give_reward(reward):
    # 通过 GameState 或 InventoryManager 处理
    pass

func _trigger_battle(npc_id):
    # 通过 CombatManager 处理
    pass

func get_npc_list():
    var result = []
    for nid in npcs:
        result.append({
            "id": nid,
            "name": npcs[nid]["name"],
            "title": npcs[nid]["title"],
            "relationship": npcs[nid]["relationship"]
        })
    return result
