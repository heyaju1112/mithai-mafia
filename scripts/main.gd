extends Control

const Board = preload("res://scripts/board.gd")
const COLORS = [Color("#f5a623"), Color("#ee7733"), Color("#e6e0bd"), Color("#995033"), Color("#ec70a5"), Color("#faf4ee")]
const NAMES = ["Red Jelly", "Blue Swirl", "Green Gummy", "Motichoor Laddu", "Jalebi", "Kaju Katli", "Lemon Drop", "Purple Berry", "Orange Candy", "Gulab Jamun", "Rasgulla", "Pink Barfi"]
const PALETTES = [[0,1,2,3,4,5],[6,7,8,9,10,11],[0,7,2,3,10,11],[6,1,8,9,4,5]]
var active_palette: Array = PALETTES[0]
var path_canvas: Control
var mascot_canvas: Control
var sparkle_canvas: Control
var world_time := 0.0
var splash: ColorRect
var hud_canvases: Array[Control] = []
var board = Board.new()
var fx: Control
var sound: AudioStreamPlayer
var music: AudioStreamPlayer
var power_icons: Dictionary = {}
var booster_icons: Dictionary = {}
var tones: Dictionary = {}
var sound_enabled := true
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
var celebration: PanelContainer
var celebration_title: Label
var celebration_score: Label
var celebration_next: Button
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
var objective_mode := 0
var ingredient_icon: Texture2D
var collect_type := 0
var collected := 0
var collect_goal := 0
var blockers: Dictionary = {}
var blocker_goal := 0
var objective_label: Label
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
	build_ingredient_icon()
	build_booster_icons()
	build_audio()
	var background := ColorRect.new()
	background.color = Color("#35194f")
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color("#52c9f5"), Color("#ffb6df"), Color("#a18be5")])
	gradient.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	var backdrop := GradientTexture2D.new()
	backdrop.gradient = gradient
	backdrop.fill_from = Vector2(0.5, 0.0)
	backdrop.fill_to = Vector2(0.5, 1.0)
	var scenery := TextureRect.new()
	var kingdom_image := Image.new()
	if kingdom_image.load_svg_from_string("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1080\" height=\"1920\" viewBox=\"0 0 1080 1920\"><defs><linearGradient id=\"s\" x2=\"0\" y2=\"1\"><stop stop-color=\"#198ef4\"/><stop offset=\".55\" stop-color=\"#b6e9ff\"/><stop offset=\"1\" stop-color=\"#ff9cde\"/></linearGradient><linearGradient id=\"h\" x2=\"0\" y2=\"1\"><stop stop-color=\"#c9ff76\"/><stop offset=\"1\" stop-color=\"#28b87f\"/></linearGradient><linearGradient id=\"p\" x2=\"0\" y2=\"1\"><stop stop-color=\"#ffd0ec\"/><stop offset=\".4\" stop-color=\"#ff73bd\"/><stop offset=\"1\" stop-color=\"#ba278a\"/></linearGradient><radialGradient id=\"c\" cx=\"30%\" cy=\"20%\" r=\"80%\"><stop stop-color=\"#fff7ef\"/><stop offset=\".3\" stop-color=\"#ff8bc5\"/><stop offset=\"1\" stop-color=\"#cf1679\"/></radialGradient></defs><rect width=\"1080\" height=\"1920\" fill=\"url(#s)\"/><g fill=\"white\" opacity=\".8\"><ellipse cx=\"90\" cy=\"110\" rx=\"130\" ry=\"48\"/><circle cx=\"90\" cy=\"80\" r=\"62\"/><ellipse cx=\"301\" cy=\"240\" rx=\"130\" ry=\"48\"/><circle cx=\"301\" cy=\"210\" r=\"62\"/><ellipse cx=\"512\" cy=\"370\" rx=\"130\" ry=\"48\"/><circle cx=\"512\" cy=\"340\" r=\"62\"/><ellipse cx=\"723\" cy=\"110\" rx=\"130\" ry=\"48\"/><circle cx=\"723\" cy=\"80\" r=\"62\"/><ellipse cx=\"934\" cy=\"240\" rx=\"130\" ry=\"48\"/><circle cx=\"934\" cy=\"210\" r=\"62\"/><ellipse cx=\"65\" cy=\"370\" rx=\"130\" ry=\"48\"/><circle cx=\"65\" cy=\"340\" r=\"62\"/></g><path d=\"M0 1050Q250 450 480 1050Q790 500 1080 950V1920H0Z\" fill=\"#c9a8fa\"/><path d=\"M0 1260Q210 760 460 1190Q850 730 1080 1160V1920H0Z\" fill=\"url(#h)\"/><g fill=\"#ffe1a1\" stroke=\"#df926b\" stroke-width=\"7\"><rect x=\"380\" y=\"660\" width=\"320\" height=\"400\" rx=\"42\"/><rect x=\"235\" y=\"760\" width=\"155\" height=\"300\" rx=\"30\"/><rect x=\"690\" y=\"760\" width=\"155\" height=\"300\" rx=\"30\"/></g><g fill=\"url(#p)\" stroke=\"#bd3489\" stroke-width=\"6\"><path d=\"M345 680Q540 490 540 435Q575 540 735 680Z\"/><path d=\"M210 780Q312 650 312 600Q335 680 415 780Z\"/><path d=\"M665 780Q765 650 765 600Q790 680 870 780Z\"/></g><g fill=\"#903d8c\"><path d=\"M480 1060V940Q540 855 600 940V1060Z\"/><rect x=\"290\" y=\"825\" width=\"48\" height=\"75\" rx=\"24\"/><rect x=\"742\" y=\"825\" width=\"48\" height=\"75\" rx=\"24\"/></g><path d=\"M0 1390Q260 1110 540 1380Q830 1100 1080 1400V1920H0Z\" fill=\"url(#p)\"/><path d=\"M0 1750Q300 1440 1080 1640V1920H0Z\" fill=\"url(#h)\"/><path d=\"M620 1920C1080 1620 230 1610 520 1370S690 1220 550 1050\" fill=\"none\" stroke=\"#fff1ac\" stroke-width=\"115\"/><path d=\"M80 650v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"80\" cy=\"650\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M55 650q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M1000 750v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"1000\" cy=\"750\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M975 750q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M80 850v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"80\" cy=\"850\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M55 850q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M1000 950v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"1000\" cy=\"950\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M975 950q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M80 1050v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"80\" cy=\"1050\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M55 1050q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M1000 1150v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"1000\" cy=\"1150\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M975 1150q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M80 1250v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"80\" cy=\"1250\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M55 1250q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M1000 1350v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"1000\" cy=\"1350\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M975 1350q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M80 1450v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"80\" cy=\"1450\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M55 1450q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M1000 1550v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"1000\" cy=\"1550\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M975 1550q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M80 1650v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"80\" cy=\"1650\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M55 1650q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/><path d=\"M1000 1750v115\" stroke=\"#fff2cc\" stroke-width=\"18\"/><circle cx=\"1000\" cy=\"1750\" r=\"48\" fill=\"url(#c)\" stroke=\"#fff8dd\" stroke-width=\"5\"/><path d=\"M975 1750q25 -35 50 0q-25 35 -50 0\" fill=\"none\" stroke=\"white\" stroke-width=\"8\"/></svg>") == OK:
		scenery.texture = ImageTexture.create_from_image(kingdom_image)
	else:
		scenery.texture = backdrop
	scenery.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scenery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scenery)
	scenery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var land := Control.new()
	land.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(land)
	land.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	land.hide()
	build_sparkles()
	land.resized.connect(land.queue_redraw)
	var margin := MarginContainer.new()
	game_panel = margin
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	var center := CenterContainer.new()
	margin.add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	center.add_child(column)
	var title := make_label("MITTAI CRUSH", 72)
	column.add_child(title)
	column.add_child(make_reward_hud())
	level_label = make_label("", 34)
	column.add_child(level_label)
	status = make_label("", 36)
	column.add_child(status)
	objective_label = make_label("", 30)
	column.add_child(objective_label)
	progress_bar = ProgressBar.new()
	progress_bar.custom_minimum_size.y = 30
	progress_bar.show_percentage = false
	column.add_child(progress_bar)
	var grid := GridContainer.new()
	grid.columns = Board.SIZE
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	column.add_child(grid)
	for i in range(Board.SIZE * Board.SIZE):
		var button := Button.new()
		button.custom_minimum_size = Vector2(127, 127)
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
		b.icon = booster_icons[kind]
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 76)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		decorate_button(b)
		b.add_theme_font_size_override("font_size", 28)
		b.custom_minimum_size.y = 108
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
	build_celebration()
	fx = Control.new()
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx)
	fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var timer := Timer.new()
	timer.wait_time = 1.0
	add_child(timer)
	timer.timeout.connect(update_rewards)
	timer.start()
	load_level()
	update_rewards()
	game_panel.hide()
	set_process_input(false)
	build_splash()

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
	status.text = "Score %d     Moves %d" % [score, moves]
	objective_label.text = objective_text()
	next_button.visible = ended and objective_complete() and level < 20
	progress_bar.max_value = objective_total()
	progress_bar.value = objective_progress()
	for i in range(buttons.size()):
		var t: int = board.cells[i]
		var button := buttons[i]
		button.modulate = Color.WHITE
		if not board.playable(i):
			button.icon = null
			button.modulate.a = 0.0
			button.disabled = true
			continue
		button.text = ""
		button.icon = tile_texture(i)
		button.add_theme_color_override("icon_disabled_color", Color.WHITE)
		button.modulate = Color(1.4, 1.4, 1.4, 0.2) if i in clearing else Color.WHITE
		button.tooltip_text = "Deliver to bottom" if t == Board.INGREDIENT else NAMES[active_palette[t]] + (" • Power sweet" if board.specials.has(i) else "")
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#5b197e") if (i + floori(float(i)/8.0)) % 2 == 0 else Color("#8135a8")
		style.set_corner_radius_all(13)
		style.content_margin_left = 1
		style.content_margin_right = 1
		style.content_margin_top = 1
		style.content_margin_bottom = 1
		style.set_border_width_all(6 if i == selected else 2)
		style.border_color = Color("#fff700") if i == selected else Color("#c96be4")
		if blockers.has(i):
			var layers: int = blockers[i]
			style.bg_color = Color("#50c8ef") if objective_mode == 2 else Color("#713a24")
			if i != selected:
				style.border_color = Color("#dcfaff") if objective_mode == 2 else Color("#eab079")
				style.set_border_width_all(5 if layers == 1 else 10)
			button.tooltip_text += " • %d layers remaining" % layers
		for state in ["normal", "hover", "pressed", "disabled"]:
			button.add_theme_stylebox_override(state, style)
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
			button.add_theme_color_override(state, Color("#44252a"))
		button.disabled = busy or ended
	update_rewards()

