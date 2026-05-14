extends Node2D

@export var car_scene: PackedScene
@export var population_size := 250

var cars = []
var best_brain: NeuralNetwork = null
var best_fitness := 0.0

var generation := 1
var current_track: Node = null

const SAVE_PATH = "user://best_brain2.json"

func _ready():
	Engine.time_scale = 1.0

func _process(delta):
	if Input.is_action_just_pressed("ui_left"):
		Engine.time_scale = max(0.1, Engine.time_scale - 0.5)
		print("Time scale: ", Engine.time_scale)
	if Input.is_action_just_pressed("ui_right"):
		Engine.time_scale = min(5.0, Engine.time_scale + 0.5)
		print("Time scale: ", Engine.time_scale)

	var all_dead = true
	for c in cars:
		if c.alive:
			all_dead = false
			break
	if all_dead:
		evolve()

func load_track(track_scene: PackedScene) -> void:
	for c in cars:
		c.queue_free()
	cars.clear()
	
	if current_track:
		current_track.queue_free()
		await get_tree().process_frame
		
	TrackManager.clear()
	
	current_track = track_scene.instantiate()
	add_child(current_track)

	current_track.global_position = Vector2.ZERO
	current_track.global_rotation = 0.0
	
	await get_tree().process_frame
	generation = 1
	best_fitness = -1
	
	spawn_population()

func save_best() -> void:
	if best_brain == null:
		print("No best car to save.")
		return
	var data = best_brain.to_dict()
	var json = JSON.stringify(data)
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(json)
		file.close()
		print("Saved best neural network (fitness: %.1f)" % best_fitness)
	else:
		print("Failed to save: ", FileAccess.get_open_error())

func load_best() -> NeuralNetwork:
	if not FileAccess.file_exists(SAVE_PATH):
		print("No neurral network found.")
		return null
		
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		print("Failed to load: ", FileAccess.get_open_error())
		return null
		
	var json = file.get_as_text()
	file.close()
	
	var data = JSON.parse_string(json)
	if data == null:
		print("Failed to parse neural network JSON.")
		return null
		
	var brain = NeuralNetwork.new(6, 12, 3)
	brain.from_dict(data)
	
	print("Loaded neural network from disk.")
	
	return brain

func inject_loaded_brain() -> void:
	var loaded = load_best()
	if loaded == null:
		return

	for c in cars:
		c.queue_free()
	cars.clear()

	var start_pos = TrackManager.start_line.global_position

	var best = car_scene.instantiate()
	best.brain = loaded.copy()
	add_child(best)
	best.global_position = start_pos
	cars.append(best)

	while cars.size() < population_size:
		var car = car_scene.instantiate()
		car.brain = loaded.copy()
		car.brain.mutate(0.1)
		add_child(car)
		car.global_position = start_pos
		cars.append(car)

	generation = 1
	print("Spawned saved neural network")

func spawn_population():
	var start_pos = TrackManager.start_line.global_position

	for i in range(population_size):
		var car = car_scene.instantiate()
		add_child(car)
		car.global_position = start_pos
		cars.append(car)

func evolve():
	if cars.is_empty():
		return
		
	cars.sort_custom(func(a, b): return a.get_fitness() > b.get_fitness())
	print("Gen %d | Best fitness: %.1f" % [generation, cars[0].get_fitness()])
	
	if cars[0].get_fitness() > best_fitness:
		best_fitness = cars[0].get_fitness()
		best_brain = cars[0].brain.copy()
	
	var new_cars = []
	var start_pos = TrackManager.start_line.global_position
	
	for i in range(2):
		var car = car_scene.instantiate()
		car.global_position = start_pos
		car.brain = cars[i].brain.copy()
		new_cars.append(car)
		
	var top_count = max(1, int(population_size * 0.10))
	
	while new_cars.size() < population_size:
		var parent = cars[randi() % top_count]
		var child = car_scene.instantiate()
		child.brain = parent.brain.copy()
		child.brain.mutate(0.1, 0.1)
		new_cars.append(child)
		
	for c in cars:
		c.queue_free()
		
	cars = new_cars
	
	for c in cars:
		add_child(c)
		c.global_position = start_pos
		
	generation += 1
	print("Generation: ", generation)
