extends Node
## First-quest progression backed by the versioned offline SaveService.

signal objective_changed(text: String)
signal quest_completed

const QUEST_ID := "echoes_of_the_forgotten"
const FINAL_STAGE := 2
var stage: int = 0

func _ready() -> void:
    stage = SaveService.get_quest_stage(QUEST_ID, 0, FINAL_STAGE)
    objective_changed.emit(get_objective())
    if stage >= FINAL_STAGE:
        quest_completed.emit()

func get_objective() -> String:
    match stage:
        0:
            return "ECHOES OF THE FORGOTTEN\nFind the ancient relic."
        1:
            return "ECHOES OF THE FORGOTTEN\nReach the sealed Nexus gate."
        _:
            return "ECHOES OF THE FORGOTTEN\nQuest complete — the Nexus has awakened."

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
