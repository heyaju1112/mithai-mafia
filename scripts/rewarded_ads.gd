extends Node
## Android-only test-ad bridge. Production SSV rewards are server-owned.
signal progress(token: String, step: int)
signal completed(token: String, count: int, status: String)
var bridge: Object

func _ready() -> void:
	if OS.has_feature("android") and Engine.has_singleton("MittaiRewardedAds"):
		bridge = Engine.get_singleton("MittaiRewardedAds")
		bridge.rewarded_progress.connect(_on_progress)
		bridge.rewarded_result.connect(_on_result)

func available() -> bool:
	return is_instance_valid(bridge)

func prepare() -> void:
	if available():
		bridge.prepare_rewarded()

func request(token: String, start_step: int, count: int, user_id: String, session_id: String = "") -> bool:
	if not available() or start_step < 1 or count < 1 or start_step + count != 4:
		return false
	bridge.show_rewarded_bundle(token, start_step, count, user_id, session_id)
	return true

func cancel(token: String) -> void:
	if available():
		bridge.cancel_rewarded(token)

func _on_progress(token: String, step: int) -> void:
	progress.emit(token, step)

func _on_result(token: String, count: int, status: String) -> void:
	completed.emit(token, count, status)
