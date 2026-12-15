extends Node
## First complete Nexus exploration quest with three persistent waystone objectives.

signal objective_changed(text: String)
signal quest_completed

const QUEST_ID := "echoes_of_the_forgotten"
const FINAL_STAGE := 3
const WAYSTONE_IDS := ["east", "north", "west"]
var stage: int = 0

func _ready() -> void:
    stage = SaveService.get_quest_stage(QUEST_ID, 0, FINAL_STAGE)
    if stage == 1 and get_activated_waystone_count() >= WAYSTONE_IDS.size():
        advance_quest()
    else:
        objective_changed.emit(get_objective())
    if stage >= FINAL_STAGE:
        quest_completed.emit()

func get_activated_waystone_count() -> int:
    var count := 0
    for waystone_id in WAYSTONE_IDS:
        if SaveService.get_flag("waystone_" + waystone_id):
            count += 1
    return count

func get_objective() -> String:
    match stage:
        0:
            return "ECHOES OF THE FORGOTTEN\nFind the ancient relic."
        1:
            return "ECHOES OF THE FORGOTTEN\nAwaken the Nexus waystones: %d / %d" % [get_activated_waystone_count(), WAYSTONE_IDS.size()]
        2:
            return "ECHOES OF THE FORGOTTEN\nReach the awakened Nexus gate."
        _:
            return "ECHOES OF THE FORGOTTEN\nQuest complete — the Nexus has awakened."

func refresh_objective() -> void:
    objective_changed.emit(get_objective())

func advance_quest() -> void:
    if stage >= FINAL_STAGE:
        return
    var next_stage := mini(stage + 1, FINAL_STAGE)
    if not SaveService.set_quest_stage(QUEST_ID, next_stage):
        return
    stage = next_stage
    objective_changed.emit(get_objective())
    if stage == FINAL_STAGE:
        quest_completed.emit()
