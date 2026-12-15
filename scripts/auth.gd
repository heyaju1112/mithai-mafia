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

# Called only with an ID token obtained from native Google account selection.
func authenticate_google(google_id_token: String) -> Dictionary:
	if google_id_token.is_empty():
		return {"error": "Google sign-in was cancelled"}
	var result := await request_auth("signInWithIdp", {"postBody": "id_token=" + google_id_token.uri_encode() + "&providerId=google.com", "requestUri": "http://localhost", "returnSecureToken": true, "returnIdpCredential": true})
	if result.has("idToken"):
		id_token = str(result["idToken"])
		uid = str(result["localId"])
		email = str(result.get("email", ""))
		return {"ok": true}
	return {"error": result.get("error", "Google authentication failed")}

func sign_out() -> void:
	id_token = ""
	uid = ""
	email = ""
