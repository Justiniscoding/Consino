extends Node2D

const card_scene = preload("res://Scenes/card.tscn")
const card_script = preload("res://Scripts/card.gd")

var cards: Array[Node]
var deck: Array[Node]
var board: Array[Node]
var hands: Array[Array]

var grayscale_material = preload("res://Grayscale.tres")

const card_hand_positions := [
	Vector2(57, 123),
	Vector2(160, 131),
	Vector2(246, 129),
	Vector2(74, 129),
	Vector2(172, 123),
	Vector2(263, 123)
]

const card_hand_rotations := [
	45, 
	0,
	-45,
	45, 
	0, 
	-45
]

const discard_position := Vector2(40, -32)

enum PokerHand{
	HIGH_CARD,
	PAIR,
	TWO_PAIR,
	THREE_OF_A_KIND,
	STRAIGHT,
	FLUSH,
	FULL_HOUSE,
	FOUR_OF_A_KIND, 
	STRAIGHT_FLUSH
}

var pot := 0
var turn_number = 0
var in_for = [0, 0, 0]
var first_check = -1
var max_bet = 0
var did_action = false
var game_over = false
var player_did_fold := false

func move_from_deck(pos: Vector2, rot: float) -> Node:
	var rand_card = deck.pick_random()
	rand_card.z_index = 999
	rand_card.move_to(pos, rot)

	deck.erase(rand_card)

	return rand_card

func deal() -> void:
	for i in 6:
		var card = move_from_deck(card_hand_positions[i], card_hand_rotations[i])
		
		$Deal.play()
		await card.move_finished

		hands[i % 3].push_back(card)

		if i == 1 or i == 4:
			card.flip()
		card.z_index = i + 1

func flop() -> void:
	var discard = move_from_deck(discard_position, 0)
	await discard.move_finished
	discard.hide()

	for i in 3:
		var card = move_from_deck(Vector2(80, 66) + Vector2(i * 40, 0), 0)
		board.push_back(card)
		$Deal.play()
		await card.move_finished
		card.z_index = i + 1

	await get_tree().create_timer(0.3).timeout

	for card in board:
		await card.flip()

func turn() -> void:
	var discard = move_from_deck(discard_position, 0)
	await discard.move_finished
	discard.hide()

	var card = move_from_deck(Vector2(200, 66), 0)
	board.push_back(card)
	$Deal.play()
	await card.move_finished
	card.z_index = 4

	card.flip()

func river() -> void:
	var discard = move_from_deck(discard_position, 0)
	await discard.move_finished
	discard.hide()

	var card = move_from_deck(Vector2(240, 66), 0)
	board.push_back(card)
	$Deal.play()
	await card.move_finished
	card.z_index = 5

	card.flip()

func cmax(numa, numb) -> int:
	if numa == 1:
		return numa
	if numb == 1:
		return numb

	return max(numa, numb)

