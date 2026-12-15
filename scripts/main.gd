extends Control

const Board = preload("res://scripts/board.gd")
const COLORS = [Color("#f5a623"), Color("#ee7733"), Color("#e6e0bd"), Color("#995033"), Color("#ec70a5"), Color("#faf4ee")]
const NAMES = ["Red Jelly", "Blue Swirl", "Green Gummy", "Motichoor Laddu", "Jalebi", "Kaju Katli"]
var board = Board.new()
const PlayerProfile = preload("res://scripts/player_profile.gd")
var player = PlayerProfile.new()
var profile_panel: CenterContainer
var username_input: LineEdit
var profile_status: Label
var profile_preview: TextureRect
var home_player: Label
var draft_avatar := 0
const AuthClient = preload("res://scripts/auth.gd")
var auth = AuthClient.new()
var account_panel: CenterContainer
var account_status: Label
var account_buttons: Array[Button] = []
const Rewards = preload("res://scripts/rewards.gd")
var rewards = Rewards.new()
var reward_labels: Array[Label] = []
var spin_panel: CenterContainer
var spin_button: Button
var spin_status: Label
var wheel: Control
var wheel_angle := 0.0
var spinning := false
var booster_label: Label
var extra_button: Button
var shuffle_button: Button
var hammer_button: Button
var hammer_armed := false
var candy_icons: Array[Texture2D] = []
var game_panel: MarginContainer
var home_panel: CenterContainer
var progress_bar: ProgressBar
var result_dialog: AcceptDialog
var map_panel: CenterContainer
var map_buttons: Array[Button] = []
var selected := -1
var level := 1
var highest := 1
var combo := 0
var pointer_start := Vector2.ZERO
var pointer_tile := -1
var next_button: Button
var level_label: Label
var clearing: Array[int] = []
var moves := 25
var score := 0
var target := 1500
var points := 10
var busy := false
var ended := false
var buttons: Array[Button] = []
var status: Label
var hint: Label

func _ready() -> void:
	player.load_state()
	add_child(auth)
	var settings := ConfigFile.new()
	if settings.load("res://backend/firebase.cfg") == OK:
		auth.api_key = str(settings.get_value("firebase", "api_key", ""))
	rewards.load_state()
	var save := ConfigFile.new()
	if save.load("user://progress.cfg") == OK:
		highest = clampi(int(save.get_value("progress", "highest", 1)), 1, 20)
	level = highest
	build_icons()
	var background := ColorRect.new()
	background.color = Color("#35194f")
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color("#389ee9"), Color("#dc83d8"), Color("#45206b")])
	gradient.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	var backdrop := GradientTexture2D.new()
	backdrop.gradient = gradient
	backdrop.fill_from = Vector2(0.5, 0.0)
	backdrop.fill_to = Vector2(0.5, 1.0)
	var scenery := TextureRect.new()
	scenery.texture = backdrop
	scenery.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scenery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scenery)
	scenery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	game_panel = margin
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	var center := CenterContainer.new()
	margin.add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 24)
	center.add_child(column)
	var title := make_label("MITTAI CRUSH", 72)
	column.add_child(title)
	var game_rewards := make_label("", 30)
	column.add_child(game_rewards)
	reward_labels.append(game_rewards)
	level_label = make_label("", 34)
	column.add_child(level_label)
	status = make_label("", 36)
	column.add_child(status)
	progress_bar = ProgressBar.new()
	progress_bar.custom_minimum_size.y = 30
	progress_bar.show_percentage = false
	column.add_child(progress_bar)
	var grid := GridContainer.new()
	grid.columns = Board.SIZE
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for i in range(Board.SIZE * Board.SIZE):
		var button := Button.new()
		button.custom_minimum_size = Vector2(110, 110)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_font_size_override("font_size", 30)
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grid.add_child(button)
		buttons.append(button)
	hint = make_label("", 32)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(hint)
	var boosters := HBoxContainer.new()
	column.add_child(boosters)
	for kind in ["Hammer", "Shuffle", "+5 Moves"]:
		var b := Button.new()
		b.text = kind
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		decorate_button(b)
		boosters.add_child(b)
		if kind == "Hammer":
			hammer_button = b
			b.pressed.connect(arm_hammer)
		elif kind == "Shuffle":
			shuffle_button = b
			b.pressed.connect(use_shuffle)
		else:
			extra_button = b
			b.pressed.connect(use_extra_moves)
	var restart := Button.new()
	restart.text = "Restart level"
	restart.custom_minimum_size.y = 100
	restart.add_theme_font_size_override("font_size", 36)
	restart.pressed.connect(restart_level)
	column.add_child(restart)
	next_button = Button.new()
	next_button.text = "Next level"
	next_button.custom_minimum_size.y = 100
	next_button.add_theme_font_size_override("font_size", 36)
	next_button.pressed.connect(advance_level)
	column.add_child(next_button)
	var menu := Button.new()
	menu.text = "Level map"
	decorate_button(menu)
	menu.pressed.connect(show_map)
	column.add_child(menu)
	decorate_button(restart)
	decorate_button(next_button)
	result_dialog = AcceptDialog.new()
	result_dialog.title = "Mittai Crush"
	add_child(result_dialog)
	build_home()
	build_account()
	build_profile()
	build_map()
	build_spin()
	var timer := Timer.new()
	timer.wait_time = 1.0
	add_child(timer)
	timer.timeout.connect(update_rewards)
	timer.start()
	load_level()
	update_rewards()
	game_panel.hide()
	set_process_input(false)

