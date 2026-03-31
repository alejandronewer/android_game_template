extends Node

const ACH_TUTORIAL_COMPLETE := "ach_tutorial_complete"
const ACH_FIRST_HIT := "ach_first_hit"
const ACH_10_HITS := "ach_10_hits"

var _local_counters := {
	"hits_total": 0
}

func _ready() -> void:
	EventBus.gameplay_event.connect(_on_gameplay_event)

func _on_gameplay_event(event_name: String, payload: Dictionary) -> void:
	match event_name:
		"TUTORIAL_COMPLETED":
			_unlock_once(ACH_TUTORIAL_COMPLETE)
		"BAT_HIT_SUCCESS":
			_local_counters["hits_total"] += 1
			_unlock_once(ACH_FIRST_HIT)

			if _local_counters["hits_total"] >= 10:
				_unlock_once(ACH_10_HITS)

func _unlock_once(achievement_id: String) -> void:
	var save := AppState.current_save_data.duplicate(true)
	var flags: Dictionary = save.get("achievements_local_flags", {})

	if flags.get(achievement_id, false):
		return

	flags[achievement_id] = true
	save["achievements_local_flags"] = flags
	SaveManager.save_local_save(save)

	if AppState.is_play_games_signed_in:
		PlayGamesManager.unlock_achievement(achievement_id)
