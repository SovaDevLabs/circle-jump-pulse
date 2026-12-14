extends SceneTree

var failures = 0
var checks = 0
var game
var screens

func _init():
	call_deferred("run")

func check(ok, label):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)
	else:
		print("PASS ", label)

func dispatch(event):
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		event.position = get_root().get_final_transform().xform(event.position)
		if event is InputEventMouseButton:
			event.global_position = event.position
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func mouse(at, pressed, button = BUTTON_LEFT):
	var event = InputEventMouseButton.new()
	event.button_index = button
	event.position = at
	event.pressed = pressed
	dispatch(event)

func touch(at, pressed, finger = 0):
	var event = InputEventScreenTouch.new()
	event.index = finger
	event.position = at
	event.pressed = pressed
	dispatch(event)

func tap(control):
	var at = center(control)
	touch(at, true)
	touch(at, false)

func key(code, pressed, echo = false):
	var event = InputEventKey.new()
	event.scancode = code
	event.pressed = pressed
	event.echo = echo
	dispatch(event)

func center(control):
	var rect = control.get_global_rect()
	return rect.position + rect.size * 0.5

func position_next_ring(horizontal_offset):
	var first = game.player.target
	for ring in get_nodes_in_group("circles"):
		if ring != first:
			ring.position = first.position + Vector2(horizontal_offset, -450)

