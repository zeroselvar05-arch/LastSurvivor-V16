extends Node
## Persistent first-quest state for the offline-first prototype.

signal objective_changed(text: String)
signal quest_completed

const SAVE_PATH := "user://last_survivor_save.cfg"
const QUEST_ID := "echoes_of_the_forgotten"
var stage: int = 0

func _ready() -> void:
    _load_progress()
    objective_changed.emit(get_objective())

func get_objective() -> String:
    match stage:
        0:
            return "ECHOES OF THE FORGOTTEN\nFind the ancient relic."
        1:
            return "ECHOES OF THE FORGOTTEN\nReach the sealed Nexus gate."
        _:
            return "ECHOES OF THE FORGOTTEN\nQuest complete — the Nexus has awakened."

func advance_quest() -> void:
    if stage >= 2:
        return
    stage += 1
    _save_progress()
    objective_changed.emit(get_objective())
    if stage == 2:
        quest_completed.emit()

func _load_progress() -> void:
    var config := ConfigFile.new()
    var error := config.load(SAVE_PATH)
    if error == OK:
        stage = clampi(int(config.get_value("quests", QUEST_ID, 0)), 0, 2)

func _save_progress() -> void:
    var config := ConfigFile.new()
    config.set_value("quests", QUEST_ID, stage)
    config.save(SAVE_PATH)