func select_tile(index: int) -> void:
	if not board.playable(index) or busy or ended:
		return
	if hammer_armed:
		if board.cells[index] == Board.INGREDIENT:
			return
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
	busy = true
	await animate_swap(first, index)
	board.swap(first, index)
	refresh()
	var hit: Array[int] = board.activation_hits(first, index)
	var activated := not hit.is_empty()
	if not activated:
		hit = board.matches()
	if hit.is_empty():
		play_sound("invalid")
		await animate_swap(first, index)
		board.swap(first, index)
		busy = false
		hint.text = "No match. Try another swap."
		refresh()
		return
	moves -= 1
	await resolve_hits(hit, index, not activated)

func resolve_hits(hit: Array[int], preferred: int = -1, create_power: bool = false) -> void:
	busy = true
	combo = 0
	while not hit.is_empty():
		combo += 1
		var created := -1
		if create_power or combo > 1:
			created = board.make_special(hit, preferred)
			if created >= 0:
				hit.erase(created)
		hit = board.expand_blasts(hit)
		apply_objective_hits(hit)
		score += hit.size() * points * mini(combo, 4)
		play_sound("blast" if hit.size() >= 8 else ("combo" if combo > 1 or hit.size() >= 4 else "match"))
		spawn_sparks(hit)
		clearing = hit.duplicate()
		hint.text = "Power sweet created!" if created >= 0 else "Combo x%d!" % combo
		refresh()
		await get_tree().create_timer(0.18).timeout
		board.clear_and_refill(hit)
		clearing.clear()
		refresh()
		await animate_fall()
		hit = board.matches()
		if combo >= 50 and not hit.is_empty():
			board.shuffle_board()
			break
	if score >= target:
		ended = true
		hint.text = "Level complete! +50 coins"
		rewards.grant_win()
		play_sound("win")
		var victory_tiles: Array[int] = [0, 7, 18, 27, 36, 45, 56, 63]
		spawn_sparks(victory_tiles)
		if level < 20:
			highest = maxi(highest, level + 1)
			var save := ConfigFile.new()
			save.set_value("progress", "highest", highest)
			save.save("user://progress.cfg")
	elif moves <= 0:
		ended = true
		hint.text = "Out of moves. One life lost."
		rewards.lose_life()
		play_sound("invalid")
	elif not board.has_move():
		board.shuffle_board()
		hint.text = "No moves left on board. Sweets shuffled!"
	else:
		hint.text = "Nice match! Keep going."
	busy = false
	refresh()
	if ended:
		show_celebration(score >= target)

func restart_level() -> void:
	if busy:
		return
	if not can_play():
		return
	load_level()

func load_level() -> void:
	active_palette = PALETTES[floori(float(level - 1) / 5.0) % PALETTES.size()]
	hammer_armed = false
	selected = -1
	score = 0
	combo = 0
	busy = false
	ended = false
	clearing.clear()
	moves = 25 - floori(float(level - 1) / 4.0)
	target = 600 + (level - 1) * 65
	var shape := 0 if level <= 5 else 1 + floori(float(level-6)/3.0) % 3
	var drop_goal := 2 + floori(float(level)/10.0) if level in [6,11,16,20] else 0
	board.configure(shape, drop_goal)
	board.start()
	configure_objective()
	hint.text = "Match sweets or combine powers!"
	refresh()

func advance_level() -> void:
	if ended and score >= target and level < 20 and can_play():
		level += 1
		load_level()