func make_label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#fff1cf"))
	label.add_theme_color_override("font_outline_color", Color("#54204e"))
	label.add_theme_constant_override("outline_size", 8)
	return label

func refresh() -> void:
	level_label.text = "Sweet Adventure  |  Level %d / 20" % level
	status.text = "Score %d / %d     Moves %d" % [score, target, moves]
	next_button.visible = ended and score >= target and level < 20
	progress_bar.max_value = target
	progress_bar.value = score
	for i in range(buttons.size()):
		var t: int = board.cells[i]
		var button := buttons[i]
		button.text = ""
		button.icon = candy_icons[t]
		button.modulate = Color(1, 1, 1, 0.2) if i in clearing else Color.WHITE
		button.tooltip_text = NAMES[t]
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#50336d")
		style.set_corner_radius_all(22)
		style.set_border_width_all(6 if i == selected else 2)
		style.border_color = Color("#fff700") if i == selected else Color("#785b98")
		for state in ["normal", "hover", "pressed", "disabled"]:
			button.add_theme_stylebox_override(state, style)
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
			button.add_theme_color_override(state, Color("#44252a"))
		button.disabled = busy or ended
	update_rewards()

func select_tile(index: int) -> void:
	if busy or ended:
		return
	if hammer_armed:
		hammer_armed = false
		if rewards.hammer > 0:
			rewards.hammer -= 1
			rewards.save_state()
			var hit: Array[int] = [index]
			await resolve_hits(hit)
		return
	if selected == index:
		selected = -1
		refresh()
		return
	if selected < 0 or not board.adjacent(selected, index):
		selected = index
		refresh()
		return
	var first := selected
	selected = -1
	board.swap(first, index)
	var hit: Array[int] = board.matches()
	if hit.is_empty():
		board.swap(first, index)
		hint.text = "No match. Try another swap."
		refresh()
		return
	moves -= 1
	await resolve_hits(hit)

