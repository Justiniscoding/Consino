extends Node2D

const card_scene = preload("res://Scenes/card.tscn")
const card_script = preload("res://Scripts/card.gd")


var cards: Array
var numOfHearts
var numOfSpades
var numOfDiamonds
var numOfClubs
var currentSuite
var numToSubtract
var cardToAdd
var counter = 0

var cheatMeterTotal = 0
var cheatMeterTimes = 0

var cheatOn = false
var yourTurnCheatDone = false

var machine
var discard: Array
var count = 0

var hitPressed = false
var standPressed = false

var bet

var numOf11s = 0

var yourHand: Array
var player1Hand: Array
var player2Hand: Array
var player3Hand:Array

var player1Score
var player2Score
var player3Score
var yourScore

var gameIsOver = false
var currentTurn = 1

var deck: Array

@onready var glow = $CanvasLayer/ColorRect

func setGlow(amount: float) -> void:
	var current = glow.material.get_shader_parameter("intensity")
	var tween = create_tween()
	tween.tween_method(
		func(v): glow.material.set_shader_parameter("intensity", v),
		current, amount, 0.4)

func initDeck() -> void:
	for i in 13:
		for j in 4:
			var card = card_scene.instantiate()

			card.card_number = i + 1

			card.suit = j
			card.face_down = true

			card.position.x = 122
			card.position.y = 76

			cards.push_back(card)
			deck.push_back(card)

			add_child(card)

func _ready() -> void:
	$CanvasLayer/ColorRect.material.set_shader_parameter("intensity", 0.0)
	initDeck()
	set_physics_process(false)
	$Bet.bet.connect(on_bet)
	
func updateDeckStatus() -> void:
	if count < -1:
		$Node2D2/AnimatedSprite2D6.frame = 2
	elif count > 1:		
		$Node2D2/AnimatedSprite2D6.frame = 0
	else:
		$Node2D2/AnimatedSprite2D6.frame = 1

func _physics_process(delta: float) -> void:
	if !gameIsOver:
		if cheatOn:
			updateDeckStatus()
		if currentTurn != 2:
			var playerTurnNum
			var stand = false
			if currentTurn == 1:
				stand = false
				while not stand:
					var playerHandValue = getValueOfHand(player1Hand)
					if playerHandValue <= 17:
						deal(1)
						var randNum = randf()
						if cheatOn and randNum < 0.15:
							Engine.time_scale = 0.3
							await cheat(true)
						return
					else:
						player1Score = getValueOfHand(player1Hand)
						stand = true
						currentTurn += 1
			elif currentTurn == 3:
				stand = false
				while not stand:
					var playerHandValue = getValueOfHand(player2Hand)
					if playerHandValue <= 17:
						deal(2)
						var randNum = randf()
						if cheatOn and randNum < 0.15:
							Engine.time_scale = 0.3
							await cheat(true)
						return
					else:
						player2Score = getValueOfHand(player2Hand)
						stand = true
						currentTurn += 1
			elif currentTurn == 4:
				if player3Hand[0].face_down:
					player3Hand[0].flip()
				stand = false
				while not stand:
					var playerHandValue = getValueOfHand(player3Hand)
					if playerHandValue <= 17:
						deal(3)
						var randNum = randf()
						if cheatOn and randNum < 0.15:
							Engine.time_scale = 0.3
							await cheat(true)
						return
					else:
						player3Score = getValueOfHand(player3Hand)
						stand = true
						currentTurn += 1
						gameIsOver = true
		else:
			if cheatOn and not yourTurnCheatDone:
				yourTurnCheatDone = true
				#set_physics_process(false)
				Engine.time_scale = 0.3
				var result = await cheat(true)
				if result == 2 and player3Hand[0].face_down:
					player3Hand[0].flip()
					$Node2D2/Label4.show()
					$Node2D2/Label4.text = "DEALER SNEAK PEAK"
					await get_tree().create_timer(1).timeout
					player3Hand[0].flip()
					$Node2D2/Label4.hide()
				#hitPressed = false
				#standPressed = false
				#set_physics_process(true)
				return
			$AnimatedSprite2D3.visible = true
			$AnimatedSprite2D4.visible = true
			$Hit.visible = true
			$Stand.visible = true
			if hitPressed:
				deal(4)
				hitPressed = false
			if standPressed or getValueOfHand(yourHand) >= 21:
				yourScore = getValueOfHand(yourHand)
				currentTurn += 1
				standPressed = false
				$Hit.hide()
				$Stand.hide()
				$AnimatedSprite2D3.hide()
				$AnimatedSprite2D4.hide()
	else:
		gameOver()			
	
