extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.finish_intro()
	var stars = scene.result_stars
	assert(stars.models.size() == 3)
	assert(stars.materials.size() == 3)
	assert(stars.models[0].mesh.get_surface_count() == 1)
	assert(stars.viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	for count in range(1,4):
		# Use the actual score rating thresholds, not a hardcoded victory award.
		scene.score = scene.star_goals()[count-1]
		scene.show_celebration(true)
		assert(stars.earned_count == count)
		assert(scene.victory_princess.rating == count)
		assert(scene.victory_princess.texture == scene.victory_princess.POSES[count-1])
		assert(scene.victory_princess.is_processing())
		assert(stars.active)
		assert(stars.viewport.render_target_update_mode == SubViewport.UPDATE_ALWAYS)
		for material in stars.materials:
			assert(float(material.get_shader_parameter("earned")) == 0.0)
		await create_timer(0.85).timeout
		assert(float(stars.materials[0].get_shader_parameter("earned")) == 1.0)
		assert(scene.victory_princess.elapsed > 0.1)
		assert(stars.models[0].rotation != Vector3.ZERO)
		await create_timer(1.25).timeout
		for i in range(3):
			assert(float(stars.materials[i].get_shader_parameter("earned")) == (1.0 if i<count else 0.0))
		assert(stars.size.x > 0 and stars.size.y > 0)
		print("Victory rating ",count,"/3: correct sequential reveal, live geometry and materials")
		scene.celebration.hide()
		await process_frame
		assert(stars.viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED)
		assert(not stars.is_processing())
		assert(not scene.victory_princess.is_processing())
	scene.show_celebration(false)
	await process_frame
	assert(not stars.is_visible_in_tree())
	assert(stars.viewport.render_target_update_mode == SubViewport.UPDATE_DISABLED)
	scene.music.stop()
	scene.queue_free()
	await create_timer(0.20).timeout
	print("Victory star smoke test passed; failure screen has no active 3D rendering")
	quit()
