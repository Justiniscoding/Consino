extends Interactable

var playing_dialog = false
var speed = 50
var minWaitTime = 3
var maxWaitTime = 10
var velocity = Vector2.ZERO
var turnSpeed := 4.0

var sentences = [["Contact gambling anonymous if you are having issues"], ["Can I get some money"], ["AHHH You look shady, get away from me"], ["Im hitting it big tonight"]]
var cheating_timer = 0
var lost_player = 0

@export var npcNUM = -1
@export var is_security := false

@onready var navAgent = $NavigationAgent2D
var currentSpot: Node2D
var isWaiting = false

var is_chasing = false

func _ready() -> void:
	if npcNUM == -1:
		npcNUM = randi_range(2, 3)

	super()

	if is_security:
		speed = 65

	navAgent.navigation_finished.connect(hasArrived)
	navAgent.velocity_computed.connect(onVelocityComputed)
	await get_tree().physics_frame
	goToNextMarker()
	
func interaction() -> void:
	var closeUp
	if npcNUM == 1:
		closeUp = "res://Art/close up waiter.png"
	elif npcNUM == 2:
		closeUp = "res://Art/close up grammy.png"
	DialogManager.load_dialog(sentences.pick_random(), load(closeUp))
	playing_dialog = true

func exited_interaction() -> void:
	if playing_dialog and DialogManager.showing_dialog:
		DialogManager.close_dialog()

	playing_dialog = false
	
func onVelocityComputed(safeVelocity: Vector2) -> void:
	if velocity.is_zero_approx():
		return
	var newPos = global_position + safeVelocity * get_physics_process_delta_time()
	global_position = NavigationServer2D.map_get_closest_point(navAgent.get_navigation_map(), newPos)

func goToNextMarker() -> void:
	if is_chasing:
		return
	Global.possibleMarkers.erase(currentSpot)
	if Global.possibleMarkers.is_empty():
		await get_tree().create_timer(randf_range(minWaitTime - 2, maxWaitTime - 2)).timeout
		goToNextMarker()
		return
	var lastSpot = currentSpot
	currentSpot = Global.possibleMarkers.pick_random()
	if lastSpot != null:
		Global.possibleMarkers.append(lastSpot)
	navAgent.target_position = currentSpot.global_position
	Global.possibleMarkers.erase(currentSpot)
	isWaiting = false
	
	
func hasArrived() -> void:
	if is_chasing:
		return
	isWaiting = true
	await get_tree().create_timer(randf_range(minWaitTime, maxWaitTime)).timeout
	goToNextMarker()


func _physics_process(_delta: float) -> void:
	if Global.heat == 11:
		is_security = true

	if (DialogManager.showing_dialog && playing_dialog) or isWaiting or navAgent.is_navigation_finished():
		velocity = Vector2.ZERO
		navAgent.velocity = Vector2.ZERO
		$AnimatedSprite2D.stop()
		$AnimatedSprite2D.frame = 0
		return

	var nextPoint = navAgent.get_next_path_position()
	var desired = global_position.direction_to(nextPoint) * speed
	velocity = velocity.lerp(desired, turnSpeed * _delta)
	navAgent.velocity = velocity  

	if abs(velocity.x) > abs(velocity.y):
		if velocity.x > 0.1:
			$AnimatedSprite2D.play("WALKRIGHT" + str(npcNUM))
		elif velocity.x < -0.1:
			$AnimatedSprite2D.play("WALKLEFT" + str(npcNUM))
	else:
		if velocity.y > 0.1:
			$AnimatedSprite2D.play("WALKDOWN" + str(npcNUM))
		elif velocity.y < -0.1:
			$AnimatedSprite2D.play("WALKUP" + str(npcNUM))
	
	if velocity.length() < 0.2:
		$AnimatedSprite2D.stop()
		$AnimatedSprite2D.frame = 0


	var saw_player = false

	if is_security:
		if $Chasing.has_overlapping_bodies():
			for body in $Chasing.get_overlapping_bodies():
				if body.name == "Player" and (is_chasing or Global.heat != 0):
					navAgent.target_position = body.position
					saw_player = true
					isWaiting = false
					is_chasing = true

		var did_cheat = false

		if $Detection.has_overlapping_bodies() and Global.heat != 11:
			for body in $Detection.get_overlapping_bodies():
				if body.name == "Player" and Global.cheating:
					cheating_timer += _delta

					did_cheat = true
					saw_player = true

					if cheating_timer > 1.0:
						if Global.heat == 10:
							Global.increase_heat(1)
						else:
							Global.increase_heat(randi_range(1, 3))
						Global.close_game.emit()
						navAgent.target_position = body.position
						is_chasing = true

		if did_cheat == false:
			cheating_timer = 0

	if not saw_player:
		lost_player += _delta

		if lost_player > 1.0:
			is_chasing = false
	else:
		lost_player = 0
