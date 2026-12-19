extends SceneTree
const Rewards = preload("res://scripts/rewards.gd")
class TestRewards extends Rewards:
	func save_state() -> void: pass
class MockBridge extends RefCounted:
	var calls := 0
	var last_first := 0
	var last_count := 0
	var last_token := ""
	var cancelled := false
	func prepare_rewarded() -> void: pass
	func show_rewarded_bundle(token: String, first: int, count: int, _user: String, _session: String) -> void:
		calls += 1
		last_first = first
		last_count = count
		last_token = token
	func cancel_rewarded(_token: String) -> void:
		cancelled = true
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.finish_intro()
	scene.rewards = TestRewards.new()
	var mock := MockBridge.new()
	scene.rewarded_ads.bridge = mock
	scene.rewards.grant_win()
	scene.score = scene.star_goals()[0]
	scene.show_celebration(true)
	await create_timer(0.6).timeout
	assert(scene.bonus_art.is_visible_in_tree())
	assert(scene.bonus_art.texture.get_size() == Vector2(478,116))
	assert(scene.bonus_art.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	assert(scene.bonus_art.stretch_mode == TextureRect.STRETCH_SCALE)
	assert(scene.bonus_note.text.contains("Watch 3 ads") and scene.bonus_note.text.contains("0/3"))
	var icon_image: Image = scene.bonus_art.texture.get_image()
	assert(icon_image.get_pixel(52,42).r > 0.8 and icon_image.get_pixel(52,42).g < 0.4)
	assert(scene.bonus_total.text == "+50")
	assert(scene.bonus_caption.text == "Watch to Double (+50)")
	assert(scene.victory_princess.rating == 1 and scene.victory_princess.is_processing())
	assert(scene.celebration_title.text == "LEVEL %d COMPLETE" % scene.level)
	assert(scene.bonus_shine.is_processing() and scene.next_shine.is_processing() and scene.map_shine.is_processing())
	assert(scene.bonus_shine.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	assert(scene.bonus_shine.shine_material.get_shader_parameter("strength") == 0.15)
	assert(scene.next_shine.shine_material.get_shader_parameter("strength") > 0.2)
	for resolution in [Vector2i(1080,1920), Vector2i(1080,2340), Vector2i(720,1600)]:
		root.size = resolution
		await process_frame
		await process_frame
		# Godot 4.3 settles container/minimum-size notifications on subsequent ticks.
		await create_timer(0.15).timeout
		print("Layout ", resolution, " score=", scene.celebration_score.get_global_rect(), " coins=", scene.bonus_total.get_global_rect(), " offer=", scene.bonus_button.get_global_rect())
		assert(scene.bonus_button.size.x >= scene.bonus_button.get_minimum_size().x)
		assert(scene.bonus_button.size.y >= scene.bonus_button.get_minimum_size().y)
		assert(scene.bonus_button.get_global_rect().end.x <= scene.victory_card.get_global_rect().end.x)
		assert(scene.bonus_art.get_global_rect().end.x <= scene.bonus_button.get_global_rect().end.x + 0.1)
		assert(scene.bonus_art.get_global_rect().end.y <= scene.bonus_button.get_global_rect().end.y + 0.1)
		assert(scene.bonus_note.get_global_rect().end.y <= scene.celebration_next.get_global_rect().position.y + 2)
		assert(scene.celebration_score.get_global_rect().end.y < scene.bonus_button.get_global_rect().position.y)
		assert(scene.bonus_total.get_global_rect().end.y < scene.bonus_button.get_global_rect().position.y)
		assert(scene.result_stars.get_global_rect().position.y >= 0)
		assert(scene.result_stars.get_global_rect().end.y <= scene.victory_card.get_global_rect().position.y + scene.victory_card.size.y * 0.14 + 2)
		assert(scene.result_stars.get_index() == 0)
		print("Play badge layout ", resolution, " size=", scene.bonus_button.size, " min=", scene.bonus_button.get_minimum_size())
	scene.bonus_button.pressed.emit()
	var token := mock.last_token
	assert(mock.calls == 1 and mock.last_first == 1 and mock.last_count == 3)
	assert(scene.bonus_overlay.is_visible_in_tree())
	assert(not scene.bonus_shine.is_processing())
	for step in [1,2]:
		scene.on_rewarded_progress(token,step)
		scene.on_rewarded_progress(token,step)
		assert(scene.rewards.coins == 50 and scene.rewards.win_bonus_ads == step)
		assert(scene.bonus_overlay.is_visible_in_tree())
		assert(mock.calls == 1)
	# Stop after two, retain progress, no fractional payout.
	scene.stop_bonus_bundle()
	assert(mock.cancelled)
	scene.on_rewarded_result(token,2,"cancelled")
	assert(scene.rewards.coins == 50 and scene.rewards.win_bonus_ads == 2)
	assert(not scene.bonus_overlay.visible)
	scene.watch_bonus_ad()
	assert(mock.calls == 2 and mock.last_first == 3 and mock.last_count == 1)
	var last_token := mock.last_token
	scene.on_rewarded_result(token,3,"complete") # stale bundle
	assert(scene.rewards.coins == 50)
	scene.on_rewarded_progress(last_token,3)
	scene.on_rewarded_result(last_token,1,"complete")
	scene.on_rewarded_result(last_token,1,"complete")
	assert(scene.rewards.coins == 100 and scene.rewards.win_bonus_claimed)
	assert(scene.bonus_button.disabled and scene.bonus_total.text == "+100" and not scene.bonus_art.visible)
	# Final native aggregate reconciles progress if Godot was suspended in fullscreen.
	scene.rewards.grant_win()
	scene.show_celebration(true)
	scene.watch_bonus_ad()
	assert(mock.last_first == 1 and mock.last_count == 3)
	scene.on_rewarded_result(mock.last_token,3,"complete")
	assert(scene.rewards.coins == 200 and scene.rewards.win_bonus_claimed)
	for stars in [2,3]:
		var base: int = Rewards.coins_for_stars(stars)
		var old_coins: int = scene.rewards.coins
		scene.rewards.grant_win(stars)
		scene.score = scene.star_goals()[stars-1]
		scene.show_celebration(true)
		assert(scene.victory_princess.rating == stars)
		assert(scene.bonus_total.text == "+%d" % base)
		assert(scene.bonus_caption.text == "Watch to Double (+%d)" % base)
		scene.watch_bonus_ad()
		assert(mock.last_count == 3)
		assert(scene.bonus_overlay_explanation.text.contains("+%d" % base))
		scene.on_rewarded_result(mock.last_token,3,"complete")
		assert(scene.rewards.coins == old_coins + base*2)
		assert(scene.bonus_total.text == "+%d" % (base*2))
	scene.show_celebration(false)
	assert(not scene.bonus_button.is_visible_in_tree())
	assert(not scene.bonus_shine.is_processing() and not scene.next_shine.is_processing() and not scene.map_shine.is_processing())
	assert(not scene.victory_princess.is_processing())
	scene.music.stop()
	scene.queue_free()
	await create_timer(0.2).timeout
	print("Bundle UI passed: one request, three progress signals, cancellation, resume, duplicate/stale rejection and aggregate settlement.")
	quit()
