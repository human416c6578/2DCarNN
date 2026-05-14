extends CanvasLayer

@export var manager: Node2D  # drag your GA manager node here

const TRACKS = [
	preload("res://scenes/Track01.tscn"),
	preload("res://scenes/Track02.tscn"),
	preload("res://scenes/Track03.tscn"),
]

func _ready():
	$Track1Button.pressed.connect(func(): manager.load_track(TRACKS[0]))
	$Track2Button.pressed.connect(func(): manager.load_track(TRACKS[1]))
	$Track3Button.pressed.connect(func(): manager.load_track(TRACKS[2]))
	$SaveBrainButton.pressed.connect(func(): manager.save_best())
	$LoadBrainButton.pressed.connect(func(): manager.inject_loaded_brain())
