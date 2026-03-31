extends Node

var plugin_singleton_name := "GodotPlayGamesServices"
var _plugin: Object = null
var _is_initialized: bool = false

func _ready() -> void:
	_resolve_plugin()

func _resolve_plugin() -> void:
	if Engine.has_singleton(plugin_singleton_name):
		_plugin = Engine.get_singleton(plugin_singleton_name)
		_is_initialized = true
	else:
		_plugin = null
		_is_initialized = false

func is_available() -> bool:
	return _is_initialized and _plugin != null

func sign_in() -> void:
	EventBus.play_games_sign_in_started.emit()

	if not is_available():
		# Stub temporal para desarrollo
		await get_tree().create_timer(0.3).timeout
		AppState.is_play_games_signed_in = false
		EventBus.play_games_sign_in_failed.emit("Play Games plugin no disponible")
		return

	# TODO: reemplazar con llamadas reales del plugin
	# Ejemplo conceptual:
	# _plugin.sign_in()
	# y conectar callbacks nativos -> _on_sign_in_success / _on_sign_in_failed

func _on_sign_in_success(player_id: String, player_name: String) -> void:
	AppState.is_play_games_signed_in = true
	AppState.play_games_player_id = player_id
	AppState.play_games_player_name = player_name
	AppState.is_cloud_save_available = true
	EventBus.play_games_sign_in_success.emit(player_id, player_name)

func _on_sign_in_failed(reason: String) -> void:
	AppState.is_play_games_signed_in = false
	AppState.play_games_player_id = ""
	AppState.play_games_player_name = ""
	AppState.is_cloud_save_available = false
	EventBus.play_games_sign_in_failed.emit(reason)

func show_achievements_ui() -> void:
	if not is_available() or not AppState.is_play_games_signed_in:
		return

	EventBus.play_games_achievements_ui_requested.emit()
	# TODO plugin real:
	# _plugin.show_achievements()

func unlock_achievement(achievement_id: String) -> void:
	if not is_available() or not AppState.is_play_games_signed_in:
		return

	# TODO plugin real:
	# _plugin.unlock_achievement(achievement_id)
	EventBus.play_games_achievement_unlocked.emit(achievement_id)

func increment_achievement(achievement_id: String, steps: int) -> void:
	if not is_available() or not AppState.is_play_games_signed_in:
		return

	# TODO plugin real:
	# _plugin.increment_achievement(achievement_id, steps)