func calculate_win() -> void:
	var overall_best_hand := 0
	var overall_hand_high_card := 0
	var overall_other_high_card := 0
	var player_hand_best = false

	var overall_best_five = []

	var hand_index = 0

	for hand in hands:
		hand_index += 1
		var total_cards = hand.duplicate()
		total_cards.append_array(board)

		total_cards.sort_custom(func(a, b):
			return a.card_number < b.card_number)

		var best_hand := PokerHand.HIGH_CARD
		var hand_high_card = 0
		var other_high_card = 0
	
		var total_highest = 0
		var total_second_highest = 0

		var best_five = []

		for i in 7:
			for j in range(i + 1, 7):
				var highest = 0
				var second_highest = 0

				var num_suites := [0, 0, 0, 0]
				var appearances := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

				var five_cards = []

				for index in total_cards.size():
					if index == i or index == j:
						continue
					
					var card = total_cards[index]

					five_cards.push_back(card)

					num_suites[card.suit] += 1
					appearances[card.card_number - 1] += 1

					if card.card_number > highest:
						second_highest = highest
						highest = card.card_number
					elif card.card_number > second_highest:
						second_highest = card.card_number
				
				var pair_count = 0
				var three_of_a_kind_count = 0

				if best_hand == PokerHand.HIGH_CARD and hand_high_card < highest:
					best_five = five_cards
					hand_high_card = highest

				for card_number in range(1, 14):
					if appearances[card_number - 1] == 4 and best_hand <= PokerHand.FOUR_OF_A_KIND:
						best_five = five_cards
						best_hand = PokerHand.FOUR_OF_A_KIND
						hand_high_card = card_number
					if appearances[card_number - 1] == 3:
						three_of_a_kind_count += 1
						if best_hand <= PokerHand.THREE_OF_A_KIND:
							if best_hand == PokerHand.THREE_OF_A_KIND:
								hand_high_card = cmax(card_number, hand_high_card)
								if hand_high_card == card_number:
									best_five = five_cards
							else:
								hand_high_card = card_number
								best_five = five_cards
							best_hand = PokerHand.THREE_OF_A_KIND
					if appearances[card_number - 1] == 2:
						pair_count += 1
						if best_hand <= PokerHand.PAIR:
							if best_hand == PokerHand.PAIR:
								hand_high_card = cmax(card_number, hand_high_card)
								if hand_high_card == card_number:
									best_five = five_cards
							else:
								hand_high_card = card_number
								best_five = five_cards

							best_hand = PokerHand.PAIR

				var is_flush = false
				var is_straight = false

				for start in 10:
					var segment_straight = true

					for card_index in range(start, start + 5):
						# ace is 1 but can also appear at end straight
						if card_index != 13 and appearances[card_index] != 1 or card_index == 13 and appearances[0] != 1:
							segment_straight = false
							break
					
					if segment_straight:
						is_straight = true
						break

				for suit in num_suites:
					if suit == 5:
						is_flush = true

						if best_hand <= PokerHand.FLUSH:
							if best_hand == PokerHand.FLUSH:
								hand_high_card = cmax(hand_high_card, highest)
								if hand_high_card == highest:
									best_five = five_cards
							else:
								hand_high_card = highest
								best_five = five_cards

							best_hand = PokerHand.FLUSH

				if pair_count == 2 and best_hand <= PokerHand.TWO_PAIR:
					best_hand = PokerHand.TWO_PAIR
					best_five = five_cards
				if pair_count == 1 and three_of_a_kind_count == 1 and best_hand <= PokerHand.FULL_HOUSE:
					best_hand = PokerHand.FULL_HOUSE
					best_five = five_cards

				if is_straight and is_flush:
					if best_hand == PokerHand.STRAIGHT_FLUSH:
						hand_high_card = cmax(highest, hand_high_card)
						if hand_high_card == highest:
							best_five = five_cards
					else:
						hand_high_card = highest
						best_five = five_cards

					best_hand = PokerHand.STRAIGHT_FLUSH
				elif is_straight and best_hand <= PokerHand.STRAIGHT:
					if best_hand == PokerHand.STRAIGHT:
						hand_high_card = cmax(highest, hand_high_card)
						if hand_high_card == highest:
							best_five = five_cards
					else:
						hand_high_card = highest
						best_five = five_cards

					best_hand = PokerHand.STRAIGHT
				elif is_flush and best_hand <= PokerHand.FLUSH:
					if best_hand == PokerHand.FLUSH:
						hand_high_card = cmax(highest, hand_high_card)
						if hand_high_card == highest:
							best_five = five_cards
					else:
						hand_high_card = highest
						best_five = five_cards

					best_hand = PokerHand.FLUSH


				total_highest = cmax(highest, total_highest)
				total_second_highest = cmax(second_highest, total_second_highest)

		other_high_card = total_second_highest if hand_high_card == total_highest else total_highest

		# print("THIS HAND HAS")
		# print(best_hand)
		# print(hand_high_card)
		# print(other_high_card)
		# print("the highest was ", total_highest)
		# print("the second highest was ", total_second_highest)

		if hand_index != 2 or not player_did_fold:
			if best_hand > overall_best_hand:
				overall_best_hand = best_hand
				overall_hand_high_card = hand_high_card
				overall_other_high_card = other_high_card
				player_hand_best = true if hand == hands[1] else false
				overall_best_five = best_five
			elif best_hand == overall_best_hand:
				if cmax(overall_hand_high_card, hand_high_card) == hand_high_card:
					overall_hand_high_card = hand_high_card
					overall_other_high_card = other_high_card
					player_hand_best = true if hand == hands[1] else false
					overall_best_five = best_five
				elif overall_hand_high_card == hand_high_card:
					if cmax(overall_other_high_card, other_high_card) == other_high_card:
						overall_other_high_card = other_high_card
						overall_best_five = best_five
						player_hand_best = true if hand == hands[1] else false

		get_node("Hand" + str(hand_index)).frame = best_hand

	for i in hands.size():
		for card in hands[i]:
			if card in overall_best_five:
				get_node("Hand" + str(i + 1)).material = null
			if card.face_down:
				await get_tree().create_timer(0.15).timeout
				card.flip()
	
	for i in range(1, 4):
		get_node("Hand" + str(i) + "Flipped").modulate.a = 0.0
		get_node("Hand" + str(i) + "Flipped").show()


		await Global.quick_tween(get_node("Hand" + str(i) + "Flipped"), "modulate:a", 1.0, 0.1).finished
		await get_tree().create_timer(0.2).timeout

		var tween = get_tree().create_tween()

		tween.tween_property(get_node("Hand" + str(i) + "Flipped"), "scale:y", 0.0, 0.15)
		tween.tween_property(get_node("Hand" + str(i) + "Flipped"), "visible", false, 0.0)
		tween.tween_property(get_node("Hand" + str(i)), "visible", true, 0.0)
		tween.tween_property(get_node("Hand" + str(i)), "scale:y", 1.0, 0.15)

		tween.play()

		await tween.finished

		get_node("Hand" + str(hand_index) + "Flipped").hide()

	
	await get_tree().create_timer(0.5).timeout

	# print("THE WINNING HAND")
	# print(overall_best_hand)
	# print(overall_hand_high_card)
	# print(overall_other_high_card)

	for card in cards:
		if not card in deck and not card in overall_best_five and not card.grayscale:
			card.toggle_grayscale()
	
	if player_hand_best:
		Global.change_money(pot)

	Global.current_bet = 0
	
	await get_tree().create_timer(2.0).timeout

	reset_game()

