extends Node

var checkpoints: Array[Node2D] = []
var finish_line: Node2D = null
var start_line: Node2D = null

func register_checkpoint(cp: Node2D) -> void:
	checkpoints.append(cp)

	checkpoints.sort_custom(func(a, b): return a.get_meta("cp_index", 0) < b.get_meta("cp_index", 0))

func register_finish(fl: Node2D) -> void:
	finish_line = fl
	
func register_start(sl: Node2D) -> void:
	start_line = sl

func clear() -> void:
	checkpoints.clear()
	finish_line = null
