extends Node2D

const SHAKE_MAX = 15.0

var time = 0
var stop_time = randf_range(1.0, 2.5)

var spin_timer = 0

@onready var current := $Faces/Face6

@onready var base_pos := position
@onready var target_pos := position

var stopped = false

signal roll(result: int)

func _ready() -> void:
	set_process(false)

func _process(delta: float) -> void:
	time += delta

	position = position.lerp(target_pos, 5 * delta)

	if stopped and position.is_equal_approx(base_pos):
		roll.emit(int(current.name.substr(4, 5)))
		set_process(false)

	if spin_timer <= 0 and not stopped:
		target_pos = base_pos + Vector2(randf_range(-SHAKE_MAX, SHAKE_MAX), randf_range(-SHAKE_MAX, SHAKE_MAX))

		spin_timer = time / 5.0
		rotation_degrees = randi_range(0, 4) * 90

		current.hide()
		var last = current
		while last == current:
			current = get_node("Faces").get_children().pick_random()
		current.show()
	else:
		spin_timer -= delta

	if time > stop_time:
		if abs(fmod(rotation_degrees, 90)) < 5 and not stopped:
			current.hide()
			var last = current
			while last == current:
				current = get_node("Faces").get_children().pick_random()
			current.show()
			target_pos = base_pos
			stopped = true

	# rotation_degrees += rot_speed * delta


func start_roll() -> void:
	$AudioStreamPlayer2D.play()
	stopped = false
	time = 0
	spin_timer = 0
	stop_time = randf_range(1.0, 2.5)
	set_process(true)
