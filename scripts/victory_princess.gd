extends TextureRect
## Original reference poses mounted as an independently animated transparent layer.
## Smooth localized motion preserves the exact face and costume artwork. No input capture.
const POSES = [
	preload("res://assets/premium/victory_character/princess_1.webp"),
	preload("res://assets/premium/victory_character/princess_2.webp"),
	preload("res://assets/premium/victory_character/princess_3.webp")
]
const MOTION = """
shader_type canvas_item;
render_mode unshaded;
uniform float elapsed = 0.0;
uniform float rating = 1.0;
void fragment() {
	vec2 uv = UV;
	// Anchor the lower torso, and move the head, crown and hands independently.
	float upper = 1.0 - smoothstep(0.48, 0.80, uv.y);
	float breath = sin(elapsed * 2.3);
	float sway = sin(elapsed * (rating > 1.5 ? 2.8 : 1.65));
	float hello_wave = sin(elapsed * 4.1);
	float edge = smoothstep(0.15, 0.34, abs(uv.x - 0.5));
	float hands = edge * exp(-pow((uv.y - 0.50) / 0.19, 2.0));
	float cheer = rating > 2.5 ? pow(0.5 + 0.5 * sin(elapsed * 4.0), 3.0) : 0.0;
	float bow = rating < 1.5 ? 0.008 * (0.5 + 0.5 * sin(elapsed * 2.0)) : 0.0;
	uv.x -= upper * sway * (rating > 1.5 ? 0.011 : 0.005);
	uv.y += upper * (breath * 0.005 + cheer * 0.020 - bow);
	if (rating > 1.5) {
		uv.y += hands * hello_wave * 0.014;
		uv.x += hands * sway * 0.008 * sign(uv.x - 0.5);
	}
	vec4 ink = texture(TEXTURE, clamp(uv, vec2(0.0), vec2(1.0)));
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
	COLOR = vec4(ink.rgb, ink.a * inside);
}
"""
var rating := 1
var elapsed := 0.0
var motion_material: ShaderMaterial
var sparkles: Control

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	texture = POSES[0]
	var shader := Shader.new()
	shader.code = MOTION
	motion_material = ShaderMaterial.new()
	motion_material.shader = shader
	material = motion_material
	sparkles = Control.new()
	sparkles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sparkles.use_parent_material = false
	add_child(sparkles)
	sparkles.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sparkles.draw.connect(_draw_glints)
	visibility_changed.connect(_visibility)
	_visibility()

func play(stars: int) -> void:
	rating = clampi(stars, 1, 3)
	texture = POSES[rating - 1]
	elapsed = 0.0
	if is_instance_valid(motion_material):
		motion_material.set_shader_parameter("rating", float(rating))
		motion_material.set_shader_parameter("elapsed", elapsed)
	_visibility()

func _visibility() -> void:
	set_process(is_visible_in_tree())

func _process(delta: float) -> void:
	elapsed += delta
	motion_material.set_shader_parameter("elapsed", elapsed)
	sparkles.queue_redraw()

func _draw_glints() -> void:
	# Small warm four-point highlights orbit the character. Stronger celebration
	# for more stars, with no flashing or interruption of the buttons.
	var points := [Vector2(0.20,0.18),Vector2(0.81,0.24),Vector2(0.16,0.48),
		Vector2(0.86,0.47),Vector2(0.30,0.09),Vector2(0.68,0.10),
		Vector2(0.10,0.67),Vector2(0.90,0.65)]
	var count := 2 if rating == 1 else (5 if rating == 2 else 8)
	for i in range(count):
		var p: Vector2 = points[i] * sparkles.size
		var wave := pow(maxf(0.0, sin(elapsed * 2.05 + i * 1.17)), 2.0)
		var radius := (4.0 + 8.0 * wave) * minf(sparkles.size.x, sparkles.size.y) / 450.0
		var shape := PackedVector2Array([p+Vector2(0,-radius),p+Vector2(radius*0.23,-radius*0.23),
			p+Vector2(radius,0),p+Vector2(radius*0.23,radius*0.23),p+Vector2(0,radius),
			p+Vector2(-radius*0.23,radius*0.23),p+Vector2(-radius,0),p+Vector2(-radius*0.23,-radius*0.23)])
		sparkles.draw_colored_polygon(shape, Color(1.0,0.82,0.32,0.76*wave))
