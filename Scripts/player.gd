extends CharacterBody2D

const speed = 75
const acceleration = 0.2
const decelleration = 0.3

var is_cheating = false

func _physics_process(_delta: float) -> void:
	# if DialogManager.showing_dialog:
	# 	return

	var x_dir = Input.get_axis("left", "right")
	var y_dir = Input.get_axis("up", "down")

	var movement_vector = Vector2(x_dir, y_dir).normalized() * speed

	if movement_vector != Vector2.ZERO:
		velocity = lerp(velocity, movement_vector, acceleration)
	else:
		velocity = lerp(velocity, Vector2.ZERO, decelleration)
	
	if abs(movement_vector.x) > abs(movement_vector.y):
		if movement_vector.x > 0.1:
			$AnimatedSprite2D.play("right")
		elif movement_vector.x < -0.1:
			$AnimatedSprite2D.play("left")
	else:
		if movement_vector.y > 0.1:
			$AnimatedSprite2D.play("down")
		elif movement_vector.y < -0.1:
			$AnimatedSprite2D.play("up")
	
	if movement_vector.is_zero_approx():
		$AnimatedSprite2D.stop()

	move_and_slide()
