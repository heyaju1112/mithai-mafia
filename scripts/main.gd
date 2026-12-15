extends Control

const Board = preload("res://scripts/board.gd")
const COLORS = [Color("#f5a623"), Color("#ee7733"), Color("#e6e0bd"), Color("#995033"), Color("#ec70a5"), Color("#faf4ee")]
const NAMES = ["Laddoo", "Jalebi", "Kaju", "Jamun", "Barfi", "Rasgulla"]
var board = Board.new()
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
	var save := ConfigFile.new()
	if save.load("user://progress.cfg") == OK:
		highest = clampi(int(save.get_value("progress", "highest", 1)), 1, 20)
	level = highest
	var margin := MarginContainer.new()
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
	level_label = make_label("", 34)
	column.add_child(level_label)
	status = make_label("", 36)
	column.add_child(status)
	var grid := GridContainer.new()
	grid.columns = Board.SIZE
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for i in range(Board.SIZE * Board.SIZE):
		var button := Button.new()
		button.custom_minimum_size = Vector2(116, 116)
		button.add_theme_font_size_override("font_size", 30)
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grid.add_child(button)
		buttons.append(button)
	hint = make_label("", 32)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(hint)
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
	load_level()

func make_label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#592c36"))
	return label

func refresh() -> void:
	level_label.text = "Sweet Adventure  |  Level %d / 20" % level
	status.text = "Score %d / %d     Moves %d" % [score, target, moves]
	next_button.visible = ended and score >= target and level < 20
	for i in range(buttons.size()):
		var t: int = board.cells[i]
		var button := buttons[i]
		button.text = ["●", "◆", "■", "♥", "★", "⬟"][t]
		button.modulate = Color(1, 1, 1, 0.2) if i in clearing else Color.WHITE
		button.tooltip_text = NAMES[t]
		var style := StyleBoxFlat.new()
		style.bg_color = COLORS[t]
		style.set_corner_radius_all(22)
		style.set_border_width_all(6 if i == selected else 2)
		style.border_color = Color("#fff700") if i == selected else Color("#713e43")
		for state in ["normal", "hover", "pressed", "disabled"]:
			button.add_theme_stylebox_override(state, style)
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
			button.add_theme_color_override(state, Color("#44252a"))
		button.disabled = busy or ended

func select_tile(index: int) -> void:
	if busy or ended:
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
	busy = true
	combo = 0
	moves -= 1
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
		hint.text = "Level complete! Sweet victory!"
		if level < 20:
			highest = maxi(highest, level + 1)
			var save := ConfigFile.new()
			save.set_value("progress", "highest", highest)
			save.save("user://progress.cfg")
	elif moves <= 0:
		ended = true
		hint.text = "Out of moves. Restart to try again."
	elif not board.has_move():
		board.shuffle_board()
		hint.text = "No moves left on board. Sweets shuffled!"
	else:
		hint.text = "Nice match! Keep going."
	busy = false
	refresh()

func restart_level() -> void:
	if busy:
		return
	load_level()

func load_level() -> void:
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
	if ended and score >= target and level < 20:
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