func resolve_hits(hit: Array[int]) -> void:
	busy = true
	combo = 0
	while not hit.is_empty():
		combo += 1
		hit = board.expand_blasts(hit)
		score += hit.size() * points * mini(combo, 4)
		clearing = hit.duplicate()
		hint.text = "Combo x%d!" % combo
		refresh()
		await get_tree().create_timer(0.18).timeout
		board.clear_and_refill(hit)
		clearing.clear()
		refresh()
		await get_tree().create_timer(0.12).timeout
		hit = board.matches()
		if combo >= 50 and not hit.is_empty():
			board.shuffle_board()
			break
	if score >= target:
		ended = true
		hint.text = "Level complete! +50 coins"
		rewards.grant_win()
		if level < 20:
			highest = maxi(highest, level + 1)
			var save := ConfigFile.new()
			save.set_value("progress", "highest", highest)
			save.save("user://progress.cfg")
	elif moves <= 0:
		ended = true
		hint.text = "Out of moves. One life lost."
		rewards.lose_life()
	elif not board.has_move():
		board.shuffle_board()
		hint.text = "No moves left on board. Sweets shuffled!"
	else:
		hint.text = "Nice match! Keep going."
	busy = false
	refresh()
	if ended:
		result_dialog.dialog_text = "Sweet victory! Level %d complete." % level if score >= target else "Out of moves. Try again!"
		result_dialog.popup_centered(Vector2i(650, 260))

func restart_level() -> void:
	if busy:
		return
	if not can_play():
		return
	load_level()

func load_level() -> void:
	hammer_armed = false
	selected = -1
	score = 0
	combo = 0
	busy = false
	ended = false
	clearing.clear()
	moves = 25 - floori(float(level - 1) / 4.0)
	target = 600 + (level - 1) * 65
	board.start()
	hint.text = "Tap neighboring sweets or swipe to match three."
	refresh()

func advance_level() -> void:
	if ended and score >= target and level < 20 and can_play():
		level += 1
		load_level()

func tile_at(pos: Vector2) -> int:
	for i in range(buttons.size()):
		if buttons[i].get_global_rect().has_point(pos):
			return i
	return -1

func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton) or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		pointer_start = event.position
		pointer_tile = tile_at(event.position) if not busy and not ended else -1
		return
	var first := pointer_tile
	pointer_tile = -1
	if first < 0 or busy or ended:
		return
	var delta: Vector2 = event.position - pointer_start
	if delta.length() < 40.0:
		select_tile(first)
		return
	var second := first
	if absf(delta.x) > absf(delta.y):
		second += 1 if delta.x > 0 else -1
	else:
		second += Board.SIZE if delta.y > 0 else -Board.SIZE
	if board.adjacent(first, second):
		selected = first
		select_tile(second)