func tile_at(pos: Vector2) -> int:
	for i in range(buttons.size()):
		if board.playable(i) and buttons[i].get_global_rect().has_point(pos):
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
	var sources: Array[String] = ["<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#ffb2b2\"/><stop offset=\".37\" stop-color=\"#ff174e\"/><stop offset=\".78\" stop-color=\"#ff174e\"/><stop offset=\"1\" stop-color=\"#99002b\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><path d=\"M10 46C2 18 34 6 52 24C67 41 81 22 94 22C120 25 108 78 81 92C50 110 19 85 10 46Z\" fill=\"url(#g)\" stroke=\"#b5073c\" stroke-width=\"2\"/><path d=\"M18 42Q11 24 32 20Q45 19 51 30\" stroke=\"#fff\" stroke-opacity=\".75\" stroke-width=\"7\" stroke-linecap=\"round\" fill=\"none\"/><path d=\"M21 67Q49 102 82 85\" stroke=\"#ff8294\" stroke-opacity=\".5\" stroke-width=\"4\" fill=\"none\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#a6f4ff\"/><stop offset=\".37\" stop-color=\"#1298ed\"/><stop offset=\".78\" stop-color=\"#1298ed\"/><stop offset=\"1\" stop-color=\"#063bab\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><circle cx=\"56\" cy=\"55\" r=\"49\" fill=\"url(#g)\" stroke=\"#1646b5\" stroke-width=\"2\"/><path d=\"M16 28Q53 60 91 22M8 53Q49 87 104 45M20 82Q67 101 99 72\" fill=\"none\" stroke=\"#6ee9ff\" stroke-width=\"10\"/><path d=\"M16 29Q53 57 91 22M8 53Q49 82 104 45\" fill=\"none\" stroke=\"#d9fbff\" stroke-width=\"3\"/><ellipse cx=\"35\" cy=\"27\" rx=\"17\" ry=\"7\" transform=\"rotate(-25 35 27)\" fill=\"url(#shine)\"/><circle cx=\"21\" cy=\"40\" r=\"3\" fill=\"white\" opacity=\".85\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#deffae\"/><stop offset=\".37\" stop-color=\"#59e322\"/><stop offset=\".78\" stop-color=\"#59e322\"/><stop offset=\"1\" stop-color=\"#168a26\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><rect x=\"6\" y=\"7\" width=\"100\" height=\"96\" rx=\"28\" fill=\"url(#g)\" stroke=\"#12832a\" stroke-width=\"2\"/><rect x=\"15\" y=\"16\" width=\"82\" height=\"78\" rx=\"23\" fill=\"none\" stroke=\"#dcffad\" stroke-width=\"5\" opacity=\".55\"/><path d=\"M19 76Q21 93 40 95H77\" fill=\"none\" stroke=\"#a4f65b\" stroke-width=\"4\" opacity=\".8\"/><ellipse cx=\"35\" cy=\"27\" rx=\"17\" ry=\"7\" transform=\"rotate(-25 35 27)\" fill=\"url(#shine)\"/><circle cx=\"21\" cy=\"40\" r=\"3\" fill=\"white\" opacity=\".85\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#fff5a0\"/><stop offset=\".37\" stop-color=\"#fca21a\"/><stop offset=\".78\" stop-color=\"#fca21a\"/><stop offset=\"1\" stop-color=\"#c46b0b\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><circle cx=\"56\" cy=\"55\" r=\"48\" fill=\"url(#g)\" stroke=\"#b85b0a\" stroke-width=\"2\"/><circle cx=\"56.0\" cy=\"55.0\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"54.6\" cy=\"53.5\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"52.8\" cy=\"57.9\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"51.4\" cy=\"56.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"56.5\" cy=\"48.9\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"55.1\" cy=\"47.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"60.5\" cy=\"60.9\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"59.1\" cy=\"59.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"47.5\" cy=\"53.5\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"46.1\" cy=\"52.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"64.1\" cy=\"49.8\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"62.7\" cy=\"48.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"53.3\" cy=\"65.2\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"51.9\" cy=\"63.7\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"50.8\" cy=\"44.9\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"49.4\" cy=\"43.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"67.4\" cy=\"59.2\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"66.0\" cy=\"57.7\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"44.1\" cy=\"59.9\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"42.7\" cy=\"58.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"61.8\" cy=\"42.7\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"60.4\" cy=\"41.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"60.3\" cy=\"68.6\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"58.9\" cy=\"67.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"43.1\" cy=\"47.5\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"41.7\" cy=\"46.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"71.1\" cy=\"51.7\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"69.7\" cy=\"50.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"46.7\" cy=\"68.2\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"45.3\" cy=\"66.7\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"53.9\" cy=\"38.5\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"52.5\" cy=\"37.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"69.2\" cy=\"66.1\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"67.8\" cy=\"64.6\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"38.3\" cy=\"55.7\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"36.9\" cy=\"54.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"68.9\" cy=\"42.1\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"67.5\" cy=\"40.6\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"55.1\" cy=\"73.7\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"53.7\" cy=\"72.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"43.7\" cy=\"40.2\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"42.3\" cy=\"38.7\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"75.5\" cy=\"57.6\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"74.1\" cy=\"56.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"39.4\" cy=\"66.5\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"38.0\" cy=\"65.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"60.5\" cy=\"34.9\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"59.1\" cy=\"33.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"66.5\" cy=\"73.3\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"65.1\" cy=\"71.8\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"35.5\" cy=\"48.5\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"34.1\" cy=\"47.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"75.9\" cy=\"45.8\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"74.5\" cy=\"44.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"47.4\" cy=\"75.6\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"46.0\" cy=\"74.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"48.3\" cy=\"33.6\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"46.9\" cy=\"32.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"76.5\" cy=\"65.8\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"75.1\" cy=\"64.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"33.2\" cy=\"61.0\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"31.8\" cy=\"59.5\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"68.9\" cy=\"34.9\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"67.5\" cy=\"33.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"60.1\" cy=\"79.0\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"58.7\" cy=\"77.5\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"36.5\" cy=\"39.9\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"35.1\" cy=\"38.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"81.0\" cy=\"52.9\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"79.6\" cy=\"51.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"38.7\" cy=\"73.7\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"37.3\" cy=\"72.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"56.1\" cy=\"29.2\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"54.7\" cy=\"27.7\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"73.6\" cy=\"74.4\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"72.2\" cy=\"72.9\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"29.6\" cy=\"52.6\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"28.2\" cy=\"51.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"77.4\" cy=\"38.8\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"76.0\" cy=\"37.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"51.1\" cy=\"81.8\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"49.7\" cy=\"80.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"41.3\" cy=\"31.7\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"39.9\" cy=\"30.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"82.9\" cy=\"62.4\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"81.5\" cy=\"60.9\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"30.9\" cy=\"67.9\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"29.5\" cy=\"66.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"65.9\" cy=\"28.3\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"64.5\" cy=\"26.8\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"66.9\" cy=\"81.7\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"65.5\" cy=\"80.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"29.6\" cy=\"42.5\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"28.2\" cy=\"41.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"84.2\" cy=\"46.3\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"82.8\" cy=\"44.8\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"40.9\" cy=\"80.7\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"39.5\" cy=\"79.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"49.7\" cy=\"25.6\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"48.3\" cy=\"24.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"80.8\" cy=\"72.6\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"79.4\" cy=\"71.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"25.5\" cy=\"58.8\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"24.1\" cy=\"57.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"76.1\" cy=\"31.4\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"74.7\" cy=\"29.9\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"57.1\" cy=\"86.3\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"55.7\" cy=\"84.8\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"33.8\" cy=\"32.5\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"32.4\" cy=\"31.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"87.8\" cy=\"56.6\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"86.4\" cy=\"55.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"31.2\" cy=\"75.5\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"29.8\" cy=\"74.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"60.5\" cy=\"22.8\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"59.1\" cy=\"21.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"74.6\" cy=\"82.0\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"73.2\" cy=\"80.5\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"23.8\" cy=\"47.6\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"22.4\" cy=\"46.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"85.0\" cy=\"38.6\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"83.6\" cy=\"37.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"45.6\" cy=\"86.9\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"44.2\" cy=\"85.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"41.9\" cy=\"24.2\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"40.5\" cy=\"22.7\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"87.4\" cy=\"68.3\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"86.0\" cy=\"66.8\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"23.6\" cy=\"66.5\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"22.2\" cy=\"65.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"72.3\" cy=\"24.4\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"70.9\" cy=\"22.9\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"64.7\" cy=\"88.8\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"63.3\" cy=\"87.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"26.5\" cy=\"35.8\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"25.1\" cy=\"34.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"91.0\" cy=\"49.2\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"89.6\" cy=\"47.7\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"34.0\" cy=\"83.1\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"32.6\" cy=\"81.6\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"53.2\" cy=\"19.1\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"51.8\" cy=\"17.6\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"82.5\" cy=\"79.7\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"81.1\" cy=\"78.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"19.5\" cy=\"54.7\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"18.1\" cy=\"53.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"83.3\" cy=\"30.4\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"81.9\" cy=\"28.9\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"52.4\" cy=\"91.8\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"51.0\" cy=\"90.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"33.6\" cy=\"25.2\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"32.2\" cy=\"23.7\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"92.8\" cy=\"61.9\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"91.4\" cy=\"60.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"24.0\" cy=\"74.9\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"22.6\" cy=\"73.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"66.2\" cy=\"18.4\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"64.8\" cy=\"16.9\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"73.3\" cy=\"89.1\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"71.9\" cy=\"87.6\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"20.0\" cy=\"41.5\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"18.6\" cy=\"40.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"91.9\" cy=\"40.6\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"90.5\" cy=\"39.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"39.2\" cy=\"90.1\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"37.8\" cy=\"88.6\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"44.6\" cy=\"17.5\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"43.2\" cy=\"16.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"89.9\" cy=\"75.1\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"88.5\" cy=\"73.6\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"17.2\" cy=\"63.1\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"15.8\" cy=\"61.6\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"79.2\" cy=\"22.6\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"77.8\" cy=\"21.1\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"60.8\" cy=\"94.8\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"59.4\" cy=\"93.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"25.4\" cy=\"28.7\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"24.0\" cy=\"27.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"96.5\" cy=\"53.7\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"95.1\" cy=\"52.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"26.8\" cy=\"83.5\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"25.4\" cy=\"82.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"58.3\" cy=\"14.0\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"56.9\" cy=\"12.5\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"82.1\" cy=\"86.9\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"80.7\" cy=\"85.4\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"15.0\" cy=\"49.1\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"13.6\" cy=\"47.6\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"90.4\" cy=\"31.5\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"89.0\" cy=\"30.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"46.4\" cy=\"95.8\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"45.0\" cy=\"94.3\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"35.4\" cy=\"18.2\" r=\"4.8\" fill=\"#ffca35\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"34.0\" cy=\"16.7\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"96.2\" cy=\"68.3\" r=\"4.8\" fill=\"#ff9c0f\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"94.8\" cy=\"66.8\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"17.2\" cy=\"72.5\" r=\"4.8\" fill=\"#f4b322\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"15.8\" cy=\"71.0\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"72.9\" cy=\"15.7\" r=\"4.8\" fill=\"#ffdc60\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"71.5\" cy=\"14.2\" r=\"1.296\" fill=\"#fff5bb\" opacity=\".65\"/><path d=\"M41 20L57 15 68 23 55 29Z\" fill=\"#f7e6b6\" stroke=\"#a68a48\"/><path d=\"M63 20l12 4-9 8-7-6Z\" fill=\"#93b84a\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#ffef9e\"/><stop offset=\".37\" stop-color=\"#ffa000\"/><stop offset=\".78\" stop-color=\"#ffa000\"/><stop offset=\"1\" stop-color=\"#b64909\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><path d=\"M16 80C-5 36 22 4 61 9S114 42 97 76 33 106 24 73 44 26 70 39 83 79 59 78 39 52 59 50\" stroke=\"#a74108\" stroke-width=\"20\" stroke-linecap=\"round\" fill=\"none\"/><path d=\"M16 77C-5 33 22 1 61 6S114 39 97 73 33 103 24 70 44 23 70 36 83 76 59 75 39 49 59 47\" stroke=\"#ff9b08\" stroke-width=\"15\" stroke-linecap=\"round\" fill=\"none\"/><path d=\"M11 52Q12 18 39 13M76 16Q100 26 100 50M30 63Q32 34 53 34M46 60Q44 50 57 48\" stroke=\"#fff5a2\" stroke-width=\"4\" stroke-linecap=\"round\" fill=\"none\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#fffef0\"/><stop offset=\".37\" stop-color=\"#f2dfc0\"/><stop offset=\".78\" stop-color=\"#f2dfc0\"/><stop offset=\"1\" stop-color=\"#b68c59\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><path d=\"M3 48L56 7 109 48V67L56 107 3 67Z\" fill=\"#bd8950\" stroke=\"#925b33\" stroke-width=\"2\"/><path d=\"M3 48L56 7 109 48 56 88Z\" fill=\"url(#g)\" stroke=\"#e0c8a8\" stroke-width=\"2\"/><path d=\"M13 47L56 14 99 48 56 79Z\" fill=\"#e3edf2\"/><path d=\"M16 46L56 15 84 36 56 34 34 59Z\" fill=\"white\" opacity=\".95\"/><path d=\"M44 67L69 42 88 49 59 74Z\" fill=\"#fafbff\"/><path d=\"M3 60L56 99 109 60\" stroke=\"#f6dfb5\" stroke-width=\"3\" fill=\"none\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#fffbc0\"/><stop offset=\".37\" stop-color=\"#ffdc15\"/><stop offset=\".78\" stop-color=\"#ffdc15\"/><stop offset=\"1\" stop-color=\"#de8c00\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><path d=\"M4 55Q12 21 56 7Q100 21 108 55Q100 88 56 104Q12 88 4 55Z\" fill=\"url(#g)\" stroke=\"#c69408\" stroke-width=\"2\"/><path d=\"M18 42Q54 17 91 42\" stroke=\"#fffde0\" stroke-width=\"9\" stroke-linecap=\"round\" fill=\"none\"/><path d=\"M18 69Q56 97 91 69\" stroke=\"#ffe777\" stroke-width=\"5\" fill=\"none\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#f6bbff\"/><stop offset=\".37\" stop-color=\"#bd39f3\"/><stop offset=\".78\" stop-color=\"#bd39f3\"/><stop offset=\"1\" stop-color=\"#6b0da0\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><g fill=\"url(#g)\" stroke=\"#7b129c\" stroke-width=\"2\"><circle cx=\"34\" cy=\"31\" r=\"26\"/><circle cx=\"77\" cy=\"31\" r=\"26\"/><circle cx=\"27\" cy=\"70\" r=\"25\"/><circle cx=\"85\" cy=\"70\" r=\"25\"/><circle cx=\"56\" cy=\"81\" r=\"26\"/><circle cx=\"56\" cy=\"52\" r=\"28\"/></g><g fill=\"#fff\" opacity=\".7\"><ellipse cx=\"25\" cy=\"20\" rx=\"9\" ry=\"4\"/><ellipse cx=\"66\" cy=\"20\" rx=\"9\" ry=\"4\"/><ellipse cx=\"45\" cy=\"39\" rx=\"12\" ry=\"5\"/></g></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#fff0a6\"/><stop offset=\".37\" stop-color=\"#ff8110\"/><stop offset=\".78\" stop-color=\"#ff8110\"/><stop offset=\"1\" stop-color=\"#c23e00\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><rect x=\"4\" y=\"16\" width=\"104\" height=\"81\" rx=\"40\" fill=\"url(#g)\" stroke=\"#ce4a00\" stroke-width=\"2\"/><path d=\"M19 42Q55 12 93 42\" stroke=\"#fff4c1\" stroke-width=\"9\" fill=\"none\" stroke-linecap=\"round\"/><path d=\"M16 73Q54 101 95 74\" stroke=\"#ffb740\" stroke-width=\"5\" fill=\"none\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#fbc27e\"/><stop offset=\".37\" stop-color=\"#b65a26\"/><stop offset=\".78\" stop-color=\"#b65a26\"/><stop offset=\"1\" stop-color=\"#60200e\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><circle cx=\"56\" cy=\"55\" r=\"48\" fill=\"url(#g)\" stroke=\"#792a13\" stroke-width=\"2\"/><circle cx=\"56.0\" cy=\"55.0\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"54.6\" cy=\"53.5\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"51.2\" cy=\"59.4\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"49.8\" cy=\"57.9\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"56.8\" cy=\"45.9\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"55.4\" cy=\"44.4\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"62.8\" cy=\"63.9\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"61.4\" cy=\"62.4\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"43.2\" cy=\"52.7\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"41.8\" cy=\"51.2\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"68.2\" cy=\"47.2\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"66.8\" cy=\"45.7\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"51.9\" cy=\"70.3\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"50.5\" cy=\"68.8\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"48.1\" cy=\"39.8\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"46.7\" cy=\"38.3\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"73.2\" cy=\"61.3\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"71.8\" cy=\"59.8\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"38.0\" cy=\"62.4\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"36.6\" cy=\"60.9\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"64.7\" cy=\"36.4\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"63.3\" cy=\"34.9\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"62.4\" cy=\"75.5\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"61.0\" cy=\"74.0\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"36.6\" cy=\"43.7\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"35.2\" cy=\"42.2\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"78.8\" cy=\"50.0\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"77.4\" cy=\"48.5\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"42.1\" cy=\"74.8\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"40.7\" cy=\"73.3\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"52.8\" cy=\"30.1\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"51.4\" cy=\"28.6\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"75.8\" cy=\"71.7\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"74.4\" cy=\"70.2\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"29.3\" cy=\"56.1\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"27.9\" cy=\"54.6\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"75.5\" cy=\"35.6\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"74.1\" cy=\"34.1\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"54.7\" cy=\"83.2\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"53.3\" cy=\"81.7\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"37.4\" cy=\"32.7\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"36.0\" cy=\"31.2\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"85.4\" cy=\"59.0\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"84.0\" cy=\"57.5\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"31.0\" cy=\"72.4\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"29.6\" cy=\"70.9\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"62.8\" cy=\"24.7\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"61.4\" cy=\"23.2\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"71.8\" cy=\"82.6\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"70.4\" cy=\"81.1\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"25.1\" cy=\"45.2\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"23.7\" cy=\"43.7\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"86.0\" cy=\"41.1\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"84.6\" cy=\"39.6\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"43.0\" cy=\"86.1\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"41.6\" cy=\"84.6\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"44.4\" cy=\"22.7\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"43.0\" cy=\"21.2\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"86.9\" cy=\"71.2\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"85.5\" cy=\"69.7\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"21.7\" cy=\"64.1\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"20.3\" cy=\"62.6\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"75.5\" cy=\"24.6\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"74.1\" cy=\"23.1\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"62.2\" cy=\"91.1\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"60.8\" cy=\"89.6\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"26.6\" cy=\"32.2\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"25.2\" cy=\"30.7\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"93.7\" cy=\"51.9\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"92.3\" cy=\"50.4\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"30.0\" cy=\"83.2\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"28.6\" cy=\"81.7\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"56.2\" cy=\"16.1\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"54.8\" cy=\"14.6\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"82.5\" cy=\"84.2\" r=\"1.8\" fill=\"#d07936\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"81.1\" cy=\"82.7\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"16.2\" cy=\"51.3\" r=\"1.8\" fill=\"#8f391a\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"14.8\" cy=\"49.8\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"88.2\" cy=\"30.5\" r=\"1.8\" fill=\"#a54d23\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"86.8\" cy=\"29.0\" r=\"0.48600000000000004\" fill=\"#fff5bb\" opacity=\".65\"/><path d=\"M20 36Q30 15 56 19\" stroke=\"#ffd6a0\" stroke-width=\"8\" stroke-linecap=\"round\" fill=\"none\"/><path d=\"M22 76Q53 102 86 84\" stroke=\"#d4884d\" stroke-width=\"4\" fill=\"none\" opacity=\".6\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#fff\"/><stop offset=\".37\" stop-color=\"#fff8e8\"/><stop offset=\".78\" stop-color=\"#fff8e8\"/><stop offset=\"1\" stop-color=\"#c7b59f\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><circle cx=\"56\" cy=\"55\" r=\"48\" fill=\"url(#g)\" stroke=\"#c7b39a\" stroke-width=\"2\"/><circle cx=\"56.0\" cy=\"55.0\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"54.6\" cy=\"53.5\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"52.1\" cy=\"58.6\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"50.7\" cy=\"57.1\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"56.7\" cy=\"47.5\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"55.3\" cy=\"46.0\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"61.6\" cy=\"62.3\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"60.2\" cy=\"60.8\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"45.5\" cy=\"53.1\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"44.1\" cy=\"51.6\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"66.1\" cy=\"48.6\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"64.7\" cy=\"47.1\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"52.6\" cy=\"67.6\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"51.2\" cy=\"66.1\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"49.5\" cy=\"42.5\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"48.1\" cy=\"41.0\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"70.2\" cy=\"60.2\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"68.8\" cy=\"58.7\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"41.2\" cy=\"61.1\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"39.8\" cy=\"59.6\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"63.1\" cy=\"39.7\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"61.7\" cy=\"38.2\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"61.3\" cy=\"71.9\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"59.9\" cy=\"70.4\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"40.0\" cy=\"45.7\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"38.6\" cy=\"44.2\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"74.8\" cy=\"50.9\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"73.4\" cy=\"49.4\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"44.5\" cy=\"71.3\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"43.1\" cy=\"69.8\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"53.3\" cy=\"34.5\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"51.9\" cy=\"33.0\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"72.3\" cy=\"68.7\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"70.9\" cy=\"67.2\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"34.0\" cy=\"55.9\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"32.6\" cy=\"54.4\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"72.0\" cy=\"39.0\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"70.6\" cy=\"37.5\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"54.9\" cy=\"78.2\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"53.5\" cy=\"76.7\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"40.7\" cy=\"36.7\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"39.3\" cy=\"35.2\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"80.2\" cy=\"58.3\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"78.8\" cy=\"56.8\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"35.5\" cy=\"69.3\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"34.1\" cy=\"67.8\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"61.6\" cy=\"30.0\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"60.2\" cy=\"28.5\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"69.0\" cy=\"77.7\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"67.6\" cy=\"76.2\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"30.6\" cy=\"46.9\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"29.2\" cy=\"45.4\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"80.7\" cy=\"43.6\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"79.3\" cy=\"42.1\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"45.3\" cy=\"80.6\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"43.9\" cy=\"79.1\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"46.4\" cy=\"28.4\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"45.0\" cy=\"26.9\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"81.4\" cy=\"68.4\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"80.0\" cy=\"66.9\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"27.8\" cy=\"62.4\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"26.4\" cy=\"60.9\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"72.1\" cy=\"30.0\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"70.7\" cy=\"28.5\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"61.1\" cy=\"84.7\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"59.7\" cy=\"83.2\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"31.8\" cy=\"36.2\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"30.4\" cy=\"34.7\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"87.0\" cy=\"52.4\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"85.6\" cy=\"50.9\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"34.6\" cy=\"78.2\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"33.2\" cy=\"76.7\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"56.2\" cy=\"23.0\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"54.8\" cy=\"21.5\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"77.8\" cy=\"79.0\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"76.4\" cy=\"77.5\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"23.3\" cy=\"52.0\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"21.9\" cy=\"50.5\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"82.5\" cy=\"34.9\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"81.1\" cy=\"33.4\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"50.0\" cy=\"88.2\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"48.6\" cy=\"86.7\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"37.8\" cy=\"26.1\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"36.4\" cy=\"24.6\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"89.3\" cy=\"64.1\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"87.9\" cy=\"62.6\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"24.9\" cy=\"71.0\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"23.5\" cy=\"69.5\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"68.3\" cy=\"21.8\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"66.9\" cy=\"20.3\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"69.5\" cy=\"88.1\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"68.1\" cy=\"86.6\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"23.3\" cy=\"39.5\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"21.9\" cy=\"38.0\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"90.9\" cy=\"44.2\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"89.5\" cy=\"42.7\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"37.3\" cy=\"86.9\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"35.9\" cy=\"85.4\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"48.2\" cy=\"18.5\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"46.8\" cy=\"17.0\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"86.7\" cy=\"76.8\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"85.3\" cy=\"75.3\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"18.2\" cy=\"59.7\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"16.8\" cy=\"58.2\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"80.9\" cy=\"25.7\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"79.5\" cy=\"24.2\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"57.4\" cy=\"93.8\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"56.0\" cy=\"92.3\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"28.5\" cy=\"27.1\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"27.1\" cy=\"25.6\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"95.5\" cy=\"57.0\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"94.1\" cy=\"55.5\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"25.2\" cy=\"80.4\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"23.8\" cy=\"78.9\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"61.6\" cy=\"15.1\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"60.2\" cy=\"13.6\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"79.0\" cy=\"88.5\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"77.6\" cy=\"87.0\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"16.1\" cy=\"45.8\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"14.7\" cy=\"44.3\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"91.9\" cy=\"34.6\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"90.5\" cy=\"33.1\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"43.2\" cy=\"94.6\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"41.8\" cy=\"93.1\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"38.6\" cy=\"16.8\" r=\"1.7\" fill=\"#fffdf0\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"37.2\" cy=\"15.3\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"95.0\" cy=\"71.5\" r=\"1.7\" fill=\"#f7efdc\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"93.6\" cy=\"70.0\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><circle cx=\"15.8\" cy=\"69.3\" r=\"1.7\" fill=\"#e1d5be\" stroke=\"#ad6618\" stroke-opacity=\".28\" stroke-width=\".65\"/><circle cx=\"14.4\" cy=\"67.8\" r=\"0.459\" fill=\"#fff5bb\" opacity=\".65\"/><ellipse cx=\"36\" cy=\"25\" rx=\"17\" ry=\"8\" fill=\"white\"/><path d=\"M23 79Q55 104 89 78\" fill=\"none\" stroke=\"#fffdf0\" stroke-width=\"4\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#fff4fa\"/><stop offset=\".37\" stop-color=\"#ff91c2\"/><stop offset=\".78\" stop-color=\"#ff91c2\"/><stop offset=\"1\" stop-color=\"#dd4190\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><path d=\"M5 34L59 7 106 34V77L56 107 5 79Z\" fill=\"#d84c8b\" stroke=\"#a62c6a\" stroke-width=\"2\"/><path d=\"M5 34L59 7 106 34 56 65Z\" fill=\"url(#g)\" stroke=\"#ffc9df\" stroke-width=\"2\"/><path d=\"M5 49L56 79 106 49M5 65L56 95 106 65\" fill=\"none\" stroke=\"#ffe0e9\" stroke-width=\"7\"/><path d=\"M22 33L58 16 88 33\" fill=\"none\" stroke=\"#fff\" stroke-width=\"5\" opacity=\".85\"/></svg>"]
	for source in sources:
		var img := Image.new()
		if img.load_svg_from_string(source) == OK:
			candy_icons.append(ImageTexture.create_from_image(img))
		else:
			img = Image.create(256, 256, false, Image.FORMAT_RGBA8)
			img.fill(Color("#f5a623"))
			candy_icons.append(ImageTexture.create_from_image(img))