func return_home() -> void:
	for card in cards:
		card.show()
		card.z_index = 1
		if card.grayscale:
			card.toggle_grayscale()
		if not card.position.is_equal_approx(Vector2(40, 65)):
			card.move_to(Vector2(40, 65), 0)
			$Shuffle.play()
			if not card.face_down:
				card.flip()

			deck.push_back(card)

func reset_game() -> void:
	return_home()
	board = []
	hands = [[], [], []]
	pot = 0
	turn_number = 0
	in_for = [0, 0, 0]
	first_check = -1
	max_bet = 0
	did_action = false
	game_over = false
	player_did_fold = false
	$In1.text = "$0"
	$In2.text = "$0"
	$In3.text = "$0"
	$Pot.text = "$0"
	hide_buttons()
	$Bet.change_button($Bet.ButtonType.BET)

	for i in range(1, 4):
		get_node("Hand" + str(i)).show()

		var tween = get_tree().create_tween()

		tween.tween_property(get_node("Hand" + str(i)), "scale:y", 0.0, 0.15)
		tween.tween_property(get_node("Hand" + str(i)), "visible", false, 0.0)
		tween.tween_property(get_node("Hand" + str(i) + "Flipped"), "visible", true, 0.0)
		tween.tween_property(get_node("Hand" + str(i) + "Flipped"), "scale:y", 1.0, 0.15)

		tween.play()

		await tween.finished

		await get_tree().create_timer(0.1).timeout

		await Global.quick_tween(get_node("Hand" + str(i) + "Flipped"), "modulate:a", 0.0, 0.1).finished

		get_node("Hand" + str(i) + "Flipped").hide()
		get_node("Hand" + str(i)).hide()
		get_node("Hand" + str(i)).material = grayscale_material

	await get_tree().create_timer(3.0).timeout

	await deal()
	cpu_actions()

func hide_buttons() -> void:
	$Bet.get_node("Bet Menu/LineEdit").text = ""
	$Bet.hide()
	$Call.hide()
	$Check.hide()
	$Fold.hide()

func increase_pot(amount: int) -> void:
	pot += amount

	$Pot.text = "$" + str(pot)

func show_next_cards() -> void:
	did_action = false
	if board.size() == 0:
		await flop()
	elif board.size() == 3:
		await turn()
	elif board.size() == 4:
		await river()
	else:
		game_over = true
		calculate_win()

