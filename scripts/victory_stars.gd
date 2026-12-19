extends Control
## Three real beveled meshes, rendered only while the victory card is visible.
## Separate from the HUD's tiny star icons: this is the earned-rating reveal.

const REVEAL_START := 0.28
const REVEAL_STEP := 0.48
const REVEAL_LENGTH := 0.70
const X_POSITIONS := [-2.35, 0.0, 2.35]
const STAR_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float earned = 0.0;
uniform float sweep = -3.0;
uniform float flash = 0.0;
varying vec2 local_xy;

void vertex() {
	local_xy = VERTEX.xy;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 view_dir = normalize(VIEW);
	vec3 key = normalize(vec3(-0.48, 0.68, 0.82));
	vec3 fill = normalize(vec3(0.68, -0.38, 0.70));
	float facing = abs(dot(n, view_dir));
	float lambert = max(dot(n, key), 0.0);
	float fill_amt = max(dot(n, fill), 0.0);
	vec3 reflected = reflect(-view_dir, n);
	float env_top = smoothstep(-0.45, 0.70, reflected.y);
	float ridge = pow(1.0-facing, 1.7);
	float key_spec = pow(max(dot(n, normalize(key+view_dir)),0.0), 18.0);
	float edge_spec = pow(max(dot(n, normalize(fill+view_dir)),0.0), 32.0);
	// Reflections travel along the metal in object space, not across a bitmap.
	float scan = local_xy.x*0.93 + local_xy.y*0.48 - sweep;
	float glint = exp(-pow(scan*8.0,2.0)) * 0.86;
	float glint_lip = exp(-pow((scan+0.075)*18.0,2.0))*0.44;
	float warm = clamp(0.20+0.50*lambert+0.23*env_top+0.20*fill_amt,0.0,1.0);
	vec3 gold = mix(vec3(0.53,0.17,0.012),vec3(1.0,0.86,0.28),warm);
	gold = mix(gold,vec3(1.0,0.93,0.57),key_spec*0.72+edge_spec*0.20);
	gold += vec3(0.13,0.059,0.005)*ridge;
	gold = mix(gold,vec3(1.0,0.99,0.84),clamp(glint+glint_lip+flash*0.22,0.0,0.92));
	// An unearned medallion is dark amethyst enamel with muted metallic sides.
	vec3 dark = mix(vec3(0.23,0.08,0.34),vec3(0.58,0.30,0.62),warm);
	dark = mix(dark,vec3(0.77,0.50,0.20),smoothstep(0.12,0.85,ridge)*0.68);
	dark += vec3(0.20,0.12,0.15)*key_spec;
	ALBEDO = clamp(mix(dark,gold,earned),0.0,1.0);
}
"""

var viewport: SubViewport
var stage: SubViewportContainer
var camera: Camera3D
var models: Array[MeshInstance3D] = []
var materials: Array[ShaderMaterial] = []
var overlay: Control
var elapsed := 0.0
var earned_count := 0
var active := false
var _gold_mesh: ArrayMesh

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A single offscreen scene services all three low-poly stars.
	stage = SubViewportContainer.new()
	stage.name = "LiveStarViewport"
	stage.stretch = true
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport = SubViewport.new()
	viewport.name = "StarStage3D"
	viewport.size = Vector2i(784, 342)
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.handle_input_locally = false
	viewport.msaa_3d = Viewport.MSAA_2X
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	stage.add_child(viewport)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 3.4
	camera.position = Vector3(0, 0, 9)
	camera.current = true
	viewport.add_child(camera)
	_gold_mesh = make_star_mesh()
	var gold_shader := Shader.new()
	gold_shader.code = STAR_SHADER
	for i in range(3):
		var model := MeshInstance3D.new()
		model.name = "RatingStar%d" % (i+1)
		model.mesh = _gold_mesh
		model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var material := ShaderMaterial.new()
		material.shader = gold_shader
		model.material_override = material
		viewport.add_child(model)
		models.append(model)
		materials.append(material)
	overlay = Control.new()
	overlay.name = "GoldSparkles"
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.draw.connect(draw_sparkles)
	resized.connect(update_camera)
	visibility_changed.connect(on_visibility_changed)
	update_camera()
	update_models()
	on_visibility_changed()

func update_camera() -> void:
	if not is_instance_valid(camera):
		return
	# The width stays generous even if a smaller device makes the stage narrow.
	var ratio := size.x / maxf(size.y,1.0)
	camera.size = maxf(3.4, 7.6 / maxf(ratio,0.1))
	queue_redraw()
	if is_instance_valid(overlay):
		overlay.queue_redraw()

func on_visibility_changed() -> void:
	if not is_instance_valid(viewport):
		return
	var visible_now := is_visible_in_tree() and active
	set_process(visible_now)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if visible_now else SubViewport.UPDATE_DISABLED

func play(count: int) -> void:
	earned_count = clampi(count,0,3)
	elapsed = 0.0
	active = true
	update_models()
	queue_redraw()
	overlay.queue_redraw()
	on_visibility_changed()

func _process(delta: float) -> void:
	elapsed += delta
	update_models()
	queue_redraw()
	overlay.queue_redraw()

func reveal_age(index: int) -> float:
	return elapsed-REVEAL_START-float(index)*REVEAL_STEP

func slot_center(index: int) -> Vector2:
	if not is_instance_valid(camera):
		return size*0.5
	var factor := size.y / camera.size
	return size*0.5+Vector2(X_POSITIONS[index]*factor, -star_height(index)*factor)

func star_height(index: int) -> float:
	return 0.16 if index == 1 else -0.04

func star_radius(index: int) -> float:
	return (1.02 if index == 1 else 0.91) * size.y / maxf(camera.size,0.1)

func update_models() -> void:
	for i in range(models.size()):
		var model := models[i]
		var material := materials[i]
		var age := reveal_age(i)
		var lit := i < earned_count and age >= 0.0
		var base_scale := 1.03 if i == 1 else 0.92
		var scale_factor := 0.91*base_scale
		var height := star_height(i)
		var yaw := deg_to_rad(-12.0 if i == 0 else (12.0 if i == 2 else 0.0))
		var pitch := deg_to_rad(9.0)
		var roll := deg_to_rad(4.0 if i == 0 else (-4.0 if i == 2 else 0.0))
		var sheen := -3.0
		var flash := 0.0
		if lit:
			var u := clampf(age/REVEAL_LENGTH,0.0,1.0)
			# Ease-out-back gives the gold piece a physical, springy landing.
			var b := u-1.0
			var spring := 1.0+2.25*b*b*b+1.25*b*b
			scale_factor = base_scale*lerpf(0.48,1.0,spring)
			height += 0.33*sin(u*PI)+0.035*sin(age*2.1+float(i))
			yaw += deg_to_rad(73.0)*pow(1.0-u,2.0)*(-1.0 if i == 2 else 1.0)
			yaw += deg_to_rad(9.0)*sin(age*1.8+float(i))*u
			roll += deg_to_rad(-31.0)*pow(1.0-u,2.0)
			pitch += deg_to_rad(-15.0)*sin(u*PI)
			var phase := fposmod(maxf(0.0,age-0.20),2.8)
			if age >= 0.20 and phase < 0.92:
				sheen = lerpf(-1.50,1.50,phase/0.92)
			flash = maxf(0.0,1.0-age/0.38)
		model.position = Vector3(X_POSITIONS[i],height,0.13 if lit else -0.05)
		model.scale = Vector3.ONE*scale_factor
		model.rotation = Vector3(pitch,yaw,roll)
		material.set_shader_parameter("earned",1.0 if lit else 0.0)
		material.set_shader_parameter("sweep",sheen)
		material.set_shader_parameter("flash",flash)

func _draw() -> void:
	if not is_instance_valid(camera):
		return
	# A feathered gold aura without a painted rectangular backdrop.
	for i in range(3):
		if i >= earned_count or reveal_age(i) < 0.0:
			continue
		var age := reveal_age(i)
		var c := slot_center(i)
		var r := star_radius(i)
		var energy := 0.62+0.38*exp(-age*3.5)
		for band in range(12,0,-1):
			var f := float(band)/12.0
			draw_circle(c,r*(0.46+0.98*f),Color(1.0,0.55+0.20*(1.0-f),0.08,0.026*energy))
		if age < 0.8:
			var pulse := 1.0-age/0.8
			draw_arc(c,r*(0.85+age*1.0),0,TAU,48,Color(1.0,0.88,0.39,0.60*pulse*pulse),maxf(1.0,r*0.035),true)
			# Alternating rays from the actual earned star only.
			for ray in range(12):
				var angle := float(ray)*TAU/12.0+age*0.65
				var direction := Vector2.from_angle(angle)
				var side := direction.orthogonal()
				var inner := c+direction*r*0.68
				var outer := c+direction*r*(1.14+age*0.54)
				draw_colored_polygon(PackedVector2Array([inner+side*r*0.06,outer,inner-side*r*0.06]),Color(1.0,0.76,0.19,0.18*pulse))

func draw_sparkles() -> void:
	if not is_instance_valid(camera):
		return
	for i in range(earned_count):
		var age := reveal_age(i)
		if age < 0:
			continue
		var c := slot_center(i)
		var r := star_radius(i)
		# Golden dust and bright pinpoints burst outwards with eased travel.
		if age < 1.15:
			var progress := age/1.15
			var fade := pow(1.0-progress,1.7)
			for j in range(18):
				var angle := float(j)*TAU/18.0+float(i)*0.37
				var d := Vector2.from_angle(angle)
				var travel := r*(0.52+(1.0-pow(1.0-progress,2.0))*(0.68+0.30*sin(float(j)*2.6)))
				var p := c+d*travel+Vector2(0,progress*progress*r*0.21)
				var a := fade*(0.65+0.35*cos(age*11.0+float(j)))
				var tint := Color(1.0,0.82,0.32,a)
				if j%3 == 0:
					draw_twinkle(p,r*(0.045+0.055*fade),tint)
				else:
					overlay.draw_circle(p,r*(0.013+0.017*fade),tint)
		# Sparse moving highlights continue after the arrival, not a static halo.
		for j in range(4):
			var cycle := fposmod(age+float(j)*0.55+float(i)*0.31,2.6)
			if cycle > 0.52:
				continue
			var intensity := sin(cycle/0.52*PI)
			var a := -PI/2.0+float(j)*TAU/4.0+0.30*sin(age*0.9+float(j))
			var p := c+Vector2.from_angle(a)*r*(0.72+0.19*sin(float(j)*2.3))
			draw_twinkle(p,r*(0.035+0.10*intensity),Color(1.0,0.96,0.66,intensity*0.94))

func draw_twinkle(p: Vector2, r: float, tint: Color) -> void:
	var points := PackedVector2Array()
	for k in range(8):
		var radius := r if k%2 == 0 else r*0.19
		points.append(p+Vector2.from_angle(-PI/2.0+float(k)*TAU/8.0)*radius)
	overlay.draw_colored_polygon(points,tint)
	overlay.draw_circle(p,r*0.20,Color(1,1,0.91,tint.a))

# Rounded convex tips and concave valleys make a soft sculpted five-point piece.
func make_outline() -> PackedVector2Array:
	var corners := PackedVector2Array()
	for i in range(10):
		var angle := PI/2.0-float(i)*TAU/10.0
		corners.append(Vector2.from_angle(angle)*(1.0 if i%2 == 0 else 0.49))
	var outline := PackedVector2Array()
	for i in range(10):
		var tip := corners[i]
		var prev := corners[(i+9)%10]
		var next := corners[(i+1)%10]
		var trim := 0.13 if i%2 == 0 else 0.20
		var a := tip.lerp(prev,trim)
		var b := tip.lerp(next,trim)
		for j in range(5):
			var t := float(j)/4.0
			outline.append(a*(1.0-t)*(1.0-t)+tip*2.0*t*(1.0-t)+b*t*t)
	return outline

func make_star_mesh() -> ArrayMesh:
	var outline := make_outline()
	var normals := PackedVector2Array()
	var n := outline.size()
	for i in range(n):
		var tangent := (outline[(i+1)%n]-outline[(i+n-1)%n]).normalized()
		# Outline is clockwise in X/Y; its left-hand normal is outward.
		normals.append(Vector2(-tangent.y,tangent.x))
	var rings := [
		Vector4(0.69,0.225,0.17,0.985),
		Vector4(0.83,0.194,0.43,0.903),
		Vector4(0.94,0.119,0.76,0.65),
		Vector4(1.0,0.035,0.99,0.14),
		Vector4(1.0,-0.035,0.99,-0.14),
		Vector4(0.94,-0.119,0.76,-0.65),
		Vector4(0.83,-0.194,0.43,-0.903),
		Vector4(0.69,-0.225,0.17,-0.985)
	]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(n):
		var j := (i+1)%n
		surface.set_normal(Vector3(0,0,1))
		surface.add_vertex(Vector3(0,0,0.285))
		add_ring_vertex(surface,outline,normals,rings[0],i)
		add_ring_vertex(surface,outline,normals,rings[0],j)
		for k in range(rings.size()-1):
			add_ring_vertex(surface,outline,normals,rings[k],i)
			add_ring_vertex(surface,outline,normals,rings[k+1],i)
			add_ring_vertex(surface,outline,normals,rings[k],j)
			add_ring_vertex(surface,outline,normals,rings[k],j)
			add_ring_vertex(surface,outline,normals,rings[k+1],i)
			add_ring_vertex(surface,outline,normals,rings[k+1],j)
		surface.set_normal(Vector3(0,0,-1))
		surface.add_vertex(Vector3(0,0,-0.285))
		add_ring_vertex(surface,outline,normals,rings[-1],j)
		add_ring_vertex(surface,outline,normals,rings[-1],i)
	return surface.commit()

func add_ring_vertex(surface: SurfaceTool, outline: PackedVector2Array, normals: PackedVector2Array, ring: Vector4, index: int) -> void:
	var point := outline[index]*ring.x
	var normal := normals[index]
	surface.set_normal(Vector3(normal.x*ring.z,normal.y*ring.z,ring.w).normalized())
	surface.add_vertex(Vector3(point.x,point.y,ring.y))
