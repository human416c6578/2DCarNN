extends Area2D

func _ready() -> void:
	TrackManager.register_finish(self)
