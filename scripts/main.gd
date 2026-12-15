extends Control

const Board = preload("res://scripts/board.gd")
const COLORS = [Color("#f5a623"), Color("#ee7733"), Color("#e6e0bd"), Color("#995033"), Color("#ec70a5"), Color("#faf4ee")]
const NAMES = ["Red Jelly", "Blue Swirl", "Green Gummy", "Motichoor Laddu", "Jalebi", "Kaju Katli", "Lemon Drop", "Purple Berry", "Orange Candy", "Gulab Jamun", "Rasgulla", "Pink Barfi"]
const PALETTES = [[0,1,2,3,4,5],[6,7,8,9,10,11],[0,7,2,3,10,11],[6,1,8,9,4,5]]
var active_palette: Array = PALETTES[0]
var path_canvas: Control
var board = Board.new()
var fx: Control
var sound: AudioStreamPlayer
var music: AudioStreamPlayer
var power_icons: Dictionary = {}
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
		button.icon = tile_texture(i)
		button.add_theme_color_override("icon_disabled_color", Color.WHITE)
		button.modulate = Color(1.4, 1.4, 1.4, 0.2) if i in clearing else Color.WHITE
		button.tooltip_text = NAMES[active_palette[t]] + (" • Power sweet" if board.specials.has(i) else "")
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#5b197e") if (i + floori(float(i)/8.0)) % 2 == 0 else Color("#8135a8")
		style.set_corner_radius_all(13)
		style.content_margin_left = 1
		style.content_margin_right = 1
		style.content_margin_top = 1
		style.content_margin_bottom = 1
		style.set_border_width_all(6 if i == selected else 2)
		style.border_color = Color("#fff700") if i == selected else Color("#c96be4")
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
	var sources: Array[String] = ["<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#ff9d9a\"/><stop offset=\"1\" stop-color=\"#bb123b\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><path d=\"M17 48C8 20 40 9 54 32S73 49 87 33C109 12 117 66 89 85S32 88 17 48Z\" fill=\"url(#g)\" stroke=\"#9c1336\" stroke-width=\"2\"/><path d=\"M25 39Q24 22 40 27\" fill=\"none\" stroke=\"#fff\" stroke-width=\"6\" stroke-linecap=\"round\" opacity=\".8\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#83edff\"/><stop offset=\"1\" stop-color=\"#1459c9\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><circle cx=\"56\" cy=\"55\" r=\"43\" fill=\"url(#g)\" stroke=\"#174dbb\" stroke-width=\"2\"/><path d=\"M20 37Q49 57 87 24M15 58Q50 79 96 44M27 81Q63 91 94 67\" fill=\"none\" stroke=\"#86edff\" stroke-width=\"8\" opacity=\".8\"/><ellipse cx=\"40\" cy=\"28\" rx=\"14\" ry=\"6\" fill=\"#fff\" opacity=\".7\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#b6ff69\"/><stop offset=\"1\" stop-color=\"#159437\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><rect x=\"15\" y=\"15\" width=\"82\" height=\"82\" rx=\"24\" fill=\"url(#g)\" stroke=\"#198134\" stroke-width=\"2\"/><rect x=\"24\" y=\"24\" width=\"64\" height=\"64\" rx=\"18\" fill=\"none\" stroke=\"#c9ff9c\" stroke-width=\"5\" opacity=\".5\"/><ellipse cx=\"40\" cy=\"29\" rx=\"14\" ry=\"5\" fill=\"#fff\" opacity=\".8\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#ffe27b\"/><stop offset=\"1\" stop-color=\"#cc6908\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><circle cx=\"56\" cy=\"55\" r=\"43\" fill=\"url(#g)\" stroke=\"#b65b07\" stroke-width=\"2\"/><circle cx=\"56.0\" cy=\"55.0\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"54.5\" cy=\"53.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"52.6\" cy=\"58.1\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"51.1\" cy=\"56.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"56.6\" cy=\"48.5\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"55.1\" cy=\"46.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"60.8\" cy=\"61.3\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"59.3\" cy=\"59.6\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"47.0\" cy=\"53.4\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"45.5\" cy=\"51.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"64.7\" cy=\"49.5\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"63.2\" cy=\"47.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"53.1\" cy=\"65.9\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"51.6\" cy=\"64.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"50.4\" cy=\"44.2\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"48.9\" cy=\"42.5\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"68.2\" cy=\"59.5\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"66.7\" cy=\"57.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"43.3\" cy=\"60.3\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"41.8\" cy=\"58.6\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"62.2\" cy=\"41.9\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"60.7\" cy=\"40.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"60.6\" cy=\"69.5\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"59.1\" cy=\"67.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"42.2\" cy=\"47.0\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"40.7\" cy=\"45.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"72.2\" cy=\"51.4\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"70.7\" cy=\"49.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"46.1\" cy=\"69.0\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"44.6\" cy=\"67.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"53.7\" cy=\"37.4\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"52.2\" cy=\"35.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"70.0\" cy=\"66.8\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"68.5\" cy=\"65.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"37.1\" cy=\"55.8\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"35.6\" cy=\"54.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"69.8\" cy=\"41.3\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"68.3\" cy=\"39.6\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"55.1\" cy=\"75.0\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"53.6\" cy=\"73.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"42.8\" cy=\"39.2\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"41.3\" cy=\"37.5\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"76.8\" cy=\"57.8\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"75.3\" cy=\"56.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"38.3\" cy=\"67.3\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"36.8\" cy=\"65.6\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"60.8\" cy=\"33.5\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"59.3\" cy=\"31.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"67.2\" cy=\"74.5\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"65.7\" cy=\"72.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"34.1\" cy=\"48.0\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"32.6\" cy=\"46.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"77.2\" cy=\"45.2\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"75.7\" cy=\"43.5\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"46.8\" cy=\"77.0\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"45.3\" cy=\"75.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"47.8\" cy=\"32.1\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"46.3\" cy=\"30.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"77.9\" cy=\"66.5\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"76.4\" cy=\"64.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"31.7\" cy=\"61.4\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"30.2\" cy=\"59.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"69.8\" cy=\"33.5\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"68.3\" cy=\"31.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"60.4\" cy=\"80.6\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"58.9\" cy=\"78.9\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"35.2\" cy=\"38.9\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"33.7\" cy=\"37.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"82.7\" cy=\"52.8\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"81.2\" cy=\"51.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"37.6\" cy=\"74.9\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"36.1\" cy=\"73.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"56.1\" cy=\"27.5\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"54.6\" cy=\"25.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"74.8\" cy=\"75.7\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"73.3\" cy=\"74.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"27.8\" cy=\"52.4\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"26.3\" cy=\"50.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"78.8\" cy=\"37.7\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"77.3\" cy=\"36.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"50.8\" cy=\"83.6\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"49.3\" cy=\"81.9\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"40.3\" cy=\"30.1\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"38.8\" cy=\"28.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"84.7\" cy=\"62.9\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"83.2\" cy=\"61.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"29.2\" cy=\"68.7\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"27.7\" cy=\"67.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"66.6\" cy=\"26.5\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"65.1\" cy=\"24.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"67.6\" cy=\"83.5\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"66.1\" cy=\"81.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"27.9\" cy=\"41.7\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"26.4\" cy=\"40.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"86.1\" cy=\"45.7\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"84.6\" cy=\"44.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"39.9\" cy=\"82.4\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"38.4\" cy=\"80.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"49.3\" cy=\"23.6\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"47.8\" cy=\"21.9\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"82.5\" cy=\"73.8\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"81.0\" cy=\"72.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"23.5\" cy=\"59.1\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"22.0\" cy=\"57.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"77.4\" cy=\"29.8\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"75.9\" cy=\"28.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"57.2\" cy=\"88.4\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"55.7\" cy=\"86.7\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"32.3\" cy=\"31.0\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"30.8\" cy=\"29.3\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"90.0\" cy=\"56.7\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"88.5\" cy=\"55.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"29.5\" cy=\"76.9\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"28.0\" cy=\"75.2\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"60.8\" cy=\"20.7\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"59.3\" cy=\"19.0\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"75.8\" cy=\"83.8\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"74.3\" cy=\"82.1\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"21.6\" cy=\"47.1\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"20.1\" cy=\"45.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"86.9\" cy=\"37.5\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"85.4\" cy=\"35.8\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"44.9\" cy=\"89.1\" r=\"5.2\" fill=\"#f6a51d\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"43.4\" cy=\"87.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"41.0\" cy=\"22.1\" r=\"5.2\" fill=\"#ef8509\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"39.5\" cy=\"20.4\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"89.5\" cy=\"69.2\" r=\"5.2\" fill=\"#ffb52b\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"88.0\" cy=\"67.5\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><circle cx=\"21.4\" cy=\"67.3\" r=\"5.2\" fill=\"#ffd35c\" stroke=\"#b96812\" stroke-width=\".6\"/><circle cx=\"19.9\" cy=\"65.6\" r=\"1.5\" fill=\"#fff1a0\" opacity=\".7\"/><path d=\"M48 17 66 23 56 31 43 25Z\" fill=\"#f7ead2\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#ffce52\"/><stop offset=\"1\" stop-color=\"#c74b08\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><path d=\"M22 76C1 40 26 8 60 12S108 43 94 74 37 101 29 70 47 28 73 40 82 76 59 77 42 54 60 51\" fill=\"none\" stroke=\"#9e3d09\" stroke-width=\"17\" stroke-linecap=\"round\"/><path d=\"M22 74C1 38 26 6 60 10S108 41 94 72 37 99 29 68 47 26 73 38 82 74 59 75 42 52 60 49\" fill=\"none\" stroke=\"#ff980e\" stroke-width=\"12\" stroke-linecap=\"round\"/><path d=\"M17 47Q24 18 49 17M85 32Q98 50 86 68M36 64Q38 42 56 40\" fill=\"none\" stroke=\"#fff0a0\" stroke-width=\"3\" stroke-linecap=\"round\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"32%\" cy=\"22%\" r=\"80%\"><stop stop-color=\"#fff8dc\"/><stop offset=\"1\" stop-color=\"#cdb38a\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"99\" rx=\"39\" ry=\"7\" fill=\"#210f38\" opacity=\".35\"/><path d=\"M8 50 56 15 104 50 104 65 56 98 8 65Z\" fill=\"#b08353\" stroke=\"#775438\" stroke-width=\"2\"/><path d=\"M8 50 56 15 104 50 56 83Z\" fill=\"url(#g)\" stroke=\"#e5cfa7\" stroke-width=\"2\"/><path d=\"M17 48 56 21 96 50 56 76Z\" fill=\"#f5f0e4\"/><path d=\"M24 48 56 26 83 46 60 44 43 62Z\" fill=\"#fff\" opacity=\".8\"/><path d=\"M8 60 56 91 104 60\" fill=\"none\" stroke=\"#dfbd8c\" stroke-width=\"2\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"20%\" r=\"85%\"><stop stop-color=\"#ffff88\"/><stop offset=\"1\" stop-color=\"#eaa417\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"100\" rx=\"39\" ry=\"6\" fill=\"#3c2046\" opacity=\".25\"/><path d=\"M12 57Q18 22 56 14Q94 22 100 57Q94 91 56 98Q18 91 12 57Z\" fill=\"url(#g)\" stroke=\"#db8b12\" stroke-width=\"3\"/><path d=\"M28 40Q55 22 81 40\" fill=\"none\" stroke=\"#fffbd6\" stroke-width=\"9\" stroke-linecap=\"round\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"20%\" r=\"85%\"><stop stop-color=\"#ebacff\"/><stop offset=\"1\" stop-color=\"#8b27cb\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"100\" rx=\"39\" ry=\"6\" fill=\"#3c2046\" opacity=\".25\"/><g fill=\"url(#g)\" stroke=\"#7123a5\" stroke-width=\"2\"><circle cx=\"37\" cy=\"34\" r=\"24\"/><circle cx=\"75\" cy=\"34\" r=\"24\"/><circle cx=\"30\" cy=\"71\" r=\"24\"/><circle cx=\"82\" cy=\"71\" r=\"24\"/><circle cx=\"56\" cy=\"78\" r=\"24\"/><circle cx=\"56\" cy=\"52\" r=\"25\"/></g><ellipse cx=\"46\" cy=\"41\" rx=\"12\" ry=\"6\" fill=\"#fff\" opacity=\".7\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"20%\" r=\"85%\"><stop stop-color=\"#ffdf68\"/><stop offset=\"1\" stop-color=\"#ef6516\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"100\" rx=\"39\" ry=\"6\" fill=\"#3c2046\" opacity=\".25\"/><rect x=\"12\" y=\"25\" width=\"88\" height=\"62\" rx=\"31\" fill=\"url(#g)\" stroke=\"#c54a0b\" stroke-width=\"3\"/><path d=\"M30 43Q56 28 81 43\" fill=\"none\" stroke=\"#fff1b0\" stroke-width=\"8\" stroke-linecap=\"round\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"20%\" r=\"85%\"><stop stop-color=\"#eaa36c\"/><stop offset=\"1\" stop-color=\"#81331b\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"100\" rx=\"39\" ry=\"6\" fill=\"#3c2046\" opacity=\".25\"/><circle cx=\"56\" cy=\"55\" r=\"43\" fill=\"url(#g)\" stroke=\"#723018\" stroke-width=\"3\"/><circle cx=\"56.0\" cy=\"55.0\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"50.4\" cy=\"60.1\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"56.9\" cy=\"44.3\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"64.0\" cy=\"65.5\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"41.0\" cy=\"52.3\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"70.3\" cy=\"45.9\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"51.2\" cy=\"73.0\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"46.7\" cy=\"37.1\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"76.2\" cy=\"62.4\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"34.9\" cy=\"63.7\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"66.2\" cy=\"33.2\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"63.5\" cy=\"79.1\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"33.2\" cy=\"41.8\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"82.8\" cy=\"49.1\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"39.6\" cy=\"78.3\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"52.2\" cy=\"25.8\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"79.2\" cy=\"74.6\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"24.7\" cy=\"56.3\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"78.9\" cy=\"32.3\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><circle cx=\"54.4\" cy=\"88.1\" r=\"2\" fill=\"#a84a25\" opacity=\".65\"/><path d=\"M28 36Q41 22 59 24\" fill=\"none\" stroke=\"#ffd5a0\" stroke-width=\"7\" stroke-linecap=\"round\" opacity=\".8\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"20%\" r=\"85%\"><stop stop-color=\"#fffef7\"/><stop offset=\"1\" stop-color=\"#d7c6ae\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"100\" rx=\"39\" ry=\"6\" fill=\"#3c2046\" opacity=\".25\"/><circle cx=\"56\" cy=\"55\" r=\"43\" fill=\"url(#g)\" stroke=\"#d0bfae\" stroke-width=\"2\"/><circle cx=\"56.0\" cy=\"55.0\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"50.5\" cy=\"60.0\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"56.9\" cy=\"44.6\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"63.8\" cy=\"65.2\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"41.4\" cy=\"52.4\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"70.0\" cy=\"46.1\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"51.3\" cy=\"72.5\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"47.0\" cy=\"37.6\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"75.7\" cy=\"62.2\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"35.5\" cy=\"63.5\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"65.9\" cy=\"33.8\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"63.3\" cy=\"78.4\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"33.8\" cy=\"42.1\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"82.1\" cy=\"49.3\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"40.1\" cy=\"77.6\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"52.3\" cy=\"26.6\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"78.6\" cy=\"74.1\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"25.5\" cy=\"56.2\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"78.3\" cy=\"32.9\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"54.5\" cy=\"87.2\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"34.8\" cy=\"29.6\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"89.6\" cy=\"59.5\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"27.5\" cy=\"74.8\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"63.8\" cy=\"20.4\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><circle cx=\"74.0\" cy=\"86.5\" r=\"2\" fill=\"#c9bba6\" opacity=\".4\"/><ellipse cx=\"39\" cy=\"30\" rx=\"16\" ry=\"8\" fill=\"#fff\"/></svg>","<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"112\" height=\"112\" viewBox=\"0 0 112 112\"><defs><radialGradient id=\"g\" cx=\"30%\" cy=\"20%\" r=\"85%\"><stop stop-color=\"#fff1f2\"/><stop offset=\"1\" stop-color=\"#ed83b1\"/></radialGradient></defs><ellipse cx=\"56\" cy=\"100\" rx=\"39\" ry=\"6\" fill=\"#3c2046\" opacity=\".25\"/><path d=\"M12 38L59 14 100 37 100 76 57 99 12 75Z\" fill=\"#c65389\" stroke=\"#9b356c\" stroke-width=\"2\"/><path d=\"M12 38L59 14 100 37 57 62Z\" fill=\"url(#g)\" stroke=\"#ffd9e9\" stroke-width=\"2\"/><path d=\"M12 61L57 83 100 60\" fill=\"none\" stroke=\"#f6b8d1\" stroke-width=\"5\"/><path d=\"M38 34L61 24 80 34\" fill=\"none\" stroke=\"#fff\" stroke-width=\"4\" opacity=\".8\"/></svg>"]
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
	var home_rewards := make_label("", 34)
	col.add_child(home_rewards)
	reward_labels.append(home_rewards)
	home_player = make_label(player.username, 32)
	col.add_child(home_player)
	var art := HBoxContainer.new()
	art.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(art)
	for tex in candy_icons.slice(0, 6):
		var icon := TextureRect.new()
		icon.texture = tex
		art.add_child(icon)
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
		for k in range(5):
			var spark := ColorRect.new()
			spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			spark.color = [Color("#fff1a0"), Color("#ff77b9"), Color("#a7f7ff")][k % 3]
			spark.size = Vector2(12, 12)
			fx.add_child(spark)
			spark.global_position = center
			var direction := Vector2.from_angle(float(k) * TAU / 5.0 + randf())
			var tween := create_tween().set_parallel(true)
			tween.tween_property(spark, "position", spark.position + direction * randf_range(36, 85), 0.30)
			tween.tween_property(spark, "modulate:a", 0.0, 0.30)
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
				Board.ROW: mark = y % 24 < 7
				Board.COLUMN: mark = x % 24 < 7
				Board.AREA: mark = absi(x-floori(float(w)/2.0)) < 7 or absi(y-floori(float(h)/2.0)) < 7
				Board.CROSS: mark = absi(x-y) < 5 or absi(x+y-w) < 5
				Board.RAINBOW:
					p = Color.from_hsv(fposmod(float(x+y)/65.0,1.0),0.85,1.0,p.a)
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
