extends Node

var ads_enabled: bool = true

func _ready() -> void:
	EventBus.ads_state_changed.connect(_on_ads_state_changed)
	_refresh_state()

func _refresh_state() -> void:
	ads_enabled = not AppState.is_remove_ads_owned

func _on_ads_state_changed(enabled: bool) -> void:
	ads_enabled = enabled

func should_show_ads() -> bool:
	return ads_enabled

func can_show_rewarded_ads() -> bool:
	# Si luego quieres rewarded, aquí puedes dejarlo separado
	return ads_enabled