func initialDeal() -> void:
	for i in 2:	
		$Deal.play()
		var player1Card = deck.pick_random()
		player1Hand.append(player1Card)
		player1Card.z_index = 999
		player1Card.move_to(Vector2(57 + (8 * i),121 + (3 * i)), 45)
		player1Card.flip()
		deck.erase(player1Card)
		await get_tree().create_timer(0.5).timeout
		player1Card.z_index = 700 + i
	for i in 2:	
		$Deal.play()

		var yourCard = deck.pick_random()
		yourHand.append(yourCard)
		deck.erase(yourCard)
		yourCard.z_index = 999
		yourCard.move_to(Vector2(160 + (8 * i),129 + (0 * i)), 0)
		yourCard.flip()
		await get_tree().create_timer(0.5).timeout
		yourCard.z_index = 700 + i
	for i in 2:	
		$Deal.play()

		var player2Card = deck.pick_random()
		player2Hand.append(player2Card)
		deck.erase(player2Card)
		player2Card.z_index = 999
		player2Card.move_to(Vector2(265 + (0 * i),119 - (13 * i)), -45)
		player2Card.flip()
		await get_tree().create_timer(0.5).timeout
		player2Card.z_index = 700 + i
	for i in 2:	
		$Deal.play()

		var player3Card = deck.pick_random()
		player3Hand.append(player3Card)
		deck.erase(player3Card)
		player3Card.z_index = 999
		player3Card.move_to(Vector2(160 + (8 * i),62 - (0 * i)), 0)
		if i != 0:
			player3Card.flip()
		await get_tree().create_timer(0.5).timeout
		player3Card.z_index = 700 + i
	

func getValueOfHand(hand: Array) -> int:
	var handValue = 0
	var acesInHand = 0
	for card in hand:
		if card.card_number >= 10:
			handValue += 10
		elif card.card_number != 1: 
			handValue += int(card.card_number)
		else:
			acesInHand += 1

	numOf11s = 0

	for card in acesInHand:
		var aceValue = 11

		if handValue + aceValue > 21 or numOf11s >= 1:
			aceValue = 1
		else:
			numOf11s += 1
		handValue += aceValue
		
	return handValue

func deal(playerNum) -> void:
	set_physics_process(false)
	var cardToDeal = deck.pick_random()
	deck.erase(cardToDeal)
	#await get_tree().create_timer(0.5).timeout
	if playerNum == 1:
		await get_tree().create_timer(randf_range(1,2)).timeout
		$Deal.play()
		player1Hand.append(cardToDeal)
		cardToDeal.z_index = 999
		cardToDeal.move_to(Vector2(57 + (8 * (player1Hand.size() - 1)),121 + (3 * (player1Hand.size() -1))), 45)
		cardToDeal.flip()
		await cardToDeal.move_finished
		cardToDeal.z_index = 750 + player1Hand.size()
	if playerNum == 2:
		await get_tree().create_timer(randf_range(1,2)).timeout
		$Deal.play()
		player2Hand.append(cardToDeal)
		cardToDeal.z_index = 999
		cardToDeal.move_to(Vector2(Vector2(265 + (0 * (player2Hand.size() -1)),119 - (13 * (player2Hand.size()-1)))), -45)
		cardToDeal.flip()
		await cardToDeal.move_finished
		cardToDeal.z_index = 750 + player2Hand.size()
	if playerNum == 3:
		$Deal.play()
		await get_tree().create_timer(randf_range(1,2)).timeout
		player3Hand.append(cardToDeal)
		cardToDeal.z_index = 999
		cardToDeal.move_to(Vector2(Vector2(160 + (8 * (player3Hand.size() -1)),62 - (0 * (player3Hand.size()-1)))), 0)
		cardToDeal.flip()
		await cardToDeal.move_finished
		cardToDeal.z_index = 750 + player3Hand.size()
	if playerNum == 4:
		$Deal.play()
		yourHand.append(cardToDeal)
		cardToDeal.z_index = 999
		cardToDeal.move_to(Vector2(Vector2(160 + (8 * (yourHand.size() -1)),129 - (0 * (yourHand.size() -1)))), 0)
		cardToDeal.flip()
		await cardToDeal.move_finished
		cardToDeal.z_index = 750 + yourHand.size()

	
	set_physics_process(true)
		
	
func gameOver() -> void:
	$Node2D.visible = false
	set_physics_process(false)
	$Label.show()
	if getValueOfHand(yourHand) > 21:
		$Label.text = "BUST, YOU LOSE"
	elif yourHand.size() == 2 and getValueOfHand(yourHand) == 21:
		$Label.text = "BLACKJACK"
		Global.change_money(int(bet) * 3)
	elif getValueOfHand(yourHand) > getValueOfHand(player3Hand) or getValueOfHand(player3Hand) > 21:
		$Label.text = "YOU WIN"
		Global.change_money(int(bet) * 2)
	elif getValueOfHand(yourHand) == getValueOfHand(player3Hand):
		$Label.text = "PUSH"
		Global.change_money(int(bet))
	else:
		$Label.text = "YOU LOSE"	
	Global.current_bet = 0
	await get_tree().create_timer(2).timeout
	if cheatOn:	
		$Label.text = ""
	reset_game()

