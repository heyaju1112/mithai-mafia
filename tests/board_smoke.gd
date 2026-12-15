extends SceneTree

const Board = preload("res://scripts/board.gd")

func _initialize() -> void:
	var board = Board.new()
	for seed_value in range(100):
		board.start(seed_value)
		if board.cells.size() != 64 or not board.matches().is_empty() or not board.has_move():
			printerr("Invalid initial board at seed ", seed_value)
			quit(1)
			return
		var hit: Array[int] = [0, 8, 16]
		board.clear_and_refill(hit)
		if board.cells.size() != 64:
			quit(1)
			return
		for tile in board.cells:
			if tile < 0 or tile >= Board.TYPES:
				quit(1)
				return
	for shape in range(4):
		for seed_value in range(25):
			board.configure(shape)
			board.start(seed_value)
			if not board.matches().is_empty() or not board.has_move():
				printerr("Invalid shaped board")
				quit(1)
				return
			var shaped_hit: Array[int] = []
			for i in range(64):
				if board.playable(i) and i % 3 == 0:
					shaped_hit.append(i)
			board.clear_and_refill(shaped_hit)
			for i in range(64):
				if (not board.playable(i) and board.cells[i] != Board.HOLE) or (board.playable(i) and (board.cells[i] < 0 or board.cells[i] >= Board.TYPES)):
					printerr("Invalid shaped gravity")
					quit(1)
					return
	board.configure(1,2)
	board.start(123)
	for expected in range(1,3):
		var ingredient: int = board.cells.find(Board.INGREDIENT)
		if ingredient < 0:
			quit(1)
			return
		var below: Array[int] = []
		for i in range(ingredient+8,64,8):
			if board.playable(i):
				below.append(i)
		board.clear_and_refill(below)
		if board.delivered != expected:
			printerr("Ingredient delivery failed")
			quit(1)
			return
	print("200 seeded board checks and 2 ingredient deliveries passed")
	quit(0)
