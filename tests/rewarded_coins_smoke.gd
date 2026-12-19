extends SceneTree
const Rewards = preload("res://scripts/rewards.gd")
class InMemoryRewards extends Rewards:
	func save_state() -> void:
		pass
func _initialize() -> void:
	var r := InMemoryRewards.new()
	r.grant_win()
	var first: int = r.win_reward_serial
	assert(r.coins == 50 and r.win_bonus_ads == 0)
	assert(not r.record_win_bonus_ad(first, 2))
	assert(r.record_win_bonus_ad(first, 1))
	assert(not r.record_win_bonus_ad(first, 1))
	assert(r.coins == 50)
	assert(r.record_win_bonus_ad(first, 2))
	assert(r.coins == 50)
	assert(r.record_win_bonus_ad(first, 3))
	assert(r.coins == 100 and r.win_bonus_claimed)
	assert(not r.record_win_bonus_ad(first, 3))
	assert(r.coins == 100)
	r.grant_win()
	assert(r.coins == 150 and r.win_bonus_ads == 0)
	assert(not r.record_win_bonus_ad(first, 1))
	assert(r.record_win_bonus_ad(r.win_reward_serial, 1))
	assert(r.coins == 150 and not r.win_bonus_claimed)
	for stars in range(1,4):
		var rated := InMemoryRewards.new()
		var base: int = [50,75,100][stars-1]
		rated.grant_win(stars)
		assert(rated.coins == base and rated.win_base_coins == base)
		var serial := rated.win_reward_serial
		for step in [1,2,3]:
			assert(rated.record_win_bonus_ad(serial,step))
			assert(rated.coins == (base*2 if step==3 else base))
			assert(not rated.record_win_bonus_ad(serial,step))
		rated.grant_win(1)
		assert(rated.coins == base*2 + 50 and rated.win_base_coins == 50)
	print("Rewarded coin smoke test: 3 callbacks, exact double reward, duplicate/stale rejection passed")
	quit()
