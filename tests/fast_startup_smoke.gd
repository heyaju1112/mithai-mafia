extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var start := Time.get_ticks_msec()
	var launch = load("res://scenes/startup.tscn").instantiate()
	root.add_child(launch)
	print("Lightweight startup scene ready in ",Time.get_ticks_msec()-start," ms")
	assert(launch.game == null)
	assert(launch.intro_video.is_playing())
	assert(launch.intro_video.volume_db == 0.0)
	assert(launch.poster.visible)
	assert(launch.splash.find_children("*","Button",true,false).is_empty())
	var last := Time.get_ticks_msec()
	var max_time := 0
	var ready_time := 0
	while not launch.intro_done:
		await process_frame
		var now := Time.get_ticks_msec()
		max_time = maxi(max_time,now-last)
		last = now
		if launch.game_ready and ready_time == 0:
			ready_time = now-start
			assert(launch.game.startup_initialized)
			assert(not launch.game.visible)
			assert(not launch.game.music.playing)
			assert(launch.game.tones.size() == 17)
			print("Game prepared behind intro in ",ready_time," ms")
		if now-start > 24000:
			assert(false, "Intro timeout")
			quit(1)
			return
	assert(launch.game_ready,"Game should be ready during intro")
	assert(launch.splash == null)
	assert(launch.game.visible)
	assert(launch.game.home_panel.is_visible_in_tree())
	assert(launch.game.music.playing)
	assert(not launch.game.game_panel.visible)
	print("Intro finished and game visible in ",Time.get_ticks_msec()-start," ms; max interframe ",max_time," ms")
	launch.queue_free()
	await process_frame
	quit()