func build_icons() -> void:
	var sources: Array[String] = ["<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#ff9d9a\"/><stop offset=\"1\" stop-color=\"#bb123b\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><path d=\"M17 48C8 20 40 9 54 32S73 49 87 33C109 12 117 66 89 85S32 88 17 48Z\" fill=\"url(#g)\" stroke=\"#9c1336\" stroke-width=\"2\"/><path d=\"M25 39Q24 22 40 27\" fill=\"none\" stroke=\"#fff\" stroke-width=\"6\" stroke-linecap=\"round\" opacity=\".8\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#83edff\"/><stop offset=\"1\" stop-color=\"#1459c9\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><circle cx=\"56\" cy=\"55\" r=\"43\" fill=\"url(#g)\" stroke=\"#174dbb\" stroke-width=\"2\"/><path d=\"M20 37Q49 57 87 24M15 58Q50 79 96 44M27 81Q63 91 94 67\" fill=\"none\" stroke=\"#86edff\" stroke-width=\"8\" opacity=\".8\"/><ellipse cx=\"40\" cy=\"28\" rx=\"14\" ry=\"6\" fill=\"#fff\" opacity=\".7\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#b6ff69\"/><stop offset=\"1\" stop-color=\"#159437\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><rect x=\"15\" y=\"15\" width=\"82\" height=\"82\" rx=\"24\" fill=\"url(#g)\" stroke=\"#198134\" stroke-width=\"2\"/><rect x=\"24\" y=\"24\" width=\"64\" height=\"64\" rx=\"18\" fill=\"none\" stroke=\"#c9ff9c\" stroke-width=\"5\" opacity=\".5\"/><ellipse cx=\"40\" cy=\"29\" rx=\"14\" ry=\"5\" fill=\"#fff\" opacity=\".8\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#ffe27b\"/><stop offset=\"1\" stop-color=\"#cc6908\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><circle cx=\"56\" cy=\"55\" r=\"43\" fill=\"url(#g)\" stroke=\"#b65b07\" stroke-width=\"2\"/><circle cx=\"56.0\" cy=\"55.0\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"54.5\" cy=\"53.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"52.6\" cy=\"58.1\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"51.1\" cy=\"56.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"56.6\" cy=\"48.5\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"55.1\" cy=\"46.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"60.8\" cy=\"61.3\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"59.3\" cy=\"59.6\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"47.0\" cy=\"53.4\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"45.5\" cy=\"51.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"64.7\" cy=\"49.5\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"63.2\" cy=\"47.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"53.1\" cy=\"65.9\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"51.6\" cy=\"64.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"50.4\" cy=\"44.2\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"48.9\" cy=\"42.5\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"68.2\" cy=\"59.5\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"66.7\" cy=\"57.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"43.3\" cy=\"60.3\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"41.8\" cy=\"58.6\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"62.2\" cy=\"41.9\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"60.7\" cy=\"40.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"60.6\" cy=\"69.5\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"59.1\" cy=\"67.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"42.2\" cy=\"47.0\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"40.7\" cy=\"45.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"72.2\" cy=\"51.4\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"70.7\" cy=\"49.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"46.1\" cy=\"69.0\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"44.6\" cy=\"67.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"53.7\" cy=\"37.4\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"52.2\" cy=\"35.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"70.0\" cy=\"66.8\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"68.5\" cy=\"65.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"37.1\" cy=\"55.8\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"35.6\" cy=\"54.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"69.8\" cy=\"41.3\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"68.3\" cy=\"39.6\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"55.1\" cy=\"75.0\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"53.6\" cy=\"73.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"42.8\" cy=\"39.2\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"41.3\" cy=\"37.5\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"76.8\" cy=\"57.8\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"75.3\" cy=\"56.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"38.3\" cy=\"67.3\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"36.8\" cy=\"65.6\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"60.8\" cy=\"33.5\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"59.3\" cy=\"31.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"67.2\" cy=\"74.5\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"65.7\" cy=\"72.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"34.1\" cy=\"48.0\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"32.6\" cy=\"46.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"77.2\" cy=\"45.2\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"75.7\" cy=\"43.5\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"46.8\" cy=\"77.0\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"45.3\" cy=\"75.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"47.8\" cy=\"32.1\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"46.3\" cy=\"30.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"77.9\" cy=\"66.5\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"76.4\" cy=\"64.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"31.7\" cy=\"61.4\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"30.2\" cy=\"59.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"69.8\" cy=\"33.5\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"68.3\" cy=\"31.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"60.4\" cy=\"80.6\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"58.9\" cy=\"78.9\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"35.2\" cy=\"38.9\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"33.7\" cy=\"37.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"82.7\" cy=\"52.8\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"81.2\" cy=\"51.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"37.6\" cy=\"74.9\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"36.1\" cy=\"73.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"56.1\" cy=\"27.5\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"54.6\" cy=\"25.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"74.8\" cy=\"75.7\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"73.3\" cy=\"74.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"27.8\" cy=\"52.4\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"26.3\" cy=\"50.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"78.8\" cy=\"37.7\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"77.3\" cy=\"36.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"50.8\" cy=\"83.6\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"49.3\" cy=\"81.9\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"40.3\" cy=\"30.1\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"38.8\" cy=\"28.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"84.7\" cy=\"62.9\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"83.2\" cy=\"61.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"29.2\" cy=\"68.7\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"27.7\" cy=\"67.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"66.6\" cy=\"26.5\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"65.1\" cy=\"24.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"67.6\" cy=\"83.5\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"66.1\" cy=\"81.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"27.9\" cy=\"41.7\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"26.4\" cy=\"40.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"86.1\" cy=\"45.7\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"84.6\" cy=\"44.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"39.9\" cy=\"82.4\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"38.4\" cy=\"80.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"49.3\" cy=\"23.6\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"47.8\" cy=\"21.9\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"82.5\" cy=\"73.8\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"81.0\" cy=\"72.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"23.5\" cy=\"59.1\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"22.0\" cy=\"57.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"77.4\" cy=\"29.8\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"75.9\" cy=\"28.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"57.2\" cy=\"88.4\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"55.7\" cy=\"86.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"32.3\" cy=\"31.0\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"30.8\" cy=\"29.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"90.0\" cy=\"56.7\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"88.5\" cy=\"55.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"29.5\" cy=\"76.9\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"28.0\" cy=\"75.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"60.8\" cy=\"20.7\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"59.3\" cy=\"19.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"75.8\" cy=\"83.8\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"74.3\" cy=\"82.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"21.6\" cy=\"47.1\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"20.1\" cy=\"45.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"86.9\" cy=\"37.5\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"85.4\" cy=\"35.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"44.9\" cy=\"89.1\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"43.4\" cy=\"87.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"41.0\" cy=\"22.1\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"39.5\" cy=\"20.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"89.5\" cy=\"69.2\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"88.0\" cy=\"67.5\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"21.4\" cy=\"67.3\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"19.9\" cy=\"65.6\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><path d=\"M48 17 66 23 56 31 43 25Z\" fill=\"#f7ead2\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#ffce52\"/><stop offset=\"1\" stop-color=\"#c74b08\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><path d=\"M22 76C1 40 26 8 60 12S108 43 94 74 37 101 29 70 47 28 73 40 82 76 59 77 42 54 60 51\" fill=\"none\" stroke=\"#9e3d09\" stroke-width=\"17\" stroke-linecap=\"round\"/><path d=\"M22 74C1 38 26 6 60 10S108 41 94 72 37 99 29 68 47 26 73 38 82 74 59 75 42 52 60 49\" fill=\"none\" stroke=\"#ff980e\" stroke-width=\"12\" stroke-linecap=\"round\"/><path d=\"M17 47Q24 18 49 17M85 32Q98 50 86 68M36 64Q38 42 56 40\" fill=\"none\" stroke=\"#fff0a0\" stroke-width=\"3\" stroke-linecap=\"round\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#fff8dc\"/><stop offset=\"1\" stop-color=\"#cdb38a\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><path d=\"M8 50 56 15 104 50 104 65 56 98 8 65Z\" fill=\"#b08353\" stroke=\"#775438\" stroke-width=\"2\"/><path d=\"M8 50 56 15 104 50 56 83Z\" fill=\"url(#g)\" stroke=\"#e5cfa7\" stroke-width=\"2\"/><path d=\"M17 48 56 21 96 50 56 76Z\" fill=\"#f5f0e4\"/><path d=\"M24 48 56 26 83 46 60 44 43 62Z\" fill=\"#fff\" opacity=\".8\"/><path d=\"M8 60 56 91 104 60\" fill=\"none\" stroke=\"#dfbd8c\" stroke-width=\"2\"/></svg>"]
	for source in sources:
		var img := Image.new()
		if img.load_svg_from_string(source) == OK:
			candy_icons.append(ImageTexture.create_from_image(img))
		else:
			img = Image.create(112, 112, false, Image.FORMAT_RGBA8)
			img.fill(Color("#f5a623"))
			candy_icons.append(ImageTexture.create_from_image(img))