func on_bet(amount) -> void:
	if amount > Global.money or amount == 0 or is_nan(amount):
		$Bet.shake()
	else:
		bet = str(amount) # stringifying because your code is bad will
		$Bet.hide()
		Global.current_bet = amount
		Global.change_money(-1 * int(bet))
		set_physics_process(false)
		await initialDeal()
		set_physics_process(true)
	
func return_home() -> void:
	$Shuffle.play()
	var reShuffle = deck.size() <= 13
	for card in cards:
		if card in deck or card in discard:
			continue
		if not card.face_down:
			card.flip()
		card.move_to(Vector2(405, 74), 0)
		discard.push_back(card)
	if reShuffle:
		count = 0
		for card in discard:
			card.move_to(Vector2(122, 76), 0)
		deck = cards.duplicate()
		discard.clear()

func reset_game() -> void:
	$Bet.get_node("Bet Menu/LineEdit").text = ""
	if cheatOn:
		await cheat(false)
		if cheatMeterTotal/cheatMeterTimes >= 1:
			count += getCountOfCardsOnTable()
		else:
			count += getCountOfCardsOnTable() + ((randf() - 0.5) * 2)

	print(count)
	$AnimatedSprite2D3.show()
	$AnimatedSprite2D4.show()
	$Bet.show()
	$Label.show()
	$Label.text = ""
	$Label.hide()
	$Bet.show()
	yourHand = []
	player1Hand = []
	player2Hand = []
	player3Hand = []
	gameIsOver = false
	currentTurn = 1
	numOf11s = 0
	hitPressed = false
	standPressed = false
	yourTurnCheatDone = false
	
	return_home()


func _on_hit_pressed() -> void:
	hitPressed = true # Replace with function body.


func _on_stand_pressed() -> void:
	standPressed = true # Replace with function body.
	
func cheat(gameSlow: bool) -> int:
	$Node2D2/Label4.show()
	$Node2D2/Label4.text = "CHEAT METER"
	$AudioStreamPlayer2D2.play()
	#$AudioStreamPlayer2D.stream_paused = true
	$AudioStreamPlayer2D.pitch_scale = 1
	setGlow(1.0)
	var meterDone = false
	$Node2D.visible = true
	$Hit.release_focus()
	$Cheat.release_focus()
	var tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if !gameSlow:
		tween.tween_property($Node2D/Area2D2/AnimatedSprite2D2, "position:x", 108, 0.8)#og 131
		tween.tween_property($Node2D/Area2D2/AnimatedSprite2D2, "position:x", 206, 0.8)#og 131
	else:
		tween.tween_property($Node2D/Area2D2/AnimatedSprite2D2, "position:x", 108, 0.35)#og 131
		tween.tween_property($Node2D/Area2D2/AnimatedSprite2D2, "position:x", 206, 0.35)#og 131
	tween.set_loops()
	#tween.set_ease(Tween.EASE_IN_OUT)
	tween.play()
	await $Button.pressed
	tween.stop()
	cheatMeterTimes += 1
	var points = 0
	if $Node2D/Area2D2/AnimatedSprite2D2.position.x >= 153 and $Node2D/Area2D2/AnimatedSprite2D2.position.x <= 160:
		points = 2
		$Node2D2/Label4.text = "PERFECT"
	elif ($Node2D/Area2D2/AnimatedSprite2D2.position.x >= 137 and $Node2D/Area2D2/AnimatedSprite2D2.position.x < 154) or ($Node2D/Area2D2/AnimatedSprite2D2.position.x > 160 and $Node2D/Area2D2/AnimatedSprite2D2.position.x <= 177):
		$Node2D2/Label4.text = "ALMOST"
		points = 1
	else:
		$Node2D2/Label4.text = "BETTER LUCK NEXT TIME"
	cheatMeterTotal += points

	await get_tree().create_timer(0.5).timeout
	Engine.time_scale = 1
	$Node2D.visible = false
	#$AudioStreamPlayer2D.stream_paused = false
	$AudioStreamPlayer2D.pitch_scale = 1.5

	$AudioStreamPlayer2D2.stop()
	$Node2D2/Label4.hide()

	setGlow(0.345)
	return points


func countValue(card) -> int:
	if card <= 6 and card > 1:
		return 1
	elif card >= 10 or card == 1:
		return -1
	else:
		return 0

func getCountOfCardsOnTable() -> int:
	var countOfTable = 0
	for card in player1Hand:
		countOfTable += countValue(card.card_number)
		#print("cardNum: ", card.card_number)
		#print("countValue: ", countValue(card.card_number))
	for card in player2Hand:
		countOfTable += countValue(card.card_number)
	for card in player3Hand:
		countOfTable += countValue(card.card_number)
	for card in yourHand:
		countOfTable += countValue(card.card_number)
		
	return countOfTable
	


func _on_cheat_pressed() -> void:
	Global.cheating = true
	setGlow(0.345)
	cheatOn = true
	Global.playingMainMusic = false
	$AudioStreamPlayer2D.play()
	await get_tree().create_timer(0.5).timeout
	$Cheat.hide()
	$AnimatedSprite2D5.hide()
	$Node2D2.visible = true
