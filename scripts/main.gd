extends Control

const Board = preload("res://scripts/board.gd")
const COLORS = [Color("#f5a623"), Color("#ee7733"), Color("#e6e0bd"), Color("#995033"), Color("#ec70a5"), Color("#faf4ee")]
const NAMES = ["Laddoo", "Jalebi", "Kaju", "Jamun", "Barfi", "Rasgulla"]
var board = Board.new()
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
	var save := ConfigFile.new()
	if save.load("user://progress.cfg") == OK:
		highest = clampi(int(save.get_value("progress", "highest", 1)), 1, 20)
	level = highest
	build_icons()
	var background := ColorRect.new()
	background.color = Color("#35194f")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
	build_map()
	load_level()
	game_panel.hide()
	set_process_input(false)

func make_label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#fff1cf"))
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
	if ended:
		result_dialog.dialog_text = "Sweet victory! Level %d complete." % level if score >= target else "Out of moves. Try again!"
		result_dialog.popup_centered(Vector2i(650, 260))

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


func build_icons() -> void:
	var sources: Array[String] = ["<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><linearGradient id=\"g\" x2=\"0\" y2=\"1\"><stop stop-color=\"#ffffff\" stop-opacity=\".85\"/><stop offset=\".28\" stop-color=\"#f6a51e\"/><stop offset=\"1\" stop-color=\"#542044\"/></linearGradient></defs><g fill=\"url(#g)\" stroke=\"#ffffff\" stroke-width=\"3\"><circle cx=\"56\" cy=\"56\" r=\"40\"/></g><ellipse cx=\"43\" cy=\"33\" rx=\"15\" ry=\"7\" fill=\"white\" opacity=\".65\" transform=\"rotate(-20 43 33)\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><linearGradient id=\"g\" x2=\"0\" y2=\"1\"><stop stop-color=\"#ffffff\" stop-opacity=\".85\"/><stop offset=\".28\" stop-color=\"#e94a83\"/><stop offset=\"1\" stop-color=\"#542044\"/></linearGradient></defs><g fill=\"url(#g)\" stroke=\"#ffffff\" stroke-width=\"3\"><rect x=\"18\" y=\"26\" width=\"76\" height=\"60\" rx=\"25\" transform=\"rotate(-18 56 56)\"/></g><ellipse cx=\"43\" cy=\"33\" rx=\"15\" ry=\"7\" fill=\"white\" opacity=\".65\" transform=\"rotate(-20 43 33)\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><linearGradient id=\"g\" x2=\"0\" y2=\"1\"><stop stop-color=\"#ffffff\" stop-opacity=\".85\"/><stop offset=\".28\" stop-color=\"#53b9ed\"/><stop offset=\"1\" stop-color=\"#542044\"/></linearGradient></defs><g fill=\"url(#g)\" stroke=\"#ffffff\" stroke-width=\"3\"><path d=\"M56 12 96 56 56 100 16 56Z\"/></g><ellipse cx=\"43\" cy=\"33\" rx=\"15\" ry=\"7\" fill=\"white\" opacity=\".65\" transform=\"rotate(-20 43 33)\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><linearGradient id=\"g\" x2=\"0\" y2=\"1\"><stop stop-color=\"#ffffff\" stop-opacity=\".85\"/><stop offset=\".28\" stop-color=\"#9359e7\"/><stop offset=\"1\" stop-color=\"#542044\"/></linearGradient></defs><g fill=\"url(#g)\" stroke=\"#ffffff\" stroke-width=\"3\"><path d=\"M56 93 22 61C-1 30 35 10 56 36 77 10 113 30 90 61Z\"/></g><ellipse cx=\"43\" cy=\"33\" rx=\"15\" ry=\"7\" fill=\"white\" opacity=\".65\" transform=\"rotate(-20 43 33)\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><linearGradient id=\"g\" x2=\"0\" y2=\"1\"><stop stop-color=\"#ffffff\" stop-opacity=\".85\"/><stop offset=\".28\" stop-color=\"#55c77b\"/><stop offset=\"1\" stop-color=\"#542044\"/></linearGradient></defs><g fill=\"url(#g)\" stroke=\"#ffffff\" stroke-width=\"3\"><path d=\"M56 13 69 41 100 45 77 67 83 98 56 83 29 98 35 67 12 45 43 41Z\"/></g><ellipse cx=\"43\" cy=\"33\" rx=\"15\" ry=\"7\" fill=\"white\" opacity=\".65\" transform=\"rotate(-20 43 33)\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><linearGradient id=\"g\" x2=\"0\" y2=\"1\"><stop stop-color=\"#ffffff\" stop-opacity=\".85\"/><stop offset=\".28\" stop-color=\"#ed633e\"/><stop offset=\"1\" stop-color=\"#542044\"/></linearGradient></defs><g fill=\"url(#g)\" stroke=\"#ffffff\" stroke-width=\"3\"><path d=\"M32 18H80L103 56 80 94H32L9 56Z\"/></g><ellipse cx=\"43\" cy=\"33\" rx=\"15\" ry=\"7\" fill=\"white\" opacity=\".65\" transform=\"rotate(-20 43 33)\"/></svg>"]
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
	col.add_child(play)
	play.pressed.connect(show_map)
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
	if n > highest:
		return
	level = n
	map_panel.hide()
	home_panel.hide()
	game_panel.show()
	load_level()
	set_process_input(true)