func decorate_button(button: Button) -> void:
	button.custom_minimum_size.y = 88
	button.add_theme_font_size_override("font_size", 38)
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#ed248a") if state == "normal" else Color("#bc166b")
		style.set_corner_radius_all(32)
		style.set_border_width_all(3)
		style.border_color = Color("#ffcb74")
		style.shadow_color = Color("#65146e88")
		style.shadow_size = 8
		style.shadow_offset = Vector2(0, 5)
		button.add_theme_stylebox_override(state, style)

func build_home() -> void:
	home_panel = CenterContainer.new()
	add_child(home_panel)
	home_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 720
	col.add_theme_constant_override("separation", 15)
	home_panel.add_child(col)
	var logo_top := make_label("MITTAI", 150)
	logo_top.add_theme_color_override("font_color", Color("#ffd83b"))
	logo_top.add_theme_constant_override("outline_size", 18)
	col.add_child(logo_top)
	var logo_bottom := make_label("CRUSH", 146)
	logo_bottom.add_theme_color_override("font_color", Color("#ff74b9"))
	logo_bottom.add_theme_constant_override("outline_size", 18)
	col.add_child(logo_bottom)
	col.add_child(make_label("Match. Crush. Celebrate.", 40))
	col.add_child(make_reward_hud())
	home_player = make_label(player.username, 32)
	col.add_child(home_player)
	mascot_canvas = Control.new()
	mascot_canvas.custom_minimum_size = Vector2(720, 260)
	mascot_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(mascot_canvas)
	mascot_canvas.draw.connect(draw_mascot)
	var play := Button.new()
	play.text = "PLAY"
	decorate_button(play)
	play.custom_minimum_size.y = 150
	play.add_theme_font_size_override("font_size", 72)
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#58d319") if state == "normal" else Color("#279b15")
		style.shadow_color = Color("#185d19")
		style.shadow_size = 14
		style.shadow_offset = Vector2(0, 9)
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
	var audio_button := Button.new()
	audio_button.text = "Sound: On" if sound_enabled else "Sound: Off"
	decorate_button(audio_button)
	col.add_child(audio_button)
	audio_button.pressed.connect(func():
		sound_enabled = not sound_enabled
		audio_button.text = "Sound: On" if sound_enabled else "Sound: Off"
		var cfg := ConfigFile.new()
		cfg.set_value("audio", "enabled", sound_enabled)
		cfg.save("user://audio.cfg")
		if not sound_enabled:
			sound.stop()
			music.stop()
		else:
			music.play()
	)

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
	path_canvas = Control.new()
	path_canvas.custom_minimum_size = Vector2(860, 1250)
	col.add_child(path_canvas)
	path_canvas.draw.connect(draw_path)
	for n in range(1, 21):
		var b := Button.new()
		decorate_button(b)
		b.size = Vector2(112, 88)
		b.position = level_position(n) - b.size / 2.0
		b.pressed.connect(open_level.bind(n))
		path_canvas.add_child(b)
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
		map_buttons[i].text = str(i + 1) if i + 1 <= highest else "•"
		map_buttons[i].disabled = i + 1 > highest
	map_panel.show()
	path_canvas.queue_redraw()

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
	for hud in hud_canvases:
		hud.queue_redraw()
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
	var full: bool = rewards.lives >= 3
	var index: int = rewards.spin()
	if index < 0:
		return
	spinning = true
	play_sound("combo")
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
	play_sound("win")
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
	for i in range(6):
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