func decorate_button(button: Button) -> void:
	button.custom_minimum_size.y = 88
	button.add_theme_font_size_override("font_size", 38)
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#c83d85") if state == "normal" else Color("#a92970")
		style.set_corner_radius_all(32)
		style.set_border_width_all(3)
		style.border_color = Color("#ffcb74")
		button.add_theme_stylebox_override(state, style)

func build_home() -> void:
	home_panel = CenterContainer.new()
	add_child(home_panel)
	home_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 720
	col.add_theme_constant_override("separation", 36)
	home_panel.add_child(col)
	col.add_child(make_label("MITTAI\nCRUSH", 112))
	col.add_child(make_label("Match. Crush. Celebrate.", 40))
	var home_rewards := make_label("", 34)
	col.add_child(home_rewards)
	reward_labels.append(home_rewards)
	home_player = make_label(player.username, 32)
	col.add_child(home_player)
	var art := HBoxContainer.new()
	art.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(art)
	for tex in candy_icons:
		var icon := TextureRect.new()
		icon.texture = tex
		art.add_child(icon)
	var play := Button.new()
	play.text = "PLAY"
	decorate_button(play)
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#38a924") if state == "normal" else Color("#22851a")
		style.set_corner_radius_all(40)
		style.set_border_width_all(5)
		style.border_color = Color("#ffda70")
		play.add_theme_stylebox_override(state, style)
	col.add_child(play)
	play.pressed.connect(func(): open_level(highest))
	var levels_button := Button.new()
	levels_button.text = "Levels"
	decorate_button(levels_button)
	col.add_child(levels_button)
	levels_button.pressed.connect(show_map)
	var lucky := Button.new()
	lucky.text = "Daily Spin"
	decorate_button(lucky)
	col.add_child(lucky)
	lucky.pressed.connect(show_spin)
	var account := Button.new()
	account.text = "Player Account"
	decorate_button(account)
	col.add_child(account)
	account.pressed.connect(show_account)
	var profile_button := Button.new()
	profile_button.text = "My Profile"
	decorate_button(profile_button)
	col.add_child(profile_button)
	profile_button.pressed.connect(show_profile)
	col.add_child(make_label("Sweet Adventure • Prototype", 30))

