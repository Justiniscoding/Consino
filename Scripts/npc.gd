extends Interactable

var playing_dialog = false
var speed = 50
var minWaitTime = 3
var maxWaitTime = 10
var velocity = Vector2.ZERO
var turnSpeed := 4.0

var sentences1 = [["Contact gambling anonymous if you are having issues"], ["What are you looking at?"]]
var sentences2 = [["AHHH You look shady, get away from me"], ["Im hitting it big tonight"],["Can I get some money?"],["GO AWAY, Im on a winning streak", "Unless you have money for me..."]]
var sentences3 = [["Ohh hey, how are you?"]]
var npc = preload("res://Scenes/npc.tscn")

var lost_player = 0
var cheating_timer = 0

@export var npcNUM = -1
@export var is_security := false

@onready var navAgent = $NavigationAgent2D
var currentSpot: Node2D
var isWaiting = false

var is_chasing = false

var close_timer = 0

func _ready() -> void:
	if npcNUM == -1:
		npcNUM = randi_range(2, 3)

	super()

	if is_security:
		speed = 65
		$NavigationAgent2D.avoidance_priority = 1.0

	navAgent.navigation_finished.connect(hasArrived)
	navAgent.velocity_computed.connect(onVelocityComputed)
	await get_tree().physics_frame
	goToNextMarker()
	
func interaction() -> void:
	var closeUp
	var sentence
	if npcNUM == 1:
		closeUp = "res://Art/Char cLose up security.png"
		sentence = sentences1.pick_random()
	elif npcNUM == 2:
		closeUp = "res://Art/close up grammy.png"
		sentence = sentences2.pick_random()
	elif npcNUM == 3:
		closeUp = "res://Art/char close casino owner.png"
		sentence = sentences3.pick_random()
		

	DialogManager.load_dialog(sentence, load(closeUp))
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
		if not is_security:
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
				var random = randf()
				if body.name == "Player" and (is_chasing or (random < (Global.heat / 700.0) or Global.heat == 11 or Global.chasers > 0)):
					navAgent.target_position = body.position + Vector2(0, 15.0)
					saw_player = true
					isWaiting = false

					if not is_chasing:
						is_chasing = true
						$NavigationAgent2D.time_horizon_agents = 0.01
						$Chase.show()
						close_timer = -2
						if Global.chasers == 0:
							if Global.cheating:
								Global.increase_heat(randi_range(1, 3))
							if Global.playing_game:
								Global.close_game.emit()
						Global.chasers += 1

					if (position - body.position - Vector2(0, 15.0)).length() < 25.0 and not Global.playing_game:
						close_timer += _delta
						if close_timer >= 0.35:
							body.set_physics_process(false)
							if not DialogManager.showing_dialog:
								DialogManager.load_dialog(["WHAT ARE YOU DOING, GET OUT OF HERE"], load("res://Art/Char cLose up security.png"))
								await DialogManager.dialog_finished
								get_tree().scene_changed.connect(Global.reset, CONNECT_ONE_SHOT)
								get_tree().reload_current_scene()
					else:
						if close_timer > 0:
							close_timer = 0


		var did_cheat = false

		if $Detection.has_overlapping_bodies():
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

						close_timer = -2
						cheating_timer = 0

						var new_gaurd = npc.instantiate()

						new_gaurd.is_security = true
						new_gaurd.npcNUM = 1
						new_gaurd.position = Vector2(480, 165)

						get_parent().add_child(new_gaurd)

						navAgent.target_position = body.position + Vector2(0, 15.0)

						if not is_chasing:
							$NavigationAgent2D.time_horizon_agents = 0.01
							Global.chasers += 1
							$Chase.show()
						is_chasing = true

		if did_cheat == false:
			cheating_timer = 0

	if not saw_player:
		lost_player += _delta

		if lost_player > 1.0 and is_chasing:
			Global.chasers -= 1
			$NavigationAgent2D.time_horizon_agents = 0.35
			is_chasing = false
			$Chase.hide()
			close_timer = 0
	else:
		lost_player = 0