func cpu_actions() -> void:
	hide_buttons()

	# print("here on turn ", turn_number)
	# print(first_check)
	# print(in_for)

	await get_tree().create_timer(0.25).timeout

	if in_for[0] == in_for[1] and in_for[0] == in_for[2] and first_check == -1 and pot != 0 and did_action:
		did_action = false
		# print("showing turn ", turn_number)
		await show_next_cards()
		if game_over:
			return

	if first_check == ((turn_number) % 3) and first_check != -1 and did_action:
		did_action = false
		# print("showing turn ", turn_number)
		await show_next_cards()
		if game_over:
			return
		first_check = -1

	await get_tree().create_timer(randf_range(1, 2)).timeout

	if turn_number == 0:
		first_check = -1
		if hands[0][0].card_number == hands[0][1].card_number:
			var amount = randi_range(5, 15) + hands[0][1].card_number
			increase_pot(amount)
			in_for[0] = amount
			max_bet = amount
		elif hands[0][0].suit == hands[0][1].suit:
			var amount = randi_range(2, 10)
			increase_pot(amount)
			in_for[0] = amount
			max_bet = amount
		elif randf() > 0.75:
			var amount = randi_range(2, 5)
			increase_pot(amount)
			in_for[0] = amount
			max_bet = amount
		else:
			first_check = 0
	elif turn_number == 2:
		if pot != 0:
			if hands[0][0].card_number == hands[0][1].card_number:
				var increase = randi_range(2, 20)
				max_bet += increase
				increase_pot(max_bet - in_for[2])
				in_for[2] = max_bet
			elif hands[0][0].suit == hands[0][1].suit or randf() > 0.7:
				var increase = randi_range(1, 10)
				max_bet += increase
				increase_pot(max_bet - in_for[2])
				in_for[2] = max_bet
			else:
				increase_pot(max_bet - in_for[2])
				in_for[2] = max_bet
			first_check = -1
		else:
			first_check = 2
	else:
		if in_for[turn_number % 3] != max_bet:
			increase_pot(max_bet - in_for[turn_number % 3])
			in_for[turn_number % 3] = max_bet
			first_check = -1
		elif randf() > 0.9:
			var raise = randi_range(25, 100)
			increase_pot(raise)
			in_for[turn_number % 3] += raise
			max_bet += raise
			first_check = -1
		elif randf() > 0.7:
			var raise = randi_range(5, 25)
			increase_pot(raise)
			in_for[turn_number % 3] += raise
			max_bet += raise
			first_check = -1
		else:
			first_check = turn_number % 3
			
	turn_number += 1

	$In1.text = "$" + str(in_for[0])
	$In2.text = "$" + str(in_for[1])
	$In3.text = "$" + str(in_for[2])

	if turn_number % 3 == 1:
		if in_for[0] == in_for[1] and in_for[0] == in_for[2] and first_check == -1 and pot != 0 and did_action:
			did_action = false
			# print("showing turn ", turn_number)
			await show_next_cards()
			if game_over:
				return

		if first_check == ((turn_number - 1) % 3) and did_action:
			did_action = false
			# print("showing turn ", turn_number)
			await show_next_cards()
			if game_over:
				return
			first_check = -1

		if pot != 0:
			$Bet.change_button($Bet.ButtonType.RAISE)
		$Bet.show()

		if in_for[1] != max_bet:
			$Call.show()
			$Fold.show()
		else:
			$Check.show()
	else:
		cpu_actions()

func _ready() -> void:
	hide_buttons()

	hands = [[], [], []]
	for i in 13:
		for j in 4:
			var card = card_scene.instantiate()

			card.card_number = i + 1

			card.suit = j
			card.face_down = true

			card.position.x = 40
			card.position.y = 65

			cards.push_back(card)
			deck.push_back(card)

			add_child(card)
	
	await get_tree().create_timer(1.0).timeout

	await deal()

	cpu_actions()

	$Bet.bet.connect(func (amount: int):
		if amount > Global.money or amount == 0 or is_nan(amount) or (max_bet - in_for[1]) + amount > Global.money:
			$Bet.shake()
		else:
			turn_number += 1
			did_action = true
			max_bet += amount
			$In2.text = "$" + str(max_bet)
			increase_pot(max_bet - in_for[1])
			Global.current_bet = max_bet
			Global.change_money(in_for[1] - max_bet)
			in_for[1] = max_bet
			first_check = -1
			cpu_actions())
	
	$Call.was_pressed.connect(func ():
		if (max_bet - in_for[1]) > Global.money:
			$Call.shake()
		else:
			did_action = true
			turn_number += 1
			Global.change_money(in_for[1] - max_bet)
			increase_pot(max_bet - in_for[1])
			in_for[1] = max_bet
			Global.current_bet = max_bet
			$In2.text = "$" + str(in_for[1])
			first_check = -1
			cpu_actions())
	
	$Check.was_pressed.connect(func ():
		turn_number += 1
		did_action = true
		first_check = 1
		cpu_actions())
	
	$Fold.was_pressed.connect(func ():
		hide_buttons()
		player_did_fold = true
		Global.current_bet = 0
		hands[1][0].toggle_grayscale()
		hands[1][1].toggle_grayscale()
		while not game_over:
			await show_next_cards())