func level_position(n: int) -> Vector2:
	var t := float(n - 1)
	return Vector2(430.0 + 300.0 * sin(t * 0.69), 1180.0 - t * 59.0)

func draw_path() -> void:
	var track := PackedVector2Array()
	for k in range(191):
		var t := float(k) / 10.0
		track.append(Vector2(430.0 + 300.0 * sin(t * 0.69), 1180.0 - t * 59.0))
	path_canvas.draw_polyline(track, Color("#ad5caa"), 44.0, true)
	path_canvas.draw_polyline(track, Color("#ffe8a1"), 30.0, true)
	for n in range(1, highest + 1):
		path_canvas.draw_circle(level_position(n), 64.0, Color("#fff2bc"))

func draw_land(land: Control) -> void:
	var w := land.size.x
	var h := land.size.y
	for i in range(7):
		var x := w * float(i) / 6.0
		land.draw_circle(Vector2(x, h * 0.94), w * 0.24, Color("#9fe6b1"))
		land.draw_circle(Vector2(x + w * 0.06, h * 1.04), w * 0.23, Color("#6bc8a6"))
	for i in range(10):
		var x := w * float((i * 37 + 13) % 100) / 100.0
		var y := h * (0.05 + float((i * 23) % 30) / 100.0)
		land.draw_circle(Vector2(x, y), 18.0 + float(i % 3) * 7.0, Color("#ffffff66"))
	for i in range(6):
		var x := w * (0.035 if i % 2 == 0 else 0.965)
		var y := h * (0.28 + float(i / 2) * 0.22)
		land.draw_line(Vector2(x, y), Vector2(x, y + 125), Color("#fff0db"), 13.0, true)
		land.draw_circle(Vector2(x, y), 43.0, Color("#f35fa0") if i % 2 == 0 else Color("#fdb653"))
		land.draw_arc(Vector2(x, y), 27.0, 0.1, TAU - 0.4, 40, Color("#fff4e4"), 8.0, true)

