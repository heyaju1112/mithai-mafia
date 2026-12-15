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
	print("100 seeded board smoke checks passed")
	quit(0)
