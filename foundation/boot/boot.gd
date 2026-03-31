extends Node

var _signal_wait_done: bool = false

func _ready() -> void:
	await _boot_sequence()

func _boot_sequence() -> void:
	print("BOOT: load_local_save")
	EventBus.boot_step_changed.emit("load_local_save")
	SaveManager.load_local_save()

	print("BOOT: init_billing")
	EventBus.boot_step_changed.emit("init_billing")
	BillingManager.initialize_billing()

	print("BOOT: restore_purchases")
	EventBus.boot_step_changed.emit("restore_purchases")
	BillingManager.restore_purchases_on_boot()

	print("BOOT: play_games_sign_in")
	EventBus.boot_step_changed.emit("play_games_sign_in")
	await _try_play_games_sign_in()

	print("BOOT: sign_in terminado")

	if AppState.is_play_games_signed_in:
		print("BOOT: cloud_download")
		EventBus.boot_step_changed.emit("cloud_download")
		await _try_cloud_sync()

	print("BOOT: boot_completed")
	AppState.is_boot_completed = true
	EventBus.boot_completed.emit()

	print("BOOT: go_to_main_menu")
	_go_to_splash()

func _try_play_games_sign_in() -> void:
	_signal_wait_done = false

	if not EventBus.play_games_sign_in_success.is_connected(_on_play_games_sign_in_success):
		EventBus.play_games_sign_in_success.connect(_on_play_games_sign_in_success)

	if not EventBus.play_games_sign_in_failed.is_connected(_on_play_games_sign_in_failed):
		EventBus.play_games_sign_in_failed.connect(_on_play_games_sign_in_failed)

	PlayGamesManager.sign_in()

	while not _signal_wait_done:
		await get_tree().process_frame

func _try_cloud_sync() -> void:
	CloudSaveManager.download_main_profile()

	var result = await EventBus.cloud_save_downloaded
	var success: bool = result[0]
	var cloud_data: Dictionary = result[1]

	print("BOOT: cloud callback success=", success)

	if not success:
		return

	if not cloud_data.is_empty():
		CloudSaveManager.resolve_conflict(AppState.current_save_data, cloud_data)
	elif AppState.has_pending_cloud_sync:
		await CloudSaveManager.upload_main_profile()

func _on_play_games_sign_in_success(_player_id: String, _player_name: String) -> void:
	print("BOOT: sign_in_success")
	_signal_wait_done = true

func _on_play_games_sign_in_failed(_reason: String) -> void:
	print("BOOT: sign_in_failed: ", _reason)
	_signal_wait_done = true

func _go_to_splash() -> void:
	var path := "res://scenes/splash/Splash.tscn"
	print("BOOT: trying scene -> ", path)

	if not ResourceLoader.exists(path):
		push_error("BOOT: No existe la escena destino: " + path)
		return

	var err := get_tree().change_scene_to_file(path)
	print("BOOT: change_scene result = ", err)
