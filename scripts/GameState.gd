extends Node

signal state_changed
signal quest_changed
signal notice_requested(message: String)

var level: int = 1
var experience: int = 0
var max_health: int = 120
var health: int = 120
var soul: int = 100
var corruption: int = 0
var defeated_shadows: int = 0
var active_quest: int = 0
var story_flags: Dictionary = {}
var character_data: Dictionary = {}
var chapter_data: Dictionary = {}
var world_data: Dictionary = {}


func _ready() -> void:
	character_data = _read_json("res://data/characters.json")
	chapter_data = _read_json("res://data/story_chapter_01.json")
	world_data = _read_json("res://data/world_config.json")
	load_game()


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("找不到游戏配置：" + path)
		return {}
	var value = JSON.parse_string(FileAccess.get_file_as_string(path))
	return value if value is Dictionary else {}


func current_quest() -> Dictionary:
	var quests: Array = chapter_data.get("quests", [])
	if active_quest < quests.size():
		return quests[active_quest]
	return {"title": "第一章已完成", "description": "可以继续探索大衍界，或打开地图布景模式。"}


func advance_quest() -> void:
	var quests: Array = chapter_data.get("quests", [])
	if active_quest >= quests.size():
		return
	var quest: Dictionary = quests[active_quest]
	gain_experience(int(quest.get("reward_exp", 30)))
	active_quest += 1
	quest_changed.emit()
	state_changed.emit()
	save_game()


func gain_experience(amount: int) -> void:
	experience += amount
	while experience >= level * 100:
		experience -= level * 100
		level += 1
		max_health += 18
		health = max_health
		notice_requested.emit("修为突破！当前境界：练气 " + str(level) + " 层")
	state_changed.emit()


func take_damage(amount: int) -> void:
	health = max(0, health - amount)
	if health == 0:
		health = max_health
		corruption = min(100, corruption + 5)
		notice_requested.emit("噬心反噬……沈惊鸿在山道旁重新醒来。")
	state_changed.emit()


func use_resonance() -> bool:
	if soul < 8:
		notice_requested.emit("阿棠的魂体已太过虚弱，不能再强行共鸣。")
		return false
	soul -= 8
	corruption = min(100, corruption + 11)
	story_flags["used_resonance"] = true
	notice_requested.emit("剑冢共鸣：战力提升，但阿棠的影子淡了一分。")
	state_changed.emit()
	save_game()
	return true


func enemy_defeated() -> void:
	defeated_shadows += 1
	gain_experience(18)
	if active_quest == 1 and defeated_shadows >= 3:
		notice_requested.emit("渔村邪影已清除，回石桥找谢云昭。")
		advance_quest()
	state_changed.emit()


func save_game() -> void:
	var save := {
		"level": level,
		"experience": experience,
		"health": health,
		"max_health": max_health,
		"soul": soul,
		"corruption": corruption,
		"defeated_shadows": defeated_shadows,
		"active_quest": active_quest,
		"story_flags": story_flags
	}
	var file := FileAccess.open("user://jianxian_save.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save, "  "))


func load_game() -> void:
	if not FileAccess.file_exists("user://jianxian_save.json"):
		return
	var save = JSON.parse_string(FileAccess.get_file_as_string("user://jianxian_save.json"))
	if save is not Dictionary:
		return
	level = int(save.get("level", level))
	experience = int(save.get("experience", experience))
	health = int(save.get("health", health))
	max_health = int(save.get("max_health", max_health))
	soul = int(save.get("soul", soul))
	corruption = int(save.get("corruption", corruption))
	defeated_shadows = int(save.get("defeated_shadows", defeated_shadows))
	active_quest = int(save.get("active_quest", active_quest))
	story_flags = save.get("story_flags", {})
