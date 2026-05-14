extends Area2D

@export var cp_index: int = 0

func _ready() -> void:
	set_meta("cp_index", cp_index)
	TrackManager.register_checkpoint(self)
