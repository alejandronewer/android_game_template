extends Node

const PRODUCT_REMOVE_ADS := "remove_ads"
const CLOUD_SLOT_MAIN := "main_profile"

var is_boot_completed: bool = false
var is_play_games_signed_in: bool = false
var play_games_player_id: String = ""
var play_games_player_name: String = ""

var is_billing_ready: bool = false
var is_remove_ads_owned: bool = false

var is_cloud_save_available: bool = false
var has_pending_cloud_sync: bool = false

var current_save_data: Dictionary = {}
var local_save_loaded: bool = false

func reset_session_flags() -> void:
	is_boot_completed = false
	is_play_games_signed_in = false
	play_games_player_id = ""
	play_games_player_name = ""
	is_billing_ready = false
	is_cloud_save_available = false
	has_pending_cloud_sync = false

func set_current_save(data: Dictionary) -> void:
	current_save_data = data
	local_save_loaded = true

func mark_cloud_sync_pending() -> void:
	has_pending_cloud_sync = true

func clear_cloud_sync_pending() -> void:
	has_pending_cloud_sync = false

func set_remove_ads_owned(value: bool) -> void:
	if is_remove_ads_owned == value:
		return
	is_remove_ads_owned = value
	EventBus.ads_state_changed.emit(not is_remove_ads_owned)