func build_map() -> void:
	map_panel = CenterContainer.new()
	add_child(map_panel)
	map_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 780
	col.add_theme_constant_override("separation", 24)
	map_panel.add_child(col)
	col.add_child(make_label("Candy Garden", 76))
	col.add_child(make_label("Choose a level", 36))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	col.add_child(grid)
	for n in range(1, 21):
		var b := Button.new()
		b.custom_minimum_size = Vector2(180, 120)
		decorate_button(b)
		b.pressed.connect(open_level.bind(n))
		grid.add_child(b)
		map_buttons.append(b)
	var back := Button.new()
	back.text = "Home"
	decorate_button(back)
	col.add_child(back)
	back.pressed.connect(show_home)
	map_panel.hide()

func show_map() -> void:
	if busy:
		return
	home_panel.hide()
	game_panel.hide()
	set_process_input(false)
	for i in range(map_buttons.size()):
		map_buttons[i].text = str(i + 1) if i + 1 <= highest else "Locked"
		map_buttons[i].disabled = i + 1 > highest
	map_panel.show()

func show_home() -> void:
	map_panel.hide()
	game_panel.hide()
	set_process_input(false)
	home_panel.show()

func open_level(n: int) -> void:
	if n > highest or not can_play():
		return
	level = n
	map_panel.hide()
	home_panel.hide()
	game_panel.show()
	load_level()
	set_process_input(true)

func can_play() -> bool:
	rewards.recover()
	if rewards.lives > 0:
		return true
	result_dialog.dialog_text = "No lives left. Wait for recovery. Rewarded ads are not connected yet."
	result_dialog.popup_centered(Vector2i(720, 300))
	return false

func clock_text(seconds: int) -> String:
	var t := maxi(0, seconds)
	return "%02d:%02d" % [floori(float(t) / 60.0), t % 60]

func update_rewards() -> void:
	rewards.recover()
	var value := "Lives %d/3   |   Coins %d" % [rewards.lives, rewards.coins]
	if rewards.lives < 3:
		value += "   |   " + clock_text(rewards.next_life - rewards.now())
	for label in reward_labels:
		label.text = value
	if is_instance_valid(spin_button):
		var left: int = maxi(0, rewards.next_spin - rewards.now())
		spin_button.disabled = spinning or left > 0
		spin_button.text = "Spin free" if left == 0 else "Next spin in " + clock_text(left)
	if is_instance_valid(hammer_button):
		hammer_button.text = "Hammer %d" % rewards.hammer
		shuffle_button.text = "Shuffle %d" % rewards.shuffle
		extra_button.text = "+5 Moves %d" % rewards.extra_moves
		hammer_button.disabled = busy or ended or rewards.hammer <= 0
		shuffle_button.disabled = busy or ended or rewards.shuffle <= 0
		extra_button.disabled = busy or ended or rewards.extra_moves <= 0