func run():
	var temp = OS.get_environment("PULSE_TEST_HOME")
	if temp.empty() or not OS.get_user_data_dir().begins_with(temp + "/"):
		printerr("Run with scripts/test-game.sh to isolate the test saves.")
		quit(1)
		return

	game = load("res://Main.tscn").instance()
	get_root().add_child(game)
	screens = game.get_node("Screens")
	var hud = game.get_node("HUD")
	var field = get_root().get_visible_rect().size / 2
	for _frame in range(20):
		yield(self, "idle_frame")
	var screen_center = get_root().get_final_transform().xform(field)
	check(screen_center.distance_to(OS.window_size / 2) <= 1.0, "playfield stays centered")
	check(OS.low_processor_usage_mode and not game.get_node("Camera2D").smoothing_enabled,
			"menu is idle")
	seed(1988)
	var play = center(screens.title.get_node("Play"))
	mouse(play, true)
	mouse(play, false)
	check(game.active_run and not OS.low_processor_usage_mode, "Play starts a run")
	if not game.active_run or not is_instance_valid(game.player):
		quit(1)
		return
	var player = game.player
	var first = player.target
	check(player.transform.x.is_equal_approx(Vector2.UP), "first frame points up")
	mouse(field, true, BUTTON_RIGHT)
	mouse(field, false, BUTTON_RIGHT)
	touch(field, false, 7)
	key(KEY_SPACE, true, true)
	key(KEY_SPACE, false)
	check(player.target == first, "right clicks, releases and key repeat are ignored")

	# Place the next ring directly above the starting ship. The first
	# press must work before physics runs, even without mouse emulation.
	position_next_ring(0)
	var raw = InputEventScreenTouch.new()
	raw.index = 7
	raw.pressed = true
	raw.position = field
	get_root().unhandled_input(raw)
	check(player.target == null, "nonzero raw touch ID launches without a synthesized mouse event")
	var velocity = player.velocity
	touch(field, true, 8)
	touch(field, false, 8)
	mouse(field, true)
	mouse(field, false)
	check(velocity.distance_to(Vector2.UP * player.JUMP_SPEED) < 0.001 and player.velocity == velocity,
			"overlapping touch and mouse events cannot relaunch a flying ship")
	for _frame in range(40):
		yield(self, "idle_frame")
	var landed = game.active_run and is_instance_valid(player) and is_instance_valid(player.target)
	check(landed and game.score == 1 and game.bonus == 2 and get_nodes_in_group("circles").size() == 2,
			"first landing scores once and retires the old ring")
	if not landed:
		quit(1)
		return

	var ring = player.target
	var pause_at = center(hud.get_node("Pause"))
	touch(pause_at, true)
	touch(pause_at, false)
	check(paused and OS.low_processor_usage_mode and player.target == ring, "Pause consumes the tap")
	var before = player.global_transform
	mouse(field, true)
	mouse(field, false)
	key(KEY_SPACE, true)
	key(KEY_SPACE, false)
	for _frame in range(10):
		yield(self, "idle_frame")
	check(paused and player.global_transform == before and player.target == ring, "paused input cannot launch")
	var resume_at = center(hud.get_node("PausePanel/Content/Resume"))
	touch(resume_at, true)
	touch(resume_at, false)
	check(not paused and player.target == ring and not OS.low_processor_usage_mode, "Resume consumes the tap")
	game._notification(MainLoop.NOTIFICATION_WM_FOCUS_OUT)
	check(paused, "focus loss pauses the run")
	key(KEY_ESCAPE, true)
	key(KEY_ESCAPE, false)
	check(not paused, "Escape resumes the run")
	game._check_suspend(game.last_tick_ms + 100)
	check(not paused, "a slow frame does not pause play")
	game._check_suspend(game.last_tick_ms + 1500)
	check(paused and player.target == ring, "suspension pauses before the next orbit step")
	game.resume_game()

	ring.mode = ring.Modes.LIMITED
	for _frame in range(100):
		yield(self, "idle_frame")
	check(game.active_run and game.bonus == 1 and ring.current_orbits == 1, "one lap resets the bonus")
	for _frame in range(190):
		yield(self, "idle_frame")
	check(not game.active_run and OS.low_processor_usage_mode and screens.current_screen == screens.get_node("EnterNameScreen"),
			"the third lap ends the run")
	if game.active_run:
		quit(1)
		return
	var entry = screens.get_node("EnterNameScreen")
	var save_button = entry.get_node("MarginContainer/VBoxContainer/VBoxContainer2/CenterContainer/Next")
	tap(entry.get_node("MarginContainer/VBoxContainer/Keys/row2").get_child(0))
	tap(save_button)
	check(game.best_score() == 1 and game.highscores[0].name == "Q" and screens.current_screen.name == "GameOverScreen",
			"on-screen keyboard and Save score open the results")
	for _frame in range(30):
		yield(self, "idle_frame")

	# A miss must work through physics and input alone. Calling die()
	# directly here would hide a broken viewport exit on scaled displays.
	for direction in [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP]:
		tap(screens.results.get_node("Actions/Play"))
		check(game.active_run and game.score == 0 and get_nodes_in_group("circles").size() == 2,
				"Play again starts a clean run for " + str(direction))
		if not game.active_run or not is_instance_valid(game.player):
			quit(1)
			return
		player = game.player
		if direction == Vector2.UP:
			# Leave a clear path for a first-frame launch.
			position_next_ring(150)
			mouse(field, true)
			mouse(field, false)
		else:
			for _frame in range(100):
				yield(self, "idle_frame")
				if player.transform.x.dot(direction) > 0.995:
					break
			if direction == Vector2.LEFT:
				key(KEY_SPACE, true)
				key(KEY_SPACE, false)
			else:
				touch(field, true, 42)
				touch(field, false, 42)
		check(player.target == null and player.velocity.normalized().dot(direction) > 0.995,
				"launch toward " + str(direction))
		for _frame in range(60):
			yield(self, "idle_frame")
		check(not game.active_run and not is_instance_valid(player) and not hud.active and
				screens.current_screen == screens.get_node("GameOverScreen") and
				screens.results.is_visible_in_tree() and screens.current_screen.content.modulate.a > 0.99 and
				get_nodes_in_group("circles").empty(), "miss shows Game over for " + str(direction))
		if game.active_run:
			quit(1)
			return

	tap(screens.results.get_node("Actions/Home"))
	for _frame in range(20):
		yield(self, "idle_frame")
	check(screens.current_screen == screens.get_node("TitleScreen") and screens.title.is_visible_in_tree(),
			"Home returns to title after a miss")
	mouse(play, true)
	mouse(play, false)
	player = game.player
	position_next_ring(0)
	touch(field, true)
	touch(field, false)
	for _frame in range(140):
		yield(self, "idle_frame")
		if game.score == 1 and player.transform.x.y > 0.995:
			break
	check(game.score == 1 and is_instance_valid(player.target), "land again after returning home")
	touch(field, true)
	touch(field, false)
	for _frame in range(60):
		yield(self, "idle_frame")
	check(not game.active_run and screens.current_screen == entry and entry.name_field.text.empty(),
			"a miss after scoring opens a fresh name field")
	tap(save_button)
	for _frame in range(30):
		yield(self, "idle_frame")
	check(screens.current_screen == screens.get_node("GameOverScreen") and
			screens.results.get_node("Scores").get_child_count() == 2, "save with a blank name and show both scores")

	var saves = get_root().get_node("settings")
	var rows = [{"name": "Bad", "score": "invalid"}]
	for n in range(1, 13):
		rows.append({"name": "Player", "score": n})
	saves.save_scores(rows)
	var filtered = saves.load_scores()
	check(filtered.size() == 10 and filtered[0].score == 12 and filtered[-1].score == 3,
			"saved scores are validated, sorted and capped")
	check(game.get_node("Music").stream.loop and game.get_node("Screens/Click").stream != null,
			"packed audio resources load and music loops")

	game.highscores = filtered
	var score_hash = File.new().get_sha256(saves.SCORE_FILE)
	tap(screens.results.get_node("Actions/Play"))
	position_next_ring(0)
	mouse(field, true)
	mouse(field, false)
	for _frame in range(40):
		yield(self, "idle_frame")
	# The second jump misses while the camera is still following the ship.
	mouse(field, true)
	mouse(field, false)
	for _frame in range(60):
		yield(self, "idle_frame")
	check(game.score == 1 and screens.current_screen == screens.get_node("GameOverScreen") and
			screens.results.get_node("Scores").get_child_count() == 10 and
			not score_hash.empty() and File.new().get_sha256(saves.SCORE_FILE) == score_hash,
			"a low score skips name entry and leaves the full leaderboard intact")

	# Exercise real misses and deferred cleanup without drawing every frame.
	VisualServer.render_loop_enabled = false
	var baseline = get_node_count()
	for attempt in range(100):
		screens.change_screen(null)
		game.new_game()
		game.pause_game()
		game.resume_game()
		position_next_ring(150)
		game.player.jump()
		for _frame in range(55):
			yield(self, "idle_frame")
		if is_instance_valid(game.player) or not get_nodes_in_group("circles").empty() or get_node_count() != baseline:
			printerr("Cleanup failed on restart ", attempt + 1)
			quit(1)
			return
	check(get_node_count() == baseline, "100 restarts leave the same number of live nodes")
	print("Pulse checks: ", checks, ", failures: ", failures)
	quit(1 if failures else 0)
