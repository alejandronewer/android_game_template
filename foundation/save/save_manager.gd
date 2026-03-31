extends Node

const SAVE_PATH := "user://save_main.json"
const SAVE_SCHEMA_VERSION := 1

func _ready() -> void:
	pass

func get_default_save() -> Dictionary:
	return {
		"schema_version": SAVE_SCHEMA_VERSION,
		"updated_at_unix": Time.get_unix_time_from_system(),
		"player_id": "",
		"profile_name": "",
		"currency_soft": 0,
		"ads_removed_cached": false,
		"career": {
			"tutorial_done": false,
			"chapter": 1,
			"stage": 1
		},
		"batting": {
			"xp": 0,
			"level": 1
		},
		"pitching": {
			"unlocked": false,
			"xp": 0,
			"level": 1
		},
		"achievements_local_flags": {},
		"settings": {
			"sfx": 1.0,
			"music": 1.0
		}
	}

func load_local_save() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		var fresh := get_default_save()
		AppState.set_current_save(fresh)
		EventBus.local_save_loaded.emit(true)
		return fresh

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		var fallback := get_default_save()
		AppState.set_current_save(fallback)
		EventBus.local_save_loaded.emit(false)
		return fallback

	var raw_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var parse_result := json.parse(raw_text)

	if parse_result != OK or typeof(json.data) != TYPE_DICTIONARY:
		var recovered := get_default_save()
		AppState.set_current_save(recovered)
		EventBus.local_save_loaded.emit(false)
		return recovered

	var data: Dictionary = json.data
	data = migrate_save_if_needed(data)
	AppState.set_current_save(data)
	EventBus.local_save_loaded.emit(true)
	return data

func save_local_save(data: Dictionary) -> bool:
	data["updated_at_unix"] = Time.get_unix_time_from_system()

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		EventBus.local_save_saved.emit(false)
		return false

	file.store_string(JSON.stringify(data, "\t"))
	file.close()

	AppState.set_current_save(data)
	EventBus.local_save_saved.emit(true)
	return true

func migrate_save_if_needed(data: Dictionary) -> Dictionary:
	var version := int(data.get("schema_version", 0))

	if version < 1:
		var base := get_default_save()
		base.merge(data, true)
		base["schema_version"] = 1
		data = base

	return data

func update_value(path: Array[String], value: Variant) -> void:
	var data := AppState.current_save_data.duplicate(true)
	var ref := data

	for i in range(path.size() - 1):
		var key := path[i]
		if not ref.has(key) or typeof(ref[key]) != TYPE_DICTIONARY:
			ref[key] = {}
		ref = ref[key]

	ref[path[-1]] = value
	save_local_save(data)
	AppState.mark_cloud_sync_pending()

func get_value(path: Array[String], default_value: Variant = null) -> Variant:
	var ref: Variant = AppState.current_save_data
	for key in path:
		if typeof(ref) != TYPE_DICTIONARY or not ref.has(key):
			return default_value
		ref = ref[key]
	return ref
