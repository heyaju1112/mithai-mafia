extends Node

# Public Firebase web API key, not a service account credential.
var api_key := ""
var id_token := ""
var uid := ""
var email := ""
var busy := false

func configured() -> bool:
	return not api_key.is_empty()

func request_auth(method: String, payload: Dictionary) -> Dictionary:
	if busy or not configured():
		return {"error": "Authentication not configured or busy"}
	busy = true
	var http := HTTPRequest.new()
	add_child(http)
	http.timeout = 20.0
	var url := "https://identitytoolkit.googleapis.com/v1/accounts:" + method + "?key=" + api_key.uri_encode()
	var err := http.request(url, PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		http.queue_free()
		busy = false
		return {"error": "Network request failed"}
	var response: Array = await http.request_completed
	http.queue_free()
	busy = false
	if response[0] != HTTPRequest.RESULT_SUCCESS:
		return {"error": "Network unavailable"}
	var bytes: PackedByteArray = response[3]
	var parsed = JSON.parse_string(bytes.get_string_from_utf8())
	if response[1] != 200 or not parsed is Dictionary:
		return {"error": "Request unsuccessful. Check your details and try again."}
	return parsed

func authenticate(address: String, password: String, register: bool) -> Dictionary:
	var result := await request_auth("signUp" if register else "signInWithPassword", {"email": address, "password": password, "returnSecureToken": true})
	if result.has("idToken"):
		id_token = str(result["idToken"])
		uid = str(result["localId"])
		email = str(result.get("email", address))
		return {"ok": true}
	return {"error": result.get("error", "Authentication failed")}

func reset_password(address: String) -> Dictionary:
	return await request_auth("sendOobCode", {"requestType": "PASSWORD_RESET", "email": address})

func sign_out() -> void:
	id_token = ""
	uid = ""
	email = ""
