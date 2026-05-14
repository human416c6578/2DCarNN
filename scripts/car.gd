extends CharacterBody2D

@export var max_speed := 800.0
@export var acceleration_power := 800.0
@export var brake_power := 1200.0
@export var friction := 300.0
@export var max_steer_angle := 5.5
@export var ray_front: RayCast2D
@export var ray_left: RayCast2D
@export var ray_right: RayCast2D
@export var ray_front_left: RayCast2D
@export var ray_front_right: RayCast2D

var checkpoints: Array[Node2D] = []
var finish_line: Node2D = null
var current_cp_index := 0
var on_final_leg := false

var speed := 0.0
var steer_input := 0.0
var accel_input := 0.0
var brake_input := 0.0

var brain: NeuralNetwork
var alive := true
var fitness := 0.0

var life_time := 0.0
var max_life := 10.0

var debug_timer := 0.0
var debug_draw := false

var distance_traveled := 0.0
var last_position := Vector2.ZERO
var next_goal: Node2D
var last_distance_to_goal := 0.0

func _ready() -> void:
	last_position = global_position

	checkpoints = TrackManager.checkpoints.duplicate()
	finish_line  = TrackManager.finish_line

	if brain == null:
		brain = NeuralNetwork.new(6, 12, 3)

	_set_next_goal()
	_connect_signals()

func _set_next_goal() -> void:
	if checkpoints.is_empty():
		next_goal = finish_line
		on_final_leg = true
	else:
		next_goal = checkpoints[current_cp_index]
		on_final_leg = false

	if next_goal != null:
		last_distance_to_goal = global_position.distance_to(next_goal.global_position)

func _connect_signals() -> void:
	for cp in checkpoints:
		cp.body_entered.connect(_on_checkpoint_entered.bind(cp))
	if finish_line:
		finish_line.body_entered.connect(_on_finish)

func _process(delta):
	handle_input()
	queue_redraw()
	debug_timer += delta
	if debug_timer > 0.5:
		debug_timer = 0.0

func handle_input():
	steer_input = 0
	accel_input = 0
	brake_input = 0

	if not alive:
		return

	var inputs = [
		speed / max_speed,
		get_sensor_distance(ray_front),
		get_sensor_distance(ray_front_left),
		get_sensor_distance(ray_front_right),
		get_sensor_distance(ray_left),
		get_sensor_distance(ray_right)
	]

	var output = brain.feed_forward(inputs)
	set_steer(output[0])
	set_acceleration(output[1])
	set_brake(output[2])

func set_steer(value: float):      steer_input = clamp(value, -1.0, 1.0)
func set_acceleration(value: float): accel_input = clamp(value, 0.0, 1.0)
func set_brake(value: float):       brake_input = clamp(value, 0.0, 1.0)

func _physics_process(delta):
	if not alive:
		return

	update_movement(delta)
	update_distance()

	life_time += delta
	if life_time > max_life:
		alive = false
		return

	var sensors = [
		get_sensor_distance(ray_front),
		get_sensor_distance(ray_front_left),
		get_sensor_distance(ray_front_right),
		get_sensor_distance(ray_left),
		get_sensor_distance(ray_right)
	]

	# Progress reward toward next goal
	if next_goal != null:
		var dist = global_position.distance_to(next_goal.global_position)
		var progress = last_distance_to_goal - dist
		if progress > 0:
			fitness += progress * 0.1
		last_distance_to_goal = dist

	# Wall proximity penalty
	for d in sensors:
		if d < 0.2:
			fitness -= (0.2 - d) * delta

	# Hard crash
	if get_slide_collision_count() > 0:
		fitness -= 50
		alive = false

func update_movement(delta):
	if accel_input > 0:
		speed += accel_input * acceleration_power * delta
	if brake_input > 0:
		speed -= brake_input * brake_power * delta
	if accel_input < 0.01:
		speed = move_toward(speed, 0, friction * delta)

	speed = clamp(speed, -max_speed, max_speed)
	rotation += steer_input * max_steer_angle * (speed / max_speed) * delta
	velocity = Vector2.UP.rotated(rotation) * speed
	move_and_slide()

func update_distance():
	var dist = global_position.distance_to(last_position)
	distance_traveled += dist
	last_position = global_position

func _on_checkpoint_entered(body: Node2D, cp: Node2D) -> void:
	if body != self:
		return

	if on_final_leg or cp != checkpoints[current_cp_index]:
		return

	fitness += 150
	current_cp_index += 1

	if current_cp_index >= checkpoints.size():

		next_goal = finish_line
		on_final_leg = true
	else:
		next_goal = checkpoints[current_cp_index]

	if next_goal != null:
		last_distance_to_goal = global_position.distance_to(next_goal.global_position)

func _on_finish(body) -> void:
	if body != self or not on_final_leg and not checkpoints.is_empty():
		return

	var time_bonus = max(0.0, (max_life - life_time) / max_life) * 3000.0
	fitness += 250 + time_bonus
	alive = false

func get_distance_to_finish() -> float:
	return global_position.distance_to(finish_line.global_position) if finish_line else 0.0

func get_fitness() -> float:
	return fitness

func _draw():
	if not debug_draw:
		return
	draw_ray(ray_front, Color.RED)
	draw_ray(ray_left, Color.GREEN)
	draw_ray(ray_right, Color.BLUE)
	draw_ray(ray_front_left, Color.YELLOW)
	draw_ray(ray_front_right, Color.ORANGE)

func draw_ray(ray: RayCast2D, color: Color):
	var start = to_local(ray.global_position)
	var end   = to_local(ray.to_global(ray.target_position))
	var thickness := 2.0
	var final_color := color
	if ray.is_colliding():
		end = to_local(ray.get_collision_point())
		final_color = Color.WHITE
		thickness = 4.0
	draw_line(start, end, final_color, thickness)

func get_sensor_distance(ray: RayCast2D) -> float:
	if ray.is_colliding():
		return global_position.distance_to(ray.get_collision_point()) / ray.target_position.length()
	return 1.0
