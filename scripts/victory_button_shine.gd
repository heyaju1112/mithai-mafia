extends ColorRect
## Local, visibility-aware shine for victory actions; no extra GPU stages.

const SHINE_SHADER := """
shader_type canvas_item;
render_mode unshaded;
uniform float aspect = 4.0;
uniform float round_radius = 0.46;
uniform float sweep_progress = 0.0;
uniform float strength = 0.25;
uniform float intensity = 0.0;
uniform float coin_glint = 0.0;

void fragment() {
	vec2 uv = UV;
	vec2 p = (uv - vec2(0.5)) * vec2(aspect, 1.0);
	vec2 q = abs(p) - vec2(aspect * 0.5 - round_radius, 0.5 - round_radius);
	float sd = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - round_radius;
	float mask = 1.0 - smoothstep(-0.009, 0.011, sd);
	float line = uv.x + (uv.y - 0.5) * 0.20 - mix(-0.30, 1.30, sweep_progress);
	float narrow = exp(-pow(line / 0.045, 2.0));
	float wide = exp(-pow(line / 0.10, 2.0));
	float sheen = (narrow * 0.70 + wide * 0.30) * strength * intensity;
	// A small four-point glint is positioned over the gold coins, not the text.
	vec2 g = (uv - vec2(0.884, 0.24)) * vec2(aspect, 1.0);
	float cross_a = exp(-pow(g.x / 0.019, 2.0) - pow(g.y / 0.105, 2.0));
	float cross_b = exp(-pow(g.x / 0.11, 2.0) - pow(g.y / 0.019, 2.0));
	float pulse = pow(max(0.0, 1.0 - abs(sweep_progress - 0.73) * 5.0), 2.0);
	float sparkle = min(1.0, cross_a + cross_b) * pulse * coin_glint * intensity;
	COLOR = vec4(1.0, 0.97, 0.79, clamp((sheen + sparkle) * mask, 0.0, 0.80));
}
"""

var delay := 0.25
var period := 4.0
var duration := 1.12
var peak := 0.25
var radius_fraction := 0.46
var sparkle := 0.0
var elapsed := 0.0
var shine_material: ShaderMaterial

func configure(shine_peak: float, start_delay: float, repeat_period: float, corner: float, coin_sparkle: float = 0.0) -> void:
	peak = shine_peak
	delay = start_delay
	period = repeat_period
	radius_fraction = corner
	sparkle = coin_sparkle

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color.WHITE
	var shader := Shader.new()
	shader.code = SHINE_SHADER
	shine_material = ShaderMaterial.new()
	shine_material.shader = shader
	material = shine_material
	shine_material.set_shader_parameter("strength", peak)
	shine_material.set_shader_parameter("round_radius", radius_fraction)
	shine_material.set_shader_parameter("coin_glint", sparkle)
	resized.connect(_sync_size)
	visibility_changed.connect(_sync_visibility)
	_sync_size()
	restart()
	_sync_visibility()

func _sync_size() -> void:
	if is_instance_valid(shine_material):
		shine_material.set_shader_parameter("aspect", size.x / maxf(size.y, 1.0))

func _sync_visibility() -> void:
	set_process(is_visible_in_tree())

func restart() -> void:
	elapsed = -delay
	if is_instance_valid(shine_material):
		shine_material.set_shader_parameter("intensity", 0.0)
		shine_material.set_shader_parameter("sweep_progress", 0.0)

func _process(delta: float) -> void:
	elapsed += delta
	var active := elapsed >= 0.0 and fposmod(elapsed, period) < duration
	var progress := clampf(fposmod(maxf(elapsed, 0.0), period) / duration, 0.0, 1.0)
	shine_material.set_shader_parameter("sweep_progress", progress)
	shine_material.set_shader_parameter("intensity", 1.0 if active else 0.0)
