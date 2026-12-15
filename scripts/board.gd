extends RefCounted

const SIZE := 8
const TYPES := 6
var cells: Array[int] = []
var rng := RandomNumberGenerator.new()
var fall_sources: Dictionary = {}

func start(seed_value: int = -1) -> void:
	if seed_value == -1:
		rng.randomize()
	else:
		rng.seed = seed_value
	shuffle_board()

func shuffle_board() -> void:
	while true:
		cells.clear()
		for y in range(SIZE):
			for x in range(SIZE):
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
			return

func adjacent(a: int, b: int) -> bool:
	if a < 0 or b < 0 or a >= SIZE*SIZE or b >= SIZE*SIZE:
		return false
	return abs(a % SIZE - b % SIZE) + abs(floori(float(a)/SIZE) - floori(float(b)/SIZE)) == 1

func swap(a: int, b: int) -> void:
	var t := cells[a]
	cells[a] = cells[b]
	cells[b] = t

func matches() -> Array[int]:
	var found: Dictionary = {}
	for y in range(SIZE):
		for x in range(SIZE):
			var i := y*SIZE+x
			var t := cells[i]
			if t < 0:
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
			if t >= 0 and cells[i+1] == t and cells[i+SIZE] == t and cells[i+SIZE+1] == t:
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
			var valid := not matches().is_empty()
			swap(i, j)
			if valid:
				return true
	return false

func clear_and_refill(hit: Array[int]) -> void:
	fall_sources.clear()
	for i in hit:
		cells[i] = -1
	for x in range(SIZE):
		var write := SIZE-1
		for y in range(SIZE-1, -1, -1):
			var t := cells[y*SIZE+x]
			if t >= 0:
				cells[write*SIZE+x] = t
				fall_sources[write*SIZE+x] = y
				write -= 1
		var spawn_y := -1
		while write >= 0:
			fall_sources[write*SIZE+x] = spawn_y
			spawn_y -= 1
			cells[write*SIZE+x] = rng.randi_range(0, TYPES-1)
			write -= 1

# Four-in-a-row triggers an immediate line blast; five clears its colour.
func expand_blasts(hit: Array[int]) -> Array[int]:
	var expanded: Dictionary = {}
	for i in hit:
		expanded[i] = true
	for i in hit:
		var t := cells[i]
		if i % SIZE < SIZE - 1 and i < SIZE * (SIZE - 1) and cells[i+1] == t and cells[i+SIZE] == t and cells[i+SIZE+1] == t:
			var row := floori(float(i)/SIZE)
			var col := i % SIZE
			for y in range(maxi(0,row-1),mini(SIZE,row+3)):
				for x in range(maxi(0,col-1),mini(SIZE,col+3)):
					expanded[y*SIZE+x] = true
		for step in [1, SIZE]:
			var run: Array[int] = [i]
			var j: int = i + step
			while j < cells.size() and (step == SIZE or floori(float(j)/SIZE) == floori(float(i)/SIZE)) and cells[j] == t:
				run.append(j)
				j += step
			if run.size() >= 5:
				for k in range(cells.size()):
					if cells[k] == t:
						expanded[k] = true
			elif run.size() == 4:
				for k in range(SIZE):
					var index: int = floori(float(i)/SIZE)*SIZE+k if step == 1 else k*SIZE+i%SIZE
					expanded[index] = true
	var result: Array[int] = []
	for i in expanded:
		result.append(i)
	return result