func candy_sprite(index: int) -> TextureRect:
	var sprite := TextureRect.new()
	sprite.texture = buttons[index].icon
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.add_child(sprite)
	sprite.size = buttons[index].size - Vector2(4, 4)
	sprite.global_position = buttons[index].global_position + Vector2(2, 2)
	return sprite

func animate_swap(a: int, b: int) -> void:
	var first := candy_sprite(a)
	var second := candy_sprite(b)
	var p := first.position
	var q := second.position
	buttons[a].icon = null
	buttons[b].icon = null
	var tween := create_tween().set_parallel(true)
	tween.tween_property(first, "position", q, 0.13).set_trans(Tween.TRANS_SINE)
	tween.tween_property(second, "position", p, 0.13).set_trans(Tween.TRANS_SINE)
	await tween.finished
	first.queue_free()
	second.queue_free()

func animate_fall() -> void:
	var sprites: Array[TextureRect] = []
	var indices: Array[int] = []
	var tween := create_tween().set_parallel(true)
	var stride := buttons[Board.SIZE].global_position.y - buttons[0].global_position.y
	for key in board.fall_sources:
		var i: int = key
		var row := floori(float(i) / Board.SIZE)
		var source: int = board.fall_sources[i]
		if row == source:
			continue
		var sprite := candy_sprite(i)
		var destination := sprite.position
		sprite.position.y -= float(row - source) * stride
		buttons[i].icon = null
		indices.append(i)
		sprites.append(sprite)
		tween.tween_property(sprite, "position", destination, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if sprites.is_empty():
		tween.kill()
		return
	await tween.finished
	for sprite in sprites:
		sprite.queue_free()
	for i in indices:
		buttons[i].icon = tile_texture(i)

func spawn_sparks(hit: Array[int]) -> void:
	for index in hit:
		var center := buttons[index].global_position + buttons[index].size / 2.0
		for k in range(8 if hit.size() < 16 else 4):
			var spark := ColorRect.new()
			spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			spark.color = [Color("#fff1a0"), Color("#ff77b9"), Color("#a7f7ff")][k % 3]
			spark.size = Vector2(18, 18)
			fx.add_child(spark)
			spark.global_position = center
			var direction := Vector2.from_angle(float(k) * TAU / 8.0 + randf())
			var tween := create_tween().set_parallel(true)
			tween.tween_property(spark, "position", spark.position + direction * randf_range(45, 130), 0.40)
			tween.tween_property(spark, "modulate:a", 0.0, 0.40)
			tween.chain().tween_callback(spark.queue_free)

func build_audio() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://audio.cfg") == OK:
		sound_enabled = bool(cfg.get_value("audio", "enabled", true))
	sound = AudioStreamPlayer.new()
	sound.volume_db = -12
	add_child(sound)
	tones["match"] = make_tone([660.0, 880.0], 0.075)
	tones["combo"] = make_tone([523.25, 659.25, 783.99, 1046.5], 0.065)
	tones["invalid"] = make_tone([260.0, 190.0], 0.09)
	tones["win"] = make_tone([523.25, 659.25, 783.99, 1046.5, 1318.5], 0.12)
	tones["blast"] = make_blast()
	music = AudioStreamPlayer.new()
	music.volume_db = -20
	add_child(music)
	music.stream = make_music()
	if sound_enabled:
		music.play()

func make_tone(notes: Array, duration: float) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * notes.size() * 2)
	for n in range(notes.size()):
		for i in range(count):
			var t := float(i) / rate
			var envelope := minf(1.0, t / 0.008) * pow(1.0 - float(i) / count, 1.6)
			var wave := sin(TAU * float(notes[n]) * t) + 0.18 * sin(TAU * float(notes[n]) * 2.0 * t)
			bytes.encode_s16((n * count + i) * 2, int(wave * envelope * 11000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	return stream

func play_sound(key: String) -> void:
	if sound_enabled and tones.has(key):
		sound.stream = tones[key]
		sound.play()

func tile_texture(i: int) -> Texture2D:
	if board.cells[i] == Board.INGREDIENT:
		return ingredient_icon
	if not board.playable(i):
		return null
	var art: int = active_palette[board.cells[i]]
	var power: int = board.specials.get(i, 0)
	if power == 0:
		return candy_icons[art]
	var key := art * 10 + power
	if power_icons.has(key):
		return power_icons[key]
	var img := candy_icons[art].get_image()
	var w := img.get_width()
	var h := img.get_height()
	for y in range(h):
		for x in range(w):
			var p := img.get_pixel(x,y)
			if p.a < 0.8:
				continue
			var mark := false
			match power:
				Board.ROW: mark = y % 52 < 14
				Board.COLUMN: mark = x % 52 < 14
				Board.AREA: mark = absi(x-floori(float(w)/2.0)) < 7 or absi(y-floori(float(h)/2.0)) < 7
				Board.CROSS: mark = absi(x-y) < 5 or absi(x+y-w) < 5
				Board.RAINBOW:
					p = Color.from_hsv(fposmod(float(x+y)/150.0,1.0),0.85,1.0,p.a)
					mark = (x%15 < 4 and y%15 < 4)
			if mark:
				p = p.lerp(Color("#fff7c1"),0.92)
			img.set_pixel(x,y,p)
	var tex := ImageTexture.create_from_image(img)
	power_icons[key] = tex
	return tex

func make_blast() -> AudioStreamWAV:
	var rate := 22050
	var count := floori(float(rate)/3.0)
	var data := PackedByteArray()
	data.resize(count * 2)
	var gen := RandomNumberGenerator.new()
	gen.seed = 7284
	for i in range(count):
		var t := float(i)/rate
		var envelope := exp(-t*16.0)
		var v := (gen.randf_range(-1.0,1.0)*0.5 + sin(TAU*(130.0*t-100.0*t*t))*0.5)*envelope
		data.encode_s16(i*2,int(v*22000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = data
	return stream

func make_music() -> AudioStreamWAV:
	# Original 16-bar instrumental motif: plucked lead, chord arpeggio and bass.
	var melody := [72,76,79,81,79,76,74,76, 71,74,79,83,81,79,74,71, 69,72,76,79,81,76,72,76, 67,71,74,77,76,74,71,67, 72,76,84,79,81,79,76,74, 71,74,79,81,83,81,79,74, 69,72,76,81,79,76,72,69, 67,71,74,79,77,74,71,74]
	var chords := [[48,60,64,67],[43,59,62,67],[45,57,60,64],[43,55,59,62],[48,60,64,67],[43,59,62,67],[45,57,60,64],[43,55,59,62]]
	var rate := 22050
	var beat := 5500
	var length := melody.size()*beat
	var bytes := PackedByteArray()
	bytes.resize(length*2)
	for i in range(length):
		var note := floori(float(i)/beat)
		var t := float(i%beat)/rate
		var f := 440.0*pow(2.0,(float(melody[note])-69.0)/12.0)
		var chord: Array = chords[floori(float(note)/8.0)]
		var bass := 440.0*pow(2.0,(float(chord[0])-69.0)/12.0)
		var arp := 440.0*pow(2.0,(float(chord[1+note%3])-69.0)/12.0)
		var env := minf(1.0,t/0.009)*exp(-t*8.0)*minf(1.0,(float(beat)/rate-t)/0.02)
		var lead := (sin(TAU*f*t)+0.35*sin(TAU*f*2.0*t)+0.12*sin(TAU*f*3.0*t))*env
		var backing := sin(TAU*arp*t)*env*0.45 + sin(TAU*bass*t)*env*0.42
		var tick := sin(TAU*950.0*t)*exp(-t*65.0)*minf(1.0,t/0.004)*0.12
		bytes.encode_s16(i*2,int(clampf((lead+backing+tick)*0.35,-1.0,1.0)*28000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = length
	return stream

func build_celebration() -> void:
	celebration = PanelContainer.new()
	add_child(celebration)
	celebration.custom_minimum_size = Vector2(860, 730)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#fff0c9")
	style.border_color = Color("#ffcb32")
	style.set_border_width_all(12)
	style.set_corner_radius_all(48)
	style.shadow_color = Color("#6e165bbb")
	style.shadow_size = 25
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		style.set_content_margin(side, 30)
	celebration.add_theme_stylebox_override("panel", style)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 25)
	celebration.add_child(col)
	celebration_title = make_label("", 72)
	celebration_title.add_theme_color_override("font_color", Color("#ffb321"))
	col.add_child(celebration_title)
	celebration_score = make_label("", 46)
	celebration_score.add_theme_color_override("font_color", Color("#a92672"))
	celebration_score.add_theme_constant_override("outline_size", 0)
	col.add_child(celebration_score)
	celebration_next = Button.new()
	decorate_button(celebration_next)
	celebration_next.custom_minimum_size.y = 130
	col.add_child(celebration_next)
	celebration_next.pressed.connect(func():
		celebration.hide()
		if score >= target and level < 20:
			advance_level()
		else:
			restart_level()
	)
	var back := Button.new()
	back.text = "Level Map"
	decorate_button(back)
	col.add_child(back)
	back.pressed.connect(func():
		celebration.hide()
		show_map()
	)
	celebration.hide()

func show_celebration(won: bool) -> void:
	celebration_title.text = "★ ★ ★\nSWEET VICTORY!" if won else "SO CLOSE!"
	celebration_score.text = "Level %d complete\nScore %d\n+50 coins" % [level, score] if won else "Score %d / %d\nOne life lost" % [score,target]
	celebration_next.text = "NEXT LEVEL" if won and level < 20 else "PLAY AGAIN"
	celebration.show()
	celebration.size = celebration.get_combined_minimum_size()
	celebration.position = (size - celebration.size) / 2.0
	celebration.pivot_offset = celebration.size / 2.0
	celebration.scale = Vector2(0.65,0.65)
	var tween := create_tween()
	tween.tween_property(celebration, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func build_booster_icons() -> void:
	var sources: Array[String] = ["<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#fff5a1\"/><stop offset=\".37\" stop-color=\"#ffb916\"/><stop offset=\".78\" stop-color=\"#ffb916\"/><stop offset=\"1\" stop-color=\"#bd7410\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><g transform=\"rotate(-35 56 55)\"><rect x=\"48\" y=\"39\" width=\"17\" height=\"65\" rx=\"8\" fill=\"#b87524\" stroke=\"#fff0ae\" stroke-width=\"3\"/><rect x=\"15\" y=\"14\" width=\"80\" height=\"40\" rx=\"14\" fill=\"url(#g)\" stroke=\"#bf7f12\" stroke-width=\"3\"/><ellipse cx=\"36\" cy=\"22\" rx=\"14\" ry=\"5\" fill=\"#fff7cf\"/></g></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#fff7ad\"/><stop offset=\".37\" stop-color=\"#ffd044\"/><stop offset=\".78\" stop-color=\"#ffd044\"/><stop offset=\"1\" stop-color=\"#ce790a\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><path d=\"M12 25H24C49 25 65 80 85 80H96M82 67L100 80 82 93M12 80H24C49 80 65 25 85 25H96M82 12L100 25 82 38\" stroke=\"#a34503\" stroke-width=\"18\" stroke-linecap=\"round\" stroke-linejoin=\"round\" fill=\"none\"/><path d=\"M12 25H24C49 25 65 80 85 80H96M82 67L100 80 82 93M12 80H24C49 80 65 25 85 25H96M82 12L100 25 82 38\" stroke=\"#ffce36\" stroke-width=\"12\" stroke-linecap=\"round\" stroke-linejoin=\"round\" fill=\"none\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"256\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"18%\" r=\"87%\"><stop stop-color=\"#caffad\"/><stop offset=\".37\" stop-color=\"#48c72b\"/><stop offset=\".78\" stop-color=\"#48c72b\"/><stop offset=\"1\" stop-color=\"#238318\"/></radialGradient><linearGradient id=\"shine\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop stop-color=\"white\" stop-opacity=\".95\"/><stop offset=\"1\" stop-color=\"white\" stop-opacity=\"0\"/></linearGradient></defs><ellipse cx=\"56\" cy=\"102\" rx=\"45\" ry=\"7\" fill=\"#331253\" opacity=\".33\"/><circle cx=\"56\" cy=\"54\" r=\"47\" fill=\"url(#g)\" stroke=\"#b37c0a\" stroke-width=\"3\"/><path d=\"M22 53H45M33.5 42V64\" stroke=\"white\" stroke-width=\"8\" stroke-linecap=\"round\"/><path d=\"M56 36H83M56 36V53H75Q90 53 87 67Q84 82 57 78\" stroke=\"white\" stroke-width=\"8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" fill=\"none\"/></svg>"]
	var names: Array[String] = ["Hammer", "Shuffle", "+5 Moves"]
	for i in range(sources.size()):
		var img := Image.new()
		if img.load_svg_from_string(sources[i]) == OK:
			booster_icons[names[i]] = ImageTexture.create_from_image(img)
		else:
			booster_icons[names[i]] = candy_icons[i]

func _process(delta: float) -> void:
	world_time += delta
	if is_instance_valid(mascot_canvas) and mascot_canvas.is_visible_in_tree():
		mascot_canvas.queue_redraw()
	if is_instance_valid(sparkle_canvas):
		sparkle_canvas.queue_redraw()

func make_reward_hud() -> Control:
	var hud := Control.new()
	hud.custom_minimum_size = Vector2(720, 85)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(draw_reward_hud.bind(hud))
	hud.resized.connect(hud.queue_redraw)
	hud_canvases.append(hud)
	return hud

func draw_reward_hud(hud: Control) -> void:
	var w := hud.size.x
	var font := ThemeDB.fallback_font
	var left := Vector2(w*0.25, 42)
	var right := Vector2(w*0.75, 42)
	for center in [left, right]:
		var panel := StyleBoxFlat.new()
		panel.bg_color = Color("#79206e")
		panel.border_color = Color("#ffd764")
		panel.set_border_width_all(4)
		panel.set_corner_radius_all(35)
		hud.draw_style_box(panel, Rect2(center-Vector2(150,34),Vector2(300,68)))
	var heart := left - Vector2(102,0)
	draw_heart(hud,heart,25.0)
	hud.draw_string(font,left-Vector2(62,-12),str(rewards.lives)+"/3",HORIZONTAL_ALIGNMENT_LEFT,-1,34,Color.WHITE)
	var coin := right - Vector2(104,0)
	hud.draw_circle(coin,25,Color("#b56d09"))
	hud.draw_circle(coin-Vector2(0,3),23,Color("#ffdf36"))
	hud.draw_arc(coin-Vector2(0,3),16,0,TAU,36,Color("#fff4a8"),3,true)
	hud.draw_string(font,coin-Vector2(9,-7),"★",HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("#b56d09"))
	hud.draw_string(font,right-Vector2(64,-12),str(rewards.coins),HORIZONTAL_ALIGNMENT_LEFT,-1,34,Color.WHITE)
	if rewards.lives < 3:
		hud.draw_string(font,left+Vector2(12,10),clock_text(rewards.next_life-rewards.now()),HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("#ffe78e"))

func draw_heart(canvas: Control, p: Vector2, r: float) -> void:
	var vertices := PackedVector2Array()
	for i in range(65):
		var t := float(i)*TAU/64.0
		vertices.append(p+Vector2(16.0*pow(sin(t),3.0),-(13.0*cos(t)-5.0*cos(2*t)-2.0*cos(3*t)-cos(4*t)))*r/18.0)
	canvas.draw_colored_polygon(vertices,Color("#ff286b"))
	canvas.draw_circle(p+Vector2(-r*0.36,-r*0.35),r*0.22,Color("#ffb3d3"))

func build_sparkles() -> void:
	sparkle_canvas = Control.new()
	sparkle_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sparkle_canvas)
	sparkle_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sparkle_canvas.draw.connect(draw_sparkles)

func draw_sparkles() -> void:
	var bounds := sparkle_canvas.size
	for i in range(22):
		var phase := world_time*0.55+float(i)*1.77
		var p := Vector2(bounds.x*float((i*37+11)%100)/100.0,bounds.y*float((i*61+17)%100)/100.0)
		p.y += sin(phase)*17.0
		var r := 5.0+4.0*sin(phase)
		var tint := Color(1.0,0.95,0.72,0.25+0.22*sin(phase))
		sparkle_canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r*2),p+Vector2(r*0.5,-r*0.5),p+Vector2(r*2,0),p+Vector2(r*0.5,r*0.5),p+Vector2(0,r*2),p+Vector2(-r*0.5,r*0.5),p+Vector2(-r*2,0),p+Vector2(-r*0.5,-r*0.5)]),tint)

func draw_mascot() -> void:
	var c := mascot_canvas.size*0.5+Vector2(0,sin(world_time*2.5)*9.0)
	mascot_canvas.draw_set_transform(c)
	mascot_canvas.draw_circle(Vector2(0,90),74,Color("#66155733"))
	mascot_canvas.draw_texture_rect(candy_icons[3],Rect2(-108,-108,216,216),false)
	mascot_canvas.draw_line(Vector2(-74,5),Vector2(-120,-20+sin(world_time*4.0)*15.0),Color("#d78a19"),19,true)
	mascot_canvas.draw_line(Vector2(74,5),Vector2(119,-10),Color("#d78a19"),19,true)
	mascot_canvas.draw_circle(Vector2(-123,-22+sin(world_time*4.0)*15.0),15,Color("#fff1cf"))
	mascot_canvas.draw_circle(Vector2(121,-10),15,Color("#fff1cf"))
	for x in [-32.0,32.0]:
		mascot_canvas.draw_circle(Vector2(x,-16),20,Color.WHITE)
		if fposmod(world_time,4.0)>3.85:
			mascot_canvas.draw_line(Vector2(x-12,-16),Vector2(x+12,-16),Color("#602638"),5,true)
		else:
			mascot_canvas.draw_circle(Vector2(x+3,-13),11,Color("#54223c"))
			mascot_canvas.draw_circle(Vector2(x+6,-17),4,Color.WHITE)
	mascot_canvas.draw_arc(Vector2(0,10),23,0.1,PI-0.1,28,Color("#76301c"),6,true)
	mascot_canvas.draw_circle(Vector2(-51,15),10,Color("#ff7182"))
	mascot_canvas.draw_circle(Vector2(51,15),10,Color("#ff7182"))
	mascot_canvas.draw_set_transform(Vector2.ZERO)

func build_splash() -> void:
	splash = ColorRect.new()
	splash.color = Color("#9a197d")
	splash.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(splash)
	splash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	splash.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation",30)
	center.add_child(col)
	var brand := make_label("MITTAI\nCRUSH",150)
	brand.add_theme_color_override("font_color",Color("#ffe463"))
	col.add_child(brand)
	var candy := TextureRect.new()
	candy.texture = candy_icons[3]
	candy.custom_minimum_size = Vector2(250,250)
	candy.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	candy.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	col.add_child(candy)
	col.add_child(make_label("A world of sweet adventures",40))
	var tween := create_tween()
	tween.tween_interval(1.1)
	tween.tween_property(splash,"modulate:a",0.0,0.4)
	tween.tween_callback(splash.queue_free)

func configure_objective() -> void:
	blockers.clear()
	collected = 0
	collect_goal = 0
	blocker_goal = 0
	collect_type = (level - 1) % Board.TYPES
	objective_mode = 4 if board.ingredient_goal > 0 else (0 if level <= 2 else (level - 2) % 4)
	if objective_mode == 1:
		collect_goal = 12 + level
		moves = 26 + floori(float(level)/6.0)
	elif objective_mode == 4:
		moves = 32
	elif objective_mode >= 2:
		var positions: Array[int] = [18,19,20,21,26,27,28,29,34,35,36,37,42,43,44,45,9,14,49,54]
		var count := mini(20, 5 + floori(float(level)/2.0))
		for k in range(count):
			var index := positions[(k + level * 3) % positions.size()]
			if not board.playable(index):
				continue
			var layers := 2 if objective_mode == 3 and k % 3 == 0 else 1
			blockers[index] = layers
			blocker_goal += layers
		moves = 26 + floori(float(level)/5.0)

func apply_objective_hits(hit: Array[int]) -> void:
	for i in hit:
		if objective_mode == 1 and board.cells[i] == collect_type:
			collected += 1
		if blockers.has(i):
			var layers: int = blockers[i] - 1
			if layers <= 0:
				blockers.erase(i)
			else:
				blockers[i] = layers

func objective_total() -> int:
	if objective_mode == 4:
		return board.ingredient_goal
	if objective_mode == 1:
		return collect_goal
	if objective_mode >= 2:
		return blocker_goal
	return target

func objective_progress() -> int:
	if objective_mode == 4:
		return board.delivered
	if objective_mode == 1:
		return mini(collected,collect_goal)
	if objective_mode >= 2:
		var remaining := 0
		for value in blockers.values():
			remaining += int(value)
		return blocker_goal - remaining
	return mini(score,target)

func objective_complete() -> bool:
	return objective_progress() >= objective_total()

func objective_text() -> String:
	if objective_mode == 4:
		return "Deliver golden mangoes: %d / %d" % [board.delivered,board.ingredient_goal]
	if objective_mode == 1:
		return "Collect %s: %d / %d" % [NAMES[active_palette[collect_type]],objective_progress(),collect_goal]
	if objective_mode >= 2:
		return "%s layers: %d / %d" % ["Ice" if objective_mode == 2 else "Chocolate",objective_progress(),blocker_goal]
	return "Target score: %d / %d" % [score,target]

func build_ingredient_icon() -> void:
	var img := Image.new()
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 112 112"><defs><radialGradient id="g" cx="30%" cy="23%" r="85%"><stop stop-color="#fffab1"/><stop offset=".4" stop-color="#ffd735"/><stop offset="1" stop-color="#d9750a"/></radialGradient></defs><ellipse cx="56" cy="103" rx="37" ry="6" fill="#532534" opacity=".35"/><path d="M53 16C87 9 106 35 98 62C90 90 57 108 30 93C2 78 10 48 28 31Z" fill="url(#g)" stroke="#bc790c" stroke-width="3"/><path d="M54 19Q61 0 84 7Q78 25 54 19Z" fill="#4ac935" stroke="#248a29" stroke-width="2"/><path d="M27 50Q32 31 48 28" fill="none" stroke="#fff8c3" stroke-width="7" stroke-linecap="round"/><path d="M56 59V84M44 73L56 87L68 73" stroke="#fff9d5" stroke-width="6" stroke-linecap="round" stroke-linejoin="round" fill="none"/></svg>'
	if img.load_svg_from_string(svg) == OK:
		ingredient_icon = ImageTexture.create_from_image(img)
	else:
		ingredient_icon = candy_icons[6]
