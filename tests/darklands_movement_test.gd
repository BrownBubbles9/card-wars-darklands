extends SceneTree

const Movement = preload("res://scripts/darklands/darklands_movement.gd")

class Host:
	var dark_lanes := [null, null, null, null]
	var events := []
	var barriers := 0
	var over := false
	var remove_on_entry := -1
	var advance_on_entry := false
	var movement

	func dark_game_over() -> bool:
		return over

	func dark_enter_land(creature: Dictionary, lane: int) -> void:
		events.append(["enter", creature["uid"], lane])
		if remove_on_entry >= 0:
			dark_lanes[remove_on_entry] = null
		if advance_on_entry:
			advance_on_entry = false
			await movement.advance_all()

	func dark_breach(creature: Dictionary) -> void:
		events.append(["breach", creature["uid"]])
		if barriers == 0:
			over = true
			return
		barriers -= 1
		dark_lanes[0] = null

var failures := 0


func _initialize() -> void:
	await _test_advance_all()
	await _test_push_and_breach()
	await _test_breach_loss()
	await _test_entry_removes_queued_creature()
	await _test_nested_movement()
	print("DarkLands movement tests: %d failures" % failures)
	quit(1 if failures else 0)


func _card(uid: int) -> Dictionary:
	return {"uid": uid, "tokens": 0}


func _ok(condition: bool, label: String) -> void:
	if condition:
		print("ok   ", label)
	else:
		failures += 1
		printerr("FAIL ", label)


func _test_advance_all() -> void:
	var h := Host.new()
	h.dark_lanes = [_card(1), _card(2), _card(3), _card(4)]
	h.barriers = 1
	var movement = Movement.new(h)
	var moved: Array = await movement.advance_all()
	_ok(h.events == [["breach", 1], ["enter", 2, 0], ["enter", 3, 1], ["enter", 4, 2]] \
		and h.dark_lanes[3] == null and moved.size() == 4,
		"Invasion advances from moat to portal and resolves each event")


func _test_push_and_breach() -> void:
	var h := Host.new()
	h.dark_lanes = [_card(1), _card(2), _card(3), _card(4)]
	h.barriers = 1
	var movement = Movement.new(h)
	var moved: Array = await movement.advance(3)
	_ok(h.events == [["breach", 1], ["enter", 2, 0], ["enter", 3, 1], ["enter", 4, 2]] \
		and moved.size() == 4,
		"Advancing into occupied lands pushes the entire chain")


func _test_breach_loss() -> void:
	var h := Host.new()
	h.dark_lanes = [_card(1), _card(2), null, null]
	var movement = Movement.new(h)
	await movement.advance(1)
	_ok(h.over and h.events == [["breach", 1]] and h.dark_lanes[1]["uid"] == 2,
		"An unprotected breach stops the remaining movement")


func _test_entry_removes_queued_creature() -> void:
	var h := Host.new()
	h.dark_lanes = [null, _card(1), null, _card(2)]
	h.remove_on_entry = 3
	var movement = Movement.new(h)
	await movement.advance_all()
	_ok(h.events == [["enter", 1, 0]] and h.dark_lanes[3] == null,
		"Entry effects resolve before advancing the next creature")


func _test_nested_movement() -> void:
	var h := Host.new()
	var first := _card(1)
	var second := _card(2)
	h.dark_lanes = [null, null, first, second]
	h.movement = Movement.new(h)
	h.advance_on_entry = true
	await h.movement.advance_all()
	_ok(h.dark_lanes == [first, null, second, null] \
		and h.events == [["enter", 1, 1], ["enter", 1, 0], ["enter", 2, 2]],
		"Nested advances track creatures already moved in the outer movement")