func arm_hammer() -> void:
	if busy or ended or rewards.hammer <= 0:
		return
	hammer_armed = not hammer_armed
	selected = -1
	hint.text = "Tap a sweet to remove it." if hammer_armed else "Hammer cancelled."
	refresh()

func use_shuffle() -> void:
	if busy or ended or rewards.shuffle <= 0:
		return
	hammer_armed = false
	rewards.shuffle -= 1
	rewards.save_state()
	board.shuffle_board()
	selected = -1
	refresh()

func use_extra_moves() -> void:
	if busy or ended or rewards.extra_moves <= 0:
		return
	rewards.extra_moves -= 1
	rewards.save_state()
	moves += 5
	refresh()

func build_spin() -> void:
	spin_panel = CenterContainer.new()
	add_child(spin_panel)
	spin_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 760
	col.add_theme_constant_override("separation", 26)
	spin_panel.add_child(col)
	col.add_child(make_label("LUCKY SPIN", 80))
	wheel = Control.new()
	wheel.custom_minimum_size = Vector2(720, 720)
	wheel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(wheel)
	wheel.draw.connect(draw_wheel)
	spin_status = make_label("One free spin every 24 hours", 32)
	col.add_child(spin_status)
	spin_button = Button.new()
	decorate_button(spin_button)
	col.add_child(spin_button)
	spin_button.pressed.connect(spin_once)
	var back := Button.new()
	back.text = "Home"
	decorate_button(back)
	col.add_child(back)
	back.pressed.connect(func(): 
		if not spinning:
			spin_panel.hide()
			show_home()
	)
	spin_panel.hide()

func show_spin() -> void:
	home_panel.hide()
	spin_panel.show()
	wheel.queue_redraw()
	update_rewards()

func draw_wheel() -> void:
	var center := wheel.size / 2.0
	var radius := minf(center.x, center.y) - 30.0
	var colors := [Color("#f7ac27"), Color("#a54be0"), Color("#ea4889"), Color("#339bdd"), Color("#43b762"), Color("#e96c45")]
	for i in range(6):
		var start := -PI / 2.0 - PI / 6.0 + float(i) * TAU / 6.0 + wheel_angle
		var vertices := PackedVector2Array([center])
		for j in range(33):
			var angle := start + float(j) * TAU / 192.0
			vertices.append(center + Vector2.from_angle(angle) * radius)
		wheel.draw_colored_polygon(vertices, colors[i])
		var label_pos := center + Vector2.from_angle(start + PI / 6.0) * radius * 0.56
		var font := ThemeDB.fallback_font
		var word: String = Rewards.PRIZES[i]
		var extent := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 28)
		wheel.draw_string(font, label_pos - Vector2(extent.x/2.0, -9), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color.WHITE)
	wheel.draw_arc(center, radius, 0, TAU, 120, Color("#ffdf76"), 12, true)
	wheel.draw_circle(center, 35, Color("#ffdf76"))
	wheel.draw_colored_polygon(PackedVector2Array([center + Vector2(-25, -radius-18), center + Vector2(25, -radius-18), center + Vector2(0, -radius+36)]), Color("#fff1a0"))

func spin_once() -> void:
	if spinning:
		return
	var full := rewards.lives >= 3
	var index: int = rewards.spin()
	if index < 0:
		return
	spinning = true
	update_rewards()
	var start := wheel_angle
	var finish := start + TAU * 4.0 + fposmod(-float(index) * TAU / 6.0 - start, TAU)
	var tween := create_tween()
	tween.tween_method(func(value: float): 
		wheel_angle = value
		wheel.queue_redraw()
	, start, finish, 3.0).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	await tween.finished
	spinning = false
	spin_status.text = "You won: " + ("50 coins (lives full)" if index == 2 and full else Rewards.PRIZES[index])
	update_rewards()

