extends Control

const Board = preload("res://scripts/board.gd")
const VictoryStars = preload("res://scripts/victory_stars.gd")
const VictoryButtonShine = preload("res://scripts/victory_button_shine.gd")
const VictoryPrincess = preload("res://scripts/victory_princess.gd")
const VICTORY_PLATE = preload("res://assets/premium/victory_character/panel.webp")
const VICTORY_STATS = preload("res://assets/premium/victory_character/stats.webp")
const VICTORY_OFFER = preload("res://assets/premium/victory_character/offer.webp")
const PREMIUM_ATLAS = preload("res://assets/premium/atlas.webp")
const HUD_ATLAS = preload("res://assets/premium/hud.webp")
const HUD_REGIONS = {"life":Rect2(0,0,291,123),"logo":Rect2(300,0,361,203),"music":Rect2(840,0,97,97),"gear":Rect2(940,0,99,99),"profile":Rect2(670,0,162,158),"level":Rect2(0,210,431,66),"mission":Rect2(0,282,837,202),"score":Rect2(0,492,245,114),"gold_star":Rect2(254,492,72,69),"silver_star":Rect2(334,492,70,68),"track":Rect2(416,492,562,52),"mango":Rect2(846,282,164,160)}
var hud_textures: Dictionary = {}
var mute_slash: Label
var premium: Dictionary = {}
var glossy_styles: Dictionary = {}
var completed_through := 0
var map_page := 0
var map_page_label: Label
var map_prev: Button
var map_next: Button
var victory_card: Control
var victory_princess: TextureRect
var bonus_caption: Label
var victory_stats: TextureRect
var bonus_overlay_explanation: Label
var failure_card: PanelContainer
var failure_text: Label
var settings_panel: Control
var settings_sound: Button
var home_audio_button: Button
var idle_since := 0.0
var suggested_pair: Array[int] = []
const COLORS = [Color("#f5a623"), Color("#ee7733"), Color("#e6e0bd"), Color("#995033"), Color("#ec70a5"), Color("#faf4ee")]
const NAMES = ["Red Jelly", "Blue Swirl", "Green Gummy", "Motichoor Laddu", "Jalebi", "Kaju Katli", "Lemon Drop", "Purple Berry", "Orange Candy", "Gulab Jamun", "Rasgulla", "Pink Barfi"]
const PALETTES = [[0,1,2,3,4,5],[6,7,8,9,10,11],[0,7,2,3,10,11],[6,1,8,9,4,5]]
var active_palette: Array = PALETTES[0]
var path_canvas: Control
var mascot_canvas: Control
var sparkle_canvas: Control
var world_time := 0.0
var splash: ColorRect
var intro_video: VideoStreamPlayer
var web_intro_poll: Timer
var hud_canvases: Array[Control] = []
var board = Board.new()
var fx: Control
var sound: AudioStreamPlayer
var impact_players: Array[AudioStreamPlayer] = []
var impact_cursor := 0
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
const RewardedAds = preload("res://scripts/rewarded_ads.gd")
var rewarded_ads = RewardedAds.new()
var bonus_button: Button
var bonus_art: TextureRect
var bonus_shine: ColorRect
var next_shine: ColorRect
var map_shine: ColorRect
var victory_label_font: FontVariation
var bonus_total: Label
var bonus_note: Label
var bonus_token := ""
var bonus_attempt := 0
var bonus_win_id := 0
var bonus_step := 0
var bonus_count := 0
var bonus_overlay: ColorRect
var bonus_overlay_title: Label
var bonus_overlay_message: Label
var bonus_stop: Button
var bonus_music_was_paused := false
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
var armed_booster := ""
var shop_panel: Control
var guide_panel: Control
var shop_balance: Label
var shop_message: Label
var booster_buttons: Dictionary = {}
var shop_buttons: Dictionary = {}
var shop_counts: Dictionary = {}
var shop_from_game := false
const BOOSTER_KEYS = ["hammer","drone","rocket","shuffle"]
const UPLOADED_BOOSTERS = preload("res://assets/premium/uploaded_boosters.webp")
var uploaded_booster_textures: Dictionary = {}
var booster_badges: Dictionary = {}
var booster_discs: Dictionary = {}
const BOOSTER_NAMES = ["Magic Hammer","Magic Drone","Rocket Blast","Magic Shuffle"]
const BOOSTER_SHORT = ["Hammer","Drone","Rocket","Shuffle"]
const BOOSTER_DESC = ["Smash one sweet and its blocker","Four 3 x 3 bomb zones","Destroy a 6 x 6 area","Shuffle the sweets"]
var candy_icons: Array[Texture2D] = []
var game_panel: MarginContainer
var home_panel: CenterContainer
var progress_bar: ProgressBar
var result_dialog: AcceptDialog
var celebration: Control
var celebration_title: Label
var celebration_score: Label
var celebration_next: Button
var map_panel: Control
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
var game_lives: Label
var game_life_clock: Label
var game_coins: Label
var game_avatar: TextureRect
var game_username: Label
var game_mute: Button
var mission_art: TextureRect
var mission_count: Label
var game_moves: Label
var score_timeline: Control
var timeline_score := 0.0
var level_ratings: Dictionary = {}
var level_best_scores: Dictionary = {}
var announced_stars := 0
var star_pulse_at: Array[float] = [-100.0,-100.0,-100.0]
var result_stars: Control
var result_star_count := 0
var star_textures: Dictionary = {}
var timeline_tween: Tween
var profile_from_game := false
var hint: Label

# The lightweight native launch scene owns the intro; prepare the game behind it.
signal startup_prepared
var startup_managed := false
var startup_initialized := false
var startup_audio_thread: Thread
var startup_art_thread: Thread

func _ready() -> void:
	if startup_managed:
		set_process(false)
		set_process_input(false)
		build_audio()
	player.load_state()
	add_child(auth)
	var settings := ConfigFile.new()
	if settings.load("res://backend/firebase.cfg") == OK:
		auth.api_key = str(settings.get_value("firebase", "api_key", ""))
	rewards.load_state()
	add_child(rewarded_ads)
	rewarded_ads.progress.connect(on_rewarded_progress)
	rewarded_ads.completed.connect(on_rewarded_result)
	# Preview QA grant: match the immutable guest ID, not the editable display name.
	if player.guest_id.begins_with("a0d6f06db2") or player.guest_id.begins_with("1426989484"):
		rewards.grant_qa_boosters()
	var save := ConfigFile.new()
	if save.load("user://progress.cfg") == OK:
		highest = clampi(int(save.get_value("progress", "highest", 1)), 1, 20)
	completed_through = clampi(int(save.get_value("progress", "completed_through", highest - 1)), 0, 20)
	level_ratings = save.get_value("progress","ratings",{})
	level_best_scores = save.get_value("progress","best_scores",{})
	level = highest
	load_premium_art()
	if startup_managed:
		await get_tree().process_frame
	build_icons()
	if startup_managed:
		await get_tree().process_frame
	for index in [0,1,2,3,4,5,11]:
		candy_icons[index] = premium["sweet_%d" % index]
	if startup_managed:
		await polish_startup_candies()
	else:
		for art in range(candy_icons.size()):
			candy_icons[art] = polish_sweet(candy_icons[art])
	build_ingredient_icon()
	build_booster_icons()
	if startup_managed:
		await get_tree().process_frame
	booster_icons["Hammer"] = premium["hammer"]
	booster_icons["Shuffle"] = premium["shuffle"]
	booster_icons["Rocket"] = make_power_art(0,Board.ROW)
	booster_icons["Rainbow"] = make_power_art(0,Board.RAINBOW)
	if startup_managed:
		await get_tree().process_frame
	if not startup_managed:
		build_audio()
	var scenery := art_rect(premium["backdrop"])
	add_child(scenery)
	scenery.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	build_sparkles()
	var margin := MarginContainer.new()
	game_panel = margin
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	var center := CenterContainer.new()
	margin.add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	center.add_child(column)
	build_game_header(column)
	var board_frame := PanelContainer.new()
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("#3c075b")
	frame.border_color = Color("#ffcf49")
	frame.set_border_width_all(6)
	frame.set_corner_radius_all(24)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		frame.set_content_margin(side, 9)
	board_frame.add_theme_stylebox_override("panel", frame)
	column.add_child(board_frame)
	var grid := GridContainer.new()
	grid.columns = Board.SIZE
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	board_frame.add_child(grid)
	for i in range(Board.SIZE * Board.SIZE):
		var button := Button.new()
		button.custom_minimum_size = Vector2(121, 121)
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
	build_booster_bar(column)
	# The actual actions live in the top navigation and result overlay.
	next_button = Button.new()
	add_child(next_button)
	next_button.hide()
	next_button.pressed.connect(advance_level)
	result_dialog = AcceptDialog.new()
	result_dialog.title = "Mittai Crush"
	add_child(result_dialog)
	build_home()
	if startup_managed:
		await get_tree().process_frame
	build_account()
	build_profile()
	if startup_managed:
		await get_tree().process_frame
	build_map()
	build_spin()
	if startup_managed:
		await get_tree().process_frame
	build_power_pages()
	build_celebration()
	build_game_settings()
	fx = Control.new()
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx)
	fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fx.draw.connect(draw_move_hint)
	fx.draw.connect(draw_sweet_glints)
	var timer := Timer.new()
	timer.wait_time = 1.0
	add_child(timer)
	timer.timeout.connect(update_rewards)
	timer.start()
	load_level()
	update_rewards()
	game_panel.hide()
	set_process_input(false)
	if startup_managed:
		# The worker is allowed to finish while the video keeps playing.
		if startup_audio_thread != null:
			while startup_audio_thread.is_alive():
				await get_tree().process_frame
			var prepared_audio: Dictionary = startup_audio_thread.wait_to_finish()
			startup_audio_thread = null
			install_generated_audio(prepared_audio)
		show_home()
		startup_initialized = true
		startup_prepared.emit()
	else:
		build_splash()

