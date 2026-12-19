extends Control
# Native launch has no preload/reference to the large game scene or game art.
const GAME_SCENE := "res://scenes/main.tscn"
var splash: ColorRect
var poster: TextureRect
var intro_video: VideoStreamPlayer
var edge_fill: TextureRect
var game: Control
var sound_enabled := true
var intro_done := false
var game_ready := false
var video_visible := false
var started_at := 0
var load_requested := false
var game_load_failed := false

func _ready() -> void:
	if OS.has_feature("web"):
		# Web already has a lightweight HTML video shell. Keep its flow intact.
		call_deferred("open_web_game")
		return
	var cfg := ConfigFile.new()
	if cfg.load("user://audio.cfg") == OK:
		sound_enabled = bool(cfg.get_value("audio", "enabled", true))
	splash = ColorRect.new()
	splash.color = Color("#451f54")
	splash.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(splash)
	splash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	poster = TextureRect.new()
	poster.texture = load("res://assets/branding/intro_poster.png")
	poster.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	poster.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	poster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	splash.add_child(poster)
	poster.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	started_at = Time.get_ticks_msec()
	build_native_intro()

func open_web_game() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)

func _process(_delta: float) -> void:
	if OS.has_feature("web"):
		return
	if not intro_done and not video_visible and is_instance_valid(intro_video) and intro_video.stream_position >= 0.08:
		video_visible = true
		edge_fill.show()
		intro_video.modulate.a = 1.0
		poster.hide()
	# Let the decoder present its first frames before the game loader competes
	# for resources. The watchdog also covers failed or slow video startup.
	if not load_requested and (video_visible or intro_done or Time.get_ticks_msec()-started_at > 450):
		load_requested = true
		var result := ResourceLoader.load_threaded_request(GAME_SCENE)
		if result != OK:
			attach_game(load(GAME_SCENE) as PackedScene)
	if load_requested and game == null and not game_load_failed:
		var status := ResourceLoader.load_threaded_get_status(GAME_SCENE)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			attach_game(ResourceLoader.load_threaded_get(GAME_SCENE) as PackedScene)
		elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			attach_game(load(GAME_SCENE) as PackedScene)

func attach_game(scene: PackedScene) -> void:
	if game != null:
		return
	if scene == null:
		game_load_failed = true
		if intro_done:
			show_start_error()
		return
	game = scene.instantiate() as Control
	game.set("startup_managed", true)
	game.hide()
	game.connect("startup_prepared", on_game_ready)
	add_child(game)
	move_child(game, 0)
	game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func on_game_ready() -> void:
	game_ready = true
	reveal_if_ready()

func on_intro_finished() -> void:
	if intro_done:
		return
	intro_done = true
	if is_instance_valid(intro_video):
		intro_video.stop()
		intro_video.hide()
	if is_instance_valid(edge_fill):
		edge_fill.hide()
	# If a very slow device is still preparing the game, keep artwork visible.
	if is_instance_valid(poster):
		poster.show()
	if game_load_failed:
		show_start_error()
	else:
		reveal_if_ready()

func show_start_error() -> void:
	var notice := Label.new()
	notice.text = "Unable to start Mittai Crush. Please reopen the app."
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.add_theme_font_size_override("font_size", 34)
	notice.add_theme_color_override("font_outline_color", Color("#451f54"))
	notice.add_theme_constant_override("outline_size", 10)
	splash.add_child(notice)
	notice.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	notice.offset_top = -180
	set_process(false)

func reveal_if_ready() -> void:
	if not intro_done or not game_ready or not is_instance_valid(splash):
		return
	game.show()
	game.set_process(true)
	game.ensure_music()
	splash.hide()
	splash.queue_free()
	splash = null
	set_process(false)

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
	intro_video.modulate.a = 0.0
	intro_video.finished.connect(on_intro_finished)
	intro_video.play()
	build_intro_edge_fill()
	edge_fill.hide()
	var watchdog := Timer.new()
	watchdog.wait_time = 20.0
	watchdog.one_shot = true
	splash.add_child(watchdog)
	watchdog.timeout.connect(on_intro_finished)
	watchdog.start()

# Use the same decoded video frame for a seamless edge extension on tall phones.
# The original video stays in its 9:16 frame, so the title is never cropped.
func build_intro_edge_fill() -> void:
	var backdrop := TextureRect.new()
	edge_fill = backdrop
	backdrop.name = "IntroEdgeFill"
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.texture = intro_video.get_video_texture()
	splash.add_child(backdrop)
	splash.move_child(backdrop, 1)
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

