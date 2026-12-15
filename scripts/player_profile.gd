extends RefCounted

const SAVE_PATH := "user://player_profile.cfg"
var guest_id := ""
var username := ""
var avatar := 0

func load_state() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		guest_id = str(config.get_value("player", "id", ""))
		username = str(config.get_value("player", "username", ""))
		avatar = clampi(int(config.get_value("player", "avatar", 0)), 0, 5)
	if guest_id.is_empty():
		guest_id = Crypto.new().generate_random_bytes(16).hex_encode()
	if not valid_name(username):
		username = "Guest_" + guest_id.substr(0, 10)
	save_state()

func valid_name(value: String) -> bool:
	var regex := RegEx.new()
	regex.compile("^[A-Za-z0-9_]{3,20}$")
	return regex.search(value) != null

func save_state() -> bool:
	var config := ConfigFile.new()
	config.set_value("player", "id", guest_id)
	config.set_value("player", "username", username)
	config.set_value("player", "avatar", avatar)
	return config.save(SAVE_PATH) == OK

func update_profile(value: String, icon_index: int) -> bool:
	if not valid_name(value) or icon_index < 0 or icon_index > 5:
		return false
	var old_name := username
	var old_avatar := avatar
	username = value
	avatar = icon_index
	if save_state():
		return true
	username = old_name
	avatar = old_avatar
	return false
