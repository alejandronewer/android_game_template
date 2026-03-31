extends Node

signal boot_step_changed(step_name: String)
signal boot_completed()
signal boot_failed(reason: String)

signal local_save_loaded(success: bool)
signal local_save_saved(success: bool)

signal play_games_sign_in_started()
signal play_games_sign_in_success(player_id: String, player_name: String)
signal play_games_sign_in_failed(reason: String)
signal play_games_achievements_ui_requested()
signal play_games_achievement_unlocked(achievement_id: String)

signal cloud_save_downloaded(success: bool, data: Dictionary)
signal cloud_save_uploaded(success: bool)
signal cloud_save_conflict_detected(local_ts: int, cloud_ts: int)

signal billing_initialized(success: bool)
signal billing_purchase_restored(product_id: String)
signal billing_purchase_completed(product_id: String)
signal billing_purchase_failed(product_id: String, reason: String)

signal ads_state_changed(ads_enabled: bool)

signal gameplay_event(event_name: String, payload: Dictionary)
