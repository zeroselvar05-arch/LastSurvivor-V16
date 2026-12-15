extends Node
## Versioned offline save service. Keeps the existing quest save compatible.
## All writes stay in user:// and require no account or network connection.

const SAVE_PATH := "user://last_survivor_save.cfg"
const CURRENT_SCHEMA_VERSION := 3
const QUEST_SECTION := "quests"
const META_SECTION := "meta"

var _data := ConfigFile.new()
var _loaded := false

func _ready() -> void:
    _load_or_migrate()

func _load_or_migrate() -> void:
    var error := _data.load(SAVE_PATH)
    if error != OK and error != ERR_FILE_NOT_FOUND:
        push_error("SaveService: could not read save file (error %s)." % error)
        _data = ConfigFile.new()
    # Existing prototype saves had quest keys but no schema marker. Preserve
    # their progress and migrate them to the current schema instead of resetting the player.
    var old_version := int(_data.get_value(META_SECTION, "schema_version", 0))
    if old_version > CURRENT_SCHEMA_VERSION:
        push_warning("SaveService: save was created by a newer game version.")
        _loaded = true
        return
    if old_version < CURRENT_SCHEMA_VERSION:
        _data.set_value(META_SECTION, "schema_version", CURRENT_SCHEMA_VERSION)
        _data.set_value(META_SECTION, "updated_unix", int(Time.get_unix_time_from_system()))
        _write()
    _loaded = true

func get_quest_stage(quest_id: String, default_stage: int = 0, max_stage: int = 999) -> int:
    if not _loaded:
        _load_or_migrate()
    return clampi(int(_data.get_value(QUEST_SECTION, quest_id, default_stage)), 0, max_stage)

func set_quest_stage(quest_id: String, stage: int) -> bool:
    if not _loaded:
        _load_or_migrate()
    _data.set_value(QUEST_SECTION, quest_id, maxi(stage, 0))
    _data.set_value(META_SECTION, "schema_version", CURRENT_SCHEMA_VERSION)
    _data.set_value(META_SECTION, "updated_unix", int(Time.get_unix_time_from_system()))
    return _write()

func get_item_count(item_id: String) -> int:
    if not _loaded:
        _load_or_migrate()
    return maxi(int(_data.get_value("inventory", item_id, 0)), 0)

func add_item(item_id: String, amount: int = 1) -> bool:
    if item_id.strip_edges().is_empty() or amount <= 0:
        return false
    if not _loaded:
        _load_or_migrate()
    var previous_count := get_item_count(item_id)
    _data.set_value("inventory", item_id, previous_count + amount)
    _data.set_value(META_SECTION, "updated_unix", int(Time.get_unix_time_from_system()))
    if _write():
        return true
    _data.set_value("inventory", item_id, previous_count)
    return false

func has_saved_progress() -> bool:
    if not _loaded:
        _load_or_migrate()
    return bool(_data.get_value("player", "has_checkpoint", false)) \
        or int(_data.get_value(QUEST_SECTION, "echoes_of_the_forgotten", 0)) > 0 \
        or int(_data.get_value("inventory", "memory_shard", 0)) > 0 \
        or get_flag("waystone_east") or get_flag("waystone_north") or get_flag("waystone_west")

func get_flag(flag_id: String, default_value: bool = false) -> bool:
    if not _loaded:
        _load_or_migrate()
    return bool(_data.get_value("flags", flag_id, default_value))

func set_flag(flag_id: String, value: bool) -> bool:
    if flag_id.strip_edges().is_empty():
        return false
    if not _loaded:
        _load_or_migrate()
    _data.set_value("flags", flag_id, value)
    _data.set_value(META_SECTION, "schema_version", CURRENT_SCHEMA_VERSION)
    _data.set_value(META_SECTION, "updated_unix", int(Time.get_unix_time_from_system()))
    return _write()

func get_player_checkpoint() -> Dictionary:
    if not _loaded:
        _load_or_migrate()
    if not bool(_data.get_value("player", "has_checkpoint", false)):
        return {}
    return {
        "position": _data.get_value("player", "position", Vector3.ZERO),
        "yaw": float(_data.get_value("player", "yaw", 0.0)),
        "pitch": float(_data.get_value("player", "pitch", -0.12))
    }

func save_player_checkpoint(position: Vector3, yaw: float, pitch: float) -> bool:
    if not _loaded:
        _load_or_migrate()
    _data.set_value("player", "has_checkpoint", true)
    _data.set_value("player", "position", position)
    _data.set_value("player", "yaw", yaw)
    _data.set_value("player", "pitch", pitch)
    _data.set_value(META_SECTION, "schema_version", CURRENT_SCHEMA_VERSION)
    _data.set_value(META_SECTION, "updated_unix", int(Time.get_unix_time_from_system()))
    return _write()

func _write() -> bool:
    var error := _data.save(SAVE_PATH)
    if error != OK:
        push_error("SaveService: could not write save file (error %s)." % error)
        return false
    return true
