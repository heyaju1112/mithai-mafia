extends RefCounted

const SIZE := 8
const TYPES := 6
var cells: Array[int] = []
var rng := RandomNumberGenerator.new()
var fall_sources: Dictionary = {}
var specials: Dictionary = {}
const ROW := 1
const COLUMN := 2
const AREA := 3
const RAINBOW := 4
const CROSS := 5
const HOLE := -2
const INGREDIENT := 6
var holes: Dictionary = {}
var ingredient_goal := 0
var delivered := 0
var spawned := 0

func playable(i: int) -> bool:
	return i >= 0 and i < SIZE*SIZE and not holes.has(i)

func configure(shape: int, goal: int = 0) -> void:
	holes.clear()
	for y in range(SIZE):
		for x in range(SIZE):
			var edge := mini(x,SIZE-1-x)+mini(y,SIZE-1-y)
			if (shape == 1 and edge < 2) or (shape == 2 and (x == 0 or x == SIZE-1) and (y < 3 or y > 4)) or (shape == 3 and (x < 2 or x > 5) and (y < 2 or y > 5)):
				holes[y*SIZE+x] = true
	ingredient_goal = goal
	delivered = 0
	spawned = 0

func start(seed_value: int = -1) -> void:
	if seed_value == -1:
		rng.randomize()
	else:
		rng.seed = seed_value
	shuffle_board()

func shuffle_board() -> void:
	specials.clear()
	spawned = delivered
	while true:
		cells.clear()
		for y in range(SIZE):
			for x in range(SIZE):
				if not playable(y*SIZE+x):
					cells.append(HOLE)
					continue
				var options: Array[int] = []
				for t in range(TYPES):
					if x >= 2 and cells[-1] == t and cells[-2] == t:
						continue
					if y >= 2 and cells[(y-1)*SIZE+x] == t and cells[(y-2)*SIZE+x] == t:
						continue
					if x > 0 and y > 0 and cells[-1] == t and cells[(y-1)*SIZE+x] == t and cells[(y-1)*SIZE+x-1] == t:
						continue
					options.append(t)
				cells.append(options[rng.randi_range(0, options.size()-1)])
		if matches().is_empty() and has_move():
			spawn_ingredient()
			return

func adjacent(a: int, b: int) -> bool:
	if not playable(a) or not playable(b):
		return false
	return abs(a % SIZE - b % SIZE) + abs(floori(float(a)/SIZE) - floori(float(b)/SIZE)) == 1

func swap(a: int, b: int) -> void:
	var t := cells[a]
	cells[a] = cells[b]
	cells[b] = t
	var pa: int = specials.get(a, 0)
	var pb: int = specials.get(b, 0)
	specials.erase(a)
	specials.erase(b)
	if pa > 0:
		specials[b] = pa
	if pb > 0:
		specials[a] = pb

func matches() -> Array[int]:
	var found: Dictionary = {}
	for y in range(SIZE):
		for x in range(SIZE):
			var i := y*SIZE+x
			var t := cells[i]
			if t < 0 or t >= TYPES:
				continue
			if x < SIZE-2 and cells[i+1] == t and cells[i+2] == t:
				for k in range(3):
					found[i+k] = true
			if y < SIZE-2 and cells[i+SIZE] == t and cells[i+2*SIZE] == t:
				for k in range(3):
					found[i+k*SIZE] = true
	for y in range(SIZE - 1):
		for x in range(SIZE - 1):
			var i := y * SIZE + x
			var t := cells[i]
			if t >= 0 and t < TYPES and cells[i+1] == t and cells[i+SIZE] == t and cells[i+SIZE+1] == t:
				for k in [i,i+1,i+SIZE,i+SIZE+1]:
					found[k] = true
	var result: Array[int] = []
	for i in found:
		result.append(i)
	return result

func has_move() -> bool:
	for i in range(cells.size()):
		for j in [i+1, i+SIZE]:
			if not adjacent(i, j):
				continue
			swap(i, j)
			var valid := not matches().is_empty() or can_activate(i, j)
			swap(i, j)
			if valid:
				return true
	return false

func spawn_ingredient() -> void:
	if spawned >= ingredient_goal:
		return
	for x in [3,4,2,5,1,6,0,7]:
		for y in range(SIZE):
			var i: int = y*SIZE+x
			if not playable(i):
				continue
			if cells[i] >= 0 and cells[i] < TYPES and not specials.has(i):
				cells[i] = INGREDIENT
				spawned += 1
				return
			break

func clear_and_refill(hit: Array[int]) -> void:
	fall_sources.clear()
	var old_powers := specials.duplicate()
	specials.clear()
	for i in hit:
		if playable(i) and cells[i] != INGREDIENT:
			cells[i] = -1
			old_powers.erase(i)
	for x in range(SIZE):
		var rows: Array[int] = []
		for y in range(SIZE):
			if playable(y*SIZE+x):
				rows.append(y)
		var write := rows.size()-1
		for k in range(rows.size()-1,-1,-1):
			var y := rows[k]
			var t := cells[y*SIZE+x]
			if t >= 0:
				if t == INGREDIENT and write == rows.size()-1:
					delivered += 1
					continue
				var dest := rows[write]*SIZE+x
				cells[dest] = t
				fall_sources[dest] = y
				if old_powers.has(y*SIZE+x):
					specials[dest] = old_powers[y*SIZE+x]
				write -= 1
		var spawn_y := -1
		while write >= 0:
			var dest := rows[write]*SIZE+x
			fall_sources[dest] = spawn_y
			spawn_y -= 1
			cells[dest] = rng.randi_range(0,TYPES-1)
			write -= 1
	if delivered == spawned and delivered < ingredient_goal:
		spawn_ingredient()

