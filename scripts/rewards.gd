extends RefCounted

const WIN_COINS := 50 # Legacy/default one-star reward.
const STAR_WIN_COINS := [50, 75, 100]
const BONUS_ADS_REQUIRED := 3
const MAX_LIVES := 3
const INTERVAL := 1800
const SPIN_INTERVAL := 86400
const SAVE_PATH := "user://rewards.cfg"
const PRIZES := ["50 coins", "100 coins", "1 life", "1 hammer", "1 shuffle", "1 drone"]

var lives := MAX_LIVES
var coins := 0
var win_reward_serial := 0
var win_base_coins := WIN_COINS
var win_bonus_ads := 0
var win_bonus_claimed := false
var next_life := 0
var next_spin := 0
var hammer := 0
var shuffle := 0
var extra_moves := 0
var rocket := 0
var drone := 0
var rainbow := 0
var qa_boosters_granted := false
const PRICES := {"hammer":100,"drone":250,"rocket":350,"shuffle":150}

func now() -> int:
	return int(Time.get_unix_time_from_system())

func load_state() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		lives = clampi(int(cfg.get_value("reward", "lives", MAX_LIVES)), 0, MAX_LIVES)
		coins = maxi(0, int(cfg.get_value("reward", "coins", 0)))
		win_reward_serial = maxi(0, int(cfg.get_value("reward", "win_reward_serial", 0)))
		win_base_coins = int(cfg.get_value("reward", "win_base_coins", WIN_COINS))
		if win_base_coins not in STAR_WIN_COINS:
			win_base_coins = WIN_COINS
		win_bonus_ads = clampi(int(cfg.get_value("reward", "win_bonus_ads", 0)), 0, BONUS_ADS_REQUIRED)
		win_bonus_claimed = bool(cfg.get_value("reward", "win_bonus_claimed", false))
		next_life = maxi(0, int(cfg.get_value("reward", "next_life", 0)))
		next_spin = maxi(0, int(cfg.get_value("reward", "next_spin", 0)))
		hammer = maxi(0, int(cfg.get_value("reward", "hammer", 0)))
		shuffle = maxi(0, int(cfg.get_value("reward", "shuffle", 0)))
		extra_moves = maxi(0, int(cfg.get_value("reward", "extra_moves", 0)))
		rocket = maxi(0,int(cfg.get_value("reward","rocket",0)))
		rainbow = maxi(0,int(cfg.get_value("reward","rainbow",0)))
		drone = maxi(0,int(cfg.get_value("reward","drone",0)))
		qa_boosters_granted = bool(cfg.get_value("reward","qa_boosters_granted",false))
		# Convert retired boosters once, preserving the value of existing purchases.
		coins += extra_moves * 250 + rainbow * 350
		extra_moves = 0
		rainbow = 0
		save_state()
	recover()

func save_state() -> void:
	var cfg := ConfigFile.new()
	for key in ["lives", "coins", "next_life", "next_spin", "hammer", "shuffle", "extra_moves", "rocket", "rainbow", "drone", "qa_boosters_granted", "win_reward_serial", "win_base_coins", "win_bonus_ads", "win_bonus_claimed"]:
		cfg.set_value("reward", key, get(key))
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_warning("Reward save failed: %s" % err)

func recover() -> void:
	if lives >= MAX_LIVES:
		return
	var t := now()
	if next_life <= 0:
		next_life = t + INTERVAL
		save_state()
		return
	if t < next_life:
		return
	var count := 1 + floori(float(t - next_life) / INTERVAL)
	lives = mini(MAX_LIVES, lives + count)
	next_life = 0 if lives == MAX_LIVES else next_life + count * INTERVAL
	save_state()

func lose_life() -> void:
	recover()
	if lives <= 0:
		return
	if lives == MAX_LIVES:
		next_life = now() + INTERVAL
	lives -= 1
	save_state()

func add_life() -> bool:
	recover()
	if lives >= MAX_LIVES:
		return false
	lives += 1
	if lives == MAX_LIVES:
		next_life = 0
	save_state()
	return true

static func coins_for_stars(stars: int) -> int:
	return STAR_WIN_COINS[clampi(stars, 1, 3) - 1]

func grant_win(stars: int = 1) -> void:
	win_base_coins = coins_for_stars(stars)
	coins += win_base_coins
	win_reward_serial += 1
	win_bonus_ads = 0
	win_bonus_claimed = false
	save_state()

# Called only after the SDK reports that a user earned the reward.
# The unique victory ID and consecutive step prevent duplicate/stale credits.
func record_win_bonus_ad(win_id: int, step: int) -> bool:
	if win_id <= 0 or win_id != win_reward_serial or win_bonus_claimed:
		return false
	if step != win_bonus_ads + 1 or step > BONUS_ADS_REQUIRED:
		return false
	win_bonus_ads = step
	if win_bonus_ads == BONUS_ADS_REQUIRED:
		win_bonus_claimed = true
		coins += win_base_coins
	save_state()
	return true

func spin() -> int:
	recover()
	if now() < next_spin:
		return -1
	var index := randi_range(0, PRIZES.size() - 1)
	next_spin = now() + SPIN_INTERVAL
	match index:
		0: coins += 50
		1: coins += 100
		2:
			if lives < MAX_LIVES:
				add_life()
			else:
				coins += 50
		3: hammer += 1
		4: shuffle += 1
		5: drone += 1
	save_state()
	return index

func buy_booster(kind: String) -> bool:
	if not PRICES.has(kind) or coins < int(PRICES[kind]):
		return false
	var old_count := int(get(kind))
	coins -= int(PRICES[kind])
	set(kind,old_count+1)
	save_state()
	return true

func use_booster(kind: String) -> bool:
	if not PRICES.has(kind) or int(get(kind)) <= 0:
		return false
	set(kind,int(get(kind))-1)
	save_state()
	return true

# One-time preview allocation, preserving any existing stock and coins.
func grant_qa_boosters() -> void:
	if qa_boosters_granted:
		return
	for kind in ["hammer","drone","rocket","shuffle"]:
		set(kind,int(get(kind))+10)
	qa_boosters_granted = true
	save_state()

