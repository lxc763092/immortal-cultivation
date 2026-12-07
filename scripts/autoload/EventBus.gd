extends Node

# 全局事件总线

signal encounter_triggered(encounter)
signal battle_started(enemy_id)
signal battle_ended(result)
signal item_acquired(item_id, count)
signal realm_breakthrough(success)
signal identity_changed(new_level)
signal morality_changed(new_value)