# A special candy is retained until a later match or deliberate activation.
func can_activate(a: int, b: int) -> bool:
	return playable(a) and playable(b) and (specials.has(a) or specials.has(b))

func activation_hits(a: int, b: int) -> Array[int]:
	var hit: Array[int] = []
	var pa: int = specials.get(a, 0)
	var pb: int = specials.get(b, 0)
	if pa == 0 and pb == 0:
		return hit
	if pa > 0 and pb > 0:
		var row := floori(float(b)/SIZE)
		var col := b % SIZE
		var both_rainbow := pa == RAINBOW and pb == RAINBOW
		var rainbow := pa == RAINBOW or pb == RAINBOW
		var other := b if pa == RAINBOW else a
		var kind := pb if pa == RAINBOW else pa
		var color := cells[other]
		for i in range(cells.size()):
			if not playable(i) or cells[i] == INGREDIENT:
				continue
			var dx := absi(i % SIZE - col)
			var dy := absi(floori(float(i)/SIZE) - row)
			var clear := both_rainbow
			if rainbow and not both_rainbow and cells[i] == color:
				clear = true
				if not specials.has(i):
					specials[i] = (ROW if i % 2 == 0 else COLUMN) if kind == ROW or kind == COLUMN else kind
			elif not rainbow:
				if pa == AREA and pb == AREA:
					clear = dx <= 2 and dy <= 2
				elif pa == AREA or pb == AREA:
					clear = dx <= 1 or dy <= 1
				else:
					clear = dx == 0 or dy == 0
			if clear or i == a or i == b:
				hit.append(i)
		return hit
	var powered := a if pa > 0 else b
	var other := b if pa > 0 else a
	if int(specials[powered]) == RAINBOW:
		var color := cells[other]
		for i in range(cells.size()):
			if playable(i) and cells[i] == color and color < TYPES:
				hit.append(i)
	if not powered in hit:
		hit.append(powered)
	return hit

func line_length(i: int, step: int) -> int:
	var total := 1
	for sign_value in [-1, 1]:
		var j: int = i + step * sign_value
		while j >= 0 and j < cells.size() and (step == SIZE or floori(float(j)/SIZE) == floori(float(i)/SIZE)) and cells[j] == cells[i]:
			total += 1
			j += step * sign_value
	return total

func square_at(i: int) -> bool:
	var row := floori(float(i)/SIZE)
	var col := i % SIZE
	for y in range(maxi(0,row-1),mini(SIZE-1,row+1)):
		for x in range(maxi(0,col-1),mini(SIZE-1,col+1)):
			var j := y*SIZE+x
			if cells[j] == cells[i] and cells[j+1] == cells[i] and cells[j+SIZE] == cells[i] and cells[j+SIZE+1] == cells[i]:
				return true
	return false

func make_special(hit: Array[int], preferred: int = -1) -> int:
	var chosen := -1
	var power := 0
	for i in hit:
		if specials.has(i) or not playable(i) or cells[i] >= TYPES:
			continue
		var h := line_length(i, 1)
		var v := line_length(i, SIZE)
		var kind := 0
		if h >= 5 or v >= 5:
			kind = RAINBOW
		elif h >= 3 and v >= 3:
			kind = CROSS
		elif square_at(i):
			kind = AREA
		elif h >= 4:
			kind = ROW
		elif v >= 4:
			kind = COLUMN
		if kind > 0 and (chosen < 0 or i == preferred or (chosen != preferred and kind > power)):
			chosen = i
			power = kind
	if chosen >= 0:
		specials[chosen] = power
	return chosen

func expand_blasts(hit: Array[int]) -> Array[int]:
	var expanded: Dictionary = {}
	var queue: Array[int] = []
	for i in hit:
		if playable(i) and cells[i] != INGREDIENT:
			expanded[i] = true
			queue.append(i)
	var cursor := 0
	while cursor < queue.size():
		var i := queue[cursor]
		cursor += 1
		var power: int = specials.get(i, 0)
		if power == 0:
			continue
		var row := floori(float(i)/SIZE)
		var col := i % SIZE
		for j in range(cells.size()):
			var dy := absi(floori(float(j)/SIZE)-row)
			var dx := absi(j%SIZE-col)
			var clear := (power == ROW and dy == 0) or (power == COLUMN and dx == 0) or (power == AREA and dx <= 1 and dy <= 1) or (power == CROSS and (dx == 0 or dy == 0)) or (power == RAINBOW and cells[j] == cells[i])
			if clear and playable(j) and cells[j] != INGREDIENT and not expanded.has(j):
				expanded[j] = true
				queue.append(j)
	return queue
