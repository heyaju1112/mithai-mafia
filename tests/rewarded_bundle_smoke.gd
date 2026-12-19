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
	scene.watch_bonus_ad()
	var token := mock.last_token
	assert(mock.calls == 1 and mock.last_first == 1 and mock.last_count == 3)
	assert(scene.bonus_overlay.is_visible_in_tree())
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
	assert(scene.bonus_button.disabled and scene.bonus_total.text == "+100 coins")
	# Final native aggregate reconciles progress if Godot was suspended in fullscreen.
	scene.rewards.grant_win()
	scene.show_celebration(true)
	scene.watch_bonus_ad()
	assert(mock.last_first == 1 and mock.last_count == 3)
	scene.on_rewarded_result(mock.last_token,3,"complete")
	assert(scene.rewards.coins == 200 and scene.rewards.win_bonus_claimed)
	scene.show_celebration(false)
	assert(not scene.bonus_button.is_visible_in_tree())
	scene.music.stop()
	scene.queue_free()
	await create_timer(0.2).timeout
	print("Bundle UI passed: one request, three progress signals, cancellation, resume, duplicate/stale rejection and aggregate settlement.")
	quit()
