extends Node

func download_main_profile() -> void:
	if not AppState.is_play_games_signed_in:
		EventBus.cloud_save_downloaded.emit(false, {})
		return

	# TODO: integrar con Saved Games real
	# Stub: simula que no hay cloud todavía
	await get_tree().create_timer(0.2).timeout
	EventBus.cloud_save_downloaded.emit(false, {})

func upload_main_profile() -> void:
	if not AppState.is_play_games_signed_in:
		return

	var data := AppState.current_save_data
	if data.is_empty():
		return

	# TODO: integrar con Saved Games real
	await get_tree().create_timer(0.2).timeout
	AppState.clear_cloud_sync_pending()
	EventBus.cloud_save_uploaded.emit(true)

func compare_local_vs_cloud(local_data: Dictionary, cloud_data: Dictionary) -> String:
	var local_ts := int(local_data.get("updated_at_unix", 0))
	var cloud_ts := int(cloud_data.get("updated_at_unix", 0))

	if cloud_data.is_empty():
		return "USE_LOCAL"

	if local_ts > cloud_ts:
		return "USE_LOCAL"

	if cloud_ts > local_ts:
		return "USE_CLOUD"

	return "SAME"

func resolve_conflict(local_data: Dictionary, cloud_data: Dictionary) -> void:
	var local_ts := int(local_data.get("updated_at_unix", 0))
	var cloud_ts := int(cloud_data.get("updated_at_unix", 0))

	EventBus.cloud_save_conflict_detected.emit(local_ts, cloud_ts)

	var decision := compare_local_vs_cloud(local_data, cloud_data)

	match decision:
		"USE_CLOUD":
			SaveManager.save_local_save(cloud_data)
		"USE_LOCAL":
			await upload_main_profile()
		"SAME":
			pass