func build_account() -> void:
	account_panel = CenterContainer.new()
	add_child(account_panel)
	account_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 740
	col.add_theme_constant_override("separation", 32)
	account_panel.add_child(col)
	col.add_child(make_label("MITTAI CRUSH", 76))
	col.add_child(make_label("Sign in with Google or play as a guest", 36))
	account_status = make_label("", 30)
	account_status.custom_minimum_size.x = 740
	account_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(account_status)
	for action in ["Continue with Google", "Sign out"]:
		var b := Button.new()
		b.text = action
		decorate_button(b)
		col.add_child(b)
		account_buttons.append(b)
		b.pressed.connect(account_action.bind(action))
	var back := Button.new()
	back.text = "Continue as Guest"
	decorate_button(back)
	col.add_child(back)
	back.pressed.connect(func():
		if not auth.busy:
			account_panel.hide()
			show_home()
	)
	account_panel.hide()

func show_account() -> void:
	home_panel.hide()
	account_panel.show()
	refresh_account()

func refresh_account() -> void:
	var signed_in: bool = not auth.uid.is_empty()
	# Disabled until the native Google account picker is connected.
	account_buttons[0].disabled = true
	account_buttons[1].disabled = auth.busy or not signed_in
	account_status.text = "Signed in as " + auth.email if signed_in else "Google sign-in is not connected yet. You can continue as a guest."

func account_action(action: String) -> void:
	if auth.busy:
		return
	if action == "Sign out":
		auth.sign_out()
		refresh_account()

func build_profile() -> void:
	profile_panel = CenterContainer.new()
	add_child(profile_panel)
	profile_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 740
	col.add_theme_constant_override("separation", 24)
	profile_panel.add_child(col)
	col.add_child(make_label("MY PROFILE", 76))
	profile_preview = TextureRect.new()
	profile_preview.custom_minimum_size = Vector2(180, 180)
	profile_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	profile_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	col.add_child(profile_preview)
	col.add_child(make_label("Guest ID: " + player.guest_id.substr(0, 12), 28))
	col.add_child(make_label("Choose your username", 36))
	username_input = LineEdit.new()
	username_input.max_length = 20
	username_input.custom_minimum_size.y = 88
	username_input.add_theme_font_size_override("font_size", 36)
	col.add_child(username_input)
	col.add_child(make_label("3–20 letters, digits or underscore", 28))
	col.add_child(make_label("Choose an avatar", 36))
	var avatars := HBoxContainer.new()
	avatars.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(avatars)
	for i in range(candy_icons.size()):
		var avatar_button := Button.new()
		avatar_button.custom_minimum_size = Vector2(108, 108)
		avatar_button.icon = candy_icons[i]
		avatar_button.expand_icon = true
		avatars.add_child(avatar_button)
		avatar_button.pressed.connect(choose_avatar.bind(i))
	profile_status = make_label("", 28)
	profile_status.custom_minimum_size.x = 740
	profile_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(profile_status)
	var save := Button.new()
	save.text = "Save Profile"
	decorate_button(save)
	col.add_child(save)
	save.pressed.connect(save_profile)
	var back := Button.new()
	back.text = "Home"
	decorate_button(back)
	col.add_child(back)
	back.pressed.connect(func():
		profile_panel.hide()
		show_home()
	)
	profile_panel.hide()

func show_profile() -> void:
	home_panel.hide()
	username_input.text = player.username
	choose_avatar(player.avatar)
	profile_status.text = "Local guest profile. Online username reservation pending."
	profile_panel.show()

func choose_avatar(index: int) -> void:
	draft_avatar = index
	profile_preview.texture = candy_icons[index]

func save_profile() -> void:
	var value := username_input.text.strip_edges()
	if not player.valid_name(value):
		profile_status.text = "Use 3–20 letters, digits or underscore."
		return
	if player.update_profile(value, draft_avatar):
		home_player.text = player.username
		profile_status.text = "Profile saved on this device."
	else:
		profile_status.text = "Unable to save profile. Please retry."