func _exit_tree() -> void:
	# A cold start may be interrupted by Android closing the activity.
	if startup_audio_thread != null and startup_audio_thread.is_started():
		startup_audio_thread.wait_to_finish()
	if startup_art_thread != null and startup_art_thread.is_started():
		startup_art_thread.wait_to_finish()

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
	level_label.text = "Level %d" % level
	status.text = str(score)
	game_moves.text = str(moves)
	game_moves.add_theme_color_override("font_color",Color("#ffb1ad") if moves <= 5 else Color("#fff4c6"))
	refresh_mission()
	next_button.hide()
	if is_instance_valid(timeline_tween):
		timeline_tween.kill()
	if score == 0:
		timeline_score = 0.0
		score_timeline.queue_redraw()
	else:
		timeline_tween = create_tween()
		timeline_tween.tween_method(update_timeline_value,timeline_score,float(score),0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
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
		button.tooltip_text = "Deliver to bottom" if t == Board.INGREDIENT else NAMES[active_palette[t]] + (" • " + power_name(int(board.specials[i])) if board.specials.has(i) else "")
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#5b197e") if (i + floori(float(i)/8.0)) % 2 == 0 else Color("#8135a8")
		style.set_corner_radius_all(13)
		style.content_margin_left = 1
		style.content_margin_right = 1
		style.content_margin_top = 1
		style.content_margin_bottom = 1
		style.set_border_width_all(6 if i == selected else 2)
		style.border_color = Color("#fff700") if i == selected else Color("#c96be4")
		if board.specials.has(i) and i != selected:
			style.border_color = Color("#ffe58c")
			style.set_border_width_all(3)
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
	reset_move_hint()
	if not board.playable(index) or busy or ended:
		return
	if armed_booster != "":
		await apply_selected_booster(index)
		return
	if hammer_armed:
		hammer_armed = false
		armed_booster = "hammer"
		await apply_selected_booster(index)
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

func resolve_hits(hit: Array[int], preferred: int = -1, create_power: bool = false, already_animated: bool = false) -> void:
	busy = true
	combo = 0
	while not hit.is_empty():
		combo += 1
		var created := -1
		if create_power or combo > 1:
			created = board.make_special(hit, preferred)
			if created >= 0:
				hit.erase(created)
		var direct_hit: Array[int] = hit.duplicate()
		hit = board.expand_blasts(hit)
		var sources: Dictionary = {}
		for tile in hit:
			if board.specials.has(tile):
				sources[tile] = board.specials[tile]
		apply_objective_hits(hit)
		score += hit.size() * points * mini(combo, 4)
		var effect := "blast" if hit.size() >= 8 else ("combo" if combo > 1 or hit.size() >= 4 else "match")
		for tile in hit:
			var kind: int = board.specials.get(tile,0)
			if kind == Board.RAINBOW:
				effect = "rainbow"
				break
			elif kind == Board.ROW or kind == Board.COLUMN or kind == Board.CROSS:
				effect = "stripe"
		if created >= 0:
			play_sound("power")
		hint.text = "Power sweet created!" if created >= 0 else "Combo x%d!" % combo
		refresh()
		if not sources.is_empty():
			await animate_power_execution(hit,direct_hit,sources)
		elif not (already_animated and combo == 1):
			play_sound(effect)
			spawn_sparks(hit)
			clearing = hit.duplicate()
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
	if objective_complete():
		ended = true
		var earned_stars := maxi(1, stars_for_score(score))
		rewards.grant_win(earned_stars)
		hint.text = "Level complete! +%d coins" % rewards.win_base_coins
		play_sound("win")
		var victory_tiles: Array[int] = [0, 7, 18, 27, 36, 45, 56, 63]
		spawn_sparks(victory_tiles)
		completed_through = maxi(completed_through, level)
		highest = maxi(highest, mini(20, level + 1))
		level_ratings[level] = maxi(int(level_ratings.get(level,0)),earned_stars)
		level_best_scores[level] = maxi(int(level_best_scores.get(level,0)),score)
		var save := ConfigFile.new()
		save.set_value("progress","ratings",level_ratings)
		save.set_value("progress","best_scores",level_best_scores)
		save.set_value("progress", "highest", highest)
		save.set_value("progress", "completed_through", completed_through)
		save.save("user://progress.cfg")
	elif moves <= 0:
		ended = true
		hint.text = "Out of moves. One life lost."
		rewards.lose_life()
		play_sound("lose")
	elif not board.has_move():
		board.shuffle_board()
		hint.text = "No moves left on board. Sweets shuffled!"
	else:
		hint.text = "Nice match! Keep going."
	busy = false
	reset_move_hint()
	refresh()
	if ended:
		show_celebration(objective_complete())

func restart_level() -> void:
	if busy:
		return
	if not can_play():
		return
	load_level()

func load_level() -> void:
	armed_booster = ""
	reset_move_hint()
	active_palette = PALETTES[floori(float(level - 1) / 5.0) % PALETTES.size()]
	hammer_armed = false
	selected = -1
	score = 0
	announced_stars = 0
	star_pulse_at = [-100.0,-100.0,-100.0]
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
	if ended and objective_complete() and level < 20 and can_play():
		level += 1
		load_level()

func tile_at(pos: Vector2) -> int:
	for i in range(buttons.size()):
		if board.playable(i) and buttons[i].get_global_rect().has_point(pos):
			return i
	return -1

func _input(event: InputEvent) -> void:
	if is_instance_valid(bonus_overlay) and bonus_overlay.visible:
		return
	if (is_instance_valid(shop_panel) and shop_panel.visible) or (is_instance_valid(guide_panel) and guide_panel.visible):
		return
	if is_instance_valid(settings_panel) and settings_panel.visible:
		return
	if not (event is InputEventMouseButton) or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		reset_move_hint()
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
	if armed_booster != "":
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
	button.add_theme_color_override("font_color", Color("#fff7d4"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_outline_color", Color("#8b194b"))
	button.add_theme_constant_override("outline_size", 4)
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, glossy_style("pink", state == "pressed"))
	button.add_theme_stylebox_override("disabled", glossy_style("muted", false))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func build_home() -> void:
	home_panel = CenterContainer.new()
	add_child(home_panel)
	home_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 720
	col.add_theme_constant_override("separation", 15)
	home_panel.add_child(col)
	var logo := art_rect(premium["logo"])
	logo.custom_minimum_size = Vector2(870,365)
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	col.add_child(logo)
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
		play.add_theme_stylebox_override(state, glossy_style("green", state == "pressed"))
	col.add_child(play)
	play.pressed.connect(func(): open_level(highest))
	var levels_button := Button.new()
	levels_button.text = "Levels"
	decorate_button(levels_button)
	col.add_child(levels_button)
	levels_button.pressed.connect(show_map)
	var shop_link := Button.new()
	shop_link.text = "Coin Shop  •  Game Powers"
	decorate_button(shop_link)
	col.add_child(shop_link)
	shop_link.pressed.connect(open_coin_shop)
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
	home_audio_button = audio_button
	audio_button.text = "Sound: On" if sound_enabled else "Sound: Off"
	decorate_button(audio_button)
	col.add_child(audio_button)
	audio_button.pressed.connect(toggle_sound)

func build_map() -> void:
	map_panel = Control.new()
	add_child(map_panel)
	map_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var art := art_rect(premium["map"])
	map_panel.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var boxes: Array[Rect2] = [
		Rect2(82,590,81,64), Rect2(173,562,77,62), Rect2(266,538,74,61),
		Rect2(354,504,78,62), Rect2(301,455,72,57), Rect2(207,436,71,58),
		Rect2(105,419,73,56), Rect2(90,359,71,56), Rect2(168,329,67,55)
	]
	for i in range(9):
		var b := Button.new()
		map_panel.add_child(b)
		transparent_button(b)
		var bounds := boxes[i]
		place_fraction(b, Rect2(bounds.position / Vector2(470,835),bounds.size / Vector2(470,835)))
		b.pressed.connect(open_map_slot.bind(i))
		map_buttons.append(b)
	var home := Button.new()
	map_panel.add_child(home)
	transparent_button(home)
	home.tooltip_text = "Home"
	place_fraction(home,Rect2(0.12,0.84,0.76,0.13))
	home.pressed.connect(show_home)
	map_prev = Button.new()
	map_prev.text = "‹"
	map_panel.add_child(map_prev)
	decorate_button(map_prev)
	map_prev.custom_minimum_size = Vector2(72,72)
	place_fraction(map_prev,Rect2(0.03,0.248,0.09,0.052))
	map_prev.pressed.connect(change_map_page.bind(-1))
	map_next = Button.new()
	map_next.text = "›"
	map_panel.add_child(map_next)
	decorate_button(map_next)
	map_next.custom_minimum_size = Vector2(72,72)
	place_fraction(map_next,Rect2(0.88,0.248,0.09,0.052))
	map_next.pressed.connect(change_map_page.bind(1))
	map_page_label = make_label("", 29)
	map_panel.add_child(map_page_label)
	place_fraction(map_page_label,Rect2(0.18,0.245,0.64,0.04))
	map_panel.hide()

func open_map_slot(slot: int) -> void:
	var n := map_page*9+slot+1
	if n <= 20 and n <= highest:
		open_level(n)

func change_map_page(step: int) -> void:
	map_page = clampi(map_page+step,0,2)
	refresh_map_page()

func refresh_map_page() -> void:
	map_page_label.text = "GARDEN %d / 3" % (map_page+1)
	map_prev.disabled = map_page == 0
	map_next.disabled = map_page == 2
	for i in range(map_buttons.size()):
		var n := map_page*9+i+1
		var b := map_buttons[i]
		b.disabled = n > highest or n > 20
		var earned: int = level_ratings.get(n,0)
		b.text = "—" if n > 20 else ("%d\n%s" % [n,"★".repeat(earned)+"☆".repeat(3-earned)] if n <= completed_through else ("%d\nPLAY" % n if n <= highest else "%d\nLOCKED" % n))
		if n <= completed_through and not level_ratings.has(n):
			b.text = "%d\nREPLAY" % n
		b.add_theme_font_size_override("font_size",32 if b.disabled else 38)
		b.add_theme_color_override("font_disabled_color",Color("#ebc1d6"))
		b.tooltip_text = ("Level %d • Best score %d • %d/3 stars" % [n,int(level_best_scores.get(n,0)),earned]) if n <= 20 else "More levels coming later"

func show_map() -> void:
	if busy:
		return
	cancel_bonus_request()
	reset_move_hint()
	if is_instance_valid(celebration):
		celebration.hide()
	if is_instance_valid(settings_panel):
		settings_panel.hide()
	home_panel.hide()
	game_panel.hide()
	set_process_input(false)
	map_page = clampi(floori(float(highest-1)/9.0),0,2)
	refresh_map_page()
	map_panel.show()

func show_home() -> void:
	cancel_bonus_request()
	reset_move_hint()
	if is_instance_valid(celebration):
		celebration.hide()
	if is_instance_valid(settings_panel):
		settings_panel.hide()
	map_panel.hide()
	game_panel.hide()
	set_process_input(false)
	home_panel.show()

func open_level(n: int) -> void:
	if n > highest or not can_play():
		return
	ensure_music()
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
	if is_instance_valid(game_lives):
		game_lives.text = "%d/3" % rewards.lives
		game_life_clock.text = "Full lives" if rewards.lives == 3 else "Next: "+clock_text(maxi(0,rewards.next_life-rewards.now()))
		game_coins.text = str(rewards.coins)
		game_username.text = player.username
		game_avatar.texture = candy_icons[player.avatar]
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
	refresh_booster_ui()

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
		if profile_from_game:
			profile_from_game = false
			game_panel.show()
			set_process_input(true)
			update_rewards()
		else:
			show_home()
	)
	profile_panel.hide()

func show_profile() -> void:
	profile_from_game = game_panel.visible
	if profile_from_game and busy:
		return
	if profile_from_game:
		game_panel.hide()
		set_process_input(false)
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
	play_sound("swap")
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
	play_sound("fall")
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
	sound.volume_db = -9
	sound.max_polyphony = 5
	add_child(sound)
	tones["hammer_smash"] = preload("res://assets/audio/hammer_smash.mp3")
	for i in range(8):
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -5.0
		add_child(voice)
		impact_players.append(voice)
	music = AudioStreamPlayer.new()
	music.volume_db = -18
	add_child(music)
	# Synthesis only creates independent audio resources. No scene or GPU
	# objects are accessed by the worker, so playback is free to continue.
	if startup_managed:
		startup_audio_thread = Thread.new()
		if startup_audio_thread.start(generate_startup_audio, Thread.PRIORITY_LOW) == OK:
			return
		startup_audio_thread = null
	install_generated_audio(generate_startup_audio())

func generate_startup_audio() -> Dictionary:
	var generated := {}
	var effects := {"match":0.24,"combo":0.47,"invalid":0.19,"win":1.25,"blast":0.48,"stripe":0.36,"rainbow":0.85,"power":0.52,"swap":0.13,"fall":0.15,"lose":0.72}
	for key in effects:
		generated[key] = sweet_effect(key, effects[key])
	for key in ["charge_fx","zap_fx","beam_fx","boom_fx","pop_fx"]:
		generated[key] = make_impact_audio(key)
	generated["_music"] = make_music()
	return generated

func install_generated_audio(generated: Dictionary) -> void:
	music.stream = generated["_music"]
	generated.erase("_music")
	tones.merge(generated, true)
	# The launch scene starts game music only after the intro ends.

func sweet_effect(kind: String, duration: float) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate*duration)
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var gen := RandomNumberGenerator.new()
	gen.seed = 7284
	var melody: Array = []
	match kind:
		"match": melody = [84,88,91]
		"combo": melody = [76,81,85,88,93]
		"power": melody = [74,81,86,90,93,98]
		"rainbow": melody = [72,76,79,83,86,90,95,98]
		"win": melody = [72,76,79,84,83,79,86,91,96]
		"lose": melody = [76,72,69,65]
		"invalid": melody = [55,49]
	for k in range(count):
		var t := float(k)/rate
		var end_fade := minf(1.0,(duration-t)/0.035)
		var v := 0.0
		if not melody.is_empty():
			var step := duration/float(melody.size())*0.72
			for n in range(melody.size()):
				var age := t-float(n)*step
				if age < 0.0 or age > 0.30:
					continue
				var hz := 440.0*pow(2.0,(float(melody[n])-69.0)/12.0)
				var env := minf(1.0,age/0.005)*exp(-age*17.0)
				v += (sin(TAU*hz*age)+0.29*sin(TAU*hz*2.01*age)+0.12*sin(TAU*hz*3.97*age))*env*0.34
		if kind == "match" or kind == "combo" or kind == "power":
			v += sin(TAU*(270.0*t-320.0*t*t))*exp(-t*36.0)*minf(1.0,t/0.003)*0.32
		if kind == "blast":
			v += (sin(TAU*(104.0*t-66.0*t*t))*0.68+gen.randf_range(-1.0,1.0)*0.28)*exp(-t*10.0)*minf(1.0,t/0.004)
		if kind == "stripe" or kind == "swap":
			v += (sin(TAU*(240.0*t+2100.0*t*t))*0.42+gen.randf_range(-1.0,1.0)*0.10)*sin(PI*t/duration)
		if kind == "fall":
			v += sin(TAU*(380.0*t-750.0*t*t))*exp(-t*27.0)*minf(1.0,t/0.005)*0.42
		bytes.encode_s16(k*2,int(clampf(v*end_fade,-0.95,0.95)*29000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = bytes
	return stream

func make_music() -> AudioStreamWAV:
	# Original sweet-shop waltz in D major, 16 bars, 3/4, 132 BPM.
	# Stereo marimba, plucked strings, soft flute, bass and hand percussion.
	var tune := [74,78,81,0,83,81, 79,76,74,0,76,78, 81,86,85,81,78,0, 76,79,78,76,73,0,
		74,78,81,86,83,81, 79,83,86,0,85,83, 81,78,76,74,76,78, 73,76,81,0,79,76,
		78,81,86,0,90,86, 85,81,78,0,81,85, 83,79,76,79,83,86, 81,78,76,73,76,81,
		74,78,81,83,86,81, 79,76,79,83,81,79, 78,81,85,83,81,76, 74,0,78,0,74,0]
	var chords := [[50,62,66,69],[43,59,62,67],[47,59,62,66],[45,57,61,64],[50,62,66,69],[43,59,62,67],[47,59,62,66],[45,57,61,64],
		[50,62,66,69],[42,57,61,66],[43,59,62,67],[45,57,61,64],[50,62,66,69],[43,59,62,67],[45,57,61,64],[50,62,66,69]]
	var rate := 22050
	var step := roundi(float(rate)*60.0/132.0/2.0)
	var length := step*tune.size()
	var bytes := PackedByteArray()
	bytes.resize(length*4)
	var noise := RandomNumberGenerator.new()
	noise.seed = 18391
	for k in range(length):
		var index := floori(float(k)/step)
		var local := float(k%step)/rate
		var bar := floori(float(index)/6)
		var beat := index%6
		var chord: Array = chords[bar]
		var edge := minf(1.0,local/0.009)*minf(1.0,(float(step)/rate-local)/0.022)
		var lead := 0.0
		if tune[index] != 0:
			var f := 440.0*pow(2.0,(float(tune[index])-69.0)/12.0)
			var phase := TAU*f*local
			lead = (sin(phase)+0.28*sin(phase*2.0)*exp(-local*10.0)+0.11*sin(phase*4.0))*exp(-local*5.4)*edge*0.25
		var arp := 440.0*pow(2.0,(float(chord[1+beat%3])-69.0)/12.0)
		var pluck := (sin(TAU*arp*local)+0.30*sin(TAU*arp*2.0*local))*exp(-local*12.0)*edge*0.14
		var bass_hz := 440.0*pow(2.0,(float(chord[0])-69.0)/12.0)
		var bass := sin(TAU*bass_hz*local)*exp(-local*7.0)*edge*(0.22 if beat == 0 else 0.07)
		var tabla := (sin(TAU*(150.0*local-200.0*local*local))*0.7+noise.randf_range(-1.0,1.0)*0.24)*exp(-local*32.0)*edge*(0.12 if beat%2 == 0 else 0.04)
		var bell := sin(TAU*arp*2.0*local)*exp(-local*9.0)*edge*0.065
		var loop_fade := minf(1.0,float(k)/180.0)*minf(1.0,float(length-k)/180.0)
		var left := (lead*0.92+pluck+bass+tabla+bell*0.4)*loop_fade
		var right := (lead+pluck*0.62+bass+tabla*0.8+bell)*loop_fade
		bytes.encode_s16(k*4,int(clampf(left,-0.95,0.95)*30000.0))
		bytes.encode_s16(k*4+2,int(clampf(right,-0.95,0.95)*30000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = true
	stream.data = bytes
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = length
	return stream

func tile_texture(i: int) -> Texture2D:
	if board.cells[i] == Board.INGREDIENT:
		return ingredient_icon
	if not board.playable(i):
		return null
	var art: int = active_palette[board.cells[i]]
	var power: int = board.specials.get(i, 0)
	if power == 0:
		return candy_icons[art]
	var key := 999 if power == Board.RAINBOW else art * 10 + power
	if not power_icons.has(key):
		power_icons[key] = make_power_art(art,power)
	return power_icons[key]

func power_name(kind: int) -> String:
	match kind:
		Board.ROW: return "Stripe Blast (row)"
		Board.COLUMN: return "Stripe Blast (column)"
		Board.AREA: return "Mithai Bomb"
		Board.RAINBOW: return "Rainbow Laddu"
		Board.CROSS: return "Royal Cross"
	return ""

func make_power_art(art: int, kind: int) -> Texture2D:
	var palette := ["#ff174c","#0797ff","#46e500","#ffac12","#ff6812","#f2d394","#ffdf00","#a52dff","#ff8810","#a65524","#fff0ce","#ff50ad"]
	var base := Color(palette[art])
	var light := "#" + base.lightened(0.72).to_html(false)
	var dark := "#" + base.darkened(0.60).to_html(false)
	var mid: String = palette[art]
	var svg: String = '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 128 128"><defs><radialGradient id="body" cx="29%" cy="18%" r="89%"><stop stop-color="'+light+'"/><stop offset=".29" stop-color="'+mid+'"/><stop offset=".72" stop-color="'+mid+'"/><stop offset="1" stop-color="'+dark+'"/></radialGradient><radialGradient id="choc" cx="27%" cy="17%" r="85%"><stop stop-color="#e0a15f"/><stop offset=".36" stop-color="#944820"/><stop offset=".78" stop-color="#60240e"/><stop offset="1" stop-color="#321006"/></radialGradient><linearGradient id="white" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#ffffff"/><stop offset=".55" stop-color="#fffdf7"/><stop offset="1" stop-color="#c9d9ff"/></linearGradient><linearGradient id="bow" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#ffb5c7"/><stop offset=".38" stop-color="#ff3372"/><stop offset="1" stop-color="#a50043"/></linearGradient></defs>'
	# A silhouette-specific stripe mask retains our original candy identity.
	if kind == Board.ROW or kind == Board.COLUMN:
		var shapes := [
			'M64 27C24 -4 1 22 11 60Q22 94 64 117Q106 94 117 60C127 22 104 -4 64 27Z',
			'M64 7A55 55 0 1 1 63.9 7Z',
			'M35 10H93Q119 10 119 36V91Q119 117 93 117H35Q9 117 9 91V36Q9 10 35 10Z',
			'M64 7A55 55 0 1 1 63.9 7Z',
			'M64 7A55 55 0 1 1 63.9 7Z',
			'M64 6L119 47Q125 53 119 64L64 119L9 64Q3 53 9 47Z',
			'M64 6C82 6 119 63 113 91Q108 119 64 119Q20 119 15 91C9 63 46 6 64 6Z',
			'M64 9A55 55 0 1 1 63.9 9Z',
			'M64 7C133 7 133 119 64 119C-5 119 -5 7 64 7Z',
			'M64 7A55 55 0 1 1 63.9 7Z',
			'M64 7A55 55 0 1 1 63.9 7Z',
			'M23 13L103 13Q117 13 117 27V101Q117 115 103 115H23Q11 115 11 101V27Q11 13 23 13Z']
		var shape: String = shapes[art]
		svg += '<path d="'+shape+'" fill="url(#body)" stroke="#ffdc73" stroke-width="4"/>'
		# Reuse the actual unique mithai texture beneath the stripes below.
		svg += '<defs><clipPath id="cut"><path d="'+shape+'"/></clipPath></defs><g clip-path="url(#cut)">'
		for stripe in [35,78]:
			if kind == Board.ROW:
				svg += '<rect x="3" y="%d" width="122" height="18" rx="8" fill="url(#white)"/>' % stripe
			else:
				svg += '<rect y="3" x="%d" height="122" width="18" rx="8" fill="url(#white)"/>' % stripe
		svg += '</g><path d="'+shape+'" fill="none" stroke="#fff6c3" stroke-width="2"/>'
	elif kind == Board.AREA:
		svg += '<path d="M29 37Q3 13 5 36L11 63L5 89Q5 111 29 88M99 37Q125 13 123 36L117 63L123 89Q123 111 99 88" fill="url(#body)" stroke="#ffdf72" stroke-width="3"/><rect x="22" y="10" width="84" height="108" rx="23" fill="url(#body)" stroke="#ffdf72" stroke-width="3"/><path d="M23 51H105V66H23Z" fill="url(#bow)"/><path d="M64 58Q23 21 30 53Q24 91 61 65M66 58Q105 21 98 53Q104 91 69 65M61 66L43 91L63 85L64 69L84 92L82 74L68 64" fill="url(#bow)" stroke="#af0847" stroke-width="2"/><rect x="56" y="49" width="17" height="20" rx="6" fill="url(#bow)" stroke="#ffb0d0" stroke-width="2"/>'
	elif kind == Board.RAINBOW:
		svg += '<circle cx="64" cy="63" r="55" fill="url(#choc)" stroke="#ffc66b" stroke-width="3"/>'
		var colors := ["#ff2858","#00aaff","#66df17","#ffdd13","#c239ff","#ff8a12"]
		for n in range(23):
			var radius := 44.0*sqrt(float(n+1)/23.0)
			var angle := float(n)*2.399963
			var p := Vector2(64,63)+Vector2.from_angle(angle)*radius
			svg += '<circle cx="%.1f" cy="%.1f" r="6.5" fill="%s" stroke="#502409" stroke-width="1.4"/><ellipse cx="%.1f" cy="%.1f" rx="3.2" ry="2" fill="#fff" opacity=".8"/>' % [p.x,p.y,colors[n%6],p.x-1.7,p.y-2.3]
	elif kind == Board.CROSS:
		svg += '<path d="M64 7Q69 7 74 17L88 43L115 47Q128 49 117 60L96 81L101 111Q104 123 92 117L64 103L36 117Q24 123 27 111L32 81L11 60Q0 49 13 47L40 43L54 17Q59 7 64 7Z" fill="url(#body)" stroke="#ffdf72" stroke-width="4"/><path d="M27 43L57 65L31 96L64 77L96 96L72 65L101 43L64 56Z" fill="#fffef2" stroke="#ffce25" stroke-width="4"/>'
	svg += '<path d="M25 34Q29 19 49 16" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round" opacity=".9"/><ellipse cx="84" cy="101" rx="16" ry="3" fill="#fff" opacity=".3"/></svg>'
	var img := Image.new()
	if img.load_svg_from_string(svg) != OK:
		return candy_icons[art]
	# Indian sweets keep their real surface texture: boondi, coils, milk or nut grain.
	if art in [3,4,5,9,10,11] and kind != Board.RAINBOW:
		var original := candy_icons[art].get_image()
		if original.is_compressed():
			original.decompress()
		original.resize(img.get_width(),img.get_height(),Image.INTERPOLATE_LANCZOS)
		for y in range(img.get_height()):
			for x in range(img.get_width()):
				var p := img.get_pixel(x,y)
				var o := original.get_pixel(x,y)
				if p.a > 0.8 and o.a > 0.85 and p.s > 0.36 and absf(p.h-base.h) < 0.15:
					var detail := clampf(o.v-0.58,-0.45,0.35)
					p = p.lightened(detail*0.52) if detail > 0.0 else p.darkened(-detail*0.52)
					img.set_pixel(x,y,p)
	return ImageTexture.create_from_image(img)

func build_celebration() -> void:
	celebration = Control.new()
	add_child(celebration)
	celebration.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.13,0.025,0.22,0.48)
	celebration.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	celebration.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# The supplied victory mockup's plate is independent of the live board.
	# A lower center aligns the crown and the three live stars with the reference.
	var victory_center := CenterContainer.new()
	celebration.add_child(victory_center)
	place_fraction(victory_center, Rect2(0.0, 0.16, 1.0, 0.84))
	victory_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	victory_card = Control.new()
	victory_card.custom_minimum_size = Vector2(930, 1095)
	victory_center.add_child(victory_card)
	var art := art_rect(VICTORY_PLATE)
	victory_card.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	victory_princess = VictoryPrincess.new()
	victory_princess.name = "VictoryPrincess"
	victory_card.add_child(victory_princess)
	place_fraction(victory_princess, victory_coords(255, 244, 530, 516))
	victory_stats = art_rect(VICTORY_STATS)
	victory_stats.name = "VictoryStatsForeground"
	victory_card.add_child(victory_stats)
	place_fraction(victory_stats, victory_coords(165, 635, 690, 162))
	result_stars = VictoryStars.new()
	result_stars.name = "VictoryRating"
	victory_card.add_child(result_stars)
	place_fraction(result_stars, Rect2(0.015, -0.17, 0.97, 0.30))
	# Layer the live stars behind the title, like the reference; retain their original size.
	victory_card.move_child(result_stars, 0)
	victory_label_font = FontVariation.new()
	victory_label_font.base_font = ThemeDB.fallback_font
	victory_label_font.variation_embolden = 0.75
	celebration_title = victory_dynamic_label("", 39, Color.WHITE)
	victory_card.add_child(celebration_title)
	place_fraction(celebration_title, victory_coords(309, 202, 406, 46))
	celebration_score = victory_dynamic_label("", 58, Color("#b56b20"))
	victory_card.add_child(celebration_score)
	place_fraction(celebration_score, victory_coords(237, 690, 190, 76))
	build_victory_reward()
	celebration_next = Button.new()
	victory_card.add_child(celebration_next)
	transparent_button(celebration_next)
	celebration_next.add_theme_font_override("font", victory_label_font)
	celebration_next.add_theme_font_size_override("font_size", 49)
	celebration_next.tooltip_text = "Next level"
	place_fraction(celebration_next, victory_coords(240, 920, 543, 128))
	celebration_next.pressed.connect(continue_after_win)
	next_shine = add_victory_shine(celebration_next, 0.29, 0.46, 3.7, 0.46)
	var back := Button.new()
	back.name = "VictoryLevelMap"
	victory_card.add_child(back)
	transparent_button(back)
	back.tooltip_text = "Level map"
	place_fraction(back, victory_coords(285, 1057, 452, 111))
	back.pressed.connect(show_map)
	map_shine = add_victory_shine(back, 0.25, 1.22, 4.1, 0.46)
	failure_card = PanelContainer.new()
	failure_card.custom_minimum_size = Vector2(850,590)
	failure_card.add_theme_stylebox_override("panel",gold_panel())
	center.add_child(failure_card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation",24)
	failure_card.add_child(col)
	var title := make_label("SO CLOSE!",80)
	title.add_theme_color_override("font_color",Color("#b71866"))
	col.add_child(title)
	failure_text = make_label("",40)
	failure_text.add_theme_color_override("font_color",Color("#9d155f"))
	failure_text.add_theme_constant_override("outline_size",0)
	col.add_child(failure_text)
	var retry := Button.new()
	retry.text = "TRY AGAIN"
	decorate_button(retry)
	col.add_child(retry)
	retry.pressed.connect(func():
		celebration.hide()
		restart_level()
	)
	var fail_map := Button.new()
	fail_map.text = "LEVEL MAP"
	decorate_button(fail_map)
	col.add_child(fail_map)
	fail_map.pressed.connect(show_map)
	celebration.hide()
	build_bonus_overlay()

# Coordinate system matches the original 1020 x 1190 reference crop; plate trimmed at (25,25).
func victory_coords(x: float, y: float, width: float, height: float) -> Rect2:
	return Rect2((x - 25.0) / 975.0, (y - 25.0) / 1148.0, width / 975.0, height / 1148.0)

func victory_dynamic_label(value: String, font_size: int, ink: Color) -> Label:
	var label := make_label(value, font_size)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_color", ink)
	label.add_theme_constant_override("outline_size", 0)
	label.add_theme_font_override("font", victory_label_font)
	return label

func add_victory_shine(target: Button, strength: float, delay: float, period: float, radius_fraction: float, sparkle: float = 0.0) -> ColorRect:
	var shine := VictoryButtonShine.new()
	shine.configure(strength, delay, period, radius_fraction, sparkle)
	target.add_child(shine)
	shine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return shine

func build_victory_reward() -> void:
	# Separate always-visible score and earned-coin cards; they are drawn in the plate.
	bonus_total = victory_dynamic_label("+50", 56, Color("#b56b20"))
	victory_card.add_child(bonus_total)
	place_fraction(bonus_total, victory_coords(548, 690, 175, 76))
	# Separate, centered gold-framed optional ad offer, just as in the reference.
	bonus_button = Button.new()
	bonus_button.name = "VictoryDoubleCoins"
	bonus_button.focus_mode = Control.FOCUS_NONE
	bonus_button.add_theme_font_override("font", victory_label_font)
	bonus_button.add_theme_font_size_override("font_size", 28)
	bonus_button.add_theme_color_override("font_color", Color("#925220"))
	bonus_button.add_theme_color_override("font_disabled_color", Color("#925220"))
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#fff6dc")
		style.border_color = Color("#d69b42")
		style.set_border_width_all(5)
		style.set_corner_radius_all(25)
		bonus_button.add_theme_stylebox_override(state, style)
	victory_card.add_child(bonus_button)
	place_fraction(bonus_button, victory_coords(272, 795, 478, 100))
	bonus_button.pressed.connect(watch_bonus_ad)
	bonus_art = art_rect(VICTORY_OFFER)
	bonus_button.add_child(bonus_art)
	bonus_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bonus_caption = victory_dynamic_label("", 19, Color("#875022"))
	bonus_button.add_child(bonus_caption)
	place_fraction(bonus_caption, Rect2(0.26, 0.53, 0.50, 0.30))
	bonus_shine = add_victory_shine(bonus_button, 0.15, 0.18, 4.6, 0.23, 0.48)
	bonus_note = victory_dynamic_label("", 17, Color("#9b5e2e"))
	victory_card.add_child(bonus_note)
	place_fraction(bonus_note, victory_coords(116, 895, 790, 25))
	refresh_victory_reward()

func build_bonus_overlay() -> void:
	# Visible only in between native fullscreen ads, never intercepts SDK controls.
	bonus_overlay = ColorRect.new()
	bonus_overlay.color = Color(0.16, 0.025, 0.23, 0.94)
	bonus_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bonus_overlay)
	bonus_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	bonus_overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(790, 480)
	panel.add_theme_stylebox_override("panel", gold_panel())
	center.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 26)
	panel.add_child(col)
	bonus_overlay_title = make_label("Ad 1 of 3", 58)
	bonus_overlay_title.add_theme_color_override("font_color", Color("#ae155f"))
	bonus_overlay_title.add_theme_constant_override("outline_size", 0)
	col.add_child(bonus_overlay_title)
	bonus_overlay_message = make_label("Preparing rewarded ad…", 34)
	bonus_overlay_message.add_theme_color_override("font_color", Color("#9d155f"))
	bonus_overlay_message.add_theme_constant_override("outline_size", 0)
	col.add_child(bonus_overlay_message)
	bonus_overlay_explanation = make_label("Complete 3 ads for extra coins", 30)
	var explanation := bonus_overlay_explanation
	explanation.add_theme_color_override("font_color", Color("#9d155f"))
	explanation.add_theme_constant_override("outline_size", 0)
	col.add_child(explanation)
	bonus_stop = Button.new()
	bonus_stop.text = "STOP ADS"
	decorate_button(bonus_stop)
	col.add_child(bonus_stop)
	bonus_stop.pressed.connect(stop_bonus_bundle)
	bonus_overlay.hide()

func refresh_bonus_overlay() -> void:
	if not is_instance_valid(bonus_overlay):
		return
	bonus_overlay_title.text = "Ad %d of 3" % mini(3, rewards.win_bonus_ads + 1)
	bonus_overlay_explanation.text = "Complete 3 ads for +%d extra coins" % rewards.win_base_coins
	bonus_overlay_message.text = "%d/3 complete • Preparing ad…" % rewards.win_bonus_ads
	bonus_stop.disabled = false
	bonus_overlay.show()

func stop_bonus_bundle() -> void:
	if bonus_token.is_empty():
		return
	bonus_stop.disabled = true
	bonus_overlay_message.text = "Stopping ads…"
	rewarded_ads.cancel(bonus_token)

func refresh_victory_reward(message: String = "") -> void:
	if not is_instance_valid(bonus_button):
		return
	var claimed: bool = rewards.win_bonus_claimed
	var playing := not bonus_token.is_empty()
	var show_reference := not claimed and not playing
	bonus_total.text = "+%d" % (rewards.win_base_coins * (2 if claimed else 1))
	bonus_total.add_theme_font_size_override("font_size", 52 if bonus_total.text.length() >= 4 else 56)
	bonus_caption.text = "Watch to Double (+%d)" % rewards.win_base_coins
	bonus_caption.visible = show_reference
	bonus_art.visible = show_reference
	bonus_button.disabled = claimed or playing or not rewarded_ads.available()
	bonus_shine.visible = show_reference and not bonus_button.disabled
	bonus_button.tooltip_text = "Get 2x coins: complete %d more ads for +%d extra coins." % [3 - rewards.win_bonus_ads, rewards.win_base_coins]
	bonus_art.modulate = Color.WHITE if rewarded_ads.available() else Color(0.76,0.76,0.76,1.0)
	if claimed:
		bonus_button.text = "✓ BONUS COLLECTED"
		bonus_note.text = "3/3 ads complete · +%d bonus coins" % rewards.win_base_coins
	elif not rewarded_ads.available():
		bonus_button.text = ""
		bonus_note.text = "Reward ads available in Android"
	elif playing:
		bonus_button.text = "PREPARING ADS…"
		bonus_note.text = "%d/3 ads complete" % rewards.win_bonus_ads
	else:
		bonus_button.text = ""
		bonus_note.text = message if not message.is_empty() else "Watch 3 ads · %d/3 complete" % rewards.win_bonus_ads

func watch_bonus_ad() -> void:
	if not victory_card.is_visible_in_tree() or not bonus_token.is_empty() or rewards.win_bonus_claimed or rewards.win_reward_serial <= 0:
		return
	bonus_win_id = rewards.win_reward_serial
	bonus_step = rewards.win_bonus_ads + 1
	bonus_count = Rewards.BONUS_ADS_REQUIRED - rewards.win_bonus_ads
	bonus_attempt += 1
	bonus_token = "%d:%d:%d" % [bonus_win_id, bonus_step, bonus_attempt]
	# The demo SDK still credits only its real earned callbacks. A live build will
	# request an authenticated server session and wait for signed SSV settlement.
	if not rewarded_ads.request(bonus_token, bonus_step, bonus_count, player.guest_id):
		bonus_token = ""
		refresh_victory_reward("Ad unavailable. Try again.")
		return
	if is_instance_valid(music):
		bonus_music_was_paused = music.stream_paused
		music.stream_paused = true
	refresh_victory_reward()
	refresh_bonus_overlay()

func cancel_bonus_request() -> void:
	if bonus_token.is_empty():
		return
	var token := bonus_token
	bonus_token = ""
	rewarded_ads.cancel(token)
	if is_instance_valid(bonus_overlay):
		bonus_overlay.hide()
	if is_instance_valid(music):
		music.stream_paused = bonus_music_was_paused

func on_rewarded_progress(token: String, step: int) -> void:
	if token != bonus_token or bonus_token.is_empty() or not victory_card.is_visible_in_tree():
		return
	if step < bonus_step or step >= bonus_step + bonus_count:
		return
	if rewards.record_win_bonus_ad(bonus_win_id, step):
		update_rewards()
		refresh_victory_reward()
		refresh_bonus_overlay()

func on_rewarded_result(token: String, completed_count: int, status: String) -> void:
	if token != bonus_token or bonus_token.is_empty():
		return
	# Reconcile the native bundle aggregate in case Android suspended Godot
	# rendering between the fullscreen ad Activities. This is debug-only SDK accounting.
	if victory_card.is_visible_in_tree() and completed_count >= 0 and completed_count <= bonus_count:
		var final_step := bonus_step + completed_count - 1
		while rewards.win_bonus_ads < final_step:
			if not rewards.record_win_bonus_ad(bonus_win_id, rewards.win_bonus_ads + 1):
				break
	bonus_token = ""
	if is_instance_valid(bonus_overlay):
		bonus_overlay.hide()
	if is_instance_valid(music):
		music.stream_paused = bonus_music_was_paused
	if not is_instance_valid(victory_card) or not victory_card.is_visible_in_tree():
		return
	update_rewards()
	if rewards.win_bonus_claimed:
		hint.text = "Level complete! +%d coins" % (rewards.win_base_coins * 2)
		play_sound("win")
		spawn_confetti(victory_card)
		refresh_victory_reward()
	else:
		var message := "Ad paused. %d/3 complete; resume anytime here." % rewards.win_bonus_ads
		if status == "unavailable" or status == "timeout":
			message = "Ad unavailable. %d/3 complete. Retry when ready." % rewards.win_bonus_ads
		refresh_victory_reward(message)

func continue_after_win() -> void:
	cancel_bonus_request()
	celebration.hide()
	if level < 20:
		advance_level()
	else:
		show_map()

func show_celebration(won: bool) -> void:
	reset_move_hint()
	victory_card.visible = won
	failure_card.visible = not won
	result_star_count = maxi(1, stars_for_score(score)) if won else 0
	celebration_title.text = "LEVEL %d COMPLETE" % level
	celebration_score.text = str(score)
	celebration_score.add_theme_font_size_override("font_size", 58 if celebration_score.text.length() <= 3 else (51 if celebration_score.text.length() <= 4 else 40))
	celebration_next.text = "" if level < 20 else "LEVEL MAP"
	if level < 20:
		transparent_button(celebration_next)
	else:
		for style in ["normal", "hover", "pressed"]:
			celebration_next.add_theme_stylebox_override(style, glossy_style("pink", style == "pressed"))
	failure_text.text = objective_text()+"\nOne life lost"
	celebration.show()
	var card: Control = victory_card if won else failure_card
	card.pivot_offset = card.size / 2.0
	card.scale = Vector2(0.65,0.65)
	var tween := create_tween()
	tween.tween_property(card, "scale", Vector2.ONE, 0.40).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if won:
		victory_princess.play(result_star_count)
		refresh_victory_reward()
		bonus_shine.restart()
		next_shine.restart()
		map_shine.restart()
		rewarded_ads.prepare()
		result_stars.play(result_star_count)
		spawn_confetti(card)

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
	update_move_hint()
	if is_instance_valid(score_timeline) and score_timeline.is_visible_in_tree():
		score_timeline.queue_redraw()
	if is_instance_valid(fx) and is_instance_valid(game_panel) and game_panel.is_visible_in_tree():
		fx.queue_redraw()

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
	# The web intro starts in the HTML shell while Godot loads. The game
	# only reports that its home screen is ready; native builds play locally.
	show_home()
	if OS.has_feature("web"):
		var enabled := "true" if sound_enabled else "false"
		var started = JavaScriptBridge.eval("Boolean(window.MittaiIntro && window.MittaiIntro.connectGame("+enabled+"))",true)
		if started == true:
			web_intro_poll = Timer.new()
			web_intro_poll.wait_time = 0.15
			web_intro_poll.process_mode = Node.PROCESS_MODE_ALWAYS
			add_child(web_intro_poll)
			web_intro_poll.timeout.connect(check_web_intro)
			web_intro_poll.start()
		else:
			ensure_music()
		return
	splash = ColorRect.new()
	splash.color = Color("#451f54")
	splash.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(splash)
	splash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	build_native_intro()

func check_web_intro() -> void:
	var state = JavaScriptBridge.eval("window.MittaiIntro ? window.MittaiIntro.state : 'error'",true)
	if state == "done" or state == "error" or state == "idle" or state == null:
		finish_intro()

func build_native_intro() -> void:
	var aspect := AspectRatioContainer.new()
	aspect.ratio = 9.0 / 16.0
	aspect.stretch_mode = AspectRatioContainer.STRETCH_FIT
	aspect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	splash.add_child(aspect)
	aspect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_video = VideoStreamPlayer.new()
	intro_video.stream = load("res://assets/video/startup_intro.ogv") as VideoStream
	intro_video.expand = true
	intro_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_video.volume_db = 0.0 if sound_enabled else -80.0
	aspect.add_child(intro_video)
	intro_video.finished.connect(finish_intro)
	intro_video.play()
	build_intro_edge_fill()
	var watchdog := Timer.new()
	watchdog.wait_time = 20.0
	watchdog.one_shot = true
	splash.add_child(watchdog)
	watchdog.timeout.connect(finish_intro)
	watchdog.start()

# Use the same decoded video frame for a seamless edge extension on tall phones.
# The original video stays in its 9:16 frame, so the title is never cropped.
func build_intro_edge_fill() -> void:
	var backdrop := TextureRect.new()
	backdrop.name = "IntroEdgeFill"
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.texture = intro_video.get_video_texture()
	splash.add_child(backdrop)
	splash.move_child(backdrop, 0)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform vec2 screen_size = vec2(1080.0, 1920.0);
void fragment() {
	float screen_aspect = screen_size.x / max(screen_size.y, 1.0);
	float video_aspect = 9.0 / 16.0;
	vec2 fit = vec2(min(1.0, video_aspect / screen_aspect),
		min(1.0, screen_aspect / video_aspect));
	vec2 source_uv = (UV - 0.5) / fit + 0.5;
	vec2 edge_distance = max(-source_uv, source_uv - 1.0);
	float outside = max(edge_distance.x, edge_distance.y);
	vec2 mirrored = 1.0 - abs(mod(source_uv, 2.0) - 1.0);
	vec3 original = texture(TEXTURE, mirrored).rgb;
	float blend = smoothstep(0.0, 0.075, outside);
	vec3 result = original;
	if (outside > 0.0) {
		vec2 step_uv = vec2(0.025, 0.016) * blend;
		vec3 blurred = original * 4.0;
		blurred += texture(TEXTURE, clamp(mirrored + vec2(step_uv.x, 0.0), 0.0, 1.0)).rgb * 2.0;
		blurred += texture(TEXTURE, clamp(mirrored - vec2(step_uv.x, 0.0), 0.0, 1.0)).rgb * 2.0;
		blurred += texture(TEXTURE, clamp(mirrored + vec2(0.0, step_uv.y), 0.0, 1.0)).rgb * 2.0;
		blurred += texture(TEXTURE, clamp(mirrored - vec2(0.0, step_uv.y), 0.0, 1.0)).rgb * 2.0;
		blurred += texture(TEXTURE, clamp(mirrored + step_uv, 0.0, 1.0)).rgb;
		blurred += texture(TEXTURE, clamp(mirrored - step_uv, 0.0, 1.0)).rgb;
		blurred += texture(TEXTURE, clamp(mirrored + vec2(step_uv.x, -step_uv.y), 0.0, 1.0)).rgb;
		blurred += texture(TEXTURE, clamp(mirrored + vec2(-step_uv.x, step_uv.y), 0.0, 1.0)).rgb;
		result = mix(original, blurred / 16.0, blend);
	}
	COLOR = vec4(result, 1.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	backdrop.material = mat
	var update_fill := func() -> void:
		mat.set_shader_parameter("screen_size", backdrop.size)
	backdrop.resized.connect(update_fill)
	update_fill.call()

func finish_intro() -> void:
	# The web game is already revealed by the DOM player. Polling controls
	# only music; it is no longer needed for the visual transition.
	if is_instance_valid(web_intro_poll):
		web_intro_poll.stop()
		web_intro_poll.queue_free()
		web_intro_poll = null
	if is_instance_valid(splash):
		splash.hide()
		splash.queue_free()
		splash = null
	ensure_music()

func ensure_music() -> void:
	if sound_enabled and is_instance_valid(music) and not music.playing:
		music.play()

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

func load_premium_art() -> void:
	var atlas: Image = PREMIUM_ATLAS.get_image()
	if atlas.is_compressed():
		atlas.decompress()
	var regions := {
		"backdrop": Rect2i(950,0,768,1364),
		"map": Rect2i(0,0,940,1670),
		"logo": Rect2i(800,1680,644,272),
		"victory": Rect2i(0,1680,790,896),
		"sweet_0": Rect2i(800,1960,256,256),
		"sweet_1": Rect2i(1060,1960,256,256),
		"sweet_2": Rect2i(1320,1960,256,256),
		"sweet_3": Rect2i(800,2220,256,256),
		"sweet_4": Rect2i(1060,2220,256,256),
		"sweet_5": Rect2i(1320,2220,256,256),
		"sweet_11": Rect2i(800,2480,256,256),
		"hammer": Rect2i(1060,2480,160,160),
		"shuffle": Rect2i(1225,2480,160,160)
	}
	for key in regions:
		var image := atlas.get_region(regions[key])
		if key == "victory":
			clear_printed_victory_stars(image)
		premium[key] = ImageTexture.create_from_image(image)

# Trace the existing ribbon/medallion silhouette; the original artwork below
# it is left intact. This is a one-time native mask operation on the atlas crop.
func clear_printed_victory_stars(image: Image) -> void:
	var contour := PackedVector2Array([
		Vector2(0,210), Vector2(168,210), Vector2(183,196), Vector2(200,185),
		Vector2(218,178), Vector2(235,174), Vector2(250,174), Vector2(266,177),
		Vector2(283,179), Vector2(294,173), Vector2(305,167), Vector2(320,163),
		Vector2(339,164), Vector2(354,166), Vector2(365,170), Vector2(372,160),
		Vector2(379,153), Vector2(389,149), Vector2(401,150), Vector2(412,153),
		Vector2(421,161), Vector2(428,169), Vector2(439,166), Vector2(451,164),
		Vector2(468,163), Vector2(484,165), Vector2(497,170), Vector2(509,176),
		Vector2(526,179), Vector2(541,177), Vector2(559,174), Vector2(575,177),
		Vector2(592,184), Vector2(608,195), Vector2(630,212), Vector2(790,212)])
	var segment := 0
	for x in range(image.get_width()):
		while segment < contour.size()-2 and float(x) >= contour[segment+1].x:
			segment += 1
		var a := contour[segment]
		var b := contour[segment+1]
		var fraction := clampf((float(x)-a.x)/maxf(1.0,b.x-a.x),0.0,1.0)
		var boundary := lerpf(a.y,b.y,fraction)
		var row := clampi(floori(boundary),0,image.get_height()-1)
		image.fill_rect(Rect2i(x,0,1,row),Color.TRANSPARENT)
		var edge := image.get_pixel(x,row)
		edge.a *= clampf(float(row+1)-boundary,0.0,1.0)
		image.set_pixel(x,row,edge)

func art_rect(texture: Texture2D) -> TextureRect:
	var art := TextureRect.new()
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return art

func place_fraction(node: Control, bounds: Rect2) -> void:
	node.anchor_left = bounds.position.x
	node.anchor_top = bounds.position.y
	node.anchor_right = bounds.end.x
	node.anchor_bottom = bounds.end.y
	node.offset_left = 0
	node.offset_top = 0
	node.offset_right = 0
	node.offset_bottom = 0

func transparent_button(b: Button) -> void:
	for state in ["normal","hover","pressed","disabled","focus"]:
		b.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_color_override("font_color",Color("#fff7c9"))
	b.add_theme_color_override("font_hover_color",Color.WHITE)
	b.add_theme_color_override("font_pressed_color",Color("#ffdc65"))
	b.add_theme_color_override("font_outline_color",Color("#9d1454"))
	b.add_theme_constant_override("outline_size",5)

func glossy_style(kind: String, pressed: bool) -> StyleBoxTexture:
	var key := kind + str(pressed)
	if glossy_styles.has(key):
		return glossy_styles[key]
	var colors: Array = ["#ff83cd","#fa258b","#ce004c","#970037"]
	match kind:
		"green": colors = ["#e0ff92","#6fda24","#23a511","#11630a"]
		"purple": colors = ["#efa2ff","#bf40e6","#7d0baf","#450573"]
		"muted": colors = ["#c2a0cc","#976d9f","#6d497d","#4b3458"]
	var shift := 4 if pressed else 0
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="420" height="120" viewBox="0 0 420 120"><defs><linearGradient id="gold" x1="0%%" y1="0%%" x2="0%%" y2="100%%"><stop stop-color="#fffac4"/><stop offset=".22" stop-color="#f9bd20"/><stop offset=".53" stop-color="#fff0a1"/><stop offset=".8" stop-color="#db8810"/><stop offset="1" stop-color="#fff5bb"/></linearGradient><linearGradient id="face" x1="0%%" y1="0%%" x2="0%%" y2="100%%"><stop stop-color="%s"/><stop offset=".26" stop-color="%s"/><stop offset=".55" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient><linearGradient id="shine" x1="0%%" y1="0%%" x2="0%%" y2="100%%"><stop stop-color="white" stop-opacity=".8"/><stop offset="1" stop-color="white" stop-opacity="0"/></linearGradient></defs><rect x="3" y="9" width="414" height="108" rx="52" fill="#4a104c" opacity=".55"/><g transform="translate(0 %d)"><rect x="4" y="3" width="412" height="106" rx="51" fill="url(#gold)" stroke="#ad630b" stroke-width="2"/><rect x="12" y="11" width="396" height="89" rx="44" fill="url(#face)" stroke="#fff0aa" stroke-width="2"/><rect x="26" y="16" width="368" height="35" rx="17" fill="url(#shine)" opacity=".63"/><ellipse cx="46" cy="25" rx="19" ry="6" fill="white" opacity=".8"/><path d="M35 88Q210 104 384 88" stroke="#ffb6d0" stroke-width="3" fill="none" opacity=".55"/></g></svg>' % [colors[0],colors[1],colors[2],colors[3],shift]
	var img := Image.new()
	img.load_svg_from_string(svg)
	var style := StyleBoxTexture.new()
	style.texture = ImageTexture.create_from_image(img)
	style.texture_margin_left = 54
	style.texture_margin_right = 54
	style.texture_margin_top = 36
	style.texture_margin_bottom = 36
	style.content_margin_left = 34
	style.content_margin_right = 34
	style.content_margin_top = 17
	style.content_margin_bottom = 21
	glossy_styles[key] = style
	return style

func gold_panel() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#fff0c4")
	style.border_color = Color("#ffc43d")
	style.set_border_width_all(6)
	style.set_corner_radius_all(32)
	style.shadow_color = Color("#60204c66")
	style.shadow_size = 10
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		style.set_content_margin(side,15)
	return style

func toggle_sound() -> void:
	sound_enabled = not sound_enabled
	var value := "Sound: On" if sound_enabled else "Sound: Off"
	if is_instance_valid(home_audio_button):
		home_audio_button.text = value
	if is_instance_valid(settings_sound):
		settings_sound.text = value
	if is_instance_valid(game_mute):
		mute_slash.visible = not sound_enabled
		game_mute.tooltip_text = "Mute music and effects" if sound_enabled else "Enable music and effects"
	var cfg := ConfigFile.new()
	cfg.set_value("audio","enabled",sound_enabled)
	cfg.save("user://audio.cfg")
	if OS.has_feature("web"):
		var enabled := "true" if sound_enabled else "false"
		JavaScriptBridge.eval("window.MittaiIntro && window.MittaiIntro.setSoundEnabled("+enabled+")",true)
	if sound_enabled:
		music.play()
	else:
		sound.stop()
		for voice in impact_players:
			voice.stop()
		music.stop()

func build_game_settings() -> void:
	settings_panel = Control.new()
	add_child(settings_panel)
	settings_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.12,0.02,0.20,0.6)
	settings_panel.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	settings_panel.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(780,520)
	panel.add_theme_stylebox_override("panel",gold_panel())
	center.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation",18)
	panel.add_child(col)
	var heading := make_label("GAME PAUSED",60)
	heading.add_theme_color_override("font_color",Color("#b71866"))
	col.add_child(heading)
	for item in ["Resume","Sound: On","Restart Level","Level Map"]:
		var b := Button.new()
		b.text = item
		decorate_button(b)
		col.add_child(b)
		match item:
			"Resume": b.pressed.connect(func():
				settings_panel.hide()
				reset_move_hint()
			)
			"Sound: On":
				settings_sound = b
				b.pressed.connect(toggle_sound)
			"Restart Level": b.pressed.connect(func():
				settings_panel.hide()
				restart_level()
			)
			"Level Map": b.pressed.connect(show_map)
	settings_panel.hide()

func show_game_settings() -> void:
	if busy or ended:
		return
	reset_move_hint()
	settings_sound.text = "Sound: On" if sound_enabled else "Sound: Off"
	settings_panel.show()

func reset_move_hint() -> void:
	idle_since = world_time
	suggested_pair.clear()
	if is_instance_valid(fx):
		fx.queue_redraw()

func find_move_hint() -> Array[int]:
	var backup: Array[int] = []
	for a in range(Board.SIZE*Board.SIZE):
		for b in [a+1,a+Board.SIZE]:
			if not board.adjacent(a,b):
				continue
			if backup.is_empty() and board.can_activate(a,b):
				backup = [a,b]
			board.swap(a,b)
			var hits: Array[int] = board.matches()
			board.swap(a,b)
			if not hits.is_empty():
				var pair: Array[int] = [a,b]
				return pair
	return backup

func update_move_hint() -> void:
	if not is_instance_valid(fx) or not is_instance_valid(game_panel) or not game_panel.visible or busy or ended or (is_instance_valid(settings_panel) and settings_panel.visible):
		if not suggested_pair.is_empty():
			reset_move_hint()
		return
	if suggested_pair.is_empty() and world_time-idle_since >= 4.0:
		suggested_pair = find_move_hint()
		if suggested_pair.is_empty():
			idle_since = world_time
	if not suggested_pair.is_empty():
		fx.queue_redraw()

func draw_move_hint() -> void:
	if suggested_pair.size() != 2 or busy or ended or not game_panel.visible:
		return
	var alpha := 0.45 + 0.5*(0.5+0.5*sin(world_time*7.5))
	for i in suggested_pair:
		var b := buttons[i]
		var rect := Rect2(b.global_position-fx.global_position+Vector2(4,4),b.size-Vector2(8,8))
		fx.draw_rect(rect,Color(1.0,0.85,0.12,alpha),false,8,true)
		var p := rect.position+rect.size*0.5
		fx.draw_circle(p+Vector2(-rect.size.x*0.3,-rect.size.y*0.3),7.0,Color(1.0,1.0,0.65,alpha))

func spawn_confetti(card: Control) -> void:
	var colors := [Color("#ffce36"),Color("#ff4aad"),Color("#49dfff"),Color("#8df64b"),Color("#bc65ff")]
	var center := card.global_position+card.size/2.0
	for i in range(48):
		var piece := ColorRect.new()
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		piece.color = colors[i%colors.size()]
		piece.size = Vector2(randf_range(8,17),randf_range(13,25))
		fx.add_child(piece)
		piece.global_position = center+Vector2(randf_range(-160,160),-250)
		piece.rotation = randf()*TAU
		var t := create_tween().set_parallel(true)
		t.tween_property(piece,"position",piece.position+Vector2(randf_range(-480,480),randf_range(220,750)),1.2).set_trans(Tween.TRANS_QUAD)
		t.tween_property(piece,"rotation",piece.rotation+TAU*2,1.2)
		t.tween_property(piece,"modulate:a",0.0,1.2)
		t.chain().tween_callback(piece.queue_free)

# Strong specular highlights are baked once, not recalculated during play.
func polish_sweet(texture: Texture2D) -> Texture2D:
	return ImageTexture.create_from_image(polish_sweet_image(texture.get_image()))

func polish_startup_candies() -> void:
	# GPU texture readback and creation stay on the main thread; work only on
	# private CPU images in the worker to avoid stalling video rendering.
	var images: Array[Image] = []
	for texture in candy_icons:
		images.append(texture.get_image())
	startup_art_thread = Thread.new()
	if startup_art_thread.start(polish_startup_images.bind(images), Thread.PRIORITY_LOW) == OK:
		while startup_art_thread.is_alive():
			await get_tree().process_frame
		images = startup_art_thread.wait_to_finish()
		startup_art_thread = null
	else:
		startup_art_thread = null
		for i in range(images.size()):
			images[i] = polish_sweet_image(images[i])
			await get_tree().process_frame
	for i in range(images.size()):
		candy_icons[i] = ImageTexture.create_from_image(images[i])
		await get_tree().process_frame

func polish_startup_images(images: Array[Image]) -> Array[Image]:
	for i in range(images.size()):
		images[i] = polish_sweet_image(images[i])
	return images

func polish_sweet_image(img: Image) -> Image:
	if img.is_compressed():
		img.decompress()
	var w := img.get_width()
	var h := img.get_height()
	for y in range(h):
		for x in range(w):
			var p := img.get_pixel(x,y)
			if p.a < 0.15:
				continue
			var uv := Vector2(float(x)/float(w), float(y)/float(h))
			var alpha := p.a
			var hsv := Color.from_hsv(p.h, minf(1.0,p.s*1.18), clampf(p.v*1.08,0.0,1.0),alpha)
			var shine := Vector2((uv.x-0.34)/0.22,(uv.y-0.24)/0.10).length_squared()
			var rim := Vector2((uv.x-0.70)/0.19,(uv.y-0.72)/0.07).length_squared()
			p = hsv.lerp(Color(1.0,0.98,0.94,alpha),0.84*exp(-shine*2.0))
			p = p.lerp(Color(1.0,0.86,0.71,alpha),0.32*exp(-rim*2.0))
			img.set_pixel(x,y,p)
	return img

func draw_sweet_glints() -> void:
	if not is_instance_valid(game_panel) or not game_panel.is_visible_in_tree() or busy or ended:
		return
	for i in range(buttons.size()):
		if not board.playable(i):
			continue
		var b := buttons[i]
		if board.specials.has(i):
			var center := b.global_position - fx.global_position + b.size/2.0
			var pulse := 0.5 + 0.5*sin(world_time*4.5+float(i))
			for halo in range(3):
				fx.draw_arc(center,b.size.x*(0.44+0.025*pulse)+float(halo)*2.0,0.0,TAU,40,Color(1.0,0.72,0.18,(0.28+0.32*pulse)/float(halo+1)),3.0,true)
		var phase := fposmod(world_time + float(i)*0.173, 4.2 if not board.specials.has(i) else 1.6)
		if phase > 0.55:
			continue
		var opacity := sin(phase/0.55*PI)
		var p := b.global_position - fx.global_position + b.size*Vector2(0.34,0.25)
		var r := b.size.x*0.11*opacity
		fx.draw_circle(p,r*0.65,Color(1,0.94,0.65,opacity*0.35))
		fx.draw_line(p-Vector2(r,0),p+Vector2(r,0),Color(1,1,1,opacity),3.0,true)
		fx.draw_line(p-Vector2(0,r),p+Vector2(0,r),Color(1,1,1,opacity),3.0,true)

func power_center(i: int) -> Vector2:
	return buttons[i].global_position + buttons[i].size/2.0 - fx.global_position

func electric_arc(origin: Vector2, destination: Vector2, tint: Color, duration: float = 0.72) -> void:
	var bolt := Node2D.new()
	fx.add_child(bolt)
	var layers: Array[Line2D] = []
	for k in range(3):
		var line := Line2D.new()
		line.width = [26.0,12.0,4.0][k]
		line.default_color = [Color(tint.r,tint.g,tint.b,0.17),Color(tint.r,tint.g,tint.b,0.72),Color("#fffdf1")][k]
		line.antialiased = true
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		bolt.add_child(line)
		layers.append(line)
	var tw := create_tween()
	tw.tween_method(func(progress: float): draw_travelling_bolt(layers,origin,destination,progress),0.0,1.0,duration*0.48)
	tw.tween_method(func(progress: float): draw_travelling_bolt(layers,origin,destination,1.0),0.0,1.0,duration*0.22)
	tw.tween_property(bolt,"modulate:a",0.0,duration*0.30)
	tw.tween_callback(bolt.queue_free)

func draw_travelling_bolt(layers: Array[Line2D], origin: Vector2, destination: Vector2, progress: float) -> void:
	var axis := (destination-origin)*progress
	var normal := axis.normalized().orthogonal()
	var points := PackedVector2Array()
	points.append(origin)
	for k in range(1,12):
		var portion := float(k)/12.0
		var amplitude := minf(24.0,axis.length()*0.055)*sin(PI*portion)
		var wobble := sin(float(k)*7.3+world_time*35.0)*amplitude
		points.append(origin+axis*portion+normal*wobble)
	points.append(origin+axis)
	for line in layers:
		if is_instance_valid(line):
			line.points = points

func power_ring(center: Vector2, radius: float, tint: Color, duration: float) -> void:
	var ring := Line2D.new()
	ring.width = 9.0
	ring.default_color = tint
	ring.antialiased = true
	ring.closed = true
	for k in range(48):
		ring.add_point(Vector2.from_angle(float(k)*TAU/48.0)*radius)
	fx.add_child(ring)
	ring.position = center
	ring.scale = Vector2(0.08,0.08)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(ring,"scale",Vector2.ONE,duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring,"modulate:a",0.0,duration)
	tw.chain().tween_callback(ring.queue_free)

func reveal_power_targets(indices: Array[int], revealed: Dictionary) -> void:
	var fresh: Array[int] = []
	for i in indices:
		if revealed.has(i):
			continue
		revealed[i] = true
		fresh.append(i)
		clearing.append(i)
		var sprite := candy_sprite(i)
		sprite.pivot_offset = sprite.size/2.0
		buttons[i].icon = null
		var tw := create_tween()
		tw.tween_property(sprite,"scale",Vector2(1.17,1.17),0.095).set_trans(Tween.TRANS_QUAD)
		tw.parallel().tween_property(sprite,"modulate",Color(1.6,1.5,1.25,1.0),0.095)
		tw.tween_property(sprite,"scale",Vector2(0.12,0.12),0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(sprite,"modulate:a",0.0,0.24)
		tw.tween_callback(sprite.queue_free)
	if not fresh.is_empty():
		spawn_sparks(fresh)
		for i in fresh:
			if fresh.size() <= 10:
				power_ring(power_center(i),buttons[i].size.x*0.52,Color("#fff1a0"),0.32)

func animate_power_execution(hit: Array[int], direct_hit: Array[int], sources: Dictionary) -> void:
	var revealed: Dictionary = {}
	var rainbows: Array[int] = []
	var other_sources: Array[int] = []
	var charge_sprites: Array[TextureRect] = []
	for key in sources:
		var i: int = key
		if int(sources[i]) == Board.RAINBOW:
			rainbows.append(i)
		else:
			other_sources.append(i)
	# Hold the board in place while the source swells and charges.
	hint.text = "Charging power..."
	play_impact("charge_fx")
	for key in sources:
		var i: int = key
		power_ring(power_center(i),buttons[i].size.x*0.82,Color("#ffe870"),0.62)
		var sprite := candy_sprite(i)
		sprite.pivot_offset = sprite.size/2.0
		buttons[i].icon = null
		charge_sprites.append(sprite)
		var tw := create_tween()
		tw.tween_property(sprite,"scale",Vector2(1.18,1.18),0.25).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(sprite,"modulate",Color(1.4,1.3,1.2,1.0),0.25)
		tw.tween_property(sprite,"scale",Vector2.ONE,0.27).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(0.58).timeout
	for sprite in charge_sprites:
		sprite.queue_free()
	for key in sources:
		var i: int = key
		buttons[i].icon = tile_texture(i)
	if not rainbows.is_empty():
		hint.text = "Rainbow lightning!"
		play_impact("zap_fx")
		var origin := power_center(rainbows[0])
		var targets: Array[int] = []
		for i in direct_hit:
			if i not in rainbows and i in hit:
				targets.append(i)
		var batch := maxi(1,ceili(float(targets.size())/6.0))
		for offset in range(0,targets.size(),batch):
			var group: Array[int] = []
			for k in range(offset,mini(offset+batch,targets.size())):
				var i := targets[k]
				electric_arc(origin,power_center(i),Color("#82dfff"),0.76)
				buttons[i].modulate = Color(1.45,1.35,1.45,1.0)
				if not sources.has(i):
					group.append(i)
			await get_tree().create_timer(0.37).timeout
			play_impact("pop_fx")
			reveal_power_targets(group,revealed)
		await get_tree().create_timer(0.32).timeout
		power_ring(origin,buttons[rainbows[0]].size.x*1.5,Color("#d9b3ff"),0.54)
		reveal_power_targets(rainbows,revealed)
		await get_tree().create_timer(0.24).timeout
	if not other_sources.is_empty():
		hint.text = "Power blast!"
		var first := buttons[0].global_position-fx.global_position
		var last := buttons[63].global_position+buttons[63].size-fx.global_position
		for i in other_sources:
			var kind: int = sources[i]
			var center := power_center(i)
			if kind == Board.ROW or kind == Board.CROSS:
				sweep_beam(center,Vector2(first.x,center.y),Color("#ffad32"))
				sweep_beam(center,Vector2(last.x,center.y),Color("#ffad32"))
			if kind == Board.COLUMN or kind == Board.CROSS:
				sweep_beam(center,Vector2(center.x,first.y),Color("#ffad32"))
				sweep_beam(center,Vector2(center.x,last.y),Color("#ffad32"))
			if kind == Board.AREA:
				burst_cloud(center,buttons[i].size.x*2.4)
				power_ring(center,buttons[i].size.x*2.4,Color("#ff9c36"),0.87)
				power_ring(center,buttons[i].size.x*1.4,Color("#fff1a0"),0.55)
		play_impact("boom_fx" if Board.AREA in sources.values() else "beam_fx")
		await get_tree().create_timer(0.27).timeout
		if Board.AREA in sources.values():
			for i in other_sources:
				if int(sources[i]) == Board.AREA:
					burst_cloud(power_center(i),buttons[i].size.x*2.7)
					power_ring(power_center(i),buttons[i].size.x*2.7,Color("#ffd77a"),0.67)
		var bands: Array = [[],[],[],[],[],[]]
		for i in hit:
			if revealed.has(i):
				continue
			var distance := 99999.0
			for source in other_sources:
				distance = minf(distance,power_center(i).distance_to(power_center(source)))
			var band := clampi(floori(distance/maxf(1.0,buttons[i].size.x*1.45)),0,5)
			bands[band].append(i)
		for group in bands:
			var typed: Array[int] = []
			typed.assign(group)
			if not typed.is_empty():
				reveal_power_targets(typed,revealed)
				await get_tree().create_timer(0.15).timeout
		await get_tree().create_timer(0.35).timeout
	reveal_power_targets(hit,revealed)
	# Let the final candy fragments and shockwave settle before gravity.
	await get_tree().create_timer(0.42).timeout

func play_sound(key: String) -> void:
	if sound_enabled and is_instance_valid(sound) and tones.has(key):
		sound.stream = tones[key]
		sound.play()

func play_impact(key: String) -> void:
	if not sound_enabled or impact_players.is_empty() or not tones.has(key):
		return
	var voice := impact_players[impact_cursor % impact_players.size()]
	impact_cursor += 1
	voice.stream = tones[key]
	voice.play()

func make_impact_audio(kind: String) -> AudioStreamWAV:
	var rate := 22050
	var duration := 0.68
	if kind == "pop_fx":
		duration = 0.21
	elif kind == "boom_fx":
		duration = 0.90
	var count := int(rate*duration)
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4821
	var low := 0.0
	for i in range(count):
		var t := float(i)/rate
		var u := t/duration
		var noise := rng.randf_range(-1.0,1.0)
		low = lerpf(low,noise,0.085)
		var v := 0.0
		match kind:
			"charge_fx":
				v = (sin(TAU*(110.0*t+620.0*t*t))*0.46+sin(TAU*(221.0*t+1240.0*t*t))*0.17+noise*0.08)*sin(PI*u)
			"zap_fx":
				var crack := pow(absf(sin(TAU*43.0*t)),7.0)
				v = (noise*0.38+sin(TAU*(620.0*t+450.0*t*t))*0.30+sin(TAU*120.0*t)*0.24)*crack*exp(-t*2.9)
			"beam_fx":
				v = (sin(TAU*(135.0*t+850.0*t*t))*0.38+sin(TAU*(270.0*t+1700.0*t*t))*0.13+low*1.3+noise*0.12)*sin(PI*u)
			"boom_fx":
				v = sin(TAU*(92.0*t-26.0*t*t))*0.65*exp(-t*5.8)+low*1.7*exp(-t*6.5)+noise*0.24*exp(-t*19.0)
			"pop_fx":
				v = (sin(TAU*(490.0*t-850.0*t*t))*0.52+noise*0.28)*exp(-t*23.0)
		var fade := minf(1.0,t/0.004)*minf(1.0,(duration-t)/0.045)
		bytes.encode_s16(i*2,int(tanh(v*1.35)*fade*30000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = bytes
	return stream

func sweep_beam(origin: Vector2, end: Vector2, tint: Color) -> void:
	var beam := Node2D.new()
	fx.add_child(beam)
	var layers: Array[Line2D] = []
	for k in range(3):
		var line := Line2D.new()
		line.width = [72.0,36.0,13.0][k]
		line.default_color = [Color(tint.r,tint.g,tint.b,0.18),Color(tint.r,tint.g,tint.b,0.82),Color("#fffce6")][k]
		line.antialiased = true
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		beam.add_child(line)
		layers.append(line)
	var tw := create_tween()
	tw.tween_method(func(p: float):
		for line in layers:
			line.points = PackedVector2Array([origin,origin.lerp(end,p)])
	,0.0,1.0,0.38)
	tw.tween_interval(0.12)
	tw.tween_property(beam,"modulate:a",0.0,0.34)
	tw.tween_callback(beam.queue_free)

func burst_cloud(center: Vector2, radius: float) -> void:
	var cloud := Node2D.new()
	fx.add_child(cloud)
	cloud.position = center
	var flash := Polygon2D.new()
	var vertices := PackedVector2Array()
	for i in range(32):
		vertices.append(Vector2.from_angle(float(i)*TAU/32.0)*(30.0 if i%2 == 0 else 16.0))
	flash.polygon = vertices
	flash.color = Color("#fff5c9")
	cloud.add_child(flash)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(flash,"scale",Vector2(3.0,3.0),0.21)
	tw.tween_property(flash,"modulate:a",0.0,0.25)
	tw.chain().tween_callback(flash.queue_free)
	for i in range(18):
		var shard := Polygon2D.new()
		shard.polygon = PackedVector2Array([Vector2(-4,0),Vector2(0,-15),Vector2(5,0),Vector2(0,8)])
		shard.color = [Color("#fff4a1"),Color("#ffb03d"),Color("#ff7546")][i%3]
		cloud.add_child(shard)
		var direction := Vector2.from_angle(float(i)*TAU/18.0+randf()*0.15)
		shard.rotation = direction.angle()+PI/2.0
		var fly := create_tween().set_parallel(true)
		fly.tween_property(shard,"position",direction*radius*randf_range(0.55,1.0),0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		fly.tween_property(shard,"modulate:a",0.0,0.65)
		fly.tween_property(shard,"scale",Vector2(0.25,0.25),0.65)
	var cleanup := create_tween()
	cleanup.tween_interval(0.72)
	cleanup.tween_callback(cloud.queue_free)

func hud_label(value: String, font_size: int, color: Color = Color("#fff7d5")) -> Label:
	var l := make_label(value,font_size)
	l.add_theme_color_override("font_color",color)
	l.add_theme_constant_override("outline_size",0)
	return l

func hud_panel(parent: Container, kind: String, minimum: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = minimum
	p.add_theme_stylebox_override("panel",royal_hud_skin(kind))
	parent.add_child(p)
	return p

func hud_symbol(kind: String) -> Texture2D:
	var markup: String = ""
	match kind:
		"heart":
			markup = '<path d="M32 56C-8 32 1 7 17 8Q27 8 32 20Q37 8 47 8C63 7 72 32 32 56Z" fill="#ff2468" stroke="#ffe18d" stroke-width="3"/><path d="M12 24Q12 12 22 13" fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round"/>'
		"coin":
			markup = '<circle cx="32" cy="32" r="28" fill="#f0a400" stroke="#fff0a0" stroke-width="4"/><circle cx="32" cy="32" r="21" fill="#ffdc3e" stroke="#bd7500" stroke-width="2"/><path d="M16 22L24 29L32 17L40 29L48 22L44 43H20Z" fill="#d68109" stroke="#fff5ad" stroke-width="2"/>'
		"music","mute":
			markup = '<path d="M25 44V13L51 7V36M25 20L51 14" fill="none" stroke="#fff5c5" stroke-width="6" stroke-linecap="round"/><ellipse cx="17" cy="45" rx="10" ry="8" fill="#fff5c5"/><ellipse cx="43" cy="37" rx="10" ry="8" fill="#fff5c5"/>'
			if kind == "mute":
				markup += '<path d="M7 7L57 57" stroke="#ff5e76" stroke-width="8" stroke-linecap="round"/>'
		"gear":
			markup = '<path d="M26 4H38L41 12L49 15L57 13L62 24L56 30V36L62 43L56 54L48 51L40 55L38 62H26L24 54L16 51L8 54L2 43L8 36V30L2 23L8 13L16 15L24 11Z" fill="#fff5c5"/><circle cx="32" cy="33" r="11" fill="#7a126d"/>'
		"home":
			markup = '<path d="M5 29L32 6L59 29L53 35L48 30V57H16V30L11 35Z" fill="#fff5c5"/><rect x="26" y="37" width="12" height="20" rx="2" fill="#8b126b"/>'
		"ice":
			markup = '<rect x="5" y="5" width="54" height="54" rx="13" fill="#60cef9" stroke="#d8faff" stroke-width="4"/><path d="M32 10V54M13 21L51 43M13 43L51 21" stroke="white" stroke-width="4" stroke-linecap="round"/>'
		"chocolate":
			markup = '<rect x="5" y="5" width="54" height="54" rx="9" fill="#582812" stroke="#f0b375" stroke-width="3"/><path d="M32 8V56M8 32H56" stroke="#bd7547" stroke-width="4"/><path d="M13 15H24M38 15H49" stroke="#e5a66c" stroke-width="3"/>'
		_:
			markup = '<path d="M32 3L41 22L62 25L47 40L50 61L32 51L14 61L17 40L2 25L23 22Z" fill="#ffce27" stroke="#fff4a3" stroke-width="3"/>'
	var img := Image.new()
	img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 64 64">'+markup+'</svg>')
	return ImageTexture.create_from_image(img)

func hud_icon(texture: Texture2D, dimensions: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = texture
	r.custom_minimum_size = dimensions
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

func hud_button(kind: String, action: Callable) -> Button:
	var b := Button.new()
	decorate_button(b)
	b.custom_minimum_size = Vector2(78,78)
	b.icon = hud_symbol(kind)
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width",48)
	for state in ["normal","hover","pressed"]:
		var style := royal_hud_skin("round").duplicate() as StyleBoxTexture
		style.content_margin_left = 12
		style.content_margin_right = 12
		style.content_margin_top = 12
		style.content_margin_bottom = 12
		b.add_theme_stylebox_override(state,style)
	b.pressed.connect(action)
	return b

func build_game_header(column: VBoxContainer) -> void:
	# Fixed design space sized for portrait. Every decorative component is
	# cropped from the approved raster artwork, not a stretched StyleBox.
	var header := Control.new()
	header.name = "PremiumGameplayHUD"
	header.custom_minimum_size = Vector2(1048,506)
	column.add_child(header)
	hud_picture(header,"life",Rect2(0,12,287,120))
	game_lives = hud_value(header,"3/3",42,Rect2(104,31,166,43))
	game_life_clock = hud_value(header,"Full lives",23,Rect2(104,77,166,29))
	hud_picture(header,"logo",Rect2(289,0,355,199))
	hud_picture(header,"profile",Rect2(652,0,158,154))
	game_avatar = hud_icon(candy_icons[player.avatar],Vector2.ZERO)
	header.add_child(game_avatar)
	game_avatar.position = Vector2(690,30)
	game_avatar.size = Vector2(80,80)
	game_username = hud_value(header,player.username,23,Rect2(665,119,132,31))
	game_username.clip_text = true
	game_username.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var profile_hit := Button.new()
	profile_hit.flat = true
	profile_hit.focus_mode = Control.FOCUS_NONE
	header.add_child(profile_hit)
	profile_hit.position = Vector2(652,0)
	profile_hit.size = Vector2(158,154)
	profile_hit.tooltip_text = "Edit profile"
	profile_hit.pressed.connect(show_profile)
	game_mute = hud_art_button(header,"music",Rect2(823,15,100,100),toggle_sound)
	mute_slash = hud_value(header,"╱",72,Rect2(823,15,100,100),Color("#ff354f"))
	mute_slash.visible = not sound_enabled
	hud_art_button(header,"gear",Rect2(936,15,100,100),show_game_settings)
	hud_picture(header,"level",Rect2(314,175,420,64))
	level_label = hud_value(header,"Level 1",38,Rect2(411,182,226,45))
	var coin := hud_icon(hud_symbol("coin"),Vector2.ZERO)
	header.add_child(coin)
	coin.position = Vector2(32,150)
	coin.size = Vector2(52,52)
	game_coins = hud_value(header,"0",32,Rect2(86,152,173,47))
	hud_picture(header,"mission",Rect2(0,239,1048,194))
	mission_art = hud_icon(hud_texture("mango"),Vector2.ZERO)
	header.add_child(mission_art)
	mission_art.position = Vector2(30,276)
	mission_art.size = Vector2(175,136)
	objective_label = hud_value(header,"",33,Rect2(213,306,558,44),Color("#661453"))
	mission_count = hud_value(header,"",30,Rect2(213,357,558,43),Color("#8a195f"))
	game_moves = hud_value(header,"25",66,Rect2(794,313,205,92),Color("#fff5c8"))
	hud_picture(header,"score",Rect2(0,437,238,111))
	status = hud_value(header,"0",42,Rect2(19,484,200,52),Color("#fff2bd"))
	score_timeline = Control.new()
	score_timeline.name = "LiveScoreTimeline"
	score_timeline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(score_timeline)
	score_timeline.position = Vector2(250,433)
	score_timeline.size = Vector2(790,114)
	score_timeline.draw.connect(draw_score_timeline)
	score_timeline.resized.connect(score_timeline.queue_redraw)
	var shop_hit := Button.new()
	shop_hit.text = "+"
	decorate_button(shop_hit)
	shop_hit.add_theme_font_size_override("font_size",32)
	header.add_child(shop_hit)
	shop_hit.position = Vector2(250,151)
	shop_hit.size = Vector2(58,55)
	shop_hit.pressed.connect(open_coin_shop)
	header.custom_minimum_size.y = 555

func refresh_mission() -> void:
	var remaining := maxi(0,objective_total()-objective_progress())
	match objective_mode:
		4:
			mission_art.texture = hud_texture("mango")
			objective_label.text = "Deliver golden mangoes"
		1:
			mission_art.texture = candy_icons[active_palette[collect_type]]
			objective_label.text = "Collect "+NAMES[active_palette[collect_type]]
		2:
			mission_art.texture = hud_symbol("ice")
			objective_label.text = "Break ice"
		3:
			mission_art.texture = hud_symbol("chocolate")
			objective_label.text = "Clear chocolate"
		_:
			mission_art.texture = rating_star(true)
			objective_label.text = "Reach the target score"
	mission_count.text = "Complete!" if remaining == 0 else ("%d left  •  %d/%d" % [remaining,objective_progress(),objective_total()])

func update_timeline_value(value: float) -> void:
	timeline_score = value
	var count := stars_for_score(int(value))
	if count > announced_stars:
		for i in range(announced_stars,count):
			star_pulse_at[i] = world_time
		announced_stars = count
		play_sound("power")
	score_timeline.queue_redraw()

func draw_score_timeline() -> void:
	var c := score_timeline
	var w := c.size.x
	var font := ThemeDB.fallback_font
	var goals := star_goals()
	c.draw_texture_rect(hud_texture("track"),Rect2(8,38,w-22,48),false)
	var start := 32.0
	var span := w-84.0
	var fill_width := span*clampf(timeline_score/float(goals[2]),0.0,1.0)
	if fill_width > 1.0:
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("#ffce15")
		fill.set_corner_radius_all(12)
		c.draw_style_box(fill,Rect2(start,51,fill_width,22))
		c.draw_line(Vector2(start+3,54),Vector2(start+maxf(3.0,fill_width-3.0),54),Color("#fff8b1"),5.0,true)
	for i in range(3):
		var x := start+span*float(i+1)/3.0
		var reached := timeline_score >= goals[i]
		var age := world_time-star_pulse_at[i]
		var pulse := 1.0+0.52*sin(clampf(age/0.9,0.0,1.0)*PI)
		var radius := 33.0*pulse
		if reached:
			c.draw_circle(Vector2(x,34),radius*1.1,Color(1.0,0.75,0.15,0.12))
		c.draw_texture_rect(rating_star(reached),Rect2(Vector2(x,34)-Vector2.ONE*radius,Vector2.ONE*radius*2.0),false)
		if age >= 0.0 and age < 0.95:
			for ray in range(12):
				var direction := Vector2.from_angle(float(ray)*TAU/12.0)
				var pos := Vector2(x,34)+direction*(radius+age*56.0)
				c.draw_line(pos-direction*5.0,pos+direction*5.0,Color(1.0,0.95,0.6,1.0-age/0.95),3.0,true)
		c.draw_string(font,Vector2(x-55,109),str(goals[i]),HORIZONTAL_ALIGNMENT_CENTER,110,26,Color("#fff3c5"))

func compact_hud_style(panel: PanelContainer, kind: String) -> void:
	var style := royal_hud_skin(kind).duplicate() as StyleBoxTexture
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel",style)

func royal_hud_skin(kind: String) -> StyleBoxTexture:
	var key := "fixed_royal_"+kind
	if glossy_styles.has(key):
		return glossy_styles[key]
	var colors: Array[String] = ["#ef3696","#ac075c","#71023e"]
	if kind in ["purple","round"]:
		colors = ["#c844c5","#8e147d","#53045b"]
	if kind == "cream":
		colors = ["#fffaf0","#ffebce","#ffd7a4"]
	var w := 640
	var h := 140
	if kind == "round":
		w = 144
		h = 144
	var r := 26 if kind == "cream" or kind == "ribbon" else 62
	var svg: String = '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">' % [w,h,w,h]
	svg += '<defs><linearGradient id="gold" x2="0" y2="1"><stop stop-color="#fff5b5"/><stop offset=".22" stop-color="#ffc835"/><stop offset=".48" stop-color="#fff1a1"/><stop offset=".74" stop-color="#c7790b"/><stop offset="1" stop-color="#ffdf63"/></linearGradient><linearGradient id="face" x2="0" y2="1"><stop stop-color="'+colors[0]+'"/><stop offset=".45" stop-color="'+colors[1]+'"/><stop offset="1" stop-color="'+colors[2]+'"/></linearGradient></defs>'
	svg += '<rect x="4" y="9" width="%d" height="%d" rx="%d" fill="#4a1249" opacity=".55"/>' % [w-8,h-10,r]
	svg += '<rect x="3" y="3" width="%d" height="%d" rx="%d" fill="url(#gold)" stroke="#a7610d" stroke-width="2"/>' % [w-6,h-12,r]
	svg += '<rect x="8" y="8" width="%d" height="%d" rx="%d" fill="none" stroke="#fff7c8" stroke-width="2"/>' % [w-16,h-22,r-5]
	svg += '<rect x="13" y="13" width="%d" height="%d" rx="%d" fill="url(#face)" stroke="#ffe6a0" stroke-width="2"/>' % [w-26,h-32,r-10]
	svg += '<path d="M%d 24H%d" stroke="#ffffff" stroke-opacity=".45" stroke-width="3" stroke-linecap="round"/>' % [r,w-r]
	svg += '</svg>'
	var img := Image.new()
	img.load_svg_from_string(svg)
	var style := StyleBoxTexture.new()
	style.texture = ImageTexture.create_from_image(img)
	# Zero slice margins: a compact control must never draw oversized corner pieces.
	style.texture_margin_left = 0
	style.texture_margin_right = 0
	style.texture_margin_top = 0
	style.texture_margin_bottom = 0
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 12
	style.content_margin_bottom = 16
	glossy_styles[key] = style
	return style

func star_goals() -> Array[int]:
	var first := target if objective_mode == 0 else maxi(1000,roundi(float(target)/500.0)*500)
	return [first,first*2,first*3]

func stars_for_score(value: int) -> int:
	var count := 0
	for threshold in star_goals():
		if value >= threshold:
			count += 1
	return count

func rating_star(earned: bool) -> Texture2D:
	return hud_texture("gold_star" if earned else "silver_star")

func hud_texture(key: String) -> Texture2D:
	if not hud_textures.has(key):
		var tex := AtlasTexture.new()
		tex.atlas = HUD_ATLAS
		tex.region = HUD_REGIONS[key]
		tex.filter_clip = true
		hud_textures[key] = tex
	return hud_textures[key]

func hud_picture(parent: Control, key: String, bounds: Rect2) -> TextureRect:
	var art := art_rect(hud_texture(key))
	parent.add_child(art)
	art.position = bounds.position
	art.size = bounds.size
	return art

func hud_value(parent: Control, value: String, font_size: int, bounds: Rect2, color: Color = Color("#fff7d5")) -> Label:
	var label := hud_label(value,font_size,color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.clip_text = true
	parent.add_child(label)
	label.position = bounds.position
	label.size = bounds.size
	return label

func hud_art_button(parent: Control, key: String, bounds: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.icon = hud_texture(key)
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width",98)
	for state in ["normal","hover","pressed","disabled","focus"]:
		b.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	parent.add_child(b)
	b.position = bounds.position
	b.size = bounds.size
	b.pressed.connect(action)
	return b

func booster_art(key: String) -> Texture2D:
	if not uploaded_booster_textures.has(key):
		var tex := AtlasTexture.new()
		tex.atlas = UPLOADED_BOOSTERS
		tex.region = Rect2(BOOSTER_KEYS.find(key)*256,0,256,256)
		tex.filter_clip = true
		uploaded_booster_textures[key] = tex
	return uploaded_booster_textures[key]

func build_booster_bar(column: VBoxContainer) -> void:
	var panel := PanelContainer.new()
	var skin := StyleBoxFlat.new()
	skin.bg_color = Color("#fce9e3")
	skin.set_corner_radius_all(34)
	skin.shadow_color = Color("#54203c80")
	skin.shadow_size = 8
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		skin.set_content_margin(side,12)
	panel.add_theme_stylebox_override("panel",skin)
	column.add_child(panel)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation",16)
	panel.add_child(bar)
	var settings := Button.new()
	settings.icon = hud_texture("gear")
	settings.expand_icon = true
	settings.custom_minimum_size = Vector2(94,134)
	settings.flat = true
	settings.focus_mode = Control.FOCUS_NONE
	settings.pressed.connect(show_game_settings)
	bar.add_child(settings)
	for key in BOOSTER_KEYS:
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(155,144)
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.add_child(slot)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.icon = booster_art(key)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width",112)
		b.custom_minimum_size = Vector2(128,128)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slot.add_child(b)
		b.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		b.offset_left = -64
		b.offset_top = -70
		b.offset_right = 64
		b.offset_bottom = 58
		for state in ["normal","hover","pressed","disabled","focus"]:
			var disc := StyleBoxFlat.new()
			disc.bg_color = Color("#ffffff") if state != "pressed" else Color("#fff2cf")
			disc.set_corner_radius_all(64)
			disc.set_border_width_all(3)
			disc.border_color = Color("#f5d4c8")
			if state == "disabled":
				disc.bg_color = Color("#f3e1df")
			b.add_theme_stylebox_override(state,disc)
		b.flat = false
		booster_buttons[key] = b
		b.tooltip_text = BOOSTER_NAMES[BOOSTER_KEYS.find(key)]
		b.pressed.connect(choose_booster.bind(key))
		var badge_panel := PanelContainer.new()
		var badge_skin := StyleBoxFlat.new()
		badge_skin.bg_color = Color("#299f94")
		badge_skin.set_corner_radius_all(22)
		badge_skin.set_border_width_all(2)
		badge_skin.border_color = Color.WHITE
		badge_panel.add_theme_stylebox_override("panel",badge_skin)
		badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(badge_panel)
		badge_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		badge_panel.offset_left = 28
		badge_panel.offset_top = 24
		badge_panel.offset_right = 76
		badge_panel.offset_bottom = 70
		var badge := hud_label("0",28,Color.WHITE)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_panel.add_child(badge)
		booster_badges[key] = badge
	var links := HBoxContainer.new()
	links.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(links)
	for title in ["COIN SHOP","POWER GUIDE"]:
		var link := Button.new()
		link.text = title
		decorate_button(link)
		link.add_theme_font_size_override("font_size",26)
		link.custom_minimum_size.y = 65
		links.add_child(link)
		if title == "COIN SHOP":
			link.pressed.connect(open_coin_shop)
		else:
			link.pressed.connect(open_power_guide)

func refresh_booster_ui() -> void:
	for key in booster_buttons:
		var b: Button = booster_buttons[key]
		var count := int(rewards.get(key))
		var badge: Label = booster_badges[key]
		badge.text = str(count)
		b.disabled = busy or ended
		b.modulate = Color("#fff0a0") if armed_booster == key else Color.WHITE
	if is_instance_valid(shop_balance):
		shop_balance.text = "%d coins available" % rewards.coins
	for key in shop_buttons:
		var b: Button = shop_buttons[key]
		b.disabled = rewards.coins < int(Rewards.PRICES[key])
		var l: Label = shop_counts[key]
		l.text = "Owned: %d" % int(rewards.get(key))

func choose_booster(key: String) -> void:
	if busy or ended:
		return
	if int(rewards.get(key)) <= 0:
		open_coin_shop()
		return
	hammer_armed = false
	if armed_booster == key:
		armed_booster = ""
		hint.text = "Power cancelled"
		refresh()
		return
	armed_booster = ""
	selected = -1
	match key:
		"shuffle":
			await shuffle_with_effect()
		"drone":
			await launch_drone()
		_:
			armed_booster = key
			hint.text = "Select a rocket target (6 x 6)" if key == "rocket" else "Tap one sweet to smash"
			refresh()

func apply_selected_booster(index: int) -> void:
	if not board.playable(index) or board.cells[index] == Board.INGREDIENT:
		return
	var key := armed_booster
	armed_booster = ""
	if not rewards.use_booster(key):
		refresh()
		return
	selected = -1
	busy = true
	refresh()
	var hit: Array[int] = [index]
	if key == "rocket":
		hit = rocket_targets(index)
		var rocket := booster_sprite("rocket",Vector2(88,1600),150)
		var tw := create_tween()
		tw.tween_property(rocket,"position",power_center(index)-rocket.size/2.0,0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tw.finished
		rocket.queue_free()
		play_impact("boom_fx")
		burst_cloud(power_center(index),360)
		power_ring(power_center(index),440,Color("#ffad32"),0.7)
		await get_tree().create_timer(0.35).timeout
	else:
		await animate_hammer_strike(index)
		# The hammer breaks every blocker layer on this single tile.
		if blockers.has(index):
			blockers.erase(index)
		# A direct hammer hit removes only its target, not a special's blast.
		board.specials.erase(index)
	await resolve_hits(hit,-1,false,key == "hammer")

func build_power_pages() -> void:
	shop_panel = make_power_overlay()
	var shop_col := power_page_content(shop_panel,"COIN SHOP")
	shop_balance = make_label("",42)
	shop_col.add_child(shop_balance)
	for i in range(BOOSTER_KEYS.size()):
		var key: String = BOOSTER_KEYS[i]
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel",gold_panel())
		shop_col.add_child(panel)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",16)
		panel.add_child(row)
		row.add_child(hud_icon(booster_art(key),Vector2(100,100)))
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var name_label := hud_label(BOOSTER_NAMES[i],32,Color("#681252"))
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		details.add_child(name_label)
		var desc := hud_label(BOOSTER_DESC[i],25,Color("#681252"))
		desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		details.add_child(desc)
		var count := hud_label("",24,Color("#96345e"))
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		details.add_child(count)
		shop_counts[key] = count
		var buy := Button.new()
		buy.text = "%d coins" % int(Rewards.PRICES[key])
		decorate_button(buy)
		buy.add_theme_font_size_override("font_size",28)
		buy.custom_minimum_size.x = 220
		buy.pressed.connect(buy_power.bind(key))
		row.add_child(buy)
		shop_buttons[key] = buy
	shop_message = make_label("Win levels to earn coins",28)
	shop_col.add_child(shop_message)
	var guide_link := Button.new()
	guide_link.text = "Game Powers Guide"
	decorate_button(guide_link)
	shop_col.add_child(guide_link)
	guide_link.pressed.connect(func(): shop_panel.hide(); open_power_guide())
	add_power_back(shop_col,shop_panel)
	guide_panel = make_power_overlay()
	var guide_col := power_page_content(guide_panel,"GAME POWERS")
	var names := ["Stripe Blast","Mithai Bomb","Rainbow Laddu","Royal Cross"]
	var descriptions := ["Match 4 in a line • Clear one row or column","Match a T or L of 5 • Clear nearby sweets","Match 5 in a line • Clear a sweet color","Match a square of 4 • Clear row and column"]
	var kinds := [Board.ROW,Board.AREA,Board.RAINBOW,Board.CROSS]
	for i in range(names.size()):
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel",gold_panel())
		guide_col.add_child(panel)
		var row := HBoxContainer.new()
		panel.add_child(row)
		row.add_child(hud_icon(make_power_art(i,kinds[i]),Vector2(116,116)))
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		details.add_child(hud_label(names[i],36,Color("#681252")))
		var desc := hud_label(descriptions[i],28,Color("#681252"))
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.add_child(desc)
	guide_col.add_child(make_label("Swap two powers for a bigger blast!",30))
	add_power_back(guide_col,guide_panel)
	shop_panel.hide()
	guide_panel.hide()

func make_power_overlay() -> Control:
	var overlay := Control.new()
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.12,0.02,0.20,0.94)
	overlay.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return overlay

func power_page_content(overlay: Control, heading: String) -> VBoxContainer:
	var center := CenterContainer.new()
	overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 920
	col.add_theme_constant_override("separation",16)
	center.add_child(col)
	col.add_child(make_label(heading,68))
	return col

func add_power_back(col: VBoxContainer, overlay: Control) -> void:
	var back := Button.new()
	back.text = "BACK"
	decorate_button(back)
	col.add_child(back)
	back.pressed.connect(func(): overlay.hide(); reset_move_hint())

func open_coin_shop() -> void:
	if busy:
		return
	shop_panel.show()
	shop_message.text = "Win levels to earn coins"
	refresh_booster_ui()

func open_power_guide() -> void:
	if busy:
		return
	guide_panel.show()

func buy_power(key: String) -> void:
	if rewards.buy_booster(key):
		shop_message.text = "Purchased " + str(BOOSTER_NAMES[BOOSTER_KEYS.find(key)])
		play_sound("power")
	else:
		shop_message.text = "Not enough coins"
	refresh_booster_ui()

func booster_sprite(key: String, center: Vector2, dimension: float) -> TextureRect:
	var sprite := hud_icon(booster_art(key),Vector2.ZERO)
	fx.add_child(sprite)
	sprite.size = Vector2.ONE*dimension
	sprite.position = center-sprite.size/2.0
	return sprite

func rocket_targets(index: int) -> Array[int]:
	var x0 := clampi(index % Board.SIZE-2,0,Board.SIZE-6)
	var y0 := clampi(floori(float(index)/Board.SIZE)-2,0,Board.SIZE-6)
	var result: Array[int] = []
	for y in range(y0,y0+6):
		for x in range(x0,x0+6):
			var i := y*Board.SIZE+x
			if board.playable(i) and board.cells[i] != Board.INGREDIENT:
				result.append(i)
	return result

func drone_blast_area(center: int) -> Array[int]:
	var result: Array[int] = []
	var cx := center % Board.SIZE
	var cy := floori(float(center)/Board.SIZE)
	for y in range(cy-1,cy+2):
		for x in range(cx-1,cx+2):
			if x < 0 or x >= Board.SIZE or y < 0 or y >= Board.SIZE:
				continue
			var tile := y*Board.SIZE+x
			if board.playable(tile) and board.cells[tile] != Board.INGREDIENT:
				result.append(tile)
	return result

func drone_targets() -> Array[int]:
	var result: Array[int] = []
	# Choose one full 3x3 footprint inside each quadrant, clockwise.
	for quadrant in [Vector2i(0,0),Vector2i(4,0),Vector2i(4,4),Vector2i(0,4)]:
		var best := -1
		var best_score := -1.0
		for y in range(quadrant.y+1,quadrant.y+3):
			for x in range(quadrant.x+1,quadrant.x+3):
				var center := y*Board.SIZE+x
				var area := drone_blast_area(center)
				if area.is_empty():
					continue
				var rating := float(area.size())+randf()*0.2
				for tile in area:
					if blockers.has(tile):
						rating += 3.0+float(blockers[tile])
					if objective_mode == 1 and board.cells[tile] == collect_type:
						rating += 3.0
					if objective_mode == 4 and board.playable(tile-Board.SIZE) and board.cells[tile-Board.SIZE] == Board.INGREDIENT:
						rating += 4.0
				if rating > best_score:
					best_score = rating
					best = center
		if best >= 0:
			result.append(best)
	return result

func drone_bomb_visual(center: Vector2) -> Node2D:
	var bomb := Node2D.new()
	fx.add_child(bomb)
	bomb.position = center
	for layer in range(3):
		var shape := Polygon2D.new()
		var vertices := PackedVector2Array()
		var radius: float = [23.0,19.0,7.0][layer]
		for k in range(32):
			vertices.append(Vector2.from_angle(float(k)*TAU/32.0)*radius)
		shape.polygon = vertices
		shape.color = [Color("#24182e"),Color("#70455c"),Color("#e2b0b9")][layer]
		shape.position = [Vector2.ZERO,Vector2(-2,-2),Vector2(-8,-9)][layer]
		bomb.add_child(shape)
	var fuse := Line2D.new()
	fuse.width = 6.0
	fuse.default_color = Color("#ffc467")
	fuse.points = PackedVector2Array([Vector2(0,-19),Vector2(7,-30),Vector2(16,-32)])
	bomb.add_child(fuse)
	return bomb

func launch_drone() -> void:
	var centers := drone_targets()
	if centers.is_empty() or not rewards.use_booster("drone"):
		return
	busy = true
	refresh()
	hint.text = "Drone preparing for takeoff..."
	var craft := make_drone_rig(Vector2(110,480),240.0)
	craft.pivot_offset = craft.size/2.0
	craft.modulate.a = 0.0
	var appear := create_tween()
	appear.tween_property(craft,"modulate:a",1.0,0.35)
	await appear.finished
	var hits: Array[int] = []
	var revealed: Dictionary = {}
	for n in range(centers.size()):
		var center := centers[n]
		var area := drone_blast_area(center)
		var destination := power_center(center)
		var hover := destination-Vector2(craft.size.x/2.0,craft.size.y/2.0+105)
		hint.text = "Drone approaching zone %d / 4" % (n+1)
		var flight := create_tween()
		flight.tween_property(craft,"rotation",-0.10,0.15)
		flight.tween_property(craft,"position",hover,0.88).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		flight.parallel().tween_property(craft,"rotation",0.0,0.88)
		await flight.finished
		for tile in area:
			power_ring(power_center(tile),buttons[tile].size.x*0.48,Color("#ffe09c"),0.55)
		hint.text = "Target locked — bomb %d / 4" % (n+1)
		await get_tree().create_timer(0.30).timeout
		var bomb := drone_bomb_visual(craft.position+Vector2(craft.size.x/2.0,craft.size.y*0.58))
		play_impact("beam_fx")
		var drop := create_tween()
		drop.tween_property(bomb,"position",destination,0.43).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		drop.parallel().tween_property(bomb,"rotation",0.65,0.43)
		await drop.finished
		bomb.queue_free()
		play_impact("boom_fx")
		var width := buttons[center].size.x
		burst_cloud(destination,width*1.65)
		power_ring(destination,width*1.75,Color("#ff9d38"),0.65)
		power_ring(destination,width*1.15,Color("#fff1ad"),0.45)
		for tile in area:
			if tile not in hits:
				hits.append(tile)
		reveal_power_targets(area,revealed)
		await get_tree().create_timer(0.48).timeout
	var exit_flight := create_tween().set_parallel(true)
	exit_flight.tween_property(craft,"position",craft.position+Vector2(-350,-260),0.48).set_trans(Tween.TRANS_SINE)
	exit_flight.tween_property(craft,"modulate:a",0.0,0.48)
	await exit_flight.finished
	craft.queue_free()
	await resolve_hits(hits,-1,false,true)

func shuffle_with_effect() -> void:
	if not rewards.use_booster("shuffle"):
		return
	busy = true
	refresh()
	hint.text = "Magic shuffle!"
	var sprites: Array[TextureRect] = []
	var locations: Array[Vector2] = []
	for i in range(board.cells.size()):
		if board.playable(i):
			var sprite := candy_sprite(i)
			sprites.append(sprite)
			locations.append(sprite.position)
			buttons[i].icon = null
	locations.shuffle()
	var tw := create_tween().set_parallel(true)
	for i in range(sprites.size()):
		tw.tween_property(sprites[i],"position",locations[i],0.55).set_trans(Tween.TRANS_SINE)
	play_sound("power")
	await tw.finished
	for sprite in sprites:
		sprite.queue_free()
	board.shuffle_board()
	busy = false
	refresh()

func animate_hammer_strike(index: int) -> void:
	var center := power_center(index)
	var dimension := buttons[index].size.x
	var blocked := blockers.has(index)
	var ice := objective_mode == 2
	var tint := Color("#b8f2ff") if ice else Color("#e6a56d")
	hint.text = "Hammer locked on!"
	power_ring(center,dimension*0.78,Color("#fff0a0"),0.65)
	var hammer := booster_sprite("hammer",center+Vector2(0,-dimension*1.5),dimension*2.35)
	hammer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hammer.pivot_offset = hammer.size*Vector2(0.68,0.76)
	hammer.rotation = -0.18
	hammer.modulate.a = 0.0
	var start := hammer.position
	var appear := create_tween().set_parallel(true)
	appear.tween_property(hammer,"modulate:a",1.0,0.22)
	appear.tween_property(hammer,"position",start+Vector2(0,-dimension*0.20),0.22).set_trans(Tween.TRANS_SINE)
	await appear.finished
	var wind := create_tween().set_parallel(true)
	wind.tween_property(hammer,"rotation",-0.95,0.32).set_trans(Tween.TRANS_SINE)
	wind.tween_property(hammer,"position",start+Vector2(dimension*0.28,-dimension*0.42),0.32).set_trans(Tween.TRANS_SINE)
	await wind.finished
	var strike := create_tween().set_parallel(true)
	strike.tween_property(hammer,"rotation",0.38,0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	strike.tween_property(hammer,"position",center-hammer.size*Vector2(0.40,0.42),0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await strike.finished
	play_impact("hammer_smash")
	power_ring(center,dimension*1.05,Color("#ffe3a0"),0.48)
	burst_cloud(center,dimension*0.85)
	var tile := buttons[index]
	var rest := tile.position
	var shake := create_tween()
	for offset in [Vector2(-5,3),Vector2(5,-3),Vector2(-3,1),Vector2.ZERO]:
		shake.tween_property(tile,"position",rest+offset,0.035)
	if blocked:
		var cracks := Node2D.new()
		fx.add_child(cracks)
		cracks.position = center
		for k in range(6):
			var ray := Vector2.from_angle(float(k)*TAU/6.0+0.23)
			var line := Line2D.new()
			line.width = 4.0
			line.default_color = tint
			line.points = PackedVector2Array([Vector2.ZERO,ray*dimension*0.18,ray.rotated(0.30)*dimension*0.32,ray*dimension*0.48])
			cracks.add_child(line)
		await get_tree().create_timer(0.13).timeout
		for k in range(12):
			var shard := Polygon2D.new()
			shard.polygon = PackedVector2Array([Vector2(-9,5),Vector2(2,-11),Vector2(10,8)])
			shard.color = tint.lightened(randf_range(0.0,0.35))
			cracks.add_child(shard)
			var drift := Vector2.from_angle(float(k)*TAU/12.0)*dimension*randf_range(0.55,1.0)
			var fly := create_tween().set_parallel(true)
			fly.tween_property(shard,"position",drift,0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			fly.tween_property(shard,"rotation",randf_range(-2.5,2.5),0.42)
			fly.tween_property(shard,"modulate:a",0.0,0.42)
		var fade := create_tween()
		fade.tween_property(cracks,"modulate:a",0.0,0.45)
		fade.tween_callback(cracks.queue_free)
	spawn_sparks([index])
	var retreat := create_tween().set_parallel(true)
	retreat.tween_property(hammer,"position",hammer.position+Vector2(0,-dimension*0.45),0.25).set_trans(Tween.TRANS_SINE)
	retreat.tween_property(hammer,"modulate:a",0.0,0.25)
	await retreat.finished
	hammer.queue_free()
	await get_tree().create_timer(0.15).timeout

func make_drone_rig(center: Vector2, dimension: float) -> Control:
	var craft := Control.new()
	craft.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx.add_child(craft)
	craft.size = Vector2.ONE*dimension
	craft.position = center-craft.size/2.0
	var visual := Control.new()
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	craft.add_child(visual)
	visual.size = craft.size
	var shadow := Polygon2D.new()
	var shadow_points := PackedVector2Array()
	for k in range(48):
		var angle := float(k)*TAU/48.0
		shadow_points.append(Vector2(cos(angle)*dimension*0.36,sin(angle)*dimension*0.14))
	shadow.polygon = shadow_points
	shadow.color = Color(0.09,0.04,0.13,0.30)
	craft.add_child(shadow)
	craft.move_child(shadow,0)
	shadow.position = Vector2(dimension*0.5,dimension*0.92)
	var atlas := preload("res://assets/premium/drone_rig.webp")
	var hull_tex := AtlasTexture.new()
	hull_tex.atlas = atlas
	hull_tex.region = Rect2(0,0,512,512)
	hull_tex.filter_clip = true
	var hull := hud_icon(hull_tex,Vector2.ZERO)
	visual.add_child(hull)
	hull.size = Vector2.ONE*dimension
	var rotor_tex := AtlasTexture.new()
	rotor_tex.atlas = atlas
	rotor_tex.region = Rect2(512,0,128,128)
	rotor_tex.filter_clip = true
	for i in range(4):
		var hub: Vector2 = [Vector2(100,141),Vector2(412,141),Vector2(100,375),Vector2(412,375)][i]
		var rotor := hud_icon(rotor_tex,Vector2.ZERO)
		visual.add_child(rotor)
		rotor.size = Vector2.ONE*dimension*96.0/512.0
		rotor.position = hub*dimension/512.0-rotor.size/2.0
		rotor.pivot_offset = rotor.size/2.0
		rotor.rotation = float(i)*0.7
		var spin := rotor.create_tween().set_loops()
		var direction := 1.0 if i == 0 or i == 3 else -1.0
		spin.tween_property(rotor,"rotation",TAU*direction,0.24).as_relative()
	var bob := visual.create_tween().set_loops()
	bob.tween_property(visual,"position:y",-5.0,0.40).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(visual,"position:y",5.0,0.40).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return craft
