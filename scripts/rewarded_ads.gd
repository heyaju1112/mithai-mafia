extends Node
## Android-only bridge. No simulated reward fallback on other platforms.
signal completed(token: String, earned: bool, status: String)
var bridge: Object

func _ready() -> void:
	if OS.has_feature("android") and Engine.has_singleton("MittaiRewardedAds"):
		bridge = Engine.get_singleton("MittaiRewardedAds")
		bridge.rewarded_result.connect(_on_result)

func available() -> bool:
	return is_instance_valid(bridge)

func prepare() -> void:
	if available():
		bridge.prepare_rewarded()

func request(token: String) -> bool:
	if not available():
		return false
	bridge.show_rewarded(token)
	return true

func cancel(token: String) -> void:
	if available():
		bridge.cancel_rewarded(token)

func _on_result(token: String, earned: bool, status: String) -> void:
	completed.emit(token, earned, status)
