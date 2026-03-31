extends Node

var plugin_singleton_name := "GodotGooglePlayBilling"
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

func initialize_billing() -> void:
	if not _is_initialized:
		AppState.is_billing_ready = false
		EventBus.billing_initialized.emit(false)
		return

	# TODO: conexión real con billing service
	AppState.is_billing_ready = true
	EventBus.billing_initialized.emit(true)

func restore_purchases_on_boot() -> void:
	if not AppState.is_billing_ready:
		return

	# TODO: query purchases real
	# Stub: usa cache local si todavía no está integrado
	var cached := bool(AppState.current_save_data.get("ads_removed_cached", false))
	AppState.set_remove_ads_owned(cached)

	if cached:
		EventBus.billing_purchase_restored.emit(AppState.PRODUCT_REMOVE_ADS)

func purchase_remove_ads() -> void:
	if not AppState.is_billing_ready:
		EventBus.billing_purchase_failed.emit(AppState.PRODUCT_REMOVE_ADS, "Billing no inicializado")
		return

	# TODO: lanzar purchase flow real
	await get_tree().create_timer(0.5).timeout
	_on_purchase_completed(AppState.PRODUCT_REMOVE_ADS)

func _on_purchase_completed(product_id: String) -> void:
	if product_id == AppState.PRODUCT_REMOVE_ADS:
		AppState.set_remove_ads_owned(true)

		var data := AppState.current_save_data.duplicate(true)
		data["ads_removed_cached"] = true
		SaveManager.save_local_save(data)

	EventBus.billing_purchase_completed.emit(product_id)

func _on_purchase_failed(product_id: String, reason: String) -> void:
	EventBus.billing_purchase_failed.emit(product_id, reason)
